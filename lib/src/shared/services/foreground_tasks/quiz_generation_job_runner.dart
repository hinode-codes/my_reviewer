// lib/src/features/learn/services/quiz_generation_job_runner.dart
import 'dart:async';
import 'dart:convert';

import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_job_payload.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/repositories/deck_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/question_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_category_repository.dart';
import 'package:my_reviewer/src/features/learn/services/quiz_source_loader.dart';
import 'package:my_reviewer/src/features/learn/transfer/quiz_json_codec.dart';
import 'package:my_reviewer/src/features/learn/transfer/quiz_json_models.dart';
 import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/models/job/job_cancelled_exception.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_read_repository.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_write_repository.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/gemini_ocr_engine.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/gemini_quiz_generator_engine.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/ocr_prompt.dart';
import 'package:my_reviewer/src/shared/utils/retry.dart';

class QuizGenerationJobRunner {
  QuizGenerationJobRunner({
    required this._engine,
    required this._jobReadRepo,
    required this._jobWriteRepo,
    required this._sourceLoader,
    required this._categoryRepository,
    required this._questionRepository,
    required this._deckRepository,
    this._parser = const QuizJsonParser(),
  });

  final GeminiQuizGeneratorEngine _engine;
  final IJobReadRepository _jobReadRepo;
  final IJobWriteRepository _jobWriteRepo;
  final QuizSourceLoader _sourceLoader;
  final QuizCategoryRepository _categoryRepository;
  final QuestionRepository _questionRepository;
  final DeckRepository _deckRepository;
  final QuizJsonParser _parser;

  OcrStreamSession? _activeSession;
  void Function()? _abortActiveJob;

  Future<void> abort() async {
    _abortActiveJob?.call();
    await _activeSession?.cancel();
  }

  Future<bool> run(
    JobModel job, {
    required Future<void> Function(
      QuizGenerationJobPayload payload,
      int generatedSoFar,
    )
    onProgress,
    required Future<void> Function(QuizGenerationJobResult result)
    onJobSucceeded,
    required Future<void> Function(String errorMessage) onJobFailed,
  }) async {
    logger.info('Processing quiz generation job ${job.id}');

    final jobDone = Completer<void>();
    jobDone.future.ignore();

    void abortThisJob() {
      if (!jobDone.isCompleted) {
        jobDone.completeError(JobCancelledException(job.id));
      }
    }

    _abortActiveJob = abortThisJob;

    final resumePrefix = _completeBalancedPrefix(job.partialOutput);
    final buffer = StringBuffer(resumePrefix);
    final baseElapsedMs = job.elapsedMs;
    final stopwatch = Stopwatch()..start();
    int currentElapsedMs() => baseElapsedMs + stopwatch.elapsedMilliseconds;

    StreamSubscription<String>? chunkSubscription;

    final statusSubscription = _jobReadRepo.watchJobStatus(job.id).listen((
      status,
    ) {
      final isStillOurs =
          status == JobStatus.running || status == JobStatus.succeeded;
      if (!isStillOurs) {
        unawaited(_activeSession?.cancel());
        unawaited(chunkSubscription?.cancel());
        abortThisJob();
      }
    });

    final heartbeatTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      unawaited(
        _jobWriteRepo
            .checkpoint(jobId: job.id, elapsedMs: currentElapsedMs())
            .catchError((_) => true),
      );
    });

    try {
      final payload = QuizGenerationJobPayload.fromRawJson(job.payload);
      if (!payload.hasAnySource) {
        throw StateError('Quiz generation job has no source material.');
      }

      final alreadyGenerated = _parseGeneratedItems(resumePrefix).length;
      await onProgress(payload, alreadyGenerated);

      final material = await _sourceLoader.load(payload);
      if (material.isEmpty) {
        throw StateError('Loaded study material was empty.');
      }

      final remainingCount = (payload.questionCount - alreadyGenerated).clamp(
        0,
        100,
      );

      if (remainingCount > 0) {
        final stillActiveAtStart = await _jobWriteRepo.checkpoint(
          jobId: job.id,
          elapsedMs: currentElapsedMs(),
        );
        if (!stillActiveAtStart) {
          logger.info('Quiz generation job ${job.id} was cancelled');
          return false;
        }

        final session = _engine.startGeneration(
          payload: payload,
          material: material,
          remainingCount: remainingCount,
          prefillLines: resumePrefix,
        );
        _activeSession = session;

        var lastReportedCount = alreadyGenerated;

        chunkSubscription = session.stream.listen(
          (chunk) async {
            try {
              chunkSubscription?.pause();
              buffer.write(chunk);

              final snapshot = buffer.toString();
              final stillActive = await _jobWriteRepo.checkpoint(
                jobId: job.id,
                partialOutput: snapshot,
                elapsedMs: currentElapsedMs(),
              );

              if (!stillActive && !jobDone.isCompleted) {
                jobDone.completeError(JobCancelledException(job.id));
                await chunkSubscription?.cancel();
              } else {
                final currentCount = _parseGeneratedItems(snapshot).length;
                if (currentCount > lastReportedCount) {
                  lastReportedCount = currentCount;
                  unawaited(onProgress(payload, currentCount));
                }
                chunkSubscription?.resume();
              }
            } catch (e) {
              if (!jobDone.isCompleted) {
                jobDone.completeError(e);
              }
            }
          },
          onDone: () {
            if (!jobDone.isCompleted) jobDone.complete();
          },
          onError: (Object e) {
            if (!jobDone.isCompleted) jobDone.completeError(e);
          },
          cancelOnError: true,
        );

        await jobDone.future;
      }

      final result = await _persistSuccess(
        job: job,
        payload: payload,
        material: material,
        rawOutput: buffer.toString(),
        elapsedMs: currentElapsedMs(),
      );

      await onJobSucceeded(result);
      logger.info(
        'Quiz generation succeeded: ${result.questionsCreated} created, '
        '${result.questionsDeduplicated} deduplicated',
      );
      return true;
    } on JobCancelledException {
      logger.info('Quiz generation job ${job.id} cancelled');
      await _jobWriteRepo.savePartialOutput(
        jobId: job.id,
        partialOutput: buffer.toString(),
        elapsedMs: currentElapsedMs(),
      );
      return false;
    } catch (error) {
      final terminalError = error.toString();
      logger.error('Error generating quiz: $terminalError');

      final partialOutput = buffer.toString();
      await _jobWriteRepo.recordFailure(
        jobId: job.id,
        errorMessage: terminalError,
        retryDelay: computeRetryDelay(
          attempt: job.attempts,
          baseDelay: OcrEngineConfig.retryBackoff,
          maxDelay: OcrEngineConfig.maxRetryDelay,
        ),
        partialOutput: partialOutput,
        elapsedMs: partialOutput.isEmpty ? 0 : currentElapsedMs(),
      );

      await onJobFailed(terminalError);
      return false;
    } finally {
      heartbeatTimer.cancel();
      stopwatch.stop();
      await chunkSubscription?.cancel().timeout(
        const Duration(seconds: 5),
        onTimeout: () {},
      );
      await statusSubscription.cancel();

      if (identical(_abortActiveJob, abortThisJob)) {
        _abortActiveJob = null;
      }
      _activeSession = null;
    }
  }

  Future<QuizGenerationJobResult> _persistSuccess({
    required JobModel job,
    required QuizGenerationJobPayload payload,
    required PreparedQuizMaterial material,
    required String rawOutput,
    required int elapsedMs,
  }) async {
    final items = _parseGeneratedItems(rawOutput);
    if (items.isEmpty) {
      throw StateError('Model output contained no valid questions.');
    }

    final categoryIdByNormalizedName = <String, String>{};
    final orderedUniqueQuestionIds = <String>[];
    final seenQuestionIds = <String>{};
    var questionsCreated = 0;
    var questionsDeduplicated = 0;

    for (final item in items) {
      final effectiveCategory = payload.categoryName?.trim().isNotEmpty == true
          ? payload.categoryName!.trim()
          : item.categoryName;

      String? categoryId;
      if (effectiveCategory != null && effectiveCategory.isNotEmpty) {
        final key = effectiveCategory.toLowerCase();
        categoryId = categoryIdByNormalizedName[key];
        if (categoryId == null) {
          final category = await _categoryRepository.getOrCreate(
            effectiveCategory,
          );
          categoryId = category.id;
          categoryIdByNormalizedName[key] = categoryId;
        }
      }

      final draft = QuestionDraft(
        categoryId: categoryId,
        sourceDocId: material.primarySourceDocId,
        kind: item.draft.kind,
        difficulty: item.draft.difficulty,
        origin: QuestionOrigin.generated,
        prompt: item.draft.prompt,
        explanation: item.draft.explanation,
        options: item.draft.options,
      );

      final persisted = await _questionRepository.createOrGetExisting(draft);
      if (persisted.created) {
        questionsCreated++;
      } else {
        questionsDeduplicated++;
      }

      if (seenQuestionIds.add(persisted.question.id)) {
        orderedUniqueQuestionIds.add(persisted.question.id);
      }
    }

    // Patch 1: Guard against the target deck being deleted while generation was
    // in flight (including a race right before appendQuestions), falling back
    // to creating a new deck so generated questions aren't orphaned.
    String? deckId = payload.targetDeckId?.trim();
    String? deckName = payload.deckName?.trim();
    var appendedToExisting = false;

    if (deckId != null && deckId.isNotEmpty) {
      final existingDeck = await _deckRepository.getById(deckId);
      if (existingDeck != null) {
        try {
          await _deckRepository.appendQuestions(
            deckId,
            orderedUniqueQuestionIds,
          );
          deckName = existingDeck.name;
          appendedToExisting = true;
        } catch (_) {
          final stillExists = await _deckRepository.getById(deckId);
          if (stillExists != null) rethrow;
          logger.error(
            'Target deck $deckId was deleted during generation; creating a new deck instead.',
          );
        }
      } else {
        logger.error(
          'Target deck $deckId no longer exists; creating a new deck instead.',
        );
      }
    }

    if (!appendedToExisting) {
      final resolvedName = (deckName == null || deckName.isEmpty)
          ? _fallbackDeckName(items)
          : deckName;
      final createdDeck = await _deckRepository.create(
        name: resolvedName,
        description: payload.deckDescription,
        origin: DeckOrigin.generated,
        questionIds: orderedUniqueQuestionIds,
      );
      deckId = createdDeck.id;
      deckName = createdDeck.name;
    }

    final result = QuizGenerationJobResult(
      deckId: deckId,
      deckName: deckName,
      questionsCreated: questionsCreated,
      questionsDeduplicated: questionsDeduplicated,
      questionIds: orderedUniqueQuestionIds,
    );

    final marked = await _jobWriteRepo.markSucceeded(
      job.id,
      finalOutput: result.toRawJson(),
      elapsedMs: elapsedMs,
    );
    if (!marked) {
      throw JobCancelledException(job.id);
    }

    return result;
  }

  /// Extracts complete top-level JSON objects via string-aware brace-depth
  /// scanning, tolerating code fences, numbered prefixes, multi-line objects,
  /// JSON arrays, wrapper objects, and truncated trailing output.
  ({List<dynamic> objects, int lastCompleteEndIndex})
  _extractCompleteJsonObjects(String raw) {
    final objects = [];
    var depth = 0;
    var inString = false;
    var escaped = false;
    var objectStart = -1;
    var lastCompleteEndIndex = 0;

    for (var i = 0; i < raw.length; i++) {
      final ch = raw.codeUnitAt(i);

      if (inString) {
        if (escaped) {
          escaped = false;
        } else if (ch == 0x5C /* \ */ ) {
          escaped = true;
        } else if (ch == 0x22 /* " */ ) {
          inString = false;
        }
        continue;
      }

      if (ch == 0x22 /* " */ ) {
        inString = true;
        continue;
      }

      if (ch == 0x7B /* { */ ) {
        if (depth == 0) {
          objectStart = i;
        }
        depth++;
      } else if (ch == 0x7D /* } */ ) {
        if (depth > 0) {
          depth--;
          if (depth == 0 && objectStart >= 0) {
            lastCompleteEndIndex = i + 1;
            final slice = raw.substring(objectStart, i + 1);
            try {
              final decoded = jsonDecode(slice);
              if (decoded is Map<String, dynamic>) {
                // Unwrap if the model emitted `{"questions": [...]}` instead
                // of bare JSONL question objects.
                if (!decoded.containsKey('prompt') &&
                    decoded['questions'] is List) {
                  for (final entry in decoded['questions'] as List) {
                    if (entry is Map<String, dynamic>) {
                      objects.add(entry);
                    }
                  }
                } else {
                  objects.add(decoded);
                }
              }
            } catch (_) {
              // Malformed object: skip while still advancing past its closing brace.
            }
            objectStart = -1;
          }
        }
      }
    }

    return (objects: objects, lastCompleteEndIndex: lastCompleteEndIndex);
  }

  List<ImportedQuestionItem> _parseGeneratedItems(String raw) {
    if (raw.trim().isEmpty) return const [];

    final extracted = _extractCompleteJsonObjects(raw).objects;
    if (extracted.isEmpty) return const [];

    final parsed = _parser.parse(jsonEncode(extracted), strict: false);
    return parsed.bundle?.questions ?? const [];
  }

  /// Keeps only balanced top-level JSON objects so a resume never continues
  /// mid-object, even if the model emitted multi-line JSON.
  String _completeBalancedPrefix(String? s) {
    if (s == null || s.isEmpty) return '';
    final endIndex = _extractCompleteJsonObjects(s).lastCompleteEndIndex;
    if (endIndex <= 0) return '';
    return '${s.substring(0, endIndex)}\n';
  }

  String _fallbackDeckName(List<ImportedQuestionItem> items) {
    for (final item in items) {
      final cat = item.categoryName?.trim();
      if (cat != null && cat.isNotEmpty) {
        return '$cat Quiz';
      }
    }
    return 'Generated Quiz';
  }
}

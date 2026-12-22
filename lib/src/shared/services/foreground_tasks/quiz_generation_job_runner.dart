import 'dart:async';
import 'dart:convert';
import 'dart:io';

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
import 'package:my_reviewer/src/features/scanned_documents/models/scan/pending_scan_page.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_write_repository.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/models/job/job_cancelled_exception.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_read_repository.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_write_repository.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/gemini_ocr_engine.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/gemini_quiz_generator_engine.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/ocr_prompt.dart';
import 'package:my_reviewer/src/shared/utils/retry.dart';
import 'package:my_reviewer/src/shared/utils/strings.dart';
import 'package:path/path.dart' as p;

class QuizGenerationJobRunner {
  QuizGenerationJobRunner({
    required this._engine,
    required this._jobReadRepo,
    required this._jobWriteRepo,
    required this._sourceLoader,
    required this._categoryRepository,
    required this._questionRepository,
    required this._deckRepository,
    required this._documentReadRepo,
    required this._documentWriteRepo,
    String Function()? idGenerator,
    this._parser = const QuizJsonParser(),
  }) : _idGenerator = idGenerator ?? generateId;

  final GeminiQuizGeneratorEngine _engine;
  final IJobReadRepository _jobReadRepo;
  final IJobWriteRepository _jobWriteRepo;
  final QuizSourceLoader _sourceLoader;
  final QuizCategoryRepository _categoryRepository;
  final QuestionRepository _questionRepository;
  final DeckRepository _deckRepository;
  final IScannedDocumentReadRepository _documentReadRepo;
  final IScannedDocumentWriteRepository _documentWriteRepo;
  final String Function() _idGenerator;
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

      final alreadyGeneratedItems = _parseGeneratedItems(resumePrefix);
      final alreadyGenerated = alreadyGeneratedItems.length;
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

        final hasForcedCategory =
            payload.categoryName?.trim().isNotEmpty ?? false;
        final existingCategoryNames = <String>[];
        if (!hasForcedCategory) {
          final dbCategories = await _categoryRepository.watchAll().first;
          existingCategoryNames.addAll([for (final c in dbCategories) c.name]);
          // Include categories from already-generated lines on resume so the
          // continuation batch stays consistent before persistence runs.
          for (final item in alreadyGeneratedItems) {
            final resumedCategory = item.categoryName?.trim();
            if (resumedCategory != null && resumedCategory.isNotEmpty) {
              existingCategoryNames.add(resumedCategory);
            }
          }
        }

        final session = _engine.startGeneration(
          payload: payload,
          material: material,
          remainingCount: remainingCount,
          existingCategories: existingCategoryNames,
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

    String? deckId = payload.targetDeckId?.trim();
    String? deckName = payload.deckName?.trim();
    final existingDeck = (deckId != null && deckId.isNotEmpty)
        ? await _deckRepository.getById(deckId)
        : null;
    final fallbackName = _fallbackDeckName(items);
    final preferredGroupName =
        existingDeck?.name ??
        ((deckName != null && deckName.isNotEmpty) ? deckName : fallbackName);

    var savedDocuments = false;
    String? savedGroupId;
    String? savedGroupName;
    var savedDocIds = const <String>[];
    String? saveDocumentsError;

    if (payload.saveScannedDocuments && payload.tempImagePaths.isNotEmpty) {
      final current = await _jobReadRepo.getById(job.id);
      if (current?.status != JobStatus.running) {
        throw JobCancelledException(job.id);
      }

      final outcome = await _saveScannedDocumentsIndependently(
        tempImagePaths: payload.tempImagePaths,
        preferredGroupName: preferredGroupName,
      );
      savedDocuments = outcome.saved;
      savedGroupId = outcome.groupId;
      savedGroupName = outcome.groupName;
      savedDocIds = outcome.savedDocIds;
      saveDocumentsError = outcome.error;
    }

    final primarySourceDocId =
        material.primarySourceDocId ??
        (savedDocIds.isNotEmpty ? savedDocIds.first : null);

    // Pre-seed with current DB categories so minor casing/whitespace drift
    // reuses the existing category row instead of creating duplicates.
    final existingCategories = await _categoryRepository.watchAll().first;
    final categoryIdByNormalizedName = <String, String>{};
    for (final category in existingCategories) {
      final normalized = category.name.trim().toLowerCase();
      if (normalized.isNotEmpty) {
        categoryIdByNormalizedName.putIfAbsent(normalized, () => category.id);
      }
    }

    final orderedUniqueQuestionIds = <String>[];
    final seenQuestionIds = <String>{};
    var questionsCreated = 0;
    var questionsDeduplicated = 0;
    final forcedCategory = payload.categoryName?.trim();

    for (final item in items) {
      final itemCategory = item.categoryName?.trim();
      final effectiveCategory =
          (forcedCategory != null && forcedCategory.isNotEmpty)
          ? forcedCategory
          : itemCategory;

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
        sourceDocId: primarySourceDocId,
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

    var appendedToExisting = false;

    if (deckId != null && deckId.isNotEmpty) {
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
          ? fallbackName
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

    final allSourceDocIds = <String>{...material.sourceDocIds, ...savedDocIds};
    if (deckId != null && allSourceDocIds.isNotEmpty) {
      try {
        await _deckRepository.addSourceDocuments(deckId, allSourceDocIds);
      } catch (error) {
        // Non-fatal: the deck and questions are already persisted (for example,
        // if the target deck was deleted right after appendQuestions).
        logger.error(
          'Failed recording source documents for deck $deckId: $error',
        );
      }
    }
    final result = QuizGenerationJobResult(
      deckId: deckId,
      deckName: deckName,
      questionsCreated: questionsCreated,
      questionsDeduplicated: questionsDeduplicated,
      questionIds: orderedUniqueQuestionIds,
      savedDocuments: savedDocuments,
      savedGroupId: savedGroupId,
      savedGroupName: savedGroupName,
      saveDocumentsError: saveDocumentsError,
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

  Future<
    ({
      bool saved,
      String? groupId,
      String? groupName,
      List<String> savedDocIds,
      String? error,
    })
  >
  _saveScannedDocumentsIndependently({
    required List<String> tempImagePaths,
    required String preferredGroupName,
  }) async {
    try {
      final existingPaths = <String>[];
      var missingCount = 0;

      for (final path in tempImagePaths) {
        if (await File(path).exists()) {
          existingPaths.add(path);
        } else {
          missingCount++;
        }
      }

      if (existingPaths.isEmpty) {
        throw StateError('Scanned image files are no longer available.');
      }

      final groupId = _idGenerator();
      final groupName = await _resolveUniqueGroupName(preferredGroupName);
      final pages = <PendingScanPage>[
        for (var i = 0; i < existingPaths.length; i++)
          PendingScanPage(
            id: _idGenerator(),
            name: 'Page ${i + 1}',
            sourceAbsolutePath: existingPaths[i],
            ext: _extractExtension(existingPaths[i]),
          ),
      ];

      await _documentWriteRepo.saveScannedDocuments(
        groupId: groupId,
        groupName: groupName,
        pages: pages,
      );

      final warning = missingCount > 0
          ? '$missingCount scanned image(s) were missing and skipped.'
          : null;
      if (warning != null) {
        logger.error(warning);
      }

      return (
        saved: true,
        groupId: groupId,
        groupName: groupName,
        savedDocIds: [for (final page in pages) page.id],
        error: warning,
      );
    } catch (error) {
      logger.error(
        'Failed saving quick-scanned documents after quiz generation: $error',
      );
      return (
        saved: false,
        groupId: null,
        groupName: null,
        savedDocIds: const <String>[],
        error: error.toString(),
      );
    }
  }

  Future<String> _resolveUniqueGroupName(String preferredName) async {
    final trimmed = preferredName.trim();
    final base = trimmed.isEmpty ? 'Generated Quiz' : trimmed;
    final existingGroups = await _documentReadRepo
        .getAllScannedDocumentGroups();
    final existingNames = {
      for (final group in existingGroups) group.name.trim().toLowerCase(),
    };

    if (!existingNames.contains(base.toLowerCase())) {
      return base;
    }

    final now = DateTime.now();
    final withTimestamp = '${base}_${_formatTimestamp(now)}';
    if (!existingNames.contains(withTimestamp.toLowerCase())) {
      return withTimestamp;
    }

    return '${base}_${now.millisecondsSinceEpoch}';
  }

  static String _formatTimestamp(DateTime now) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${now.year}${two(now.month)}${two(now.day)}_'
        '${two(now.hour)}${two(now.minute)}${two(now.second)}';
  }

  static String _extractExtension(String path) {
    final raw = p.extension(path).replaceFirst('.', '').toLowerCase();
    return raw.isEmpty ? 'jpg' : raw;
  }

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
            } catch (_) {}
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

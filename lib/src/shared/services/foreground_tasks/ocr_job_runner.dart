import 'dart:async';

import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/ocr_job_payload.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_transcription_write_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/group_storage_layout.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/strings.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/models/job/job_cancelled_exception.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_read_repository.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_write_repository.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/gemini_ocr_engine.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/ocr_layout.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/ocr_prompt.dart';
import 'package:my_reviewer/src/shared/utils/retry.dart';

class OcrJobRunner {
  OcrJobRunner({
    required this._engine,
    required this._jobReadRepo,
    required this._jobWriteRepo,
    required this._documentDao,
    required this._storageLayout,
    required this._transcriptionRepo,
  });

  final GeminiOcrEngine _engine;
  final IJobReadRepository _jobReadRepo;
  final IJobWriteRepository _jobWriteRepo;
  final ScannedDocumentDao _documentDao;
  final GroupStorageLayout _storageLayout;
  final ITranscriptionWriteRepository _transcriptionRepo;

  OcrStreamSession? _activeSession;
  void Function()? _abortActiveJob;

  /// Aborts the in-flight job so a stopped stream never resolves as success.
  Future<void> abort() async {
    _abortActiveJob?.call();
    await _activeSession?.cancel();
  }

  /// Runs [job] to completion, returning `true` if the job succeeded.
  Future<bool> run(
    JobModel job, {
    required Future<void> Function(OcrJobPayload payload) onJobStarted,
    required Future<void> Function(String errorMessage) onJobFailed,
  }) async {
    logger.info("Processing ${job.id}");

    final jobDone = Completer<void>();
    jobDone.future.ignore();

    void abortThisJob() {
      if (!jobDone.isCompleted) {
        jobDone.completeError(JobCancelledException(job.id));
      }
    }

    _abortActiveJob = abortThisJob;

    final resumeText = _completeLinesOnly(job.partialOutput);
    final buffer = StringBuffer(resumeText);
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
      final payload = OcrJobPayload.fromRawJson(job.payload);
      await onJobStarted(payload);

      final doc = await _documentDao.getDocument(payload.docId);
      final absoluteImagePath = _storageLayout.pageAbsolutePath(
        doc.groupId,
        doc.id,
        doc.ext,
      );
      final stillActiveAtStart = await _jobWriteRepo.checkpoint(
        jobId: job.id,
        elapsedMs: currentElapsedMs(),
      );

      if (!stillActiveAtStart) {
        logger.info("Transcription has been cancelled");
        return false;
      }

      final session = _engine.startTranscription(
        absoluteImagePath: absoluteImagePath,
        prefillText: resumeText,
      );
      _activeSession = session;

      chunkSubscription = session.stream.listen(
        (chunk) async {
          try {
            chunkSubscription?.pause();
            buffer.write(chunk);

            final stillActive = await _jobWriteRepo.checkpoint(
              jobId: job.id,
              partialOutput: buffer.toString(),
              elapsedMs: currentElapsedMs(),
            );

            if (!stillActive && !jobDone.isCompleted) {
              jobDone.completeError(JobCancelledException(job.id));
              await chunkSubscription?.cancel();
            } else {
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

      await _persistSuccess(
        job: job,
        payload: payload,
        rawOutput: buffer.toString(),
        elapsedMs: currentElapsedMs(),
      );

      logger.info("SUCCESS!");
      return true;
    } on JobCancelledException {
      logger.info("Transcription has been cancelled");
      await _jobWriteRepo.savePartialOutput(
        jobId: job.id,
        partialOutput: buffer.toString(),
        elapsedMs: currentElapsedMs(),
      );

      return false;
    } catch (error) {
      final terminalError = error.toString();
      logger.error("Error transcribing $terminalError");
      logger.info("ATTEMPTS BEFORE RETRY: ${job.attempts}");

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
        onTimeout: () {
          logger.info("Chunk Subscription cancellation exceeded 5 seconds!");
        },
      );
      await statusSubscription.cancel();

      if (identical(_abortActiveJob, abortThisJob)) {
        _abortActiveJob = null;
      }
      _activeSession = null;
    }
  }

  Future<void> _persistSuccess({
    required JobModel job,
    required OcrJobPayload payload,
    required String rawOutput,
    required int elapsedMs,
  }) async {
    final ocrLines = parseOcrLines(rawOutput);
    logger.info("Parsed ${ocrLines.length} OCR lines");

    final finalOutput = ocrLines.isEmpty
        ? rawOutput
        : layoutToMarkdown(ocrLines);
    final wordCount = countWords(finalOutput);

    // Re-read: the page may have moved since the job started.
    final doc = await _documentDao.getDocument(payload.docId);

    // Must run before markSucceeded: the controller reads the transcription
    // row as soon as the job flips to succeeded.
    await _transcriptionRepo.saveTranscription(
      groupId: doc.groupId,
      docId: payload.docId,
      content: finalOutput,
      jsonlContent: ocrLines.isNotEmpty ? rawOutput : null,
      timeMsToTranscribe: elapsedMs,
      timeMsToRead: estimateReadTimeMs(wordCount),
      wordCount: wordCount,
      ext: payload.ext,
      alongside: () async {
        final marked = await _jobWriteRepo.markSucceeded(
          job.id,
          finalOutput: "",
          elapsedMs: elapsedMs,
        );
        if (!marked) {
          throw JobCancelledException(job.id);
        }
      },
    );
  }

  /// Keeps only complete JSON lines so a resume never continues mid-object.
  String _completeLinesOnly(String? s) {
    if (s == null || s.isEmpty) {
      return "";
    }

    final cut = s.lastIndexOf('\n');

    return cut < 0 ? "" : s.substring(0, cut + 1);
  }
}

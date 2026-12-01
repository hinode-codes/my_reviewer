import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/main.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/ocr_job_payload.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/lazy_async_resource.dart';
import 'package:my_reviewer/src/locators/background_locator.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/models/job_cancelled_exception.dart';
import 'package:my_reviewer/src/shared/models/job_model.dart';
import 'package:my_reviewer/src/shared/models/storage/storage_root.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_read_repository.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_write_repository.dart';

import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_edge_ai_llama/flutter_edge_ai_llama.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';

@pragma("vm:entry-point")
void startOcrForegroundTask() {
  FlutterForegroundTask.setTaskHandler(OcrForegroundTask());
}

class OcrForegroundTask extends TaskHandler {
  bool _isProcessing = false;
  int _current = 0;
  int _total = 0;
  int _completed = 0;
  final String userPrompt = "Transcribe this handwritten page to Markdown.";
  final Duration firstTokenTimeout = const Duration(minutes: 5);
  final Duration _warmupTimeout = Duration(minutes: 5);
  final int maxTokens = 4096;
  final int maxImageDimension = 1560;
  final int jpegQuality = 96;
  final Duration retryBackoff = Duration(seconds: 10);
  late final LazyAsyncResource<InferenceModel> _model = LazyAsyncResource(
    load: () {
      return FlutterEdgeAi.getActiveModel(
        maxTokens: maxTokens,
        preferredBackend: PreferredBackend.gpu,
        supportImage: true,
      );
    },
    isOpen: (model) => !model.isClosed,
    close: (model) => model.close(),
  );

  // Wakes the worker when the queue changes (replaces polling).
  StreamSubscription<DateTime?>? _nextJobSubscription;
  StreamSubscription<int>? _countSubscription;

  /// Stops native decoding of the session currently generating, if any.
  /// Registered and cleared by [transcribeImage].
  Future<void> Function()? _stopNative;

  /// Fails the in-flight job's completer with a cancellation, so a native
  /// stream that ends normally after a stop can never read as success.
  /// Registered and cleared by [_processNext].
  void Function()? _abortCurrentJob;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    if (kDebugMode) {
      logger.info("Calling onStart() in OcrForegroundTask");
    }

    await setupBackgroundLocator();

    final storageService = getItBackground<IFileStorageService>();
    final modelPath = storageService.resolveAbsolutePath(
      baseModelRelativePath,
      root: StorageRoot.support,
    );
    final adapterPath = storageService.resolveAbsolutePath(
      adapterModelRelativePath,
      root: StorageRoot.support,
    );
    final mmprojFilePath = storageService.resolveAbsolutePath(
      mmprojRelativePath,
      root: StorageRoot.support,
    );

    if (await File(modelPath).exists() &&
        await File(adapterPath).exists() &&
        await File(mmprojFilePath).exists()) {
      logger.info("Starting OcrForegroundTask...");
      // integrate
      final llamaProvider = LlamaEngineProvider(
        projectorResolver: (_, _) {
          return Future.value(mmprojFilePath);
        },
      );

      await FlutterEdgeAi.initialize(inferenceEngines: [llamaProvider]);
      await FlutterEdgeAi.installModel(
        modelType: ModelType.qwen3,
        fileType: ModelFileType.gguf,
      ).fromFile(modelPath).withLoraFromFile(adapterPath).install();

      // start

      await getItBackground<IJobWriteRepository>().recoverStaleJobs(
        staleThreshold: Duration(seconds: 30),
      );

      _countSubscription = getItBackground<IJobReadRepository>()
          .watchQueuedCount()
          .listen(_processCountChange);
      _nextJobSubscription = getItBackground<IJobReadRepository>()
          .watchNextRunAfter()
          .listen((_) => _processNext());
    } else {
      logger.error(
        "Cannot start OcrForegroundTask because there's no model files yet. Wait for download",
      );

      await FlutterForegroundTask.stopService();
    }
  }

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(Comparable<DateTime> timestamp, bool isTimeout) async {
    final subscription = _nextJobSubscription;
    _nextJobSubscription = null;
    final subscription2 = _countSubscription;
    _countSubscription = null;

    // Abort first, so the native stream ending can't read as success and
    // mark a half-finished job as succeeded.
    _abortCurrentJob?.call();

    final stop = _stopNative;

    if (stop != null) {
      try {
        await stop();
      } catch (_) {}
    }

    await _model.dispose();
    await subscription?.cancel();
    await subscription2?.cancel();
  }

  Future<void> _processCountChange(int count) async {
    _total = _current + count;
  }

  Future<void> _processNext() async {
    // Null subscription means onDestroy ran: do not start new work.
    if (_isProcessing || _nextJobSubscription == null) {
      return;
    }

    _isProcessing = true;

    JobModel? maybeJob;

    try {
      maybeJob = await getItBackground<IJobWriteRepository>().claimNextJob();
    } catch (err) {
      logger.error("Failed to get next job: $err");

      _isProcessing = false;

      return;
    }

    if (maybeJob == null) {
      _isProcessing = false;

      logger.info("No more jobs");
      await FlutterForegroundTask.stopService();

      return;
    }

    final job = maybeJob;

    final storageService = getItBackground<IFileStorageService>();
    StreamSubscription<String>? chunkSubscription;
    final jobDone = Completer<void>();
    jobDone.future.ignore();

    void abort() {
      if (!jobDone.isCompleted) {
        jobDone.completeError(JobCancelledException(job.id));
      }
    }

    _abortCurrentJob = abort;

    final statusSubscription = getItBackground<IJobReadRepository>()
        .watchJobStatus(job.id)
        .listen((status) {
          final isStillOurs =
              status == JobStatus.running || status == JobStatus.succeeded;

          if (!isStillOurs) {
            // Native stop first; Dart-side unwinding follows.
            final stop = _stopNative;

            if (stop != null) {
              unawaited(stop().catchError((_) {}));
            }

            unawaited(chunkSubscription?.cancel());

            abort();
          }
        });

    logger.info("Processing ${job.id.toString()}");

    _current = _completed + 1;

    final buffer = StringBuffer(job.partialOutput ?? "");
    final now = DateTime.now();

    try {
      final updateStatus = await FlutterForegroundTask.updateService(
        notificationText: "Transcribing $_current / $_total",
        notificationInitialRoute: DocsPageViewerTranscriptionRouteData(
          // bad
          groupId: job.groupKey ?? "",
          docId: job.id,
        ).location,
      );

      if (updateStatus is ServiceRequestFailure) {
        logger.info(updateStatus.error.toString());
      }

      final payload = OcrJobPayload.fromRawJson(job.payload);
      final absoluteImagePath = storageService.resolveAbsolutePath(
        payload.relativePath,
      );
      final model = await Future.any<InferenceModel>([
        _model.get().timeout(
          _warmupTimeout,
          onTimeout: () => throw TimeoutException(
            "OCR model warm-up exceeded ${_warmupTimeout.inMinutes}m",
            _warmupTimeout,
          ),
        ),
        // Completes only with the cancellation error, so this branch only ever throws.
        jobDone.future.then<InferenceModel>(
          (_) => throw StateError('unreachable'),
        ),
      ]);

      logger.info("Model has loaded.");

      if (!await getItBackground<IJobWriteRepository>().checkpoint(
        jobId: job.id,
      )) {
        logger.info("Transcription has been cancelled");

        return;
      }

      final rawStream = transcribeImage(
        absoluteImagePath: absoluteImagePath,
        prefillText: job.partialOutput,
        model: model,
      );

      chunkSubscription = rawStream.listen(
        (chunk) async {
          try {
            chunkSubscription?.pause();
            buffer.write(chunk);

            final stillActive = await getItBackground<IJobWriteRepository>()
                .checkpoint(jobId: job.id, partialOutput: buffer.toString());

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
          if (!jobDone.isCompleted) {
            jobDone.complete();
          }
        },
        onError: (e) {
          if (!jobDone.isCompleted) {
            jobDone.completeError(e);
          }
        },
        cancelOnError: true,
      );

      await jobDone.future;
      await getItBackground<IJobWriteRepository>().markSucceeded(job.id);

      _completed += 1;
    } on JobCancelledException {
      logger.info("Transcription has been cancelled");
      await getItBackground<IJobWriteRepository>().checkpoint(
        jobId: job.id,
        partialOutput: buffer.toString(),
      );
    } catch (error) {
      final terminalError = error.toString();

      logger.error("Error transcribing $terminalError");

      await getItBackground<IJobWriteRepository>().recordFailure(
        jobId: job.id,
        errorMessage: terminalError,
        retryDelay: retryBackoff * (job.attempts + 1),
        partialOutput: buffer.toString(),
        elapsedMs: DateTime.now().difference(now).inMilliseconds,
      );

      final updateStatus = await FlutterForegroundTask.updateService(
        notificationText: "Failed because: $terminalError",
        notificationInitialRoute: DocsRouteData().location,
      );

      if (updateStatus is ServiceRequestFailure) {
        logger.error(updateStatus.error.toString());
      }
    } finally {
      await chunkSubscription?.cancel().timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          logger.info("Chunk Subcription cancellation exceeded 5 seconds!");
        },
      );
      await statusSubscription.cancel();

      // Only clear our own hook: a later job may have registered its own.
      if (identical(_abortCurrentJob, abort)) {
        _abortCurrentJob = null;
      }

      _isProcessing = false;

      unawaited(_processNext());
    }
  }

  Stream<String> transcribeImage({
    required String absoluteImagePath,
    String? prefillText,
    required InferenceModel model,
  }) async* {
    final session = await model.openSession();

    Future<void>? stopping;

    // One-shot: the status listener, onDestroy and the finally below share a
    // single stopGeneration() call. A variable (not a local function) so the
    // identity check in the finally compares the same closure object.
    final Future<void> Function() stopOnce = () =>
        stopping ??= Future.sync(session.stopGeneration);

    _stopNative = stopOnce;

    var generating = false;
    var finished = false;

    try {
      {
        final imageBytes =
            (await FlutterImageCompress.compressWithFile(
              absoluteImagePath,
              minWidth: maxImageDimension,
              minHeight: maxImageDimension,
              quality: jpegQuality,
            )) ??
            await File(absoluteImagePath).readAsBytes();

        logger.info('\n[OCR] Image prepared (${imageBytes.length ~/ 1024} KB)');
        logger.info("Adding query chunk...\n");

        await session.addQueryChunk(
          Message.withImage(
            text: prefillText != null && prefillText.isNotEmpty
                ? "$userPrompt\nContinue transcribing immediately after the following already-transcribed text without repeating it:\n$prefillText"
                : userPrompt,
            imageBytes: imageBytes,
          ),
        );
      }

      // A cancel that landed before generation started had nothing native to
      // stop, so do not start decoding at all.
      if (stopping != null) {
        return;
      }

      var receivedFirstChunk = false;
      generating = true;

      logger.info("\nInit getResponseAsync() in session...");

      final stream = session.getResponseAsync().timeout(
        firstTokenTimeout,
        onTimeout: (sink) {
          if (!receivedFirstChunk) {
            sink.addError(
              TimeoutException(
                "OCR engine produced no tokens within ${firstTokenTimeout.inMinutes}m",
                firstTokenTimeout,
              ),
            );
          }
        },
      );

      await for (final chunk in stream) {
        if (chunk.isNotEmpty) {
          receivedFirstChunk = true;

          yield chunk;
        }
      }

      finished = true;
    } finally {
      // Only clear our own hook: if the 5s cancel timeout fired, this
      // generator can finish after the next job registered its hook.
      if (identical(_stopNative, stopOnce)) {
        _stopNative = null;
      }

      // Only stop what is actually decoding; a failure in image prep has
      // nothing native to stop.
      if (generating && !finished) {
        try {
          await stopOnce();
        } catch (_) {}
      }

      await session.close();
    }
  }
}

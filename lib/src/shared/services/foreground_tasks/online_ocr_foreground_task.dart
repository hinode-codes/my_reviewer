import 'dart:async';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_transcription_write_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/group_storage_layout.dart';
import 'package:my_reviewer/src/locators/background_locator.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/constants/ai_model.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_read_repository.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_write_repository.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/gemini_ocr_engine.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/ocr_job_runner.dart';

@pragma("vm:entry-point")
void startOcrForegroundTask() {
  FlutterForegroundTask.setTaskHandler(OcrForegroundTask());
}

class OcrForegroundTask extends TaskHandler {
  bool _isProcessing = false;
  int _current = 0;
  int _total = 0;
  int _completed = 0;

  GeminiOcrEngine? _engine;
  OcrJobRunner? _runner;

  StreamSubscription<DateTime?>? _nextJobSubscription;
  StreamSubscription<int>? _countSubscription;
  Timer? _wakeTimer;

  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {
    logger.info("Calling onStart() in OcrForegroundTask");
    await setupBackgroundLocator();

    if (aiToken.isEmpty) {
      logger.error(
        "Cannot start OcrForegroundTask because AI_TOKEN is empty. Run with --dart-define=AI_TOKEN=...",
      );
      await FlutterForegroundTask.stopService();
      return;
    }

    logger.info("Starting OcrForegroundTask...");

    final jobReadRepo = getItBackground<IJobReadRepository>();
    final jobWriteRepo = getItBackground<IJobWriteRepository>();

    final engine = GeminiOcrEngine(apiToken: aiToken);
    _engine = engine;
    _runner = OcrJobRunner(
      engine: engine,
      jobReadRepo: jobReadRepo,
      jobWriteRepo: jobWriteRepo,
      documentDao: getItBackground<ScannedDocumentDao>(),
      storageLayout: getItBackground<GroupStorageLayout>(),
      transcriptionRepo: getItBackground<ITranscriptionWriteRepository>(),
    );

    await jobWriteRepo.recoverStaleJobs(
      staleThreshold: const Duration(seconds: 30),
    );

    final queuedCountStream = jobReadRepo
        .watchQueuedCount()
        .asBroadcastStream();
    _countSubscription = queuedCountStream.listen(_onQueuedCountChanged);
    await _onQueuedCountChanged(await queuedCountStream.first);

    _nextJobSubscription = jobReadRepo.watchNextRunAfter().listen((_) {
      _wakeTimer?.cancel();
      _wakeTimer = null;
      unawaited(_processNext());
    });

    unawaited(_processNext());
  }

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(Comparable<DateTime> timestamp, bool isTimeout) async {
    final nextSub = _nextJobSubscription;
    _nextJobSubscription = null;
    final countSub = _countSubscription;
    _countSubscription = null;

    _wakeTimer?.cancel();
    _wakeTimer = null;

    await _runner?.abort();
    _runner = null;

    _engine?.dispose();
    _engine = null;

    await nextSub?.cancel();
    await countSub?.cancel();
  }

  Future<void> _onQueuedCountChanged(int count) async {
    _total = _current + count;
    await _updateNotification(text: "Transcribing $_current / $_total");
  }

  Future<void> _processNext() async {
    final runner = _runner;
    if (_isProcessing || _nextJobSubscription == null || runner == null) {
      return;
    }

    _isProcessing = true;

    final JobModel? job;
    try {
      job = await getItBackground<IJobWriteRepository>().claimNextJob();
    } catch (err) {
      logger.error("Failed to get next job: $err");
      _isProcessing = false;
      return;
    }

    if (job == null) {
      await _scheduleWakeOrStop();
      _isProcessing = false;
      return;
    }

    _wakeTimer?.cancel();
    _wakeTimer = null;
    _current = _completed + 1;

    try {
      final succeeded = await runner.run(
        job,
        onJobStarted: (payload) => _updateNotification(
          text: "Transcribing $_current / $_total",
          route: DocsPageViewerTranscriptionRouteData(
            groupId: payload.groupId,
            docId: payload.docId,
          ).location,
        ),
        onJobFailed: (error) => _updateNotification(
          text: "Failed because: $error",
          route: DocsRouteData().location,
        ),
      );

      if (succeeded) {
        _completed += 1;
      }
    } finally {
      _isProcessing = false;
      unawaited(_processNext());
    }
  }

  Future<void> _scheduleWakeOrStop() async {
    final next = await getItBackground<IJobReadRepository>().getNextRunAfter();

    if (next != null) {
      final wait = next.difference(DateTime.now());
      const minWait = Duration(milliseconds: 500);

      _wakeTimer?.cancel();

      _wakeTimer = Timer(wait < minWait ? minWait : wait, _processNext);

      return;
    }

    logger.info("No more jobs");
    await FlutterForegroundTask.stopService();
  }

  Future<void> _updateNotification({
    required String text,
    String? route,
  }) async {
    final status = await FlutterForegroundTask.updateService(
      notificationText: text,
      notificationInitialRoute: route,
    );

    if (status is ServiceRequestFailure) {
      logger.info(status.error.toString());
    }
  }
}

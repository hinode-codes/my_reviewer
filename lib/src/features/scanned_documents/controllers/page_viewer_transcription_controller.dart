import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/ocr_job_payload.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_transcription_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_transcription_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/strings.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';
import 'package:my_reviewer/src/shared/models/selection/selection.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_read_repository.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_write_repository.dart';
import 'package:my_reviewer/src/shared/services/downloader.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_commander.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_type.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';
import 'package:my_reviewer/src/shared/utils/debounce.dart';
import 'package:my_reviewer/src/shared/utils/log.dart';
import 'package:my_reviewer/src/shared/utils/stamped_future_cache.dart';
import 'package:my_reviewer/src/shared/utils/throttle.dart';

/// HEADS UP FUTURE ME:
/// Make sure there can only be one job for one doc or transcription. EVER.
/// They CANNOT and SHOULD NOT BE DELETED unless
/// the document itself was deleted (already handled by use-case).
///
/// Since a doc can ever have one operation (transcription),
/// this makes sense. However, this current implementation
/// is tightly coupling the job with the transcription.
///
/// enqueue was changed in a way where it does not have deduplication
/// in mind. Therefore, always call requeueJob
///
/// for all non-starting queues.
///
/// For now, this spaghetti code is fine.
class PageViewerTranscriptionController extends ChangeNotifier {
  PageViewerTranscriptionController();

  // Markdown is a full page of text, so keep a bounded number of them.
  static const int _maxCachedMarkdowns = 20;

  final _debouncer = Debounce(delay: const Duration(milliseconds: 500));

  final Map<String, PageTranscriptionState> _states = {};
  Set<String> _watchedIds = {};
  int _lastRevision = -1;
  int _generation = 0;
  bool _disposed = false;
  final _throttle = Throttle(interval: const Duration(milliseconds: 250));

  final _markdownCache = StampedFutureCache<String>(
    maxEntries: _maxCachedMarkdowns,
  );

  // The three pieces of one watch generation, cancelled together.
  StreamController<void>? _refresh;
  StreamSubscription<List<JobModel>>? _jobsSub;
  StreamSubscription<List<ScannedDocumentTranscriptionModel>>?
  _transcriptionsSub;
  StreamSubscription<Map<String, PageTranscriptionState>>? _sub;

  PageTranscriptionState stateFor(String docId) {
    final existing = _states[docId];

    if (existing != null) {
      return existing;
    }

    if (!_watchedIds.contains(docId) && !_disposed) {
      scheduleMicrotask(() {
        if (!_disposed && !_watchedIds.contains(docId)) {
          _watch({..._watchedIds, docId});
        }
      });
    }

    return const PageTranscriptionLoading();
  }

  void updateViewer(PageViewerController viewer) {
    if (viewer.status != ItemsStatus.ready ||
        viewer.loadedRevision == _lastRevision) {
      return;
    }
    _lastRevision = viewer.loadedRevision;

    final ids = viewer.loaded.values.map((d) => d.id).toSet();
    _debouncer(() => _watch(ids));
  }

  Future<void> requeue(String jobId, {bool? resetProgress}) async {
    debugMark('requeue: called');

    if (!await debugTimed(
      'requeue/areAllModelsDownloaded',
      () => areAllModelsDownloaded(getIt<IFileStorageService>()),
    )) {
      return;
    }

    try {
      await debugTimed(
        'requeue/requeueJob',
        () => getIt<IJobWriteRepository>().requeueJob(
          jobId,
          resetProgress: resetProgress ?? false,
        ),
      );

      await debugTimed(
        'requeue/startWithPermission',
        () => getIt<ForegroundTaskCommander>().startWithPermission(
          ForegroundTaskType.ocr,
        ),
      );
    } catch (err) {
      logger.error(err);

      rethrow;
    }
  }

  Future<void> cancel(ScannedDocumentModel doc) async {
    try {
      await getIt<IJobWriteRepository>().cancelByDocIds([doc.id]);
    } catch (err) {
      logger.error(err);

      rethrow;
    }
  }

  Future<void> enqueue(ScannedDocumentModel doc) async {
    debugMark('enqueue: called');

    if (!await debugTimed(
      'enqueue/areAllModelsDownloaded',
      () => areAllModelsDownloaded(getIt<IFileStorageService>()),
    )) {
      return;
    }

    try {
      await debugTimed(
        'enqueue/repo.enqueue',
        () => getIt<IJobWriteRepository>().enqueue(
          payload: OcrJobPayload(
            docId: doc.id,
            groupId: doc.groupId,
            relativePath: doc.relativePath,
            ext: "md",
          ).toRawJson(),
          maxAttempts: 3,
          runAfter: DateTime.now().add(Duration(seconds: 1)),
        ),
      );

      await debugTimed(
        'enqueue/startWithPermission',
        () => getIt<ForegroundTaskCommander>().startWithPermission(
          ForegroundTaskType.ocr,
        ),
      );
    } catch (err) {
      logger.error(err);

      rethrow;
    }
  }

  void _watch(Set<String> ids) {
    if (setEquals(ids, _watchedIds)) {
      return;
    }

    _watchedIds = ids;

    _states.removeWhere((id, _) => !ids.contains(id));

    for (final id in ids) {
      _states.putIfAbsent(id, PageTranscriptionLoading.new);
    }

    _cancelWatchers();

    final generation = ++_generation;

    // Latest value from each source, local to this generation so a stale
    // pipeline can never read the next generation's data.
    List<JobModel>? jobs;
    Map<String, ScannedDocumentTranscriptionModel>? transcriptions;

    final refresh = StreamController<void>();
    _refresh = refresh;

    void requestRefresh() {
      // Wait until both sources have reported once, so a missing row means
      // "no row yet" and not "not loaded yet".
      if (jobs != null && transcriptions != null && !refresh.isClosed) {
        refresh.add(null);
      }
    }

    void fail(Object err, StackTrace stackTrace) {
      if (!refresh.isClosed) {
        refresh.addError(err, stackTrace);
      }
    }

    _jobsSub = getIt<IJobReadRepository>().watchJobsForDocs(ids).listen((
      latest,
    ) {
      if (_disposed || generation != _generation) {
        return;
      }

      jobs = latest;
      requestRefresh();
    }, onError: fail);

    _transcriptionsSub = getIt<ITranscriptionReadRepository>()
        .watchByDocIds(ids)
        .listen((rows) {
          if (_disposed || generation != _generation) {
            return;
          }

          transcriptions = {for (final row in rows) row.docId: row};
          requestRefresh();
        }, onError: fail);

    // asyncMap runs one refresh at a time and reads the latest values when it
    // starts, so results can't land out of order.
    _sub = refresh.stream
        .asyncMap(
          (_) => debugTimed(
            'toStates',
            () => _toStates(ids, jobs!, transcriptions!),
          ),
        )
        .listen(
          (states) {
            if (_disposed || generation != _generation) {
              return;
            }

            var stageChanged = false;
            var anyChanged = false;

            for (final entry in states.entries) {
              final previous = _states[entry.key];

              // Unchanged: keep the old instance so select() stays quiet.
              if (previous == entry.value) {
                continue;
              }

              if (previous.runtimeType != entry.value.runtimeType) {
                stageChanged = true;
                debugMark(
                  'stage ${entry.key}: ${previous.runtimeType} -> '
                  '${entry.value.runtimeType}',
                );
              }

              _states[entry.key] = entry.value; // always keep the latest data
              anyChanged = true;
            }

            if (!anyChanged) {
              return;
            }

            _throttle(notifyListeners, force: stageChanged);
          },
          onError: (Object err) {
            if (_disposed || generation != _generation) {
              return;
            }

            for (final id in ids) {
              _states[id] = PageTranscriptionLoadFailed(error: err);
            }

            _throttle(notifyListeners);
          },
        );

    _throttle(notifyListeners);
  }

  /// Reloads everything this controller watches. Used by the load-failed view.
  void retryLoad() {
    final ids = _watchedIds;

    // _watch returns early when the id set is unchanged. Resetting it makes
    // the same ids subscribe again.
    _watchedIds = {};

    // Failures aren't cached, but a stale success for a file that has since
    // changed shouldn't survive a manual refresh either.
    _markdownCache.clear();

    // Show a spinner while retrying instead of the old error.
    _states.updateAll(
      (_, state) => state is PageTranscriptionLoadFailed
          ? const PageTranscriptionLoading()
          : state,
    );

    _watch(ids);
  }

  void _cancelWatchers() {
    unawaited(_jobsSub?.cancel());
    unawaited(_transcriptionsSub?.cancel());
    unawaited(_sub?.cancel());
    unawaited(_refresh?.close());
  }

  @override
  void dispose() {
    _disposed = true;

    _throttle.dispose();
    _debouncer.dispose();
    _cancelWatchers();
    _markdownCache.clear();
    super.dispose();
  }

  Future<Map<String, PageTranscriptionState>> _toStates(
    Set<String> docIds,
    List<JobModel> jobs,
    Map<String, ScannedDocumentTranscriptionModel> transcriptions,
  ) async {
    final latest = <String, JobModel>{};

    for (final job in jobs) {
      final payload = OcrJobPayload.fromRawJson(job.payload);

      latest[payload.docId] = job;
    }

    final states = await Future.wait([
      for (final id in docIds)
        () async {
          final job = latest[id];

          return MapEntry(
            id,
            job == null
                ? const PageTranscriptionNone()
                : await _stateFor(job, transcriptions[id]),
          );
        }(),
    ]);

    return Map.fromEntries(states);
  }

  Future<PageTranscriptionState> _stateFor(
    JobModel job,
    ScannedDocumentTranscriptionModel? transcription,
  ) async {
    final now = DateTime.now();

    switch (job.status) {
      case JobStatus.succeeded:
        try {
          return await _succeededState(job, transcription);
        } catch (err) {
          logger.error("Failed to read markdown of job ${job.id}: $err");

          return PageTranscriptionLoadFailed(error: err);
        }
      case JobStatus.running:
        final cleanedPartial = cleanStreamingOcrMarkdown(
          job.partialOutput ?? "",
        );
        return PageTranscriptionRunning(
          jobId: job.id,
          partialOutput: cleanedPartial,
          wordCount: countWords(cleanedPartial),
          elapsedMs: job.elapsedMs,
        );
      case JobStatus.queued
          when job.lastError != null && job.attempts < job.maxAttempts:
        return PageTranscriptionRetrying(
          jobId: job.id,
          attempts: job.attempts,
          maxAttempts: job.maxAttempts,
          errorMessage: job.lastError.toString(),
          retryDelay: job.runAfter
              .difference(now)
              .inMilliseconds
              .clamp(0, 1 << 31),
          queueNumber: job.queueNumber!,
        );
      case JobStatus.queued when job.canResumeFromPrefill:
        return PageTranscriptionResumed(
          jobId: job.id,
          partialOutput: cleanStreamingOcrMarkdown(job.partialOutput ?? ""),
          elapsedMs: job.elapsedMs,
        );
      case JobStatus.queued when job.lastError == null:
        return PageTranscriptionQueued(
          jobId: job.id,
          queueNumber: job.queueNumber!,
        );
      case JobStatus.cancelled:
        return PageTranscriptionCancelled(
          jobId: job.id,
          partialOutput: cleanStreamingOcrMarkdown(job.partialOutput ?? ""),
          elapsedMs: job.elapsedMs,
        );

      case JobStatus.dead:
        return PageTranscriptionDead(
          jobId: job.id,
          errorMessage: job.lastError ?? "",
          partialOutput: cleanStreamingOcrMarkdown(job.partialOutput ?? ""),
        );
      default:
        return PageTranscriptionNone();
    }
  }

  Future<PageTranscriptionState> _succeededState(
    JobModel job,
    ScannedDocumentTranscriptionModel? transcription,
  ) async {
    if (transcription == null) {
      // The jobs stream can report succeeded a moment before the
      // transcriptions stream catches up, and jobs finished before
      // transcription rows existed have no row at all. markSucceeded keeps
      // the final text on the job, so show that instead of failing.
      final markdown = cleanOcrMarkdown(job.partialOutput ?? "");
      final wordCount = countWords(markdown);

      return PageTranscriptionSucceeded(
        jobId: job.id,
        markdown: markdown,
        wordCount: wordCount,
        readingTimeMs: estimateReadTimeMs(wordCount),
        timeMsToTranscribe: job.elapsedMs,
      );
    }

    return PageTranscriptionSucceeded(
      jobId: job.id,
      markdown: await _markdownFor(transcription),
      wordCount: transcription.wordCount,
      readingTimeMs: transcription.timeMsToRead,
      timeMsToTranscribe: transcription.timeMsToTranscribe,
    );
  }

  Future<String> _markdownFor(ScannedDocumentTranscriptionModel transcription) {
    return _markdownCache.get(
      transcription.docId,
      // wordCount is in the stamp too, because updatedAt may only have
      // one-second resolution, so two quick edits could share a value.
      stamp: (
        transcription.updatedAt,
        transcription.relativePath,
        transcription.wordCount,
      ),
      load: () async {
        final raw = await getIt<IFileStorageService>().readText(
          transcription.relativePath,
        );
        return cleanOcrMarkdown(raw);
      },
    );
  }
}

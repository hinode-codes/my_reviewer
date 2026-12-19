import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/features/scanned_documents/controllers/page_viewer_controller.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/ocr_job_payload.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_transcription_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_transcription_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_transcription_write_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/ui/viewer/transcription/renderer/ocr_svg_builder.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/group_storage_layout.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/strings.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';
import 'package:my_reviewer/src/shared/models/selection/selection.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_read_repository.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_write_repository.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_commander.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_type.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/ocr_layout.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';
import 'package:my_reviewer/src/shared/utils/debounce.dart';
import 'package:my_reviewer/src/shared/utils/log.dart';
import 'package:my_reviewer/src/shared/utils/stamped_future_cache.dart';
import 'package:my_reviewer/src/shared/utils/throttle.dart';

typedef _LatestJobEntry = ({JobModel job, String groupId, String ext});

/// HEADS UP FUTURE ME:
/// Make sure there can only be one job for one doc or transcription. EVER.
/// They CANNOT and SHOULD NOT BE DELETED unless
/// the document itself was deleted (already handled by use-case).
///
/// Since a doc can only ever have one operation (transcription),
/// this makes sense. However, this current implementation
/// is tightly coupling the job with the transcription.
///
/// enqueue was changed in a way where it does not have deduplication
/// in mind. Therefore, always call requeueJob
///
/// for all non-starting queues.
///
/// For now, this spaghetti code is fine.
///
///
/// Edit: might/should be fine now :)
class PageViewerTranscriptionController extends ChangeNotifier {
  PageViewerTranscriptionController();

  // Markdown is a full page of text, so keep a bounded number of them.
  static const int _maxCachedJsonLs = 20;

  final _debouncer = Debounce(delay: const Duration(milliseconds: 500));

  final Map<String, PageTranscriptionState> _states = {};
  final Map<String, _LatestJobEntry> _latestJobsByDocId = {};
  final Map<String, ScannedDocumentTranscriptionModel> _latestTranscriptions =
      {};

  Set<String> _watchedIds = {};
  int _lastRevision = -1;
  int _metadataRevision = 0;
  int _generation = 0;
  bool _disposed = false;

  /// Bumped whenever the cached transcription metadata rows change so
  /// selectors reading [transcriptionFor] stay up to date.
  int get metadataRevision => _metadataRevision;

  // Only read, to look up a page's current groupId when it has a transcription
  // but no job (the job payload used to be the only place this controller got
  // it from).
  PageViewerController? _viewer;
  final _throttle = Throttle(interval: const Duration(milliseconds: 250));

  final _jsonlCache = StampedFutureCache<String>(maxEntries: _maxCachedJsonLs);

  // The three pieces of one watch generation, cancelled together.
  StreamController<void>? _refresh;
  StreamSubscription<List<JobModel>>? _jobsSub;
  StreamSubscription<List<ScannedDocumentTranscriptionModel>>?
  _transcriptionsSub;
  StreamSubscription<Map<String, PageTranscriptionState>>? _sub;

  /// Latest transcription metadata row for [docId], if one exists.
  ScannedDocumentTranscriptionModel? transcriptionFor(String docId) =>
      _latestTranscriptions[docId];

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
    // Before the early return: the viewer must be known even while it is not
    // ready yet, because _toStates can run before the first ready update.
    _viewer = viewer;

    if (viewer.status != ItemsStatus.ready ||
        viewer.loadedRevision == _lastRevision) {
      return;
    }
    _lastRevision = viewer.loadedRevision;

    final ids = viewer.loaded.values.map((d) => d.id).toSet();
    _debouncer(() => _watch(ids));
  }

  Future<void> requeue(String jobId, {bool? resetProgress}) async {
    if ((await getIt.getAsync<AppSettingsService>()).effectiveAiToken.isEmpty) {
      throw StateError("AI Token is empty. Cannot generate.");
    }
    debugMark('requeue: called');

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
    if ((await getIt.getAsync<AppSettingsService>()).effectiveAiToken.isEmpty) {
      throw StateError("AI Token is empty. Cannot generate.");
    }
    debugMark('enqueue: called');

    try {
      await debugTimed(
        'enqueue/repo.enqueue',
        () => getIt<IJobWriteRepository>().enqueue(
          payload: OcrJobPayload(
            docId: doc.id,
            groupId: doc.groupId,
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

  /// Runs OCR again for [doc], which already shows a transcription.
  ///
  /// With a job row, that job is requeued (the rule above: one job per doc).
  /// Without one (it was deleted from the jobs page and the transcription
  /// stayed) there is nothing to requeue, so a fresh job is enqueued.
  /// The job repository's enqueue clears any other OCR job for the doc first.
  Future<void> transcribeAgain(ScannedDocumentModel doc) {
    final job = _latestJobsByDocId[doc.id]?.job;

    if (job == null) {
      return enqueue(doc);
    }

    return requeue(job.id, resetProgress: true);
  }

  /// Replaces the [index]th `[illegible]` occurrence in the transcription for
  /// [docId] with [replacement], atomically updates storage + DB metrics via
  /// [ITranscriptionWriteRepository], and refreshes the viewer state.
  ///
  /// Keyed by doc, not job: the transcription can outlive its job.
  Future<void> replaceIllegible({
    required String docId,
    required int lineIndex,
    required String replacement,
  }) async {
    debugMark('replaceIllegible: doc=$docId lineIndex=$lineIndex');

    try {
      final targetDocId = docId;
      final state = _states[targetDocId];

      if (state is! PageTranscriptionSucceeded) {
        return;
      }

      final currentSucceeded = state;
      final jobEntry = _latestJobsByDocId[targetDocId];
      final transcription = _latestTranscriptions[targetDocId];

      // Updating needs only the transcription row. Creating one (the legacy
      // case of a succeeded job whose row is missing) needs the job's
      // groupId and ext.
      if (transcription == null && jobEntry == null) {
        return;
      }

      final updatedJsonl = OcrSvgBuilder.replaceIllegibleAtLine(
        currentSucceeded.content,
        lineIndex,
        replacement,
      );

      if (updatedJsonl == currentSucceeded.content) {
        return;
      }

      final ocrLines = parseOcrLines(updatedJsonl);
      final updatedMarkdown = ocrLines.isEmpty
          ? OcrSvgBuilder.extractPlainText(updatedJsonl)
          : layoutToMarkdown(ocrLines);
      final wordCount = countWords(updatedMarkdown);
      final readingTimeMs = estimateReadTimeMs(wordCount);
      final writeRepo = getIt<ITranscriptionWriteRepository>();

      if (transcription != null) {
        await writeRepo.updateTranscriptionContent(
          docId: targetDocId,
          content: updatedMarkdown,
          jsonlContent: updatedJsonl,
          timeMsToRead: readingTimeMs,
          wordCount: wordCount,
        );
      } else if (jobEntry != null) {
        await writeRepo.saveTranscription(
          groupId: jobEntry.groupId,
          docId: targetDocId,
          content: updatedMarkdown,
          jsonlContent: updatedJsonl,
          timeMsToTranscribe: currentSucceeded.timeMsToTranscribe,
          timeMsToRead: readingTimeMs,
          wordCount: wordCount,
          ext: jobEntry.ext,
        );
      }

      if (_disposed) {
        return;
      }

      _states[targetDocId] = PageTranscriptionSucceeded(
        jobId: currentSucceeded.jobId,
        content: updatedJsonl,
        wordCount: wordCount,
        readingTimeMs: readingTimeMs,
        timeMsToTranscribe: currentSucceeded.timeMsToTranscribe,
      );
      notifyListeners();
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
    _latestJobsByDocId.removeWhere((id, _) => !ids.contains(id));
    _latestTranscriptions.removeWhere((id, _) => !ids.contains(id));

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

    var lastNotifiedMetadataRevision = _metadataRevision;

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

            final metadataChanged =
                _metadataRevision != lastNotifiedMetadataRevision;
            lastNotifiedMetadataRevision = _metadataRevision;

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

            if (!anyChanged && !metadataChanged) {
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
    _jsonlCache.clear();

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
    _viewer = null;

    _throttle.dispose();
    _debouncer.dispose();
    _cancelWatchers();
    _jsonlCache.clear();
    super.dispose();
  }

  Future<Map<String, PageTranscriptionState>> _toStates(
    Set<String> docIds,
    List<JobModel> jobs,
    Map<String, ScannedDocumentTranscriptionModel> transcriptions,
  ) async {
    final latest = <String, _LatestJobEntry>{};

    for (final job in jobs) {
      final payload = OcrJobPayload.fromRawJson(job.payload);

      latest[payload.docId] = (
        job: job,
        groupId: payload.groupId,
        ext: payload.ext,
      );
    }

    final metadataChanged = !mapEquals(_latestTranscriptions, transcriptions);

    _latestJobsByDocId
      ..clear()
      ..addAll(latest);
    _latestTranscriptions
      ..clear()
      ..addAll(transcriptions);
    if (metadataChanged) {
      _metadataRevision++;
    }

    final states = await Future.wait([
      for (final id in docIds)
        () async {
          final entry = latest[id];
          final transcription = transcriptions[id];

          final PageTranscriptionState state;
          if (entry != null) {
            state = await _stateFor(entry.job, entry.groupId, transcription);
          } else if (transcription != null) {
            // The job is gone (deleted from the jobs page) but the
            // transcription stays readable.
            state = await _transcriptionOnlyState(id, transcription);
          } else {
            state = const PageTranscriptionNone();
          }

          return MapEntry<String, PageTranscriptionState>(id, state);
        }(),
    ]);

    return Map.fromEntries(states);
  }

  Future<PageTranscriptionState> _stateFor(
    JobModel job,
    String groupId,
    ScannedDocumentTranscriptionModel? transcription,
  ) async {
    final now = DateTime.now();

    switch (job.status) {
      case JobStatus.succeeded:
        try {
          return await _succeededState(job, groupId, transcription);
        } catch (err) {
          logger.error("Failed to read transcription of job ${job.id}: $err");

          return PageTranscriptionLoadFailed(error: err);
        }
      case JobStatus.running:
        final rawPartial = job.partialOutput ?? '';
        return PageTranscriptionRunning(
          jobId: job.id,
          partialOutput: rawPartial,
          wordCount: countWords(OcrSvgBuilder.extractPlainText(rawPartial)),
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
          partialOutput: job.partialOutput ?? '',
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
          partialOutput: job.partialOutput ?? '',
          elapsedMs: job.elapsedMs,
        );
      case JobStatus.dead:
        return PageTranscriptionDead(
          jobId: job.id,
          errorMessage: job.lastError ?? '',
          partialOutput: job.partialOutput ?? '',
        );
      default:
        return const PageTranscriptionNone();
    }
  }

  /// The group of a page the viewer has loaded, or null when it is not loaded.
  String? _groupIdFor(String docId) {
    final viewer = _viewer;
    if (viewer == null) {
      return null;
    }

    for (final doc in viewer.loaded.values) {
      if (doc.id == docId) {
        return doc.groupId;
      }
    }

    return null;
  }

  /// State for a page that has a transcription but no job row.
  Future<PageTranscriptionState> _transcriptionOnlyState(
    String docId,
    ScannedDocumentTranscriptionModel transcription,
  ) async {
    final groupId = _groupIdFor(docId);

    // Without the group the files cannot be located. Loading (not None)
    // because None would offer "Transcribe" for a page that has a
    // transcription. It resolves on the next emission once the viewer has
    // the page.
    if (groupId == null) {
      return const PageTranscriptionLoading();
    }

    try {
      return await _succeededState(null, groupId, transcription);
    } catch (err) {
      logger.error("Failed to read transcription of doc $docId: $err");

      return PageTranscriptionLoadFailed(error: err);
    }
  }

  Future<PageTranscriptionState> _succeededState(
    JobModel? job,
    String groupId,
    ScannedDocumentTranscriptionModel? transcription,
  ) async {
    if (transcription == null) {
      final raw = job?.partialOutput ?? '';
      final wordCount = countWords(OcrSvgBuilder.extractPlainText(raw));

      return PageTranscriptionSucceeded(
        jobId: job?.id,
        content: raw,
        wordCount: wordCount,
        readingTimeMs: estimateReadTimeMs(wordCount),
        timeMsToTranscribe: job?.elapsedMs ?? 0,
      );
    }

    return PageTranscriptionSucceeded(
      jobId: job?.id,
      content: await _jsonlFor(groupId, job, transcription),
      wordCount: transcription.wordCount,
      readingTimeMs: transcription.timeMsToRead,
      timeMsToTranscribe: transcription.timeMsToTranscribe,
    );
  }

  Future<String> _jsonlFor(
    String groupId,
    JobModel? job,
    ScannedDocumentTranscriptionModel transcription,
  ) {
    final jsonlRelativePath = GroupStorageLayout.buildTranscriptionRelativePath(
      groupId,
      transcription.docId,
      'jsonl',
    );

    return _jsonlCache.get(
      transcription.docId,
      stamp: (
        transcription.updatedAt,
        jsonlRelativePath,
        transcription.wordCount,
      ),
      load: () async {
        final storage = getIt<IFileStorageService>();
        try {
          return await storage.readText(jsonlRelativePath);
        } catch (_) {
          // Fallback for pre-SVG transcriptions that only have a .md file.
          final partial = job?.partialOutput;
          if (partial != null && partial.trim().isNotEmpty) {
            return partial;
          }
          final mdRelativePath =
              GroupStorageLayout.buildTranscriptionRelativePath(
                groupId,
                transcription.docId,
                transcription.ext,
              );
          return cleanOcrMarkdown(await storage.readText(mdRelativePath));
        }
      },
    );
  }
}

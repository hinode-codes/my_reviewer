import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/ocr_job_payload.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/page_transcription_state.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_transcription_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_transcription_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/strings.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/models/job_model.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_read_repository.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_write_repository.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_commander.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_type.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';
import 'package:my_reviewer/src/shared/utils/strings.dart';

/// Transcription state for the pages of one group: job progress from the
/// jobs repo, finished results from the transcription repo.
///
/// Page navigation (index, zoom, which docs exist) lives in
/// [PageViewerController]; this controller only answers "what is the
/// transcription state of this page?" and starts or restarts OCR.
class PageTranscriptionController extends ChangeNotifier {
  PageTranscriptionController({
    required this._groupId,
    required this._transcriptionReadRepository,
    required this._jobReadRepository,
    required this._jobWriteRepository,
    required this._storageService,
  }) {
    _jobSub = _jobReadRepository
        .watchByGroupKey(_groupId)
        .listen(_onJobGroupChange);
    _transcriptionSub = _transcriptionReadRepository
        .watchByGroupId(_groupId)
        .listen(_onTranscriptionsChange);
  }

  final String _groupId;
  final ITranscriptionReadRepository _transcriptionReadRepository;
  final IJobReadRepository _jobReadRepository;
  final IJobWriteRepository _jobWriteRepository;
  final IFileStorageService _storageService;

  late final StreamSubscription<List<JobModel>> _jobSub;
  late final StreamSubscription<List<ScannedDocumentTranscriptionModel>>
  _transcriptionSub;

  bool _disposed = false;

  List<JobModel> _jobs = List.unmodifiable([]);

  /// Finished transcriptions of the group, from the transcription repo.
  final Map<String, ScannedDocumentTranscriptionModel> _transcriptions = {};
  final Map<String, String> _markdown = {};

  PageTranscriptionState stateFor(ScannedDocumentModel doc) {
    final indexOf = _jobs.indexWhere((j) => j.itemKey == doc.id);

    if (indexOf == -1) {
      return _readyOrNotQueued(doc.id);
    }

    final job = _jobs[indexOf];

    return switch (job.status) {
      JobStatus.running => TranscriptionInProgress(
        jobId: job.id,
        streamingMarkdown: job.partialOutput ?? "",
        wordCount: countWords(job.partialOutput ?? ""),
        elapsedMs: job.elapsedMs,
      ),
      JobStatus.queued
          when job.lastError != null && job.lastError!.isNotEmpty =>
        TranscriptionRetrying(
          jobId: job.id,
          attempt: job.attempts,
          maxAttempts: job.maxAttempts,
          errorMessage: job.lastError!,
          partialMarkdown: job.partialOutput ?? "",
        ),
      JobStatus.queued => TranscriptionQueued(
        jobId: job.id,
        queuePosition: indexOf + 1,
        partialMarkdown: job.partialOutput ?? "",
      ),
      JobStatus.dead => TranscriptionFailed(
        jobId: job.id,
        partialMarkdown: job.partialOutput ?? "",
        errorMessage: job.lastError,
      ),
      JobStatus.succeeded => _succeeded(job),
      JobStatus.cancelled => _readyOrNotQueued(doc.id),
    };
  }

  /// No active job for the page: a saved transcription still counts.
  PageTranscriptionState _readyOrNotQueued(String docId) =>
      _ready(docId) ?? const TranscriptionNotQueued();

  PageTranscriptionState _succeeded(JobModel job) {
    final docId = job.itemKey;

    if (docId == null) {
      debugPrint("Succeeded non-itemKey value job ${job.id}");
      return const TranscriptionNotQueued();
    }

    // The job is done but the repo hasn't emitted the saved record (or its
    // file hasn't been read) yet. Keep showing the streamed text until it does.
    return _ready(docId) ??
        TranscriptionInProgress(
          jobId: job.id,
          streamingMarkdown: job.partialOutput ?? "",
          wordCount: countWords(job.partialOutput ?? ""),
          elapsedMs: job.elapsedMs,
        );
  }

  TranscriptionReady? _ready(String docId) {
    final record = _transcriptions[docId];
    final markdown = _markdown[docId];

    if (record == null || markdown == null) {
      return null;
    }

    return TranscriptionReady(
      markdown: markdown,
      wordCount: record.wordCount,
      timeMsToRead: record.timeMsToRead,
      timeMsToTranscribe: record.timeMsToTranscribe,
    );
  }

  void _onJobGroupChange(List<JobModel> jobs) {
    _jobs = List.unmodifiable(jobs);

    notifyListeners();
  }

  /// Fires whenever a transcription is saved, updated, or deleted. Reads the
  /// files first so [stateFor] flips to ready in one step, never showing an
  /// empty body.
  Future<void> _onTranscriptionsChange(
    List<ScannedDocumentTranscriptionModel> records,
  ) async {
    final markdown = <String, String>{};

    for (final record in records) {
      markdown[record.docId] = await _readMarkdown(record);
    }

    if (_disposed) {
      return;
    }

    _transcriptions
      ..clear()
      ..addEntries(records.map((r) => MapEntry(r.docId, r)));
    _markdown
      ..clear()
      ..addAll(markdown);

    notifyListeners();
  }

  Future<String> _readMarkdown(ScannedDocumentTranscriptionModel record) async {
    try {
      final file = File(
        _storageService.resolveAbsolutePath(record.relativePath),
      );

      return await file.exists() ? await file.readAsString() : "";
    } catch (err) {
      debugPrint(
        'Failed to read transcription file ${record.relativePath}: $err',
      );
      return "";
    }
  }

  Future<void> enqueue(ScannedDocumentModel doc) async {
    try {
      final payload = OcrJobPayload(
        groupId: doc.groupId,
        docId: doc.id,
        relativePath: doc.relativePath,
      );

      await _jobWriteRepository.enqueue(
        id: generateId(),
        payload: payload.toRawJson(),
        groupKey: doc.groupId,
        itemKey: doc.id,
        maxAttempts: 3,
        deduplicateActiveByItemKey: true,
      );
    } catch (_) {
      rethrow;
    } finally {
      getIt<ForegroundTaskCommander>().start(ForegroundTaskType.ocr);
    }
  }

  Future<void> requeue(ScannedDocumentModel doc) async {
    final existingJobIndex = _jobs.indexWhere((j) => j.itemKey == doc.id);

    if (existingJobIndex != -1) {
      try {
        final requeued = await _jobWriteRepository.requeueDeadJob(
          _jobs[existingJobIndex].id,
        );

        if (requeued) {
          getIt<ForegroundTaskCommander>().start(ForegroundTaskType.ocr);
          return;
        }
      } catch (_) {
        notifyListeners();
        rethrow;
      }
    }

    await enqueue(doc);
  }

  @override
  void dispose() {
    _disposed = true;
    _jobSub.cancel();
    _transcriptionSub.cancel();
    super.dispose();
  }
}

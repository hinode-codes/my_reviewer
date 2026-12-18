import 'dart:async';

import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_job_payload.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_source.dart';
import 'package:my_reviewer/src/features/learn/models/selectable_group_item.dart';
import 'package:my_reviewer/src/features/learn/repositories/deck_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/question_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_transcription_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/group_storage_layout.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_read_repository.dart';

/// State of the "generate from documents" screen: which groups or pages are
/// selected. Split out of the old `QuizSourcePickerController`.
class QuizDocumentSourceController extends ChangeNotifier {
  QuizDocumentSourceController({
    this.targetDeckId,
    IScannedDocumentReadRepository? documentReadRepository,
    ITranscriptionReadRepository? transcriptionReadRepository,
    QuestionRepository? questionRepository,
    DeckRepository? deckRepository,
    IJobReadRepository? jobReadRepository,
    GroupStorageLayout? storageLayout,
  }) : _documentReadRepo =
           documentReadRepository ?? getIt<IScannedDocumentReadRepository>(),
       _transcriptionReadRepo =
           transcriptionReadRepository ?? getIt<ITranscriptionReadRepository>(),
       _questionRepo = questionRepository ?? getIt<QuestionRepository>(),
       _deckRepo = deckRepository ?? getIt<DeckRepository>(),
       _jobReadRepo = jobReadRepository ?? getIt<IJobReadRepository>(),
       _storageLayout = storageLayout ?? getIt<GroupStorageLayout>() {
    unawaited(_loadGroups());
  }

  /// Non-null when appending to an existing deck.
  final String? targetDeckId;

  final IScannedDocumentReadRepository _documentReadRepo;
  final ITranscriptionReadRepository _transcriptionReadRepo;
  final QuestionRepository _questionRepo;
  final DeckRepository _deckRepo;
  final IJobReadRepository _jobReadRepo;
  final GroupStorageLayout _storageLayout;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  Object? _loadError;
  Object? get loadError => _loadError;

  List<SelectableGroupItem> _groups = const [];
  List<SelectableGroupItem> get groups => _groups;

  /// Whole-group selection (mutually exclusive with [_selectedDocIds]).
  String? _selectedGroupId;
  String? get selectedGroupId => _selectedGroupId;

  /// Specific page selection across one or more groups.
  Set<String> _selectedDocIds = const {};
  Set<String> get selectedDocIds => _selectedDocIds;

  /// Group IDs currently expanded to show individual page thumbnails.
  Set<String> _expandedGroupIds = const {};
  Set<String> get expandedGroupIds => _expandedGroupIds;

  bool _disposed = false;

  bool get canContinue =>
      _selectedGroupId != null || _selectedDocIds.isNotEmpty;

  int get selectedPageCount {
    if (_selectedDocIds.isNotEmpty) {
      return _selectedDocIds.length;
    }
    if (_selectedGroupId != null) {
      for (final group in _groups) {
        if (group.groupId == _selectedGroupId) return group.pageCount;
      }
    }
    return 0;
  }

  /// Selects or deselects an entire document group.
  void toggleWholeGroup(String groupId) {
    if (_selectedGroupId == groupId) {
      _selectedGroupId = null;
    } else {
      _selectedGroupId = groupId;
      _selectedDocIds = const {};
    }
    notifyListeners();
  }

  void toggleExpandedGroup(String groupId) {
    final next = {..._expandedGroupIds};
    if (!next.remove(groupId)) {
      next.add(groupId);
    }
    _expandedGroupIds = Set.unmodifiable(next);
    notifyListeners();
  }

  /// Toggles an individual page. If the whole group was previously selected,
  /// transitions cleanly to page-level selection.
  void togglePage(SelectableGroupItem group, String docId) {
    final next = {..._selectedDocIds};

    if (_selectedGroupId == group.groupId) {
      _selectedGroupId = null;
      for (final page in group.pages) {
        if (page.docId != docId) {
          next.add(page.docId);
        }
      }
    } else {
      _selectedGroupId = null;
      if (!next.remove(docId)) {
        next.add(docId);
      }
    }

    _selectedDocIds = Set.unmodifiable(next);
    notifyListeners();
  }

  QuizGenerationSource? buildSource() {
    if (!canContinue) return null;

    if (_selectedDocIds.isNotEmpty) {
      final orderedDocIds = [
        for (final group in _groups)
          for (final page in group.pages)
            if (_selectedDocIds.contains(page.docId)) page.docId,
      ];
      return QuizGenerationSource(
        docIds: orderedDocIds,
        targetDeckId: targetDeckId,
      );
    }

    if (_selectedGroupId != null) {
      // Always expand to explicit pages so pages filtered out of [_groups]
      // (already used or in-flight globally) are never sent again.
      final selectedGroup = _groups
          .where((g) => g.groupId == _selectedGroupId)
          .firstOrNull;
      if (selectedGroup == null || selectedGroup.pages.isEmpty) {
        return null;
      }
      return QuizGenerationSource(
        docIds: [for (final page in selectedGroup.pages) page.docId],
        targetDeckId: targetDeckId,
      );
    }

    return null;
  }

  Future<void> reload() => _loadGroups();

  ({Set<String> docIds, Set<String> groupIds}) _extractInFlightSources(
    Iterable<JobModel> jobs,
  ) {
    final docIds = <String>{};
    final groupIds = <String>{};

    for (final job in jobs) {
      if (job.type != JobType.quizGeneration) continue;

      final QuizGenerationJobPayload payload;
      try {
        payload = QuizGenerationJobPayload.fromRawJson(job.payload);
      } catch (error) {
        logger.error(
          'Failed parsing in-flight quiz job ${job.id} payload: $error',
        );
        continue;
      }

      if (payload.docIds.isNotEmpty) {
        for (final id in payload.docIds) {
          final trimmed = id.trim();
          if (trimmed.isNotEmpty) {
            docIds.add(trimmed);
          }
        }
      } else {
        final groupId = payload.sourceGroupId?.trim();
        if (groupId != null && groupId.isNotEmpty) {
          groupIds.add(groupId);
        }
      }
    }

    return (docIds: docIds, groupIds: groupIds);
  }

  Future<void> _loadGroups() async {
    _isLoading = true;
    _loadError = null;
    if (!_disposed) notifyListeners();

    try {
      // Read in-flight jobs before committed source IDs so a job finishing
      // between the two awaits is still caught by the committed sets below.
      final (queuedJobs, runningJobs) = await (
        _jobReadRepo.getByStatus(JobStatus.queued),
        _jobReadRepo.getByStatus(JobStatus.running),
      ).wait;
      final inFlight = _extractInFlightSources([...queuedJobs, ...runningJobs]);

      final (groups, questionDocIds, deckDocIds) = await (
        _documentReadRepo.getAllScannedDocumentGroups(),
        _questionRepo.getAllSourceDocIds(),
        _deckRepo.getAllSourceDocIds(),
      ).wait;

      final usedDocIds = {...questionDocIds, ...deckDocIds, ...inFlight.docIds};

      final items = <SelectableGroupItem>[];
      for (final group in groups) {
        if (inFlight.groupIds.contains(group.id)) continue;

        final (docs, transcriptions) = await (
          _documentReadRepo.getScannedDocumentsByGroupId(group.id),
          _transcriptionReadRepo.getByGroupId(group.id),
        ).wait;

        final availableDocs = usedDocIds.isEmpty
            ? docs
            : [
                for (final doc in docs)
                  if (!usedDocIds.contains(doc.id)) doc,
              ];

        if (availableDocs.isEmpty) continue;

        final transcribedDocIds = {
          for (final transcription in transcriptions) transcription.docId,
        };

        final pages = [
          for (final doc in availableDocs)
            SelectablePageItem(
              docId: doc.id,
              groupId: group.id,
              name: doc.name,
              thumbnailAbsolutePath: _storageLayout.pageAbsolutePath(
                group.id,
                doc.id,
                doc.ext,
              ),
              isTranscribed: transcribedDocIds.contains(doc.id),
            ),
        ];

        items.add(
          SelectableGroupItem(
            groupId: group.id,
            name: group.name,
            pages: List.unmodifiable(pages),
          ),
        );
      }

      if (_disposed) return;
      _groups = List.unmodifiable(items);
      _isLoading = false;
      notifyListeners();
    } catch (error) {
      logger.error('Failed loading scanned groups for quiz picker: $error');
      if (_disposed) return;
      _loadError = error;
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

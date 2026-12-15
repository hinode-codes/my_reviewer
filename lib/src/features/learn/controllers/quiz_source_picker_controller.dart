// lib/src/features/learn/controllers/quiz_source_picker_controller.dart
import 'dart:async';

import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_source.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_groups_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_transcription_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/group_storage_layout.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';

enum QuizSourceTab { documents, notes }

class SelectablePageItem {
  const SelectablePageItem({
    required this.docId,
    required this.groupId,
    required this.name,
    required this.thumbnailAbsolutePath,
    required this.isTranscribed,
  });

  final String docId;
  final String groupId;
  final String name;
  final String thumbnailAbsolutePath;
  final bool isTranscribed;
}

class SelectableGroupItem {
  const SelectableGroupItem({
    required this.groupId,
    required this.name,
    required this.pages,
  });

  final String groupId;
  final String name;
  final List<SelectablePageItem> pages;

  int get pageCount => pages.length;
  int get transcribedCount => pages.where((p) => p.isTranscribed).length;
}

class QuizSourcePickerController extends ChangeNotifier {
  QuizSourcePickerController({
  })  : _groupsDao = getIt<ScannedDocumentGroupsDao>(),
        _documentDao = getIt<ScannedDocumentDao>(),
        _transcriptionDao = getIt<ScannedDocumentTranscriptionDao>(),
        _storageLayout = getIt<GroupStorageLayout>() {
    unawaited(_loadGroups());
  }

  final ScannedDocumentGroupsDao _groupsDao;
  final ScannedDocumentDao _documentDao;
  final ScannedDocumentTranscriptionDao _transcriptionDao;
  final GroupStorageLayout _storageLayout;

  final notesController = TextEditingController();

  QuizSourceTab _tab = QuizSourceTab.documents;
  QuizSourceTab get tab => _tab;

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

  bool get canContinue => switch (_tab) {
        QuizSourceTab.documents =>
          _selectedGroupId != null || _selectedDocIds.isNotEmpty,
        QuizSourceTab.notes => notesController.text.trim().isNotEmpty,
      };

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

  void setTab(QuizSourceTab next) {
    if (_tab == next) return;
    _tab = next;
    notifyListeners();
  }

  void onNotesChanged() {
    notifyListeners();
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
      // Transition from whole-group selection to all-except-tapped page.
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

    if (_tab == QuizSourceTab.notes) {
      return QuizGenerationSource(sourceText: notesController.text.trim());
    }

    if (_selectedDocIds.isNotEmpty) {
      // Preserve natural group/page order rather than tap order.
      final orderedDocIds = [
        for (final group in _groups)
          for (final page in group.pages)
            if (_selectedDocIds.contains(page.docId)) page.docId,
      ];
      return QuizGenerationSource(docIds: orderedDocIds);
    }

    if (_selectedGroupId != null) {
      return QuizGenerationSource(sourceGroupId: _selectedGroupId);
    }

    return null;
  }

  Future<void> reload() => _loadGroups();

  Future<void> _loadGroups() async {
    _isLoading = true;
    _loadError = null;
    if (!_disposed) notifyListeners();

    try {
      // Adjust if your ScannedDocumentGroupsDao uses a different list method name.
      final List<ScannedDocumentGroupsDbModelData> groupRows =
          await _groupsDao.watchAllGroups().first;

      final items = <SelectableGroupItem>[];
      for (final group in groupRows) {
        final docs = await _documentDao.getDocumentsForGroup(group.id);
        if (docs.isEmpty) continue;

        final pages = <SelectablePageItem>[];
        for (final doc in docs) {
          final transcription = await _transcriptionDao.getByDocId(doc.id);
          pages.add(
            SelectablePageItem(
              docId: doc.id,
              groupId: group.id,
              name: doc.name,
              thumbnailAbsolutePath: _storageLayout.pageAbsolutePath(
                group.id,
                doc.id,
                doc.ext,
              ),
              isTranscribed: transcription != null,
            ),
          );
        }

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
    notesController.dispose();
    super.dispose();
  }
}
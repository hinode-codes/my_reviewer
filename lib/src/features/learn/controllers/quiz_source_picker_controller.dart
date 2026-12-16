import 'dart:async';
import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_source.dart';
import 'package:my_reviewer/src/features/learn/repositories/question_repository.dart';
import 'package:my_reviewer/src/features/learn/transfer/quiz_json_models.dart';
import 'package:my_reviewer/src/features/learn/transfer/quiz_transfer_service.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_transcription_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/group_storage_layout.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';

enum QuizCreateMode { generate, importJson }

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
    this.targetDeckId,
    IScannedDocumentReadRepository? documentReadRepository,
    ITranscriptionReadRepository? transcriptionReadRepository,
    QuestionRepository? questionRepository,
    GroupStorageLayout? storageLayout,
    QuizTransferService? transferService,
  }) : _documentReadRepo =
           documentReadRepository ?? getIt<IScannedDocumentReadRepository>(),
       _transcriptionReadRepo =
           transcriptionReadRepository ?? getIt<ITranscriptionReadRepository>(),
       _questionRepo = questionRepository ?? getIt<QuestionRepository>(),
       _storageLayout = storageLayout ?? getIt<GroupStorageLayout>(),
       _transferService = transferService ?? getIt<QuizTransferService>() {
    unawaited(_loadGroups());
  }

  /// Non-null when adding questions into an existing deck instead of creating
  /// a brand-new deck.
  final String? targetDeckId;

  final IScannedDocumentReadRepository _documentReadRepo;
  final ITranscriptionReadRepository _transcriptionReadRepo;
  final QuestionRepository _questionRepo;
  final GroupStorageLayout _storageLayout;
  final QuizTransferService _transferService;

  final notesController = TextEditingController();
  final importJsonController = TextEditingController();
  final importDeckNameController = TextEditingController();

  QuizCreateMode _mode = QuizCreateMode.generate;
  QuizCreateMode get mode => _mode;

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

  String? _pickedFileName;
  String? get pickedFileName => _pickedFileName;

  String? _pickedFileContent;

  QuizImportParseResult? _importPreview;
  QuizImportParseResult? get importPreview => _importPreview;

  bool _isImporting = false;
  bool get isImporting => _isImporting;

  String? _importErrorMessage;
  String? get importErrorMessage => _importErrorMessage;

  bool _disposed = false;

  String get _activeRawJson =>
      _pickedFileContent ?? importJsonController.text.trim();

  bool get hasImportTextInput => importJsonController.text.trim().isNotEmpty;

  /// True when the JSON contains standalone questions without any deck wrapper
  /// and we are creating a new deck.
  bool get importNeedsFallbackDeckName {
    final bundle = _importPreview?.bundle;
    return targetDeckId == null &&
        bundle != null &&
        bundle.decks.isEmpty &&
        bundle.questions.isNotEmpty;
  }

  bool get canContinue => switch (_mode) {
    QuizCreateMode.generate => switch (_tab) {
      QuizSourceTab.documents =>
        _selectedGroupId != null || _selectedDocIds.isNotEmpty,
      QuizSourceTab.notes => notesController.text.trim().isNotEmpty,
    },
    QuizCreateMode.importJson =>
      !_isImporting && (_importPreview?.isValid ?? false),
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

  void setMode(QuizCreateMode next) {
    if (_mode == next) return;
    _mode = next;
    notifyListeners();
  }

  void setTab(QuizSourceTab next) {
    if (_tab == next) return;
    _tab = next;
    notifyListeners();
  }

  void onNotesChanged() {
    notifyListeners();
  }

  Future<void> pickJsonFile({required String invalidEncodingMessage}) async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );

    if (_disposed || file == null) {
      return;
    }

    final String raw;
    try {
      final bytes = await file.readAsBytes();
      raw = utf8.decode(bytes);
    } on FormatException {
      if (_disposed) return;
      _pickedFileName = file.name;
      _pickedFileContent = null;
      _importPreview = null;
      _importErrorMessage = invalidEncodingMessage;
      notifyListeners();
      return;
    } catch (error) {
      logger.error('Failed reading selected JSON file: $error');
      if (_disposed) return;
      _pickedFileName = file.name;
      _pickedFileContent = null;
      _importPreview = null;
      _importErrorMessage = error.toString();
      notifyListeners();
      return;
    }

    if (_disposed) return;

    importJsonController.clear();
    _pickedFileName = file.name;
    _pickedFileContent = raw.trim();
    _importErrorMessage = null;
    _importPreview = _pickedFileContent!.isEmpty
        ? null
        : _transferService.previewImport(_pickedFileContent!);
    notifyListeners();
  }

  void clearPickedFile() {
    _pickedFileName = null;
    _pickedFileContent = null;
    _importPreview = null;
    _importErrorMessage = null;
    importDeckNameController.clear();
    notifyListeners();
  }

  void onImportJsonChanged() {
    _pickedFileName = null;
    _pickedFileContent = null;
    _importErrorMessage = null;
    final raw = importJsonController.text.trim();
    _importPreview = raw.isEmpty ? null : _transferService.previewImport(raw);
    notifyListeners();
  }

  void clearImportJson() {
    importJsonController.clear();
    importDeckNameController.clear();
    _pickedFileName = null;
    _pickedFileContent = null;
    _importPreview = null;
    _importErrorMessage = null;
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
    if (_mode != QuizCreateMode.generate || !canContinue) return null;

    if (_tab == QuizSourceTab.notes) {
      return QuizGenerationSource(sourceText: notesController.text.trim());
    }

    if (_selectedDocIds.isNotEmpty) {
      final orderedDocIds = [
        for (final group in _groups)
          for (final page in group.pages)
            if (_selectedDocIds.contains(page.docId)) page.docId,
      ];
      return QuizGenerationSource(docIds: orderedDocIds);
    }

    if (_selectedGroupId != null) {
      if (targetDeckId != null) {
        final selectedGroup = _groups
            .where((g) => g.groupId == _selectedGroupId)
            .firstOrNull;
        if (selectedGroup != null) {
          return QuizGenerationSource(
            docIds: [for (final page in selectedGroup.pages) page.docId],
          );
        }
      }
      return QuizGenerationSource(sourceGroupId: _selectedGroupId);
    }

    return null;
  }

  /// Imports the validated JSON (from file or text input) via
  /// [QuizTransferService]. Returns `null` if validation or persistence fails.
  Future<QuizImportSummary?> importJson({
    required String fallbackDeckName,
  }) async {
    if (_isImporting || !(_importPreview?.isValid ?? false)) {
      return null;
    }

    _isImporting = true;
    _importErrorMessage = null;
    notifyListeners();

    try {
      final raw = _preparePayloadForImport(
        _activeRawJson,
        fallbackDeckName: fallbackDeckName,
      );
      final summary = await _transferService.importFromJson(
        raw,
        targetDeckId: targetDeckId,
      );
      return summary;
    } on QuizImportValidationException catch (e) {
      _importErrorMessage = e.issues.isNotEmpty
          ? e.issues.first.message
          : e.toString();
      return null;
    } catch (error) {
      logger.error('Failed importing quiz JSON: $error');
      _importErrorMessage = error.toString();
      return null;
    } finally {
      _isImporting = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  /// If the user imports a standalone question array (without a deck wrapper)
  /// while creating a new deck, wraps it into a single-deck payload so a
  /// visible deck is created on the Learn screen.
  String _preparePayloadForImport(
    String rawJson, {
    required String fallbackDeckName,
  }) {
    if (!importNeedsFallbackDeckName) {
      return rawJson;
    }

    final customName = importDeckNameController.text.trim();
    final deckName = customName.isNotEmpty ? customName : fallbackDeckName;
    final decoded = jsonDecode(rawJson);

    if (decoded is List) {
      return jsonEncode({'name': deckName, 'questions': decoded});
    }
    if (decoded is Map<String, dynamic> && decoded['questions'] is List) {
      return jsonEncode({'name': deckName, 'questions': decoded['questions']});
    }
    return rawJson;
  }

  Future<void> reload() => _loadGroups();

  Future<void> _loadGroups() async {
    _isLoading = true;
    _loadError = null;
    if (!_disposed) notifyListeners();

    try {
      final (groups, usedDocIds) = await (
        _documentReadRepo.getAllScannedDocumentGroups(),
        targetDeckId == null
            ? Future.value(const <String>{})
            : _questionRepo.getSourceDocIdsByDeckId(targetDeckId!),
      ).wait;

      final items = <SelectableGroupItem>[];
      for (final group in groups) {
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
    notesController.dispose();
    importJsonController.dispose();
    importDeckNameController.dispose();
    super.dispose();
  }
}

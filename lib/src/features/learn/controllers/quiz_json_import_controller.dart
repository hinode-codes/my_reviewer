import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/transfer/quiz_json_models.dart';
import 'package:my_reviewer/src/features/learn/transfer/quiz_transfer_service.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';

/// State of the "import JSON" screen. The fallback deck name for standalone
/// question arrays now comes from the universal deck name, so the old
/// per-screen name field is gone.
class QuizJsonImportController extends ChangeNotifier {
  QuizJsonImportController({
    this.targetDeckId,
    QuizTransferService? transferService,
  }) : _transferService = transferService ?? getIt<QuizTransferService>();

  final String? targetDeckId;
  final QuizTransferService _transferService;

  final importJsonController = TextEditingController();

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

  bool get canContinue => !_isImporting && (_importPreview?.isValid ?? false);

  /// True when the JSON holds standalone questions without a deck wrapper and
  /// a new deck is being created, so the universal deck name is applied.
  bool get usesSessionDeckName {
    final bundle = _importPreview?.bundle;
    return targetDeckId == null &&
        bundle != null &&
        bundle.decks.isEmpty &&
        bundle.questions.isNotEmpty;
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
    _pickedFileName = null;
    _pickedFileContent = null;
    _importPreview = null;
    _importErrorMessage = null;
    notifyListeners();
  }

  /// Imports the validated JSON via [QuizTransferService]. Returns `null` if
  /// validation or persistence fails.
  Future<QuizImportSummary?> importJson({required String deckName}) async {
    if (_isImporting || !(_importPreview?.isValid ?? false)) {
      return null;
    }

    _isImporting = true;
    _importErrorMessage = null;
    notifyListeners();

    try {
      final raw = _preparePayloadForImport(_activeRawJson, deckName: deckName);
      return await _transferService.importFromJson(
        raw,
        targetDeckId: targetDeckId,
      );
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

  /// Wraps a standalone question array into a single-deck payload so a visible
  /// deck is created on the Learn screen, named with the universal deck name.
  String _preparePayloadForImport(String rawJson, {required String deckName}) {
    if (!usesSessionDeckName) {
      return rawJson;
    }

    final decoded = jsonDecode(rawJson);

    if (decoded is List) {
      return jsonEncode({'name': deckName, 'questions': decoded});
    }
    if (decoded is Map<String, dynamic> && decoded['questions'] is List) {
      return jsonEncode({'name': deckName, 'questions': decoded['questions']});
    }
    return rawJson;
  }

  @override
  void dispose() {
    _disposed = true;
    importJsonController.dispose();
    super.dispose();
  }
}

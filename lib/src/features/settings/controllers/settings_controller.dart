import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/learn/repositories/question_srs_repository.dart';
import 'package:my_reviewer/src/features/settings/models/auto_transcribe_policy.dart';
import 'package:my_reviewer/src/features/settings/models/srs_settings.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/features/settings/services/content_archive_export_service.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/constants/ai_model.dart';

/// Controller managing user-configurable application settings.
class SettingsController extends ChangeNotifier {
  SettingsController();

  late final AppSettingsService _settingsService;
  late final ContentArchiveExportService _exportService;
  late final QuestionSrsRepository _srsRepository;

  AutoTranscribePolicy _autoTranscribe = AutoTranscribePolicy.fallback;
  int _dailyGoal = AppSettingsService.defaultDailyGoal;
  int _quizQuestionCount = AppSettingsService.defaultQuizQuestionCount;
  String _effectiveAiToken = aiToken;
  String? _previousAiToken;
  bool _hasCustomAiToken = false;

  String get effectiveAiToken => _effectiveAiToken;
  String? get previousAiToken => _previousAiToken;
  bool get hasCustomAiToken => _hasCustomAiToken;
  String _transcriptionModel = geminiOcrModel;
  String _quizGenerationModel = geminiQuizModel;
  String _transcriptionPrompt = '';
  String _quizGenerationPrompt = '';

  SrsSettings _srsSettings = const SrsSettings();
  bool _isUpdatingSrs = false;
  bool _isExporting = false;

  bool _disposed = false;

  AutoTranscribePolicy get autoTranscribe => _autoTranscribe;
  int get dailyGoal => _dailyGoal;
  int get quizQuestionCount => _quizQuestionCount;

  String get transcriptionModel => _transcriptionModel;
  String get quizGenerationModel => _quizGenerationModel;
  String get transcriptionPrompt => _transcriptionPrompt;
  String get quizGenerationPrompt => _quizGenerationPrompt;

  SrsSettings get srsSettings => _srsSettings;
  bool get isUpdatingSrs => _isUpdatingSrs;
  bool get isExporting => _isExporting;

  Future<void> initialize() async {
    _settingsService = await getIt.getAsync();
    _exportService = getIt();
    _srsRepository = getIt();

    _autoTranscribe = _settingsService.autoTranscribePolicy;
    _dailyGoal = _settingsService.dailyGoal;
    _quizQuestionCount = _settingsService.quizQuestionCount;
    _effectiveAiToken = _settingsService.effectiveAiToken;
    _hasCustomAiToken = _settingsService.hasCustomAiToken;
    _transcriptionModel = _settingsService.transcriptionModel;
    _quizGenerationModel = _settingsService.quizGenerationModel;
    _transcriptionPrompt = _settingsService.transcriptionPrompt;
    _quizGenerationPrompt = _settingsService.quizGenerationPrompt;
    _srsSettings = _settingsService.srsSettings;

    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<ExportedArchive> exportAllContentAsZip() async {
    if (_isExporting) {
      throw StateError('An export is already in progress');
    }

    _isExporting = true;
    notifyListeners();

    try {
      return await _exportService.exportAllAsZip();
    } finally {
      _isExporting = false;
      notifyListeners();
    }
  }

  Future<void> setAutoTranscribe(AutoTranscribePolicy value) async {
    if (_autoTranscribe == value) return;

    _autoTranscribe = value;
    if (!_disposed) notifyListeners();

    await _settingsService.setAutoTranscribePolicy(value);
  }

  Future<void> setDailyGoal(int value) async {
    final clamped = value.clamp(
      AppSettingsService.minDailyGoal,
      AppSettingsService.maxDailyGoal,
    );
    if (_dailyGoal == clamped) return;

    _dailyGoal = clamped;
    if (!_disposed) notifyListeners();

    await _settingsService.setDailyGoal(clamped);
  }

  Future<void> setQuizQuestionCount(int value) async {
    final clamped = value.clamp(
      AppSettingsService.minQuizQuestionCount,
      AppSettingsService.maxQuizQuestionCount,
    );
    if (_quizQuestionCount == clamped) return;

    _quizQuestionCount = clamped;
    if (!_disposed) notifyListeners();

    await _settingsService.setQuizQuestionCount(clamped);
  }

  Future<void> setAiToken(String token) async {
    final beforeSave = _effectiveAiToken;
    await _settingsService.setAiToken(token);
    final afterSave = _settingsService.effectiveAiToken;

    if (beforeSave != afterSave) {
      _previousAiToken = beforeSave;
    }

    _effectiveAiToken = afterSave;
    _hasCustomAiToken = _settingsService.hasCustomAiToken;

    if (!_disposed) notifyListeners();
  }

  /// Returns the previous in-memory token from before the last save and clears it.
  String? consumePreviousAiToken() {
    final previous = _previousAiToken;
    if (previous == null) return null;
    _previousAiToken = null;
    if (!_disposed) notifyListeners();
    return previous;
  }

  Future<void> setTranscriptionModel(String model) async {
    if (_transcriptionModel == model ||
        !availableGeminiModels.contains(model)) {
      return;
    }

    _transcriptionModel = model;
    if (!_disposed) notifyListeners();

    await _settingsService.setTranscriptionModel(model);
  }

  Future<void> setQuizGenerationModel(String model) async {
    if (_quizGenerationModel == model ||
        !availableGeminiModels.contains(model)) {
      return;
    }

    _quizGenerationModel = model;
    if (!_disposed) notifyListeners();

    await _settingsService.setQuizGenerationModel(model);
  }

  Future<int> updateSrsSettingsLive(SrsSettings updated) async {
    final previous = _srsSettings;
    if (previous == updated) return 0;

    _isUpdatingSrs = true;
    _srsSettings = updated;
    if (!_disposed) notifyListeners();

    try {
      await _settingsService.setSrsSettings(updated);
      return await _srsRepository.recalculateAllForSettings(
        previous: previous,
        updated: updated,
      );
    } finally {
      _isUpdatingSrs = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

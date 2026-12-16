import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/settings/models/auto_transcribe_policy.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/features/settings/services/content_archive_export_service.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';

/// Controller managing user-configurable application settings.
class SettingsController extends ChangeNotifier {
  SettingsController();

  late final AppSettingsService _settingsService;
  late final ContentArchiveExportService _exportService;

  AutoTranscribePolicy _autoTranscribe = AutoTranscribePolicy.fallback;
  int _dailyGoal = AppSettingsService.defaultDailyGoal;
  int _quizQuestionCount = AppSettingsService.defaultQuizQuestionCount;
  bool _isExporting = false;

  bool _disposed = false;

  AutoTranscribePolicy get autoTranscribe => _autoTranscribe;
  int get dailyGoal => _dailyGoal;
  int get quizQuestionCount => _quizQuestionCount;
  bool get isExporting => _isExporting;

  Future<void> initialize() async {
    _settingsService = await getIt.getAsync();
    _exportService = getIt();
    _autoTranscribe = _settingsService.autoTranscribePolicy;
    _dailyGoal = _settingsService.dailyGoal;
    _quizQuestionCount = _settingsService.quizQuestionCount;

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
    if (_autoTranscribe == value) {
      return;
    }

    _autoTranscribe = value;

    if (!_disposed) {
      notifyListeners();
    }

    await _settingsService.setAutoTranscribePolicy(value);
  }

  Future<void> setDailyGoal(int value) async {
    final clamped = value.clamp(
      AppSettingsService.minDailyGoal,
      AppSettingsService.maxDailyGoal,
    );

    if (_dailyGoal == clamped) {
      return;
    }

    _dailyGoal = clamped;

    if (!_disposed) {
      notifyListeners();
    }

    await _settingsService.setDailyGoal(clamped);
  }

  Future<void> setQuizQuestionCount(int value) async {
    final clamped = value.clamp(
      AppSettingsService.minQuizQuestionCount,
      AppSettingsService.maxQuizQuestionCount,
    );

    if (_quizQuestionCount == clamped) {
      return;
    }

    _quizQuestionCount = clamped;

    if (!_disposed) {
      notifyListeners();
    }

    await _settingsService.setQuizQuestionCount(clamped);
  }

  @override
  void dispose() {
    _disposed = true;

    super.dispose();
  }
}

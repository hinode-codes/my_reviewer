import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/settings/models/auto_transcribe_policy.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';

/// Controller managing user-configurable application settings.
class SettingsController extends ChangeNotifier {
  SettingsController();

  late final AppSettingsService _settingsService;

  AutoTranscribePolicy _autoTranscribe = AutoTranscribePolicy.fallback;
  int _dailyGoal = AppSettingsService.defaultDailyGoal;

  bool _disposed = false;

  AutoTranscribePolicy get autoTranscribe => _autoTranscribe;
  int get dailyGoal => _dailyGoal;
  
  /// How many questions each generated quiz asks the model for.
  int get quizQuestionCount => _quizQuestionCount;

  Future<void> initialize() async {
    _settingsService = await getIt.getAsync();
    _autoTranscribe = _settingsService.autoTranscribePolicy;
    _dailyGoal = _settingsService.dailyGoal;
    _quizQuestionCount = _settingsService.quizQuestionCount;
 
    if (!_disposed) {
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

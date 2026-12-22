import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_reviewer/src/features/settings/constants/ai_prompts.dart';
import 'package:my_reviewer/src/features/settings/models/auto_transcribe_policy.dart';
import 'package:my_reviewer/src/features/settings/models/srs_settings.dart';
import 'package:my_reviewer/src/shared/constants/ai_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Centralized singleton service managing user preferences and credentials.
///
/// Non-sensitive preferences are persisted via [SharedPreferencesAsync], while
/// sensitive credentials (such as API/model tokens) are stored in
/// [FlutterSecureStorage].
class AppSettingsService {
  AppSettingsService({
    SharedPreferencesAsync? prefs,
    FlutterSecureStorage? secureStorage,
  }) : _prefs = prefs ?? SharedPreferencesAsync(),
       _secureStorage = secureStorage ?? const FlutterSecureStorage();

  final SharedPreferencesAsync _prefs;
  final FlutterSecureStorage _secureStorage;

  static const _autoTranscribePolicyKey = 'auto_transcribe_policy';
  static const _dailyGoalKey = 'daily_goal_questions';
  static const _quizQuestionCountKey = 'quiz_question_count';

  static const _aiTokenKey = 'ai_api_token';
  static const _transcriptionModelKey = 'transcription_model';
  static const _quizGenerationModelKey = 'quiz_generation_model';

  static const _srsStartingEaseKey = 'srs_starting_ease_factor';
  static const _srsGraduatingIntervalKey = 'srs_graduating_interval_days';
  static const _srsIntervalModifierKey = 'srs_interval_modifier_percent';
  static const _srsMaxIntervalKey = 'srs_max_interval_days';

  static const defaultDailyGoal = 10;
  static const minDailyGoal = 1;
  static const maxDailyGoal = 100;

  static const defaultQuizQuestionCount = 12;
  static const minQuizQuestionCount = 4;
  static const maxQuizQuestionCount = 40;
  static const quizQuestionCountStep = 2;

  AutoTranscribePolicy _autoTranscribePolicy = AutoTranscribePolicy.fallback;
  AutoTranscribePolicy get autoTranscribePolicy => _autoTranscribePolicy;

  int _dailyGoal = defaultDailyGoal;
  int get dailyGoal => _dailyGoal;

  int _quizQuestionCount = defaultQuizQuestionCount;
  int get quizQuestionCount => _quizQuestionCount;

  String? _storedAiToken;
  bool get hasCustomAiToken =>
      _storedAiToken != null && _storedAiToken!.trim().isNotEmpty;

  /// Saved token override if present; otherwise compile-time `AI_TOKEN`.
  String get effectiveAiToken =>
      hasCustomAiToken ? _storedAiToken!.trim() : aiToken;

  String _transcriptionModel = geminiOcrModel;
  String get transcriptionModel => _transcriptionModel;

  String _quizGenerationModel = geminiQuizModel;
  String get quizGenerationModel => _quizGenerationModel;

  String get transcriptionPrompt => defaultTranscriptionPrompt;
  String get quizGenerationPrompt => defaultQuizGenerationPrompt;

  SrsSettings _srsSettings = const SrsSettings();
  SrsSettings get srsSettings => _srsSettings;

  Future<void> initialize() => reload();

  /// Re-reads all persisted settings and secure credentials from disk.
  /// Safe to call in both the UI isolate and the background task isolate.
  Future<void> reload() async {
    final stored = await _prefs.getString(_autoTranscribePolicyKey);
    final storedGoal = await _prefs.getInt(_dailyGoalKey);
    final storedQuestionCount = await _prefs.getInt(_quizQuestionCountKey);

    final storedToken = await _secureStorage.read(key: _aiTokenKey);
    final storedTranscriptionModel = await _prefs.getString(
      _transcriptionModelKey,
    );
    final storedQuizModel = await _prefs.getString(_quizGenerationModelKey);

    final storedEase = await _prefs.getDouble(_srsStartingEaseKey);
    final storedGraduating = await _prefs.getInt(_srsGraduatingIntervalKey);
    final storedModifier = await _prefs.getInt(_srsIntervalModifierKey);
    final storedMaxInterval = await _prefs.getInt(_srsMaxIntervalKey);

    _autoTranscribePolicy = AutoTranscribePolicy.values.firstWhere(
      (policy) => policy.name == stored,
      orElse: () => AutoTranscribePolicy.fallback,
    );
    _dailyGoal = (storedGoal ?? defaultDailyGoal).clamp(
      minDailyGoal,
      maxDailyGoal,
    );
    _quizQuestionCount = (storedQuestionCount ?? defaultQuizQuestionCount)
        .clamp(minQuizQuestionCount, maxQuizQuestionCount);

    _storedAiToken = (storedToken == null || storedToken.trim().isEmpty)
        ? null
        : storedToken.trim();

    _transcriptionModel =
        availableGeminiModels.contains(storedTranscriptionModel)
        ? storedTranscriptionModel!
        : geminiOcrModel;
    _quizGenerationModel = availableGeminiModels.contains(storedQuizModel)
        ? storedQuizModel!
        : geminiQuizModel;

    _srsSettings = SrsSettings(
      startingEaseFactor: (storedEase ?? SrsSettings.defaultStartingEaseFactor)
          .clamp(
            SrsSettings.minStartingEaseFactor,
            SrsSettings.maxStartingEaseFactor,
          ),
      graduatingIntervalDays:
          (storedGraduating ?? SrsSettings.defaultGraduatingIntervalDays).clamp(
            SrsSettings.minGraduatingIntervalDays,
            SrsSettings.maxGraduatingIntervalDays,
          ),
      intervalModifierPercent:
          (storedModifier ?? SrsSettings.defaultIntervalModifierPercent).clamp(
            SrsSettings.minIntervalModifierPercent,
            SrsSettings.maxIntervalModifierPercent,
          ),
      maxIntervalDays: (storedMaxInterval ?? SrsSettings.defaultMaxIntervalDays)
          .clamp(
            SrsSettings.minMaxIntervalDays,
            SrsSettings.maxMaxIntervalDays,
          ),
    );
  }

  Future<void> setAutoTranscribePolicy(AutoTranscribePolicy policy) async {
    _autoTranscribePolicy = policy;
    await _prefs.setString(_autoTranscribePolicyKey, policy.name);
  }

  Future<void> setDailyGoal(int goal) async {
    _dailyGoal = goal.clamp(minDailyGoal, maxDailyGoal);
    await _prefs.setInt(_dailyGoalKey, _dailyGoal);
  }

  Future<void> setQuizQuestionCount(int count) async {
    _quizQuestionCount = count.clamp(
      minQuizQuestionCount,
      maxQuizQuestionCount,
    );
    await _prefs.setInt(_quizQuestionCountKey, _quizQuestionCount);
  }

  Future<void> setAiToken(String token) async {
    final trimmed = token.trim();
    if (trimmed.isEmpty || trimmed == aiToken) {
      _storedAiToken = null;
      await _secureStorage.delete(key: _aiTokenKey);
    } else {
      _storedAiToken = trimmed;
      await _secureStorage.write(key: _aiTokenKey, value: trimmed);
    }
  }

  Future<void> setTranscriptionModel(String model) async {
    if (!availableGeminiModels.contains(model)) return;
    _transcriptionModel = model;
    await _prefs.setString(_transcriptionModelKey, model);
  }

  Future<void> setQuizGenerationModel(String model) async {
    if (!availableGeminiModels.contains(model)) return;
    _quizGenerationModel = model;
    await _prefs.setString(_quizGenerationModelKey, model);
  }

  Future<void> setSrsSettings(SrsSettings settings) async {
    _srsSettings = settings;
    await Future.wait([
      _prefs.setDouble(_srsStartingEaseKey, settings.startingEaseFactor),
      _prefs.setInt(_srsGraduatingIntervalKey, settings.graduatingIntervalDays),
      _prefs.setInt(_srsIntervalModifierKey, settings.intervalModifierPercent),
      _prefs.setInt(_srsMaxIntervalKey, settings.maxIntervalDays),
    ]);
  }
}

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:my_reviewer/src/features/settings/models/auto_transcribe_policy.dart';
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
  }) : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  static const _autoTranscribePolicyKey = 'auto_transcribe_policy';
  static const _dailyGoalKey = 'daily_goal_questions';
  static const _quizQuestionCountKey = 'quiz_question_count';

  static const defaultDailyGoal = 10;
  static const minDailyGoal = 1;
  static const maxDailyGoal = 100;

  static const defaultQuizQuestionCount = 8;
  static const minQuizQuestionCount = 4;
  static const maxQuizQuestionCount = 40;
  static const quizQuestionCountStep = 2;

  AutoTranscribePolicy _autoTranscribePolicy = AutoTranscribePolicy.fallback;
  AutoTranscribePolicy get autoTranscribePolicy => _autoTranscribePolicy;

  int _dailyGoal = defaultDailyGoal;
  int get dailyGoal => _dailyGoal;
   
  int _quizQuestionCount = defaultQuizQuestionCount;
  int get quizQuestionCount => _quizQuestionCount;

  Future<void> initialize() async {
    final stored = await _prefs.getString(_autoTranscribePolicyKey);
    final storedGoal = await _prefs.getInt(_dailyGoalKey);
     final storedQuestionCount = await _prefs.getInt(_quizQuestionCountKey);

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
  }

  Future<void> setAutoTranscribePolicy(AutoTranscribePolicy policy) async {
    _autoTranscribePolicy = policy;
    
    _prefs.setString(_autoTranscribePolicyKey, policy.name);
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
}

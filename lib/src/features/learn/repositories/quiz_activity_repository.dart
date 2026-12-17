// lib/src/features/learn/repositories/quiz_activity_repository.dart
import 'package:my_reviewer/src/features/learn/db/dao/quiz_activity_dao.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_db_constants.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_activity.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_stats_models.dart';
import 'package:my_reviewer/src/features/learn/repositories/learn_row_mappers.dart';
import 'package:my_reviewer/src/features/learn/repositories/question_repository.dart';

class QuizActivityRepository {
  QuizActivityRepository(this._activityDao, this._questionRepository);

  final QuizActivityDao _activityDao;
  final QuestionRepository _questionRepository;

  Stream<List<DailyQuizActivity>> watchDailyActivity({
    required String fromDay,
    required String toDay,
  }) {
    return _activityDao
        .watchDailyActivity(fromDay: fromDay, toDay: toDay)
        .map((rows) => [for (final row in rows) row.toDomain()]);
  }

  /// Watches today's activity for the daily goal ring, emitting an empty
  /// [DailyQuizActivity] when no questions have been answered yet.
  Stream<DailyQuizActivity> watchTodayActivity() {
    final today = QuizDay.today();
    return watchDailyActivity(
      fromDay: today,
      toDay: today,
    ).map((days) => days.isEmpty ? DailyQuizActivity.empty(today) : days.first);
  }

  Stream<int> watchCompletedAttemptCount({
    required String fromDay,
    required String toDay,
  }) => _activityDao.watchCompletedAttemptCount(fromDay: fromDay, toDay: toDay);

  /// Active days (`yyyy-MM-dd`), newest first, excluding skipped-only days.
  Stream<List<String>> watchActiveDays() => _activityDao.watchActiveDays();

  Stream<List<AttemptDayEntry>> watchAttemptsOnDay(String day) {
    return _activityDao
        .watchAttemptsOnDay(day)
        .map((rows) => [for (final row in rows) row.toDomain()]);
  }

  Stream<List<CategoryPerformance>> watchCategoryAccuracy() {
    return _activityDao.watchCategoryAccuracy().map(
      (rows) => [for (final row in rows) row.toDomain()],
    );
  }

  Stream<AttemptHeader?> watchAttemptHeader(String attemptId) {
    return _activityDao
        .watchAttemptHeader(attemptId)
        .map((row) => row?.toDomain());
  }

  Stream<List<AttemptAnswerDetail>> watchAttemptAnswerDetails(
    String attemptId,
  ) {
    return _activityDao
        .watchAttemptAnswerDetails(attemptId)
        .map((rows) => [for (final row in rows) row.toDomain()]);
  }

  Future<Map<String, List<AttemptQuestionOption>>> getOptionsByQuestionIds(
    List<String> questionIds,
  ) async {
    final rows = await _activityDao.getOptionsForQuestions(questionIds);
    final grouped = <String, List<AttemptQuestionOption>>{};
    for (final row in rows) {
      final option = row.toDomain();
      (grouped[option.questionId] ??= []).add(option);
    }
    return grouped;
  }

  Stream<List<CompletedQuizAttemptRecord>> watchCompletedQuizAttemptsForDeck(
    String deckId,
  ) {
    return _activityDao
        .watchCompletedQuizAttemptsForDeck(deckId)
        .map((rows) => [for (final row in rows) row.toDomain()]);
  }

  Stream<List<CategoryOutcomeStats>> watchCategoryOutcomesForDeck(
    String deckId,
  ) {
    return _activityDao
        .watchCategoryOutcomesForDeck(deckId)
        .map((rows) => [for (final row in rows) row.toDomain()]);
  }

  Stream<List<DifficultyOutcomeStats>> watchDifficultyOutcomesForDeck(
    String deckId,
  ) {
    return _activityDao
        .watchDifficultyOutcomesForDeck(deckId)
        .map((rows) => [for (final row in rows) row.toDomain()]);
  }

  Stream<List<CompletedQuizAttemptRecord>> watchCompletedQuizAttempts() {
    return _activityDao.watchCompletedQuizAttempts().map(
      (rows) => [for (final row in rows) row.toDomain()],
    );
  }

  Stream<List<MostMissedQuestion>> watchMostMissed({int limit = 10}) {
    return _activityDao
        .watchMostMissed(limit: limit)
        .map((rows) => [for (final row in rows) row.toDomain()]);
  }

  /// Resolves wrong and skipped question IDs from the latest completed quiz
  /// attempt into full composed [QuizQuestion]s for an unsaved review session.
  Future<List<QuizQuestion>> getMissedQuestions({int limit = 20}) async {
    final ids = await _activityDao.getMissedQuestionIds(limit: limit);
    return _questionRepository.getByIds(ids);
  }

  Stream<String?> watchLatestCompletedQuizAttemptId() =>
      _activityDao.watchLatestCompletedQuizAttemptId();
}

// db/dao/quiz_activity_dao.dart
import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/db/models/attempts_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/decks_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/questions_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/quiz_categories_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_activity_models.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_db_constants.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';

part 'quiz_activity_dao.g.dart';

@DriftAccessor(
  tables: [
    AttemptsDbModel,
    AttemptAnswersDbModel,
    QuestionsDbModel,
    QuizCategoriesDbModel,
    DecksDbModel,
  ],
)
class QuizActivityDao extends DatabaseAccessor<AppDatabase>
    with _$QuizActivityDaoMixin {
  QuizActivityDao(super.db);

  static const _answeredOutcomes = [
    AnswerOutcome.correct,
    AnswerOutcome.incorrect,
  ];

  Expression<bool> get _isAnswered =>
      attemptAnswersDbModel.outcome.isInValues(_answeredOutcomes);

  /// The attempt's calendar day as `yyyy-MM-dd`, in the user's time at the
  /// moment it started.
  Expression<String> get _localDay => DateTimeExpressions.fromUnixEpoch(
    attemptsDbModel.startedAt.unixepoch +
        attemptsDbModel.utcOffsetMinutes *
            const Constant<int>(QuizDbConstants.secondsPerMinute),
  ).date;

  JoinedSelectStatement<HasResultSet, dynamic> _answersWithAttempts() =>
      selectOnly(attemptAnswersDbModel).join([
        innerJoin(
          attemptsDbModel,
          attemptsDbModel.id.equalsExp(attemptAnswersDbModel.attemptId),
          useColumns: false,
        ),
      ]);

  // ---- Heatmap, goal ring, month summary -------------------------------

  /// Questions answered per day in [fromDay]..[toDay] (inclusive), oldest
  /// first. Skipped questions do not count. The goal ring reads today's
  /// entry; the heatmap and month summary read the range.
  Stream<List<DayActivity>> watchDailyActivity({
    required String fromDay,
    required String toDay,
  }) {
    return _dayCounts(
      outcomeFilter: _isAnswered,
      fromDay: fromDay,
      toDay: toDay,
    ).watch().asyncMap((answeredRows) async {
      // Two queries rather than a conditional sum: FILTER needs a newer
      // SQLite than many devices ship. Same tables, so the watch above
      // re-fires for both.
      final correctRows = await _dayCounts(
        outcomeFilter: attemptAnswersDbModel.outcome.equalsValue(
          AnswerOutcome.correct,
        ),
        fromDay: fromDay,
        toDay: toDay,
      ).get();
      final correctByDay = {for (final r in correctRows) r.day: r.count};

      return [
        for (final r in answeredRows)
          (
            day: r.day,
            answered: r.count,
            correct: correctByDay[r.day] ?? 0,
            timeMs: r.timeMs,
          ),
      ];
    });
  }

  Selectable<({String day, int count, int timeMs})> _dayCounts({
    required Expression<bool> outcomeFilter,
    required String fromDay,
    required String toDay,
  }) {
    final day = _localDay;
    final count = attemptAnswersDbModel.id.count();
    final time = attemptAnswersDbModel.timeMs.sum();

    final query = _answersWithAttempts()
      ..addColumns([day, count, time])
      ..where(
        outcomeFilter &
            day.isBiggerOrEqualValue(fromDay) &
            day.isSmallerOrEqualValue(toDay),
      )
      ..groupBy([day])
      ..orderBy([OrderingTerm.asc(day)]);

    return query.map(
      (row) => (
        day: row.read(day)!,
        count: row.read(count)!,
        timeMs: row.read(time) ?? 0,
      ),
    );
  }

  Stream<int> watchCompletedAttemptCount({
    required String fromDay,
    required String toDay,
  }) {
    final day = _localDay;
    final count = attemptsDbModel.id.count();

    return (selectOnly(attemptsDbModel)
          ..addColumns([count])
          ..where(
            attemptsDbModel.status.equalsValue(AttemptStatus.completed) &
                day.isBiggerOrEqualValue(fromDay) &
                day.isSmallerOrEqualValue(toDay),
          ))
        .map((row) => row.read(count)!)
        .watchSingle();
  }

  // ---- Streak flame ------------------------------------------------------

  /// Every day with at least one answered question, newest first. Feed it
  /// to StreakCalculator; a year of activity is at most a few hundred rows.
  Stream<List<String>> watchActiveDays() {
    final day = _localDay;

    final query =
        selectOnly(attemptAnswersDbModel, distinct: true).join([
            innerJoin(
              attemptsDbModel,
              attemptsDbModel.id.equalsExp(attemptAnswersDbModel.attemptId),
              useColumns: false,
            ),
          ])
          ..addColumns([day])
          ..where(_isAnswered)
          ..orderBy([OrderingTerm.desc(day)]);

    return query.map((row) => row.read(day)!).watch();
  }

  // ---- Day sheet ---------------------------------------------------------

  Stream<List<AttemptDaySummary>> watchAttemptsOnDay(String day) {
    final answers = attemptAnswersDbModel;

    Expression<int> countWhere(Expression<bool> outcomeFilter) =>
        subqueryExpression<int>(
          selectOnly(answers)
            ..addColumns([answers.id.count()])
            ..where(
              answers.attemptId.equalsExp(attemptsDbModel.id) & outcomeFilter,
            ),
        );

    final answered = countWhere(_isAnswered);
    final correct = countWhere(
      answers.outcome.equalsValue(AnswerOutcome.correct),
    );
    final time = subqueryExpression<int>(
      selectOnly(answers)
        ..addColumns([answers.timeMs.sum()])
        ..where(answers.attemptId.equalsExp(attemptsDbModel.id)),
    );

    final query =
        select(attemptsDbModel).join([
            leftOuterJoin(
              decksDbModel,
              decksDbModel.id.equalsExp(attemptsDbModel.deckId),
            ),
          ])
          ..addColumns([answered, correct, time])
          ..where(_localDay.equals(day))
          ..orderBy([OrderingTerm.desc(attemptsDbModel.startedAt)]);

    return query.watch().map(
      (rows) => [
        for (final row in rows)
          (
            attempt: row.readTable(attemptsDbModel),
            deck: row.readTableOrNull(decksDbModel),
            answered: row.read(answered) ?? 0,
            correct: row.read(correct) ?? 0,
            timeMs: row.read(time) ?? 0,
          ),
      ],
    );
  }

  // ---- Insights ----------------------------------------------------------

  /// Accuracy per category (null category = uncategorised). Ranking and a
  /// minimum-answers cutoff for "weakest" belong in the controller.
  Stream<List<CategoryAccuracy>> watchCategoryAccuracy() {
    return _categoryCounts(_isAnswered).watch().asyncMap((answeredRows) async {
      final correctRows = await _categoryCounts(
        attemptAnswersDbModel.outcome.equalsValue(AnswerOutcome.correct),
      ).get();
      final correctById = {for (final r in correctRows) r.id: r.count};

      return [
        for (final r in answeredRows)
          (
            categoryId: r.id,
            categoryName: r.name,
            answered: r.count,
            correct: correctById[r.id] ?? 0,
          ),
      ];
    });
  }

  Selectable<({String? id, String? name, int count})> _categoryCounts(
    Expression<bool> outcomeFilter,
  ) {
    final count = attemptAnswersDbModel.id.count();

    final query =
        selectOnly(attemptAnswersDbModel).join([
            innerJoin(
              questionsDbModel,
              questionsDbModel.id.equalsExp(attemptAnswersDbModel.questionId),
              useColumns: false,
            ),
            leftOuterJoin(
              quizCategoriesDbModel,
              quizCategoriesDbModel.id.equalsExp(questionsDbModel.categoryId),
              useColumns: false,
            ),
          ])
          ..addColumns([
            quizCategoriesDbModel.id,
            quizCategoriesDbModel.name,
            count,
          ])
          ..where(outcomeFilter)
          ..groupBy([quizCategoriesDbModel.id]);

    return query.map(
      (row) => (
        id: row.read(quizCategoriesDbModel.id),
        name: row.read(quizCategoriesDbModel.name),
        count: row.read(count)!,
      ),
    );
  }

  Stream<List<MissedQuestion>> watchMostMissed({required int limit}) {
    final misses = attemptAnswersDbModel.id.count();

    final query =
        selectOnly(attemptAnswersDbModel).join([
            innerJoin(
              questionsDbModel,
              questionsDbModel.id.equalsExp(attemptAnswersDbModel.questionId),
              useColumns: false,
            ),
          ])
          ..addColumns([questionsDbModel.id, questionsDbModel.prompt, misses])
          ..where(
            attemptAnswersDbModel.outcome.equalsValue(AnswerOutcome.incorrect),
          )
          ..groupBy([questionsDbModel.id])
          ..orderBy([OrderingTerm.desc(misses)])
          ..limit(limit);

    return query
        .map(
          (row) => (
            questionId: row.read(questionsDbModel.id)!,
            prompt: row.read(questionsDbModel.prompt)!,
            missCount: row.read(misses)!,
          ),
        )
        .watch();
  }

  /// Questions ever answered wrongly, most recent miss first: the input for
  /// "retry missed". A question missed once and since answered correctly
  /// still appears; refine when mastery tracking exists.
  Future<List<String>> getMissedQuestionIds({required int limit}) {
    final lastMiss = attemptAnswersDbModel.answeredAt.max();

    return (selectOnly(attemptAnswersDbModel)
          ..addColumns([attemptAnswersDbModel.questionId, lastMiss])
          ..where(
            attemptAnswersDbModel.outcome.equalsValue(AnswerOutcome.incorrect) &
                attemptAnswersDbModel.questionId.isNotNull(),
          )
          ..groupBy([attemptAnswersDbModel.questionId])
          ..orderBy([OrderingTerm.desc(lastMiss)])
          ..limit(limit))
        .map((row) => row.read(attemptAnswersDbModel.questionId)!)
        .get();
  }
}

import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/db/models/attempts_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/decks_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/question_options_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/questions_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/quiz_categories_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_activity_models.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_db_constants.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';

part 'quiz_activity_dao.g.dart';

typedef CompletedQuizAttemptRow = ({
  String attemptId,
  String? deckId,
  String? deckName,
  DateTime startedAt,
  DateTime? finishedAt,
  int correct,
  int incorrect,
  int skipped,
  int timeMs,
});

typedef CategoryOutcomeRow = ({
  String? categoryId,
  String? categoryName,
  int correct,
  int incorrect,
  int skipped,
});

typedef DifficultyOutcomeRow = ({
  QuestionDifficulty difficulty,
  int correct,
  int incorrect,
  int skipped,
});

typedef AttemptHeaderRow = ({
  String attemptId,
  String? deckId,
  String? deckName,
  DateTime startedAt,
  DateTime? finishedAt,
});

typedef AttemptAnswerDetailRow = ({
  String answerId,
  String? questionId,
  String? selectedOptionId,
  AnswerOutcome outcome,
  int timeMs,
  DateTime answeredAt,
  String? prompt,
  String? explanation,
  QuestionDifficulty? difficulty,
  String? categoryId,
  String? categoryName,
});

typedef AttemptQuestionOptionRow = ({
  String optionId,
  String questionId,
  int position,
  String label,
  OptionRole role,
});

@DriftAccessor(
  tables: [
    AttemptsDbModel,
    AttemptAnswersDbModel,
    QuestionsDbModel,
    QuizCategoriesDbModel,
    DecksDbModel,
    QuestionOptionsDbModel,
  ],
)
class QuizActivityDao extends DatabaseAccessor<AppDatabase>
    with _$QuizActivityDaoMixin {
  QuizActivityDao(super.db);

  static const _engagedOutcomes = [
    AnswerOutcome.correct,
    AnswerOutcome.incorrect,
    AnswerOutcome.reviewed,
  ];

  static const _gradedOutcomes = [
    AnswerOutcome.correct,
    AnswerOutcome.incorrect,
  ];

  static const _quizOutcomes = [
    AnswerOutcome.correct,
    AnswerOutcome.incorrect,
    AnswerOutcome.skipped,
  ];

  Expression<bool> get _isEngaged =>
      attemptAnswersDbModel.outcome.isInValues(_engagedOutcomes);

  Expression<bool> get _isGraded =>
      attemptAnswersDbModel.outcome.isInValues(_gradedOutcomes);

  Expression<bool> get _isQuizAttempt =>
      attemptsDbModel.mode.equalsValue(AttemptMode.quiz);

  /// The attempt's calendar day as `yyyy-MM-dd`, in the user's time at the
  /// moment it started.
  Expression<String> get _localDay => DateTimeExpressions.fromUnixEpoch(
    attemptsDbModel.startedAt.unixepoch +
        attemptsDbModel.utcOffsetMinutes *
            const Constant<int>(QuizDbConstants.secondsPerMinute),
  ).date;

  static const _missedOutcomes = [
    AnswerOutcome.incorrect,
    AnswerOutcome.skipped,
  ];

  Expression<bool> get _isMissedOutcome =>
      attemptAnswersDbModel.outcome.isInValues(_missedOutcomes);

  Expression<String> get _latestCompletedQuizAttemptId =>
      subqueryExpression<String>(
        selectOnly(attemptsDbModel)
          ..addColumns([attemptsDbModel.id])
          ..where(
            _isQuizAttempt &
                attemptsDbModel.status.equalsValue(AttemptStatus.completed),
          )
          ..orderBy([
            OrderingTerm.desc(attemptsDbModel.finishedAt),
            OrderingTerm.desc(attemptsDbModel.startedAt),
          ])
          ..limit(1),
      );

  JoinedSelectStatement<HasResultSet, dynamic> _answersWithAttempts() =>
      selectOnly(attemptAnswersDbModel).join([
        innerJoin(
          attemptsDbModel,
          attemptsDbModel.id.equalsExp(attemptAnswersDbModel.attemptId),
          useColumns: false,
        ),
      ]);

  // ---- Heatmap, goal ring, month summary -------------------------------

  /// Items reviewed or answered per day in [fromDay]..[toDay] (inclusive),
  /// oldest first. Skipped items do not count. The goal ring reads today's
  /// entry; the heatmap and month summary read the range.
  Stream<List<DayActivity>> watchDailyActivity({
    required String fromDay,
    required String toDay,
  }) {
    return _dayCounts(
      outcomeFilter: _isQuizAttempt & _isGraded,
      fromDay: fromDay,
      toDay: toDay,
    ).watch().asyncMap((answeredRows) async {
      // Two queries rather than a conditional sum: FILTER needs a newer
      // SQLite than many devices ship. Same tables, so the watch above
      // re-fires for both.
      final correctRows = await _dayCounts(
        outcomeFilter:
            _isQuizAttempt &
            attemptAnswersDbModel.outcome.equalsValue(AnswerOutcome.correct),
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
  /// Every day with at least one graded quiz question, newest first.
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
          ..where(_isQuizAttempt & _isGraded)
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

    final answered = countWhere(_isEngaged);
    final correct = countWhere(
      _isQuizAttempt & answers.outcome.equalsValue(AnswerOutcome.correct),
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
          ..where(
            _localDay.equals(day) &
                (attemptsDbModel.status
                        .equalsValue(AttemptStatus.abandoned)
                        .not() |
                    answered.isBiggerThanValue(0)),
          )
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

  // ---- Insights (Quiz mastery only) ------------------------------------

  /// Quiz accuracy per category (null category = uncategorised). Excludes
  /// passive flashcard sessions so card flips do not inflate mastery stats.
  /// Ranking and a minimum-answers cutoff for "weakest" belong in the
  /// controller.
  Stream<List<CategoryAccuracy>> watchCategoryAccuracy() {
    return _categoryCounts(_isGraded).watch().asyncMap((answeredRows) async {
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
              attemptsDbModel,
              attemptsDbModel.id.equalsExp(attemptAnswersDbModel.attemptId),
              useColumns: false,
            ),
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
          ..where(_isQuizAttempt & outcomeFilter)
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
    final answeredOrder = attemptAnswersDbModel.answeredAt.min();

    final query =
        selectOnly(attemptAnswersDbModel).join([
            innerJoin(
              attemptsDbModel,
              attemptsDbModel.id.equalsExp(attemptAnswersDbModel.attemptId),
              useColumns: false,
            ),
            innerJoin(
              questionsDbModel,
              questionsDbModel.id.equalsExp(attemptAnswersDbModel.questionId),
              useColumns: false,
            ),
          ])
          ..addColumns([
            questionsDbModel.id,
            questionsDbModel.prompt,
            misses,
            answeredOrder,
          ])
          ..where(
            attemptsDbModel.id.equalsExp(_latestCompletedQuizAttemptId) &
                _isMissedOutcome,
          )
          ..groupBy([questionsDbModel.id])
          ..orderBy([OrderingTerm.asc(answeredOrder)])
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

  /// Wrong and skipped quiz questions from the latest completed quiz attempt,
  /// ordered as answered in that attempt.
  Future<List<String>> getMissedQuestionIds({required int limit}) {
    final answeredOrder = attemptAnswersDbModel.answeredAt.min();

    final query =
        selectOnly(attemptAnswersDbModel).join([
            innerJoin(
              attemptsDbModel,
              attemptsDbModel.id.equalsExp(attemptAnswersDbModel.attemptId),
              useColumns: false,
            ),
          ])
          ..addColumns([attemptAnswersDbModel.questionId, answeredOrder])
          ..where(
            attemptsDbModel.id.equalsExp(_latestCompletedQuizAttemptId) &
                _isMissedOutcome &
                attemptAnswersDbModel.questionId.isNotNull(),
          )
          ..groupBy([attemptAnswersDbModel.questionId])
          ..orderBy([OrderingTerm.asc(answeredOrder)])
          ..limit(limit);

    return query
        .map((row) => row.read(attemptAnswersDbModel.questionId)!)
        .get();
  }

  Stream<String?> watchLatestCompletedQuizAttemptId() {
    final query = selectOnly(attemptsDbModel)
      ..addColumns([attemptsDbModel.id])
      ..where(
        _isQuizAttempt &
            attemptsDbModel.status.equalsValue(AttemptStatus.completed),
      )
      ..orderBy([
        OrderingTerm.desc(attemptsDbModel.finishedAt),
        OrderingTerm.desc(attemptsDbModel.startedAt),
        OrderingTerm.desc(attemptsDbModel.id),
      ])
      ..limit(1);

    return query.map((row) => row.read(attemptsDbModel.id)).watchSingleOrNull();
  }

  // ---- Completed Quiz Attempts (Global & Deck) --------------------------

  Stream<List<CompletedQuizAttemptRow>> watchCompletedQuizAttempts() =>
      _watchCompletedQuizAttempts();

  Stream<List<CompletedQuizAttemptRow>> watchCompletedQuizAttemptsForDeck(
    String deckId,
  ) => _watchCompletedQuizAttempts(deckId: deckId);

  Stream<List<CompletedQuizAttemptRow>> _watchCompletedQuizAttempts({
    String? deckId,
  }) {
    final answers = attemptAnswersDbModel;

    Expression<int> countOutcome(AnswerOutcome outcome) =>
        subqueryExpression<int>(
          selectOnly(answers)
            ..addColumns([answers.id.count()])
            ..where(
              answers.attemptId.equalsExp(attemptsDbModel.id) &
                  answers.outcome.equalsValue(outcome),
            ),
        );

    final correct = countOutcome(AnswerOutcome.correct);
    final incorrect = countOutcome(AnswerOutcome.incorrect);
    final skipped = countOutcome(AnswerOutcome.skipped);
    final timeMs = subqueryExpression<int>(
      selectOnly(answers)
        ..addColumns([answers.timeMs.sum()])
        ..where(answers.attemptId.equalsExp(attemptsDbModel.id)),
    );

    Expression<bool> whereExpr =
        _isQuizAttempt &
        attemptsDbModel.status.equalsValue(AttemptStatus.completed);
    if (deckId != null) {
      whereExpr = whereExpr & attemptsDbModel.deckId.equals(deckId);
    }

    final query =
        select(attemptsDbModel).join([
            leftOuterJoin(
              decksDbModel,
              decksDbModel.id.equalsExp(attemptsDbModel.deckId),
            ),
          ])
          ..addColumns([correct, incorrect, skipped, timeMs])
          ..where(whereExpr)
          ..orderBy([
            OrderingTerm.desc(attemptsDbModel.finishedAt),
            OrderingTerm.desc(attemptsDbModel.startedAt),
          ]);

    return query.map<CompletedQuizAttemptRow>((row) {
      final attempt = row.readTable(attemptsDbModel);
      final deck = row.readTableOrNull(decksDbModel);
      return (
        attemptId: attempt.id,
        deckId: attempt.deckId,
        deckName: deck?.name,
        startedAt: attempt.startedAt,
        finishedAt: attempt.finishedAt,
        correct: row.read(correct) ?? 0,
        incorrect: row.read(incorrect) ?? 0,
        skipped: row.read(skipped) ?? 0,
        timeMs: row.read(timeMs) ?? 0,
      );
    }).watch();
  }

  // ---- Deck Stats Breakdowns (Completed Quiz Attempts Only) -------------

  Stream<List<CategoryOutcomeRow>> watchCategoryOutcomesForDeck(String deckId) {
    final count = attemptAnswersDbModel.id.count();

    final query =
        selectOnly(attemptAnswersDbModel).join([
            innerJoin(
              attemptsDbModel,
              attemptsDbModel.id.equalsExp(attemptAnswersDbModel.attemptId),
              useColumns: false,
            ),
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
            attemptAnswersDbModel.outcome,
            count,
          ])
          ..where(
            _isQuizAttempt &
                attemptsDbModel.status.equalsValue(AttemptStatus.completed) &
                attemptsDbModel.deckId.equals(deckId) &
                attemptAnswersDbModel.outcome.isInValues(_quizOutcomes),
          )
          ..groupBy([quizCategoriesDbModel.id, attemptAnswersDbModel.outcome]);

    return query.watch().map((rows) {
      final byId =
          <
            String?,
            ({String? name, int correct, int incorrect, int skipped})
          >{};

      for (final row in rows) {
        final id = row.read(quizCategoriesDbModel.id);
        final name = row.read(quizCategoriesDbModel.name);
        final outcome = row.readWithConverter(attemptAnswersDbModel.outcome)!;
        final n = row.read(count) ?? 0;

        final prev =
            byId[id] ?? (name: name, correct: 0, incorrect: 0, skipped: 0);
        byId[id] = (
          name: prev.name ?? name,
          correct: prev.correct + (outcome == AnswerOutcome.correct ? n : 0),
          incorrect:
              prev.incorrect + (outcome == AnswerOutcome.incorrect ? n : 0),
          skipped: prev.skipped + (outcome == AnswerOutcome.skipped ? n : 0),
        );
      }

      return <CategoryOutcomeRow>[
        for (final entry in byId.entries)
          (
            categoryId: entry.key,
            categoryName: entry.value.name,
            correct: entry.value.correct,
            incorrect: entry.value.incorrect,
            skipped: entry.value.skipped,
          ),
      ];
    });
  }

  Stream<List<DifficultyOutcomeRow>> watchDifficultyOutcomesForDeck(
    String deckId,
  ) {
    final count = attemptAnswersDbModel.id.count();

    final query =
        selectOnly(attemptAnswersDbModel).join([
            innerJoin(
              attemptsDbModel,
              attemptsDbModel.id.equalsExp(attemptAnswersDbModel.attemptId),
              useColumns: false,
            ),
            innerJoin(
              questionsDbModel,
              questionsDbModel.id.equalsExp(attemptAnswersDbModel.questionId),
              useColumns: false,
            ),
          ])
          ..addColumns([
            questionsDbModel.difficulty,
            attemptAnswersDbModel.outcome,
            count,
          ])
          ..where(
            _isQuizAttempt &
                attemptsDbModel.status.equalsValue(AttemptStatus.completed) &
                attemptsDbModel.deckId.equals(deckId) &
                attemptAnswersDbModel.outcome.isInValues(_quizOutcomes),
          )
          ..groupBy([
            questionsDbModel.difficulty,
            attemptAnswersDbModel.outcome,
          ]);

    return query.watch().map((rows) {
      final byDiff =
          <QuestionDifficulty, ({int correct, int incorrect, int skipped})>{};

      for (final row in rows) {
        final difficulty = row.readWithConverter(questionsDbModel.difficulty)!;
        final outcome = row.readWithConverter(attemptAnswersDbModel.outcome)!;
        final n = row.read(count) ?? 0;

        final prev =
            byDiff[difficulty] ?? (correct: 0, incorrect: 0, skipped: 0);
        byDiff[difficulty] = (
          correct: prev.correct + (outcome == AnswerOutcome.correct ? n : 0),
          incorrect:
              prev.incorrect + (outcome == AnswerOutcome.incorrect ? n : 0),
          skipped: prev.skipped + (outcome == AnswerOutcome.skipped ? n : 0),
        );
      }

      return <DifficultyOutcomeRow>[
        for (final entry in byDiff.entries)
          (
            difficulty: entry.key,
            correct: entry.value.correct,
            incorrect: entry.value.incorrect,
            skipped: entry.value.skipped,
          ),
      ];
    });
  }

  // ---- Attempt Stats (Single Completed Quiz Attempt) --------------------

  Stream<AttemptHeaderRow?> watchAttemptHeader(String attemptId) {
    final query =
        select(attemptsDbModel).join([
            leftOuterJoin(
              decksDbModel,
              decksDbModel.id.equalsExp(attemptsDbModel.deckId),
            ),
          ])
          ..where(
            attemptsDbModel.id.equals(attemptId) &
                _isQuizAttempt &
                attemptsDbModel.status.equalsValue(AttemptStatus.completed),
          )
          ..limit(1);

    return query.map<AttemptHeaderRow>((row) {
      final attempt = row.readTable(attemptsDbModel);
      final deck = row.readTableOrNull(decksDbModel);
      return (
        attemptId: attempt.id,
        deckId: attempt.deckId,
        deckName: deck?.name,
        startedAt: attempt.startedAt,
        finishedAt: attempt.finishedAt,
      );
    }).watchSingleOrNull();
  }

  Stream<List<AttemptAnswerDetailRow>> watchAttemptAnswerDetails(
    String attemptId,
  ) {
    final query =
        select(attemptAnswersDbModel).join([
            leftOuterJoin(
              questionsDbModel,
              questionsDbModel.id.equalsExp(attemptAnswersDbModel.questionId),
            ),
            leftOuterJoin(
              quizCategoriesDbModel,
              quizCategoriesDbModel.id.equalsExp(questionsDbModel.categoryId),
            ),
          ])
          ..where(attemptAnswersDbModel.attemptId.equals(attemptId))
          ..orderBy([
            OrderingTerm.asc(attemptAnswersDbModel.answeredAt),
            OrderingTerm.asc(attemptAnswersDbModel.id),
          ]);

    return query.map<AttemptAnswerDetailRow>((row) {
      final answer = row.readTable(attemptAnswersDbModel);
      final question = row.readTableOrNull(questionsDbModel);
      final category = row.readTableOrNull(quizCategoriesDbModel);

      return (
        answerId: answer.id,
        questionId: answer.questionId,
        selectedOptionId: answer.selectedOptionId,
        outcome: answer.outcome,
        timeMs: answer.timeMs,
        answeredAt: answer.answeredAt,
        prompt: question?.prompt,
        explanation: question?.explanation,
        difficulty: question?.difficulty,
        categoryId: category?.id,
        categoryName: category?.name,
      );
    }).watch();
  }

  Future<List<AttemptQuestionOptionRow>> getOptionsForQuestions(
    List<String> questionIds,
  ) {
    if (questionIds.isEmpty) return Future.value(const []);

    final query = select(questionOptionsDbModel)
      ..where((t) => t.questionId.isIn(questionIds))
      ..orderBy([
        (t) => OrderingTerm.asc(t.questionId),
        (t) => OrderingTerm.asc(t.position),
      ]);

    return query
        .map<AttemptQuestionOptionRow>(
          (row) => (
            optionId: row.id,
            questionId: row.questionId,
            position: row.position,
            label: row.label,
            role: row.role,
          ),
        )
        .get();
  }
}

import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/db/models/attempts_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/decks_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/question_options_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/questions_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/quiz_categories_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_activity_models.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_db_constants.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_attempt.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';

part 'quiz_activity_dao.g.dart';

typedef CompletedQuizAttemptRow = ({
  String attemptId,
  String? deckId,
  String? deckName,
  DateTime startedAt,
  DateTime? finishedAt,
  int questionCount,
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
  QuestionKind? kind,
  QuestionDifficulty? difficulty,
  String? categoryId,
  String? categoryName,
  String? textAnswer,
  String? blankAnswersJson,
});

typedef AttemptQuestionOptionRow = ({
  String optionId,
  String questionId,
  int position,
  String label,
  OptionRole role,
  String? blankLabel,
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
    final day = _localDay;
    final query = _answersWithAttempts()
      ..addColumns([
        day,
        attemptAnswersDbModel.outcome,
        attemptAnswersDbModel.blankAnswersJson,
        attemptAnswersDbModel.timeMs,
      ])
      ..where(
        _isQuizAttempt &
            attemptAnswersDbModel.outcome.isInValues(_quizOutcomes) &
            day.isBiggerOrEqualValue(fromDay) &
            day.isSmallerOrEqualValue(toDay),
      )
      ..orderBy([OrderingTerm.asc(day)]);

    return query.watch().map((rows) {
      final byDay =
          <
            String,
            ({
              int answered,
              int correct,
              int incorrect,
              int skipped,
              int timeMs,
            })
          >{};

      for (final row in rows) {
        final d = row.read(day)!;
        final outcome = row.readWithConverter(attemptAnswersDbModel.outcome)!;
        final blanksJson = row.read(attemptAnswersDbModel.blankAnswersJson);
        final time = row.read(attemptAnswersDbModel.timeMs) ?? 0;

        final prev =
            byDay[d] ??
            (answered: 0, correct: 0, incorrect: 0, skipped: 0, timeMs: 0);
        final isGraded = _gradedOutcomes.contains(outcome);
        final counts = countGranularOutcomes(
          outcome: outcome,
          blankAnswersJson: blanksJson,
        );

        byDay[d] = (
          answered: prev.answered + (isGraded ? 1 : 0),
          correct: prev.correct + counts.correct,
          incorrect: prev.incorrect + counts.incorrect,
          skipped: prev.skipped + counts.skipped,
          timeMs: prev.timeMs + (isGraded ? time : 0),
        );
      }

      return [
        for (final entry in byDay.entries)
          if (entry.value.answered > 0)
            (
              day: entry.key,
              answered: entry.value.answered,
              correct: entry.value.correct,
              incorrect: entry.value.incorrect,
              skipped: entry.value.skipped,
              timeMs: entry.value.timeMs,
            ),
      ];
    });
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
    final query =
        select(attemptsDbModel).join([
            leftOuterJoin(
              decksDbModel,
              decksDbModel.id.equalsExp(attemptsDbModel.deckId),
            ),
            leftOuterJoin(
              attemptAnswersDbModel,
              attemptAnswersDbModel.attemptId.equalsExp(attemptsDbModel.id),
            ),
          ])
          ..where(_localDay.equals(day))
          ..orderBy([OrderingTerm.desc(attemptsDbModel.startedAt)]);

    return query.watch().map((rows) {
      final grouped =
          <
            String,
            ({
              AttemptsDbModelData attempt,
              DecksDbModelData? deck,
              int answered,
              int correct,
              int incorrect,
              int skipped,
              int timeMs,
            })
          >{};

      for (final row in rows) {
        final attempt = row.readTable(attemptsDbModel);
        final deck = row.readTableOrNull(decksDbModel);
        final answer = row.readTableOrNull(attemptAnswersDbModel);

        final prev =
            grouped[attempt.id] ??
            (
              attempt: attempt,
              deck: deck,
              answered: 0,
              correct: 0,
              incorrect: 0,
              skipped: 0,
              timeMs: 0,
            );

        if (answer == null) {
          grouped[attempt.id] = prev;
          continue;
        }

        final isEngaged = _engagedOutcomes.contains(answer.outcome);
        final counts = attempt.mode == AttemptMode.quiz
            ? countGranularOutcomes(
                outcome: answer.outcome,
                blankAnswersJson: answer.blankAnswersJson,
              )
            : (correct: 0, incorrect: 0, skipped: 0);

        grouped[attempt.id] = (
          attempt: prev.attempt,
          deck: prev.deck,
          answered: prev.answered + (isEngaged ? 1 : 0),
          correct: prev.correct + counts.correct,
          incorrect: prev.incorrect + counts.incorrect,
          skipped: prev.skipped + counts.skipped,
          timeMs: prev.timeMs + answer.timeMs,
        );
      }

      return [
        for (final entry in grouped.values)
          if (entry.attempt.status != AttemptStatus.abandoned ||
              entry.answered > 0)
            entry,
      ];
    });
  }

  // ---- Insights (Quiz mastery only) ------------------------------------

  /// Quiz accuracy per category (null category = uncategorised). Excludes
  /// passive flashcard sessions so card flips do not inflate mastery stats.
  /// Ranking and a minimum-answers cutoff for "weakest" belong in the
  /// controller.
  Stream<List<CategoryAccuracy>> watchCategoryAccuracy() {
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
            attemptAnswersDbModel.blankAnswersJson,
          ])
          ..where(
            _isQuizAttempt &
                attemptAnswersDbModel.outcome.isInValues(_quizOutcomes),
          );

    return query.watch().map((rows) {
      final byId =
          <
            String?,
            ({
              String? name,
              int answered,
              int correct,
              int incorrect,
              int skipped,
            })
          >{};

      for (final row in rows) {
        final id = row.read(quizCategoriesDbModel.id);
        final name = row.read(quizCategoriesDbModel.name);
        final outcome = row.readWithConverter(attemptAnswersDbModel.outcome)!;
        final blanksJson = row.read(attemptAnswersDbModel.blankAnswersJson);

        final prev =
            byId[id] ??
            (name: name, answered: 0, correct: 0, incorrect: 0, skipped: 0);
        final isGraded = _gradedOutcomes.contains(outcome);
        final counts = countGranularOutcomes(
          outcome: outcome,
          blankAnswersJson: blanksJson,
        );

        byId[id] = (
          name: prev.name ?? name,
          answered: prev.answered + (isGraded ? 1 : 0),
          correct: prev.correct + counts.correct,
          incorrect: prev.incorrect + counts.incorrect,
          skipped: prev.skipped + counts.skipped,
        );
      }

      return [
        for (final entry in byId.entries)
          if (entry.value.answered > 0)
            (
              categoryId: entry.key,
              categoryName: entry.value.name,
              answered: entry.value.answered,
              correct: entry.value.correct,
              incorrect: entry.value.incorrect,
              skipped: entry.value.skipped,
            ),
      ];
    });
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
            leftOuterJoin(
              attemptAnswersDbModel,
              attemptAnswersDbModel.attemptId.equalsExp(attemptsDbModel.id),
            ),
          ])
          ..where(whereExpr)
          ..orderBy([
            OrderingTerm.desc(attemptsDbModel.finishedAt),
            OrderingTerm.desc(attemptsDbModel.startedAt),
          ]);

    return query.watch().map((rows) {
      final grouped = <String, CompletedQuizAttemptRow>{};

      for (final row in rows) {
        final attempt = row.readTable(attemptsDbModel);
        final deck = row.readTableOrNull(decksDbModel);
        final answer = row.readTableOrNull(attemptAnswersDbModel);

        final prev =
            grouped[attempt.id] ??
            (
              attemptId: attempt.id,
              deckId: attempt.deckId,
              deckName: deck?.name,
              startedAt: attempt.startedAt,
              finishedAt: attempt.finishedAt,
              questionCount: 0,
              correct: 0,
              incorrect: 0,
              skipped: 0,
              timeMs: 0,
            );

        if (answer == null) {
          grouped[attempt.id] = prev;
          continue;
        }

        final isQuizOutcome = _quizOutcomes.contains(answer.outcome);
        final counts = isQuizOutcome
            ? countGranularOutcomes(
                outcome: answer.outcome,
                blankAnswersJson: answer.blankAnswersJson,
              )
            : (correct: 0, incorrect: 0, skipped: 0);

        grouped[attempt.id] = (
          attemptId: prev.attemptId,
          deckId: prev.deckId,
          deckName: prev.deckName,
          startedAt: prev.startedAt,
          finishedAt: prev.finishedAt,
          questionCount: prev.questionCount + (isQuizOutcome ? 1 : 0),
          correct: prev.correct + counts.correct,
          incorrect: prev.incorrect + counts.incorrect,
          skipped: prev.skipped + counts.skipped,
          timeMs: prev.timeMs + answer.timeMs,
        );
      }

      return grouped.values.toList(growable: false);
    });
  }

  // ---- Deck Stats Breakdowns (Completed Quiz Attempts Only) -------------
  Stream<List<CategoryOutcomeRow>> watchCategoryOutcomesForDeck(String deckId) {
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
            attemptAnswersDbModel.blankAnswersJson,
          ])
          ..where(
            _isQuizAttempt &
                attemptsDbModel.status.equalsValue(AttemptStatus.completed) &
                attemptsDbModel.deckId.equals(deckId) &
                attemptAnswersDbModel.outcome.isInValues(_quizOutcomes),
          );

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
        final blanksJson = row.read(attemptAnswersDbModel.blankAnswersJson);

        final prev =
            byId[id] ?? (name: name, correct: 0, incorrect: 0, skipped: 0);
        final counts = countGranularOutcomes(
          outcome: outcome,
          blankAnswersJson: blanksJson,
        );

        byId[id] = (
          name: prev.name ?? name,
          correct: prev.correct + counts.correct,
          incorrect: prev.incorrect + counts.incorrect,
          skipped: prev.skipped + counts.skipped,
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
            attemptAnswersDbModel.blankAnswersJson,
          ])
          ..where(
            _isQuizAttempt &
                attemptsDbModel.status.equalsValue(AttemptStatus.completed) &
                attemptsDbModel.deckId.equals(deckId) &
                attemptAnswersDbModel.outcome.isInValues(_quizOutcomes),
          );

    return query.watch().map((rows) {
      final byDiff =
          <QuestionDifficulty, ({int correct, int incorrect, int skipped})>{};

      for (final row in rows) {
        final difficulty = row.readWithConverter(questionsDbModel.difficulty)!;
        final outcome = row.readWithConverter(attemptAnswersDbModel.outcome)!;
        final blanksJson = row.read(attemptAnswersDbModel.blankAnswersJson);

        final prev =
            byDiff[difficulty] ?? (correct: 0, incorrect: 0, skipped: 0);
        final counts = countGranularOutcomes(
          outcome: outcome,
          blankAnswersJson: blanksJson,
        );

        byDiff[difficulty] = (
          correct: prev.correct + counts.correct,
          incorrect: prev.incorrect + counts.incorrect,
          skipped: prev.skipped + counts.skipped,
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
        kind: question?.kind,
        textAnswer: answer.textAnswer,
        blankAnswersJson: answer.blankAnswersJson,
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
            blankLabel: row.blankLabel,
          ),
        )
        .get();
  }
}

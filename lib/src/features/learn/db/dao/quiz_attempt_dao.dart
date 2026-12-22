// db/dao/quiz_attempt_dao.dart

import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/db/models/attempts_db_model.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';

part 'quiz_attempt_dao.g.dart';

@DriftAccessor(tables: [AttemptsDbModel, AttemptAnswersDbModel])
class QuizAttemptDao extends DatabaseAccessor<AppDatabase>
    with _$QuizAttemptDaoMixin {
  QuizAttemptDao(super.db);

  Future<void> insertAttempt(AttemptsDbModelCompanion entry) =>
      into(attemptsDbModel).insert(entry);
  Future<int> deleteCompletedQuizAttemptsByIds(List<String> attemptIds) async {
    if (attemptIds.isEmpty) return 0;

    return transaction(() async {
      final matchingRows =
          await (select(attemptsDbModel)..where(
                (t) =>
                    t.id.isIn(attemptIds) &
                    t.mode.equalsValue(AttemptMode.quiz) &
                    t.status.equalsValue(AttemptStatus.completed),
              ))
              .get();

      final ids = [for (final row in matchingRows) row.id];
      if (ids.isEmpty) return 0;

      await (delete(
        attemptAnswersDbModel,
      )..where((t) => t.attemptId.isIn(ids))).go();

      return (delete(attemptsDbModel)..where((t) => t.id.isIn(ids))).go();
    });
  }

  Future<int> deleteCompletedQuizAttemptsForDecks({
    required List<String> deckIds,
    required bool includeDeletedDeck,
  }) async {
    if (deckIds.isEmpty && !includeDeletedDeck) return 0;

    return transaction(() async {
      final matchingRows =
          await (select(attemptsDbModel)..where((t) {
                final base =
                    t.mode.equalsValue(AttemptMode.quiz) &
                    t.status.equalsValue(AttemptStatus.completed);

                if (deckIds.isNotEmpty && includeDeletedDeck) {
                  return base & (t.deckId.isIn(deckIds) | t.deckId.isNull());
                }
                if (deckIds.isNotEmpty) {
                  return base & t.deckId.isIn(deckIds);
                }
                return base & t.deckId.isNull();
              }))
              .get();

      final ids = [for (final row in matchingRows) row.id];
      if (ids.isEmpty) return 0;

      await (delete(
        attemptAnswersDbModel,
      )..where((t) => t.attemptId.isIn(ids))).go();

      return (delete(attemptsDbModel)..where((t) => t.id.isIn(ids))).go();
    });
  }

  /// The unfinished attempt to resume for a deck, if any.
  Future<AttemptsDbModelData?> getInProgress(String deckId, AttemptMode mode) {
    return (select(attemptsDbModel)
          ..where(
            (t) =>
                t.deckId.equals(deckId) &
                t.mode.equalsValue(mode) &
                t.status.equalsValue(AttemptStatus.inProgress),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)])
          ..limit(1))
        .getSingleOrNull();
  }

  Future<void> upsertAnswer(AttemptAnswersDbModelCompanion entry) =>
      into(attemptAnswersDbModel).insert(
        entry,
        onConflict: DoUpdate(
          (_) => AttemptAnswersDbModelCompanion(
            selectedOptionId: entry.selectedOptionId,
            textAnswer: entry.textAnswer,
            blankAnswersJson: entry.blankAnswersJson,
            outcome: entry.outcome,
            timeMs: entry.timeMs,
            answeredAt: entry.answeredAt,
          ),
          target: [
            attemptAnswersDbModel.attemptId,
            attemptAnswersDbModel.questionId,
          ],
        ),
      );
  Future<void> recordAnswer(AttemptAnswersDbModelCompanion entry) =>
      into(attemptAnswersDbModel).insert(entry);

  Future<List<AttemptAnswersDbModelData>> getAnswers(String attemptId) =>
      (select(attemptAnswersDbModel)
            ..where((t) => t.attemptId.equals(attemptId))
            ..orderBy([(t) => OrderingTerm.asc(t.answeredAt)]))
          .get();

  /// Only an in-progress attempt can be closed. Returns rows changed (0 or 1).
  Future<int> closeAttempt(
    String attemptId, {
    required AttemptStatus status,
    required DateTime finishedAt,
  }) {
    assert(status != AttemptStatus.inProgress);

    return (update(attemptsDbModel)..where(
          (t) =>
              t.id.equals(attemptId) &
              t.status.equalsValue(AttemptStatus.inProgress),
        ))
        .write(
          AttemptsDbModelCompanion(
            status: Value(status),
            finishedAt: Value(finishedAt),
          ),
        );
  }
}

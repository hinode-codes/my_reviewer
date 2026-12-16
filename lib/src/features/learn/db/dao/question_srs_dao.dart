import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/db/models/decks_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/question_srs_db_model.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';

part 'question_srs_dao.g.dart';

@DriftAccessor(tables: [QuestionSrsDbModel, DeckQuestionsDbModel])
class QuestionSrsDao extends DatabaseAccessor<AppDatabase>
    with _$QuestionSrsDaoMixin {
  QuestionSrsDao(super.db);

  Future<QuestionSrsDbModelData?> getByQuestionId(String questionId) {
    return (select(
      questionSrsDbModel,
    )..where((t) => t.questionId.equals(questionId))).getSingleOrNull();
  }

  Future<List<QuestionSrsDbModelData>> getByDeckId(String deckId) {
    final query = select(questionSrsDbModel).join([
      innerJoin(
        deckQuestionsDbModel,
        deckQuestionsDbModel.questionId.equalsExp(
          questionSrsDbModel.questionId,
        ),
      ),
    ])..where(deckQuestionsDbModel.deckId.equals(deckId));

    return query.map((row) => row.readTable(questionSrsDbModel)).get();
  }

  Future<List<QuestionSrsDbModelData>> getAll() =>
      select(questionSrsDbModel).get();

  Future<void> batchUpdate(List<QuestionSrsDbModelCompanion> entries) {
    if (entries.isEmpty) return Future.value();
    return batch((b) {
      for (final entry in entries) {
        b.update(
          questionSrsDbModel,
          entry,
          where: (t) => t.questionId.equals(entry.questionId.value),
        );
      }
    });
  }

  Future<T> inTransaction<T>(Future<T> Function() action) =>
      transaction(action);

  /// Emits a map of `deckId -> dueFlashcardCount` (new + due review cards).
  Stream<Map<String, int>> watchDueCountsByDeck() {
    final query = select(deckQuestionsDbModel).join([
      leftOuterJoin(
        questionSrsDbModel,
        questionSrsDbModel.questionId.equalsExp(
          deckQuestionsDbModel.questionId,
        ),
      ),
    ]);

    return query.watch().map((rows) {
      final now = DateTime.now();
      final counts = <String, int>{};

      for (final row in rows) {
        final deckQuestion = row.readTable(deckQuestionsDbModel);
        final srs = row.readTableOrNull(questionSrsDbModel);
        final isDue =
            srs == null ||
            srs.state == SrsCardState.newCard ||
            !srs.dueAt.isAfter(now);

        if (isDue) {
          counts[deckQuestion.deckId] = (counts[deckQuestion.deckId] ?? 0) + 1;
        }
      }

      return counts;
    });
  }

  Future<void> upsert(QuestionSrsDbModelCompanion entry) {
    return into(questionSrsDbModel).insertOnConflictUpdate(entry);
  }
}

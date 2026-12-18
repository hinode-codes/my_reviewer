// db/dao/deck_dao.dart
import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/db/models/attempts_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/decks_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_activity_models.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';

part 'deck_dao.g.dart';

@DriftAccessor(
  tables: [
    DecksDbModel,
    DeckCoversDbModel,
    DeckQuestionsDbModel,
    AttemptsDbModel,
    DeckSourceDocumentsDbModel,
  ],
)
class DeckDao extends DatabaseAccessor<AppDatabase> with _$DeckDaoMixin {
  DeckDao(super.db);

  Future<Set<String>> getAllSourceDocIds() async {
    final query = selectOnly(deckSourceDocumentsDbModel, distinct: true)
      ..addColumns([deckSourceDocumentsDbModel.docId]);
    final rows = await query.get();
    return {
      for (final row in rows) row.read(deckSourceDocumentsDbModel.docId)!,
    };
  }

  Future<void> addSourceDocuments(
    String deckId,
    Iterable<String> docIds,
  ) async {
    final uniqueIds = {
      for (final id in docIds)
        if (id.trim().isNotEmpty) id.trim(),
    };
    if (uniqueIds.isEmpty) return;

    final existingRows = await (select(
      scannedDocumentsDbModel,
    )..where((d) => d.id.isIn(uniqueIds))).get();
    if (existingRows.isEmpty) return;

    await batch((b) {
      for (final doc in existingRows) {
        b.insert(
          deckSourceDocumentsDbModel,
          DeckSourceDocumentsDbModelCompanion.insert(
            deckId: deckId,
            docId: doc.id,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  Future<Set<String>> getSourceDocIds(String deckId) async {
    final query = selectOnly(deckSourceDocumentsDbModel)
      ..addColumns([deckSourceDocumentsDbModel.docId])
      ..where(deckSourceDocumentsDbModel.deckId.equals(deckId));
    final rows = await query.get();
    return {
      for (final row in rows) row.read(deckSourceDocumentsDbModel.docId)!,
    };
  }

  Future<({DecksDbModelData deck, DeckCoversDbModelData? cover})?> getById(
    String id,
  ) async {
    final query = select(decksDbModel).join([
      leftOuterJoin(
        deckCoversDbModel,
        deckCoversDbModel.deckId.equalsExp(decksDbModel.id),
      ),
    ])..where(decksDbModel.id.equals(id));

    final row = await query.getSingleOrNull();
    if (row == null) return null;

    return (
      deck: row.readTable(decksDbModel),
      cover: row.readTableOrNull(deckCoversDbModel),
    );
  }

  Future<
    List<
      ({DecksDbModelData deck, DeckCoversDbModelData? cover, int questionCount})
    >
  >
  getDecksWithCountsForQuestion(String questionId) async {
    final questionCount = subqueryExpression<int>(
      selectOnly(deckQuestionsDbModel)
        ..addColumns([deckQuestionsDbModel.questionId.count()])
        ..where(deckQuestionsDbModel.deckId.equalsExp(decksDbModel.id)),
    );

    final matchingDeckIds = selectOnly(deckQuestionsDbModel)
      ..addColumns([deckQuestionsDbModel.deckId])
      ..where(deckQuestionsDbModel.questionId.equals(questionId));

    final query =
        select(decksDbModel).join([
            leftOuterJoin(
              deckCoversDbModel,
              deckCoversDbModel.deckId.equalsExp(decksDbModel.id),
            ),
          ])
          ..addColumns([questionCount])
          ..where(decksDbModel.id.isInQuery(matchingDeckIds))
          ..orderBy([OrderingTerm.desc(decksDbModel.createdAt)]);

    final rows = await query.get();
    return [
      for (final row in rows)
        (
          deck: row.readTable(decksDbModel),
          cover: row.readTableOrNull(deckCoversDbModel),
          questionCount: row.read(questionCount) ?? 0,
        ),
    ];
  }

  Future<List<String>> getDeckIdsForQuestion(String questionId) {
    final query = selectOnly(deckQuestionsDbModel)
      ..addColumns([deckQuestionsDbModel.deckId])
      ..where(deckQuestionsDbModel.questionId.equals(questionId));

    return query.map((row) => row.read(deckQuestionsDbModel.deckId)!).get();
  }

  /// Decks with their cover, size and last attempt, newest first.
  Stream<List<DeckListItem>> watchDecks({required int limit}) {
    final questionCount = subqueryExpression<int>(
      selectOnly(deckQuestionsDbModel)
        ..addColumns([deckQuestionsDbModel.questionId.count()])
        ..where(deckQuestionsDbModel.deckId.equalsExp(decksDbModel.id)),
    );
    final lastAttempt = subqueryExpression<DateTime>(
      selectOnly(attemptsDbModel)
        ..addColumns([attemptsDbModel.startedAt.max()])
        ..where(attemptsDbModel.deckId.equalsExp(decksDbModel.id)),
    );

    final query =
        select(decksDbModel).join([
            leftOuterJoin(
              deckCoversDbModel,
              deckCoversDbModel.deckId.equalsExp(decksDbModel.id),
            ),
          ])
          ..addColumns([questionCount, lastAttempt])
          ..orderBy([OrderingTerm.desc(decksDbModel.createdAt)])
          ..limit(limit);

    return query.watch().map(
      (rows) => [
        for (final row in rows)
          (
            deck: row.readTable(decksDbModel),
            cover: row.readTableOrNull(deckCoversDbModel),
            questionCount: row.read(questionCount) ?? 0,
            lastAttemptAt: row.read(lastAttempt),
          ),
      ],
    );
  }

  Future<void> insertDeck(DecksDbModelCompanion entry) =>
      into(decksDbModel).insert(entry);

  Future<int> updateDeck(String id, DecksDbModelCompanion changes) =>
      (update(decksDbModel)..where((t) => t.id.equals(id))).write(
        changes.copyWith(updatedAt: Value(DateTime.now())),
      );

  Future<int> deleteDeck(String id) =>
      (delete(decksDbModel)..where((t) => t.id.equals(id))).go();

  Future<void> setCover(
    String deckId, {
    required DeckCoverKind kind,
    required String reference,
  }) => into(deckCoversDbModel).insertOnConflictUpdate(
    DeckCoversDbModelCompanion.insert(
      deckId: deckId,
      kind: kind,
      reference: reference,
    ),
  );

  Future<int> clearCover(String deckId) =>
      (delete(deckCoversDbModel)..where((t) => t.deckId.equals(deckId))).go();

  /// Replaces the deck's questions with [orderedQuestionIds].
  Future<void> replaceQuestions(
    String deckId,
    List<String> orderedQuestionIds,
  ) {
    return transaction(() async {
      await (delete(
        deckQuestionsDbModel,
      )..where((t) => t.deckId.equals(deckId))).go();

      for (var i = 0; i < orderedQuestionIds.length; i++) {
        await into(deckQuestionsDbModel).insert(
          DeckQuestionsDbModelCompanion.insert(
            deckId: deckId,
            questionId: orderedQuestionIds[i],
            position: i,
          ),
        );
      }
    });
  }

  /// Adds questions at the end, skipping ones already in the deck.
  Future<void> appendQuestions(String deckId, List<String> questionIds) {
    return transaction(() async {
      final last = deckQuestionsDbModel.position.max();
      final current =
          await (selectOnly(deckQuestionsDbModel)
                ..addColumns([last])
                ..where(deckQuestionsDbModel.deckId.equals(deckId)))
              .map((row) => row.read(last))
              .getSingle();

      var next = (current ?? -1) + 1;
      for (final questionId in questionIds) {
        await into(deckQuestionsDbModel).insert(
          DeckQuestionsDbModelCompanion.insert(
            deckId: deckId,
            questionId: questionId,
            position: next++,
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }
    });
  }

  Future<int> removeQuestion(String deckId, String questionId) =>
      (delete(deckQuestionsDbModel)..where(
            (t) => t.deckId.equals(deckId) & t.questionId.equals(questionId),
          ))
          .go();
}

// db/dao/question_dao.dart
import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/db/models/decks_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/question_options_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/models/questions_db_model.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_activity_models.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';

part 'question_dao.g.dart';

typedef SelectableQuestionRow = ({
  String id,
  String prompt,
  QuestionDifficulty difficulty,
  String? categoryId,
  String? categoryName,
});

@DriftAccessor(
  tables: [QuestionsDbModel, QuestionOptionsDbModel, DeckQuestionsDbModel],
)
class QuestionDao extends DatabaseAccessor<AppDatabase>
    with _$QuestionDaoMixin {
  QuestionDao(super.db);

  Future<Set<String>> getAllSourceDocIds() async {
    final query = selectOnly(questionsDbModel, distinct: true)
      ..addColumns([questionsDbModel.sourceDocId])
      ..where(questionsDbModel.sourceDocId.isNotNull());
    final rows = await query.get();
    return {for (final row in rows) row.read(questionsDbModel.sourceDocId)!};
  }

  Future<List<SelectableQuestionRow>> getSelectableQuestions({
    String? excludeDeckId,
  }) async {
    final query = select(questionsDbModel).join([
      leftOuterJoin(
        quizCategoriesDbModel,
        quizCategoriesDbModel.id.equalsExp(questionsDbModel.categoryId),
      ),
    ])..orderBy([OrderingTerm.asc(questionsDbModel.prompt)]);

    if (excludeDeckId != null) {
      final linkedIds =
          await (selectOnly(deckQuestionsDbModel)
                ..addColumns([deckQuestionsDbModel.questionId])
                ..where(deckQuestionsDbModel.deckId.equals(excludeDeckId)))
              .map((row) => row.read(deckQuestionsDbModel.questionId)!)
              .get();
      if (linkedIds.isNotEmpty) {
        query.where(questionsDbModel.id.isNotIn(linkedIds));
      }
    }

    final rows = await query.get();
    return [
      for (final row in rows)
        (
          id: row.readTable(questionsDbModel).id,
          prompt: row.readTable(questionsDbModel).prompt,
          difficulty: row.readTable(questionsDbModel).difficulty,
          categoryId: row.readTableOrNull(quizCategoriesDbModel)?.id,
          categoryName: row.readTableOrNull(quizCategoriesDbModel)?.name,
        ),
    ];
  }

  /// Distinct non-null source document IDs of questions already in [deckId].
  Future<Set<String>> getSourceDocIdsByDeckId(String deckId) async {
    final sourceDocId = questionsDbModel.sourceDocId;
    final query = selectOnly(questionsDbModel, distinct: true)
      ..addColumns([sourceDocId])
      ..join([
        innerJoin(
          deckQuestionsDbModel,
          deckQuestionsDbModel.questionId.equalsExp(questionsDbModel.id),
        ),
      ])
      ..where(
        deckQuestionsDbModel.deckId.equals(deckId) & sourceDocId.isNotNull(),
      );

    final rows = await query.get();
    return {for (final row in rows) ?row.read(sourceDocId)};
  }

  Future<QuestionsDbModelData?> getById(String id) => (select(
    questionsDbModel,
  )..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<QuestionsDbModelData?> getByDedupeKey(String key) => (select(
    questionsDbModel,
  )..where((t) => t.dedupeKey.equals(key))).getSingleOrNull();

  /// The bank, newest first. Limit-based so it plugs into ItemsFeed.
  Stream<List<QuestionsDbModelData>> watchBank({
    String? categoryId,
    QuestionDifficulty? difficulty,
    required int limit,
  }) {
    return (select(questionsDbModel)
          ..where(
            (t) =>
                (categoryId == null
                    ? const Constant(true)
                    : t.categoryId.equals(categoryId)) &
                (difficulty == null
                    ? const Constant(true)
                    : t.difficulty.equalsValue(difficulty)),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)])
          ..limit(limit))
        .watch();
  }

  /// A deck's questions in deck order.
  Stream<List<QuestionsDbModelData>> watchByDeckId(String deckId) {
    final query =
        select(questionsDbModel).join([
            innerJoin(
              deckQuestionsDbModel,
              deckQuestionsDbModel.questionId.equalsExp(questionsDbModel.id),
            ),
          ])
          ..where(deckQuestionsDbModel.deckId.equals(deckId))
          ..orderBy([OrderingTerm.asc(deckQuestionsDbModel.position)]);

    return query.watch().map(
      (rows) => [for (final row in rows) row.readTable(questionsDbModel)],
    );
  }

  Future<List<QuestionOptionsDbModelData>> getOptions(
    Iterable<String> questionIds,
  ) {
    final ids = questionIds.toSet();
    if (ids.isEmpty) return Future.value(const []);

    return (select(questionOptionsDbModel)
          ..where((t) => t.questionId.isIn(ids))
          ..orderBy([
            (t) => OrderingTerm.asc(t.questionId),
            (t) => OrderingTerm.asc(t.position),
          ]))
        .get();
  }

  /// Inserts a question and its options together. Positions come from list
  /// order, so callers never number options themselves.
  Future<void> insertQuestion(
    QuestionsDbModelCompanion question,
    List<NewOption> options,
  ) {
    assert(question.id.present, 'Pass the id so options can reference it');
    _assertValidOptions(question.kind.value, options);

    return transaction(() async {
      await into(questionsDbModel).insert(question);
      await _insertOptions(question.id.value, options);
    });
  }

  Future<void> updateQuestion(
    String id,
    QuestionsDbModelCompanion changes, {
    List<NewOption>? replaceOptions,
  }) {
    return transaction(() async {
      await (update(questionsDbModel)..where((t) => t.id.equals(id))).write(
        changes.copyWith(updatedAt: Value(DateTime.now())),
      );

      if (replaceOptions != null) {
        await (delete(
          questionOptionsDbModel,
        )..where((t) => t.questionId.equals(id))).go();
        await _insertOptions(id, replaceOptions);
      }
    });
  }

  Future<int> deleteQuestion(String id) =>
      (delete(questionsDbModel)..where((t) => t.id.equals(id))).go();

  Future<void> _insertOptions(
    String questionId,
    List<NewOption> options,
  ) async {
    for (var i = 0; i < options.length; i++) {
      await into(questionOptionsDbModel).insert(
        QuestionOptionsDbModelCompanion.insert(
          questionId: questionId,
          position: i,
          label: options[i].label,
          role: options[i].role,
        ),
      );
    }
  }

  void _assertValidOptions(QuestionKind kind, List<NewOption> options) {
    assert(
      options.where((o) => o.role == OptionRole.correct).length == 1,
      'A question needs exactly one correct option',
    );
    assert(
      kind != QuestionKind.trueFalse || options.length == 2,
      'True/false has exactly two options',
    );
  }
}

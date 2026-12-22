// lib/src/features/learn/repositories/question_repository.dart
import 'package:my_reviewer/src/features/learn/db/dao/question_dao.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_activity_models.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/models/selectable_existing_question.dart';
import 'package:my_reviewer/src/features/learn/repositories/learn_row_mappers.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';
import 'package:my_reviewer/src/shared/utils/strings.dart';

class QuestionRepository {
  QuestionRepository(this._questionDao);

  final QuestionDao _questionDao;

  static String? _normalizeBlankLabel(String? raw) {
    final trimmed = raw?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  static List<NewOption> _normalizeOptions(QuestionDraft draft) => [
    for (final o in draft.options)
      (
        label: o.label.trim(),
        role: o.role,
        blankLabel: draft.kind == QuestionKind.fillInTheBlank
            ? _normalizeBlankLabel(o.blankLabel)
            : null,
      ),
  ];

  Future<QuizQuestion?> getById(String id) async {
    final row = await _questionDao.getById(id);
    if (row == null) return null;
    final options = await _questionDao.getOptions([id]);
    return row.toDomain(options);
  }

  Future<Set<String>> getAllSourceDocIds() => _questionDao.getAllSourceDocIds();

  Future<List<SelectableExistingQuestion>> getSelectableQuestions({
    String? excludeDeckId,
  }) async {
    final rows = await _questionDao.getSelectableQuestions(
      excludeDeckId: excludeDeckId,
    );
    return [
      for (final r in rows)
        SelectableExistingQuestion(
          id: r.id,
          prompt: r.prompt,
          difficulty: r.difficulty,
          categoryId: r.categoryId,
          categoryName: r.categoryName,
        ),
    ];
  }

  Future<Set<String>> getSourceDocIdsByDeckId(String deckId) =>
      _questionDao.getSourceDocIdsByDeckId(deckId);

  /// Loads multiple questions with their options in a single option query,
  /// preserving the order of [ids] and omitting missing IDs.
  Future<List<QuizQuestion>> getByIds(List<String> ids) async {
    if (ids.isEmpty) return const [];

    final rows = await Future.wait(ids.map(_questionDao.getById));
    final foundRows = [for (final row in rows) ?row];
    if (foundRows.isEmpty) return const [];

    final options = await _questionDao.getOptions(foundRows.map((r) => r.id));
    final composed = foundRows.toDomainList(options);
    final byId = {for (final q in composed) q.id: q};

    return [
      for (final id in ids)
        if (byId.containsKey(id)) byId[id]!,
    ];
  }

  Future<QuizQuestion?> getByDedupeKey(String dedupeKey) async {
    final row = await _questionDao.getByDedupeKey(dedupeKey);
    if (row == null) return null;
    final options = await _questionDao.getOptions([row.id]);
    return row.toDomain(options);
  }

  Stream<List<QuizQuestion>> watchBank({
    String? categoryId,
    QuestionDifficulty? difficulty,
    required int limit,
  }) {
    return _questionDao
        .watchBank(categoryId: categoryId, difficulty: difficulty, limit: limit)
        .asyncMap(_composeQuestions);
  }

  Stream<List<QuizQuestion>> watchByDeckId(String deckId) {
    return _questionDao.watchByDeckId(deckId).asyncMap(_composeQuestions);
  }

  Future<QuizQuestion> create(QuestionDraft draft) async {
    draft.validate();

    final id = generateId();
    final trimmedOptions = _normalizeOptions(draft);

    await _questionDao.insertQuestion(
      draft.toInsertCompanion(id: id),
      trimmedOptions,
    );

    final created = await getById(id);
    return created!;
  }

  /// Inserts [draft] or returns the existing question with the same
  /// [QuestionDraft.dedupeKey]. Ideal for imports and AI generation jobs.
  Future<({QuizQuestion question, bool created})> createOrGetExisting(
    QuestionDraft draft,
  ) async {
    draft.validate();

    final existing = await getByDedupeKey(draft.dedupeKey);
    if (existing != null) {
      return (question: existing, created: false);
    }

    try {
      final created = await create(draft);
      return (question: created, created: true);
    } on Exception {
      final concurrent = await getByDedupeKey(draft.dedupeKey);
      if (concurrent != null) {
        return (question: concurrent, created: false);
      }
      rethrow;
    }
  }

  Future<void> update(String id, QuestionDraft draft) async {
    draft.validate();

    final trimmedOptions = _normalizeOptions(draft);

    await _questionDao.updateQuestion(
      id,
      draft.toUpdateCompanion(),
      replaceOptions: trimmedOptions,
    );
  }

  /// Atomically moves all questions from [sourceCategoryId] into
  /// [targetCategoryId] and deletes [sourceCategoryId].
  Future<void> mergeCategory({
    required String sourceCategoryId,
    required String targetCategoryId,
  }) => _questionDao.mergeCategory(
    sourceCategoryId: sourceCategoryId,
    targetCategoryId: targetCategoryId,
  );

  /// Atomically sets `categoryId` to null on all questions in [categoryId]
  /// and deletes the category row.
  Future<void> deleteCategoryAndUnlink(String categoryId) =>
      _questionDao.deleteCategoryAndUnlink(categoryId);

  /// Deletes the question from the bank and any decks. Existing attempt answers
  /// have their `questionId` set to null so daily activity and streaks remain.
  Future<void> delete(String id) => _questionDao.deleteQuestion(id);

  Future<List<QuizQuestion>> _composeQuestions(
    List<QuestionsDbModelData> rows,
  ) async {
    if (rows.isEmpty) return const [];
    final options = await _questionDao.getOptions(rows.map((r) => r.id));
    return rows.toDomainList(options);
  }
}

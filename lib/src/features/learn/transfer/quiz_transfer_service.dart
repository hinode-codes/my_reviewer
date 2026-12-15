import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/repositories/deck_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/question_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_category_repository.dart';
import 'package:my_reviewer/src/features/learn/transfer/quiz_json_codec.dart';
import 'package:my_reviewer/src/features/learn/transfer/quiz_json_models.dart';

class QuizImportValidationException implements Exception {
  const QuizImportValidationException(this.issues);

  final List<QuizImportIssue> issues;

  @override
  String toString() =>
      'QuizImportValidationException(${issues.length} issue(s)): '
      '${issues.map((e) => e.toString()).join('; ')}';
}

class QuizTransferService {
  QuizTransferService({
    required this._deckRepository,
    required this._questionRepository,
    required this._categoryRepository,
    this._serializer = const QuizJsonSerializer(),
    this._parser = const QuizJsonParser(),
  });

  final DeckRepository _deckRepository;
  final QuestionRepository _questionRepository;
  final QuizCategoryRepository _categoryRepository;
  final QuizJsonSerializer _serializer;
  final QuizJsonParser _parser;

  /// Exports a single deck and its ordered questions to JSON.
  Future<String> exportDeck(String deckId, {bool pretty = true}) async {
    final deck = await _deckRepository.getById(deckId);
    if (deck == null) {
      throw StateError('Deck not found: $deckId');
    }

    final questions = await _questionRepository.watchByDeckId(deckId).first;
    final categoryNamesById = await _loadCategoryNames();

    return _serializer.encodeDeck(
      deck,
      questions,
      categoryNamesById: categoryNamesById,
      pretty: pretty,
    );
  }

  /// Exports standalone questions (e.g. from a bank selection or filtered view)
  /// to JSON.
  Future<String> exportQuestions(
    List<QuizQuestion> questions, {
    bool pretty = true,
  }) async {
    final categoryNamesById = await _loadCategoryNames();
    return _serializer.encodeQuestions(
      questions,
      categoryNamesById: categoryNamesById,
      pretty: pretty,
    );
  }

  /// Validates and parses [rawJson] without writing to the database.
  QuizImportParseResult previewImport(String rawJson, {bool strict = true}) {
    return _parser.parse(rawJson, strict: strict);
  }

  /// Parses, validates, and persists [rawJson].
  ///
  /// - Categories are matched or created by name.
  /// - Questions are deduplicated via [QuestionRepository.createOrGetExisting].
  /// - If [targetDeckId] is provided, all imported questions are appended to
  ///   that deck instead of creating new decks.
  Future<QuizImportSummary> importFromJson(
    String rawJson, {
    String? targetDeckId,
    bool strict = true,
  }) async {
    final parsed = _parser.parse(rawJson, strict: strict);
    final bundle = parsed.bundle;
    if (bundle == null) {
      throw QuizImportValidationException(parsed.issues);
    }

    final categoryIdByNormalizedName = <String, String>{};
    var questionsCreated = 0;
    var questionsDeduplicated = 0;
    var decksCreated = 0;

    Future<String> persistItem(ImportedQuestionItem item) async {
      String? categoryId;
      final rawCategory = item.categoryName;
      if (rawCategory != null && rawCategory.trim().isNotEmpty) {
        final key = rawCategory.trim().toLowerCase();
        categoryId = categoryIdByNormalizedName[key];
        if (categoryId == null) {
          final category = await _categoryRepository.getOrCreate(rawCategory);
          categoryId = category.id;
          categoryIdByNormalizedName[key] = categoryId;
        }
      }

      final draftWithCategory = QuestionDraft(
        categoryId: categoryId,
        sourceDocId: item.draft.sourceDocId,
        kind: item.draft.kind,
        difficulty: item.draft.difficulty,
        origin: QuestionOrigin.imported,
        prompt: item.draft.prompt,
        explanation: item.draft.explanation,
        options: item.draft.options,
      );

      final result = await _questionRepository.createOrGetExisting(
        draftWithCategory,
      );
      if (result.created) {
        questionsCreated++;
      } else {
        questionsDeduplicated++;
      }
      return result.question.id;
    }

    if (targetDeckId != null) {
      final orderedUniqueIds = <String>[];
      final seenIds = <String>{};

      for (final deck in bundle.decks) {
        for (final item in deck.questions) {
          final id = await persistItem(item);
          if (seenIds.add(id)) orderedUniqueIds.add(id);
        }
      }
      for (final item in bundle.questions) {
        final id = await persistItem(item);
        if (seenIds.add(id)) orderedUniqueIds.add(id);
      }

      if (orderedUniqueIds.isNotEmpty) {
        await _deckRepository.appendQuestions(targetDeckId, orderedUniqueIds);
      }
    } else {
      for (final deck in bundle.decks) {
        final orderedUniqueIds = <String>[];
        final seenIds = <String>{};

        for (final item in deck.questions) {
          final id = await persistItem(item);
          if (seenIds.add(id)) orderedUniqueIds.add(id);
        }

        await _deckRepository.create(
          name: deck.name,
          description: deck.description,
          origin: DeckOrigin.imported,
          cover: deck.cover,
          questionIds: orderedUniqueIds,
        );
        decksCreated++;
      }

      for (final item in bundle.questions) {
        await persistItem(item);
      }
    }

    return QuizImportSummary(
      decksCreated: decksCreated,
      questionsCreated: questionsCreated,
      questionsDeduplicated: questionsDeduplicated,
      categoriesResolved: categoryIdByNormalizedName.length,
      warnings: parsed.warnings,
    );
  }

  Future<Map<String, String>> _loadCategoryNames() async {
    final categories = await _categoryRepository.watchAll().first;
    return {for (final c in categories) c.id: c.name};
  }
}

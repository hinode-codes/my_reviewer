import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_category.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/repositories/deck_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/question_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_category_repository.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/categorized_question_shelves.dart';

class QuestionBankController extends ChangeNotifier {
  QuestionBankController({
    required this._questionRepository,
    required this._categoryRepository,
    required this._deckRepository,
  });

  static const int _bankQueryLimit = 10000;

  final QuestionRepository _questionRepository;
  final QuizCategoryRepository _categoryRepository;
  final DeckRepository _deckRepository;

  List<QuizQuestion> _questions = [];
  Map<String, QuizCategory> _categoriesById = {};
  bool _isLoading = true;

  List<QuizQuestion> get questions => List.unmodifiable(_questions);
  bool get isLoading => _isLoading;

  String resolveCategoryName(
    String? categoryId, {
    String fallback = 'Uncategorized',
  }) {
    if (categoryId == null) return fallback;
    return _categoriesById[categoryId]?.name ?? fallback;
  }

  List<QuestionShelfEntry> buildSliverEntries({
    required String uncategorizedLabel,
  }) {
    return buildCategorizedQuestionEntries(
      questions: _questions,
      resolveCategoryName: resolveCategoryName,
      uncategorizedLabel: uncategorizedLabel,
    );
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    await reload();
  }

  Future<void> reload() async {
    final results = await Future.wait([
      _questionRepository.watchBank(limit: _bankQueryLimit).first,
      _categoryRepository.watchAll().first,
    ]);

    _questions = List<QuizQuestion>.of(results[0] as List<QuizQuestion>);
    final categories = results[1] as List<QuizCategory>;
    _categoriesById = {for (final c in categories) c.id: c};
    _isLoading = false;
    notifyListeners();
  }

  Future<List<({QuizDeck deck, int questionCount})>> getOwningDecksWithCounts(
    String questionId,
  ) {
    return _deckRepository.getDecksWithCountsForQuestion(questionId);
  }

  Future<void> removeQuestionFromDecks({
    required String questionId,
    required List<String> deckIds,
  }) async {
    for (final deckId in deckIds) {
      await _deckRepository.removeQuestion(deckId, questionId);
    }
    notifyListeners();
  }

  Future<void> deleteQuestion(String questionId) async {
    await _questionRepository.delete(questionId);
    _questions = [
      for (final q in _questions)
        if (q.id != questionId) q,
    ];
    notifyListeners();
  }
}

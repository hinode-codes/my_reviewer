import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_edit_controller.dart';
import 'package:my_reviewer/src/features/learn/controllers/stats_selection_feed.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_category.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/repositories/deck_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/question_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_category_repository.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/categorized_question_shelves.dart';
import 'package:my_reviewer/src/shared/controllers/selection/selectable_items.dart';
import 'package:my_reviewer/src/shared/controllers/task_controller.dart';
import 'package:my_reviewer/src/shared/models/dialogs/task.dart';

final class DeckDeletionConstraint {
  const DeckDeletionConstraint({
    required this.deck,
    required this.currentCount,
    required this.selectedCount,
    required this.minRequired,
  });

  final QuizDeck deck;
  final int currentCount;
  final int selectedCount;
  final int minRequired;

  int get remainingCount => currentCount - selectedCount;
}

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

  final StatsSelectionFeed<QuizQuestion> _selectionFeed =
      StatsSelectionFeed<QuizQuestion>(keyOf: (q) => q.id);

  SelectableItems<QuizQuestion> get selection => _selectionFeed.selection;

  TaskController<int>? _deleteTask;

  List<QuizQuestion> _questions = [];
  Map<String, QuizCategory> _categoriesById = {};
  bool _isLoading = true;
  bool _disposed = false;

  List<QuizQuestion> get questions => List.unmodifiable(_questions);
  bool get isLoading => _isLoading;

  List<QuizCategory> get categories {
    final sorted = _categoriesById.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return List.unmodifiable(sorted);
  }

  int questionCountForCategory(String categoryId) {
    var count = 0;
    for (final q in _questions) {
      if (q.categoryId == categoryId) count++;
    }
    return count;
  }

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
    if (_disposed) return;

    _questions = List<QuizQuestion>.of(results[0] as List<QuizQuestion>);
    final categories = results[1] as List<QuizCategory>;
    _categoriesById = {for (final c in categories) c.id: c};
    _isLoading = false;
    _selectionFeed.update(_questions);
    notifyListeners();
  }

  Future<CategoryRenameResult> renameCategory({
    required String categoryId,
    required String newName,
  }) async {
    final result = await _categoryRepository.renameSafely(categoryId, newName);
    if (result is CategoryRenameSucceeded && !_disposed) {
      await reload();
    }
    return result;
  }

  Future<void> mergeCategories({
    required String sourceCategoryId,
    required String targetCategoryId,
  }) async {
    if (sourceCategoryId == targetCategoryId) return;

    try {
      await _questionRepository.mergeCategory(
        sourceCategoryId: sourceCategoryId,
        targetCategoryId: targetCategoryId,
      );
    } finally {
      if (!_disposed) {
        await reload();
      }
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    try {
      await _questionRepository.deleteCategoryAndUnlink(categoryId);
    } finally {
      if (!_disposed) {
        await reload();
      }
    }
  }

  Future<List<({QuizDeck deck, int questionCount})>> getOwningDecksWithCounts(
    String questionId,
  ) {
    return _deckRepository.getDecksWithCountsForQuestion(questionId);
  }

  /// Returns decks that would fall below [DeckEditController.minQuestionsRequired]
  /// if all questions in [questionIds] were deleted together.
  Future<List<DeckDeletionConstraint>> findMinimumDeckViolations(
    Iterable<String> questionIds,
  ) async {
    final uniqueIds = questionIds.toSet().toList(growable: false);
    if (uniqueIds.isEmpty) return const [];

    final owningPerQuestion = await Future.wait([
      for (final id in uniqueIds)
        _deckRepository.getDecksWithCountsForQuestion(id),
    ]);

    final byDeckId =
        <String, ({QuizDeck deck, int currentCount, int selectedCount})>{};

    for (final owningDecks in owningPerQuestion) {
      final seenDeckIds = <String>{};
      for (final entry in owningDecks) {
        if (!seenDeckIds.add(entry.deck.id)) continue;

        final existing = byDeckId[entry.deck.id];
        if (existing == null) {
          byDeckId[entry.deck.id] = (
            deck: entry.deck,
            currentCount: entry.questionCount,
            selectedCount: 1,
          );
        } else {
          byDeckId[entry.deck.id] = (
            deck: existing.deck,
            currentCount: existing.currentCount,
            selectedCount: existing.selectedCount + 1,
          );
        }
      }
    }

    final minRequired = DeckEditController.minQuestionsRequired;
    final violations =
        <DeckDeletionConstraint>[
          for (final entry in byDeckId.values)
            if (entry.currentCount - entry.selectedCount < minRequired)
              DeckDeletionConstraint(
                deck: entry.deck,
                currentCount: entry.currentCount,
                selectedCount: entry.selectedCount,
                minRequired: minRequired,
              ),
        ]..sort(
          (a, b) =>
              a.deck.name.toLowerCase().compareTo(b.deck.name.toLowerCase()),
        );

    return violations;
  }

  Future<void> removeQuestionFromDecks({
    required String questionId,
    required List<String> deckIds,
  }) async {
    for (final deckId in deckIds) {
      await _deckRepository.removeQuestion(deckId, questionId);
    }
    if (!_disposed) {
      notifyListeners();
    }
  }

  Future<void> deleteQuestion(String questionId) async {
    await _questionRepository.delete(questionId);
    if (_disposed) return;

    _questions = [
      for (final q in _questions)
        if (q.id != questionId) q,
    ];
    _selectionFeed.update(_questions);
    notifyListeners();
  }

  TaskController<int> prepareDeleteSelectedTask(List<QuizQuestion> selected) {
    final ids = [for (final q in selected) q.id];

    _deleteTask?.dispose();
    final task = TaskController<int>((onProgress) async {
      final counter = TaskProgressCounter(
        total: ids.length,
        onProgress: onProgress,
      );
      final deletedIds = <String>{};

      try {
        for (final id in ids) {
          await _questionRepository.delete(id);
          deletedIds.add(id);
          counter.next();
        }
      } finally {
        if (!_disposed && deletedIds.isNotEmpty) {
          _questions = [
            for (final q in _questions)
              if (!deletedIds.contains(q.id)) q,
          ];
          _selectionFeed.update(_questions);
          notifyListeners();
        }
      }

      onProgress(const TaskProgress.finishing());
      return deletedIds.length;
    });
    _deleteTask = task;
    return task;
  }

  @override
  void dispose() {
    _disposed = true;
    _deleteTask?.dispose();
    _selectionFeed.dispose();
    super.dispose();
  }
}

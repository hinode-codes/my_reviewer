import 'dart:async';

import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/selectable_existing_question.dart';
import 'package:my_reviewer/src/features/learn/repositories/deck_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/question_repository.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';

/// State of the "select existing questions" screen. Split out of the old
/// `QuizSourcePickerController`; filtering and selection logic unchanged.
class QuizExistingQuestionsController extends ChangeNotifier {
  QuizExistingQuestionsController({
    this.targetDeckId,
    QuestionRepository? questionRepository,
    DeckRepository? deckRepository,
  }) : _questionRepo = questionRepository ?? getIt<QuestionRepository>(),
       _deckRepo = deckRepository ?? getIt<DeckRepository>() {
    unawaited(_loadExistingQuestions());
  }

  static const String uncategorizedCategoryKey = '__uncategorized__';

  final String? targetDeckId;

  final QuestionRepository _questionRepo;
  final DeckRepository _deckRepo;

  final existingSearchController = TextEditingController();

  bool _isLoadingExistingQuestions = false;
  bool get isLoadingExistingQuestions => _isLoadingExistingQuestions;

  Object? _existingQuestionsError;
  Object? get existingQuestionsError => _existingQuestionsError;

  List<SelectableExistingQuestion> _existingQuestions = const [];
  List<SelectableExistingQuestion> get existingQuestions => _existingQuestions;

  Set<String> _selectedQuestionIds = const {};
  Set<String> get selectedQuestionIds => _selectedQuestionIds;
  int get selectedQuestionCount => _selectedQuestionIds.length;

  /// Null = all topics, [uncategorizedCategoryKey] = uncategorized, else categoryId.
  String? _selectedCategoryKey;
  String? get selectedCategoryKey => _selectedCategoryKey;

  QuestionDifficulty? _selectedDifficulty;
  QuestionDifficulty? get selectedDifficulty => _selectedDifficulty;

  bool _isSavingManualDeck = false;
  bool get isSavingManualDeck => _isSavingManualDeck;

  String? _manualDeckErrorMessage;
  String? get manualDeckErrorMessage => _manualDeckErrorMessage;

  bool _disposed = false;

  bool get canContinue =>
      !_isSavingManualDeck && _selectedQuestionIds.isNotEmpty;

  List<({String id, String name})> get existingCategories {
    final byId = <String, String>{};
    for (final q in _existingQuestions) {
      final id = q.categoryId;
      final name = q.categoryName?.trim();
      if (id != null && name != null && name.isNotEmpty) {
        byId[id] = name;
      }
    }
    final list = [
      for (final entry in byId.entries) (id: entry.key, name: entry.value),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return List.unmodifiable(list);
  }

  bool get hasUncategorizedExistingQuestions =>
      _existingQuestions.any((q) => q.categoryId == null);

  List<SelectableExistingQuestion> get filteredExistingQuestions {
    final query = existingSearchController.text.trim().toLowerCase();
    return [
      for (final q in _existingQuestions)
        if (_matchesExistingFilters(q, query)) q,
    ];
  }

  bool _matchesExistingFilters(SelectableExistingQuestion q, String query) {
    if (_selectedDifficulty != null && q.difficulty != _selectedDifficulty) {
      return false;
    }
    if (_selectedCategoryKey != null) {
      if (_selectedCategoryKey == uncategorizedCategoryKey) {
        if (q.categoryId != null) return false;
      } else if (q.categoryId != _selectedCategoryKey) {
        return false;
      }
    }
    if (query.isNotEmpty && !q.prompt.toLowerCase().contains(query)) {
      return false;
    }
    return true;
  }

  void onExistingSearchChanged() => notifyListeners();

  void clearExistingSearch() {
    if (existingSearchController.text.isEmpty) return;
    existingSearchController.clear();
    notifyListeners();
  }

  void setExistingCategoryFilter(String? categoryKey) {
    if (_selectedCategoryKey == categoryKey) return;
    _selectedCategoryKey = categoryKey;
    notifyListeners();
  }

  void setExistingDifficultyFilter(QuestionDifficulty? difficulty) {
    if (_selectedDifficulty == difficulty) return;
    _selectedDifficulty = difficulty;
    notifyListeners();
  }

  void toggleExistingQuestion(String questionId) {
    final next = {..._selectedQuestionIds};
    if (!next.remove(questionId)) {
      next.add(questionId);
    }
    _selectedQuestionIds = Set.unmodifiable(next);
    _manualDeckErrorMessage = null;
    notifyListeners();
  }

  void selectAllFilteredQuestions() {
    final filtered = filteredExistingQuestions;
    if (filtered.isEmpty) return;
    final next = {..._selectedQuestionIds};
    for (final q in filtered) {
      next.add(q.id);
    }
    _selectedQuestionIds = Set.unmodifiable(next);
    _manualDeckErrorMessage = null;
    notifyListeners();
  }

  void clearSelectedQuestions() {
    if (_selectedQuestionIds.isEmpty) return;
    _selectedQuestionIds = const {};
    _manualDeckErrorMessage = null;
    notifyListeners();
  }

  Future<void> reloadExistingQuestions() => _loadExistingQuestions();

  Future<void> _loadExistingQuestions() async {
    _isLoadingExistingQuestions = true;
    _existingQuestionsError = null;
    if (!_disposed) notifyListeners();

    try {
      final rows = await _questionRepo.getSelectableQuestions(
        excludeDeckId: targetDeckId,
      );
      if (_disposed) return;

      final availableIds = {for (final q in rows) q.id};
      _existingQuestions = List.unmodifiable(rows);
      _selectedQuestionIds = Set.unmodifiable(
        _selectedQuestionIds.where(availableIds.contains),
      );
      _isLoadingExistingQuestions = false;
      notifyListeners();
    } catch (error) {
      logger.error('Failed loading existing questions for picker: $error');
      if (_disposed) return;
      _existingQuestionsError = error;
      _isLoadingExistingQuestions = false;
      notifyListeners();
    }
  }

  /// Creates a deck named [deckName] (or appends when [targetDeckId] is set).
  Future<({int questionCount, bool createdNewDeck})?> save({
    required String deckName,
  }) async {
    if (_isSavingManualDeck || _selectedQuestionIds.isEmpty) {
      return null;
    }

    _isSavingManualDeck = true;
    _manualDeckErrorMessage = null;
    notifyListeners();

    final questionIds = _selectedQuestionIds.toList(growable: false);
    final isCreatingNewDeck = targetDeckId == null;

    try {
      if (isCreatingNewDeck) {
        await _deckRepo.create(
          name: deckName,
          origin: DeckOrigin.manual,
          questionIds: questionIds,
        );
      } else {
        await _deckRepo.appendQuestions(targetDeckId!, questionIds);
      }

      return (
        questionCount: questionIds.length,
        createdNewDeck: isCreatingNewDeck,
      );
    } catch (error) {
      logger.error('Failed saving manual deck from existing questions: $error');
      _manualDeckErrorMessage = error.toString();
      return null;
    } finally {
      _isSavingManualDeck = false;
      if (!_disposed) {
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    existingSearchController.dispose();
    super.dispose();
  }
}

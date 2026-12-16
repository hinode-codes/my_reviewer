import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_category.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/repositories/deck_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/question_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_category_repository.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/categorized_question_shelves.dart';

class DeckEditController extends ChangeNotifier {
  DeckEditController({
    required this.deckId,
    required this._deckRepository,
    required this._questionRepository,
    required this._categoryRepository,
  });

  static const int minQuestionsRequired = 1;
  static const int _bankQueryLimit = 10000;

  final String deckId;
  final DeckRepository _deckRepository;
  final QuestionRepository _questionRepository;
  final QuizCategoryRepository _categoryRepository;

  QuizDeck? _deck;
  String _draftName = '';
  List<String> _originalQuestionIds = [];
  List<QuizQuestion> _deckQuestions = [];
  List<QuizQuestion> _allBankQuestions = [];
  Map<String, QuizCategory> _categoriesById = {};
  bool _isLoading = true;
  bool _isSaving = false;

  QuizDeck? get deck => _deck;
  String get draftName => _draftName;
  List<QuizQuestion> get deckQuestions => List.unmodifiable(_deckQuestions);
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;

  bool get hasMinimumQuestions => _deckQuestions.length >= minQuestionsRequired;

  bool get canLeave => _isLoading || hasMinimumQuestions;

  bool get hasChanges {
    final orig = _deck;
    if (orig == null) return false;
    if (_draftName.trim() != orig.name.trim()) return true;
    final currentIds = [for (final q in _deckQuestions) q.id];
    return !listEquals(currentIds, _originalQuestionIds);
  }

  bool get canSave =>
      !_isLoading &&
      !_isSaving &&
      _draftName.trim().isNotEmpty &&
      hasMinimumQuestions &&
      hasChanges;

  Set<String> get _deckQuestionIds => {for (final q in _deckQuestions) q.id};

  List<QuizQuestion> get unaddedQuestions {
    final existingIds = _deckQuestionIds;
    return [
      for (final q in _allBankQuestions)
        if (!existingIds.contains(q.id)) q,
    ];
  }

  bool get hasAvailableQuestionsToAdd => unaddedQuestions.isNotEmpty;

  List<({String? categoryId, String categoryName})> get availableCategories {
    final categoryIds = <String?>{};
    for (final q in unaddedQuestions) {
      categoryIds.add(q.categoryId);
    }

    final result = <({String? categoryId, String categoryName})>[
      for (final id in categoryIds)
        (categoryId: id, categoryName: resolveCategoryName(id)),
    ];

    result.sort((a, b) {
      if (a.categoryId == null) return 1;
      if (b.categoryId == null) return -1;
      return a.categoryName.toLowerCase().compareTo(
        b.categoryName.toLowerCase(),
      );
    });
    return result;
  }

  List<QuizQuestion> unaddedQuestionsFor({
    required String? categoryId,
    required QuestionDifficulty difficulty,
  }) {
    return [
      for (final q in unaddedQuestions)
        if (q.categoryId == categoryId && q.difficulty == difficulty) q,
    ];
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
      questions: _deckQuestions,
      resolveCategoryName: resolveCategoryName,
      uncategorizedLabel: uncategorizedLabel,
    );
  }

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    final results = await Future.wait([
      _deckRepository.getById(deckId),
      _questionRepository.watchByDeckId(deckId).first,
      _questionRepository.watchBank(limit: _bankQueryLimit).first,
      _categoryRepository.watchAll().first,
    ]);

    _deck = results[0] as QuizDeck?;
    _draftName = _deck?.name ?? '';
    _deckQuestions = List<QuizQuestion>.of(results[1] as List<QuizQuestion>);
    _originalQuestionIds = [for (final q in _deckQuestions) q.id];
    _allBankQuestions = results[2] as List<QuizQuestion>;
    final categories = results[3] as List<QuizCategory>;
    _categoriesById = {for (final c in categories) c.id: c};

    _isLoading = false;
    notifyListeners();
  }

  Future<void> reloadQuestion(String questionId) async {
    final updated = await _questionRepository.getById(questionId);
    if (updated == null) {
      removeQuestion(questionId);
      _allBankQuestions = [
        for (final q in _allBankQuestions)
          if (q.id != questionId) q,
      ];
      notifyListeners();
      return;
    }

    _deckQuestions = [
      for (final q in _deckQuestions) q.id == questionId ? updated : q,
    ];
    _allBankQuestions = [
      for (final q in _allBankQuestions) q.id == questionId ? updated : q,
    ];
    notifyListeners();
  }

  void updateName(String value) {
    _draftName = value;
    notifyListeners();
  }

  void addQuestion(QuizQuestion question) {
    if (_deckQuestionIds.contains(question.id)) return;
    _deckQuestions = [..._deckQuestions, question];
    notifyListeners();
  }

  void removeQuestion(String questionId) {
    _deckQuestions = [
      for (final q in _deckQuestions)
        if (q.id != questionId) q,
    ];
    notifyListeners();
  }

  Future<List<QuizDeck>> getOwningDecks(String questionId) async {
    final savedDecks = await _deckRepository.getDecksForQuestion(questionId);
    final result = <QuizDeck>[
      for (final d in savedDecks)
        if (d.id != deckId) d,
    ];

    final currentDeck = _deck;
    if (currentDeck != null && _deckQuestionIds.contains(questionId)) {
      final resolvedName = _draftName.trim().isNotEmpty
          ? _draftName.trim()
          : currentDeck.name;
      result.insert(
        0,
        QuizDeck(
          id: currentDeck.id,
          name: resolvedName,
          description: currentDeck.description,
          origin: currentDeck.origin,
          createdAt: currentDeck.createdAt,
          updatedAt: currentDeck.updatedAt,
          cover: currentDeck.cover,
        ),
      );
    }

    return result;
  }

  Future<bool> save() async {
    if (!canSave) return false;

    _isSaving = true;
    notifyListeners();

    try {
      await _deckRepository.update(deckId, name: _draftName.trim());
      await _deckRepository.replaceQuestions(deckId, [
        for (final q in _deckQuestions) q.id,
      ]);
      return true;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}

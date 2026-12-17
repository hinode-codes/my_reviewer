import 'package:flutter/foundation.dart';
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
  static const int _maxHistoryLength = 50;
  static const Duration _renameCoalesceWindow = Duration(milliseconds: 600);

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

  final List<_DeckEditSnapshot> _undoStack = [];
  final List<_DeckEditSnapshot> _redoStack = [];
  bool _lastActionWasRename = false;
  DateTime? _lastRenameAt;

  QuizDeck? get deck => _deck;
  String get draftName => _draftName;
  List<QuizQuestion> get deckQuestions => List.unmodifiable(_deckQuestions);
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;

  bool get hasMinimumQuestions => _deckQuestions.length >= minQuestionsRequired;

  bool get canLeave => !_isSaving && (_isLoading || !hasChanges);
  bool get canUndo => !_isLoading && !_isSaving && _undoStack.isNotEmpty;
  bool get canRedo => !_isLoading && !_isSaving && _redoStack.isNotEmpty;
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

    _undoStack.clear();
    _redoStack.clear();
    _lastActionWasRename = false;
    _lastRenameAt = null;

    _isLoading = false;
    notifyListeners();
  }

  Future<void> reloadQuestion(String questionId) async {
    final updated = await _questionRepository.getById(questionId);
    if (updated == null) {
      _deckQuestions = [
        for (final q in _deckQuestions)
          if (q.id != questionId) q,
      ];
      _allBankQuestions = [
        for (final q in _allBankQuestions)
          if (q.id != questionId) q,
      ];
      _removeQuestionFromHistory(questionId);
      notifyListeners();
      return;
    }

    _deckQuestions = [
      for (final q in _deckQuestions) q.id == questionId ? updated : q,
    ];
    _allBankQuestions = [
      for (final q in _allBankQuestions) q.id == questionId ? updated : q,
    ];
    _replaceQuestionInHistory(updated);
    notifyListeners();
  }

  void updateName(String value) {
    if (value == _draftName) return;
    _pushUndoSnapshot(isRename: true);
    _draftName = value;
    notifyListeners();
  }

  void addQuestion(QuizQuestion question) {
    if (_deckQuestionIds.contains(question.id)) return;
    _pushUndoSnapshot();
    _deckQuestions = [..._deckQuestions, question];
    notifyListeners();
  }

  void removeQuestion(String questionId) {
    if (!_deckQuestionIds.contains(questionId)) return;
    _pushUndoSnapshot();
    _deckQuestions = [
      for (final q in _deckQuestions)
        if (q.id != questionId) q,
    ];
    notifyListeners();
  }

  void undo() {
    if (!canUndo) return;
    final previous = _undoStack.removeLast();
    _redoStack.add(_captureSnapshot());
    _draftName = previous.name;
    _deckQuestions = List<QuizQuestion>.of(previous.questions);
    _lastActionWasRename = false;
    _lastRenameAt = null;
    notifyListeners();
  }

  void redo() {
    if (!canRedo) return;
    final next = _redoStack.removeLast();
    _undoStack.add(_captureSnapshot());
    _draftName = next.name;
    _deckQuestions = List<QuizQuestion>.of(next.questions);
    _lastActionWasRename = false;
    _lastRenameAt = null;
    notifyListeners();
  }

  _DeckEditSnapshot _captureSnapshot() => _DeckEditSnapshot(
    name: _draftName,
    questions: List<QuizQuestion>.unmodifiable(_deckQuestions),
  );

  void _pushUndoSnapshot({bool isRename = false}) {
    final now = DateTime.now();
    final shouldCoalesce =
        isRename &&
        _lastActionWasRename &&
        _lastRenameAt != null &&
        now.difference(_lastRenameAt!) <= _renameCoalesceWindow;

    _redoStack.clear();

    if (!shouldCoalesce) {
      _undoStack.add(_captureSnapshot());
      if (_undoStack.length > _maxHistoryLength) {
        _undoStack.removeAt(0);
      }
    }

    _lastActionWasRename = isRename;
    _lastRenameAt = isRename ? now : null;
  }

  void _replaceQuestionInHistory(QuizQuestion updated) {
    void replace(List<_DeckEditSnapshot> stack) {
      for (var i = 0; i < stack.length; i++) {
        final snap = stack[i];
        stack[i] = _DeckEditSnapshot(
          name: snap.name,
          questions: List<QuizQuestion>.unmodifiable([
            for (final q in snap.questions) q.id == updated.id ? updated : q,
          ]),
        );
      }
    }

    replace(_undoStack);
    replace(_redoStack);
  }

  void _removeQuestionFromHistory(String questionId) {
    bool sameState(_DeckEditSnapshot a, _DeckEditSnapshot b) {
      if (a.name != b.name || a.questions.length != b.questions.length) {
        return false;
      }
      for (var i = 0; i < a.questions.length; i++) {
        if (a.questions[i].id != b.questions[i].id) return false;
      }
      return true;
    }

    void stripAndDedupe(
      List<_DeckEditSnapshot> stack,
      _DeckEditSnapshot current,
    ) {
      final cleaned = <_DeckEditSnapshot>[];
      for (final snap in stack) {
        final stripped = _DeckEditSnapshot(
          name: snap.name,
          questions: List<QuizQuestion>.unmodifiable([
            for (final q in snap.questions)
              if (q.id != questionId) q,
          ]),
        );
        if (cleaned.isEmpty || !sameState(cleaned.last, stripped)) {
          cleaned.add(stripped);
        }
      }
      while (cleaned.isNotEmpty && sameState(cleaned.last, current)) {
        cleaned.removeLast();
      }
      stack
        ..clear()
        ..addAll(cleaned);
    }

    final current = _captureSnapshot();
    stripAndDedupe(_undoStack, current);
    stripAndDedupe(_redoStack, current);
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

class _DeckEditSnapshot {
  const _DeckEditSnapshot({required this.name, required this.questions});

  final String name;
  final List<QuizQuestion> questions;
}

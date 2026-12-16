import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_category.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/repositories/question_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_category_repository.dart';

class EditableQuestionOption {
  const EditableQuestionOption({
    required this.keyId,
    required this.label,
    required this.role,
  });

  final String keyId;
  final String label;
  final OptionRole role;

  bool get isCorrect => role == OptionRole.correct;

  EditableQuestionOption copyWith({String? label, OptionRole? role}) {
    return EditableQuestionOption(
      keyId: keyId,
      label: label ?? this.label,
      role: role ?? this.role,
    );
  }
}

class QuestionEditController extends ChangeNotifier {
  QuestionEditController({
    this.questionId,
    required this._questionRepository,
    required this._categoryRepository,
  });

  static const String trueOptionLabel = 'True';
  static const String falseOptionLabel = 'False';

  final String? questionId;
  final QuestionRepository _questionRepository;
  final QuizCategoryRepository _categoryRepository;

  QuizQuestion? _original;
  List<QuizCategory> _categories = [];
  String _prompt = '';
  String? _categoryId;
  String _newCategoryName = '';
  bool _isCreatingNewCategory = false;
  QuestionDifficulty _difficulty = QuestionDifficulty.medium;
  QuestionKind _kind = QuestionKind.multipleChoice;

  List<EditableQuestionOption> _multipleChoiceOptions = [];
  List<EditableQuestionOption> _trueFalseOptions = [];

  bool _isLoading = true;
  bool _isSaving = false;
  int _nextKeyCounter = 0;

  bool get isCreating => questionId == null;
  QuizQuestion? get original => _original;
  List<QuizCategory> get categories => List.unmodifiable(_categories);
  String get prompt => _prompt;
  String? get categoryId => _categoryId;
  String get newCategoryName => _newCategoryName;
  bool get isCreatingNewCategory => _isCreatingNewCategory;
  bool get hasExistingCategories => _categories.isNotEmpty;
  QuestionDifficulty get difficulty => _difficulty;
  QuestionKind get kind => _kind;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;

  bool get isTrueFalse => _kind == QuestionKind.trueFalse;

  List<EditableQuestionOption> get _activeOptions =>
      isTrueFalse ? _trueFalseOptions : _multipleChoiceOptions;

  List<EditableQuestionOption> get options => List.unmodifiable(_activeOptions);

  bool get _hasValidCategory {
    if (_isCreatingNewCategory) {
      return _newCategoryName.trim().isNotEmpty;
    }
    if (isCreating) {
      return _categoryId != null && _categories.any((c) => c.id == _categoryId);
    }
    if (_original?.categoryId == null && _categoryId == null) {
      return true;
    }
    return _categoryId != null && _categories.any((c) => c.id == _categoryId);
  }

  bool get isValid {
    if (!isCreating && _original == null) return false;
    if (_prompt.trim().isEmpty) return false;
    if (!_hasValidCategory) return false;

    final active = _activeOptions;
    final correctCount = active.where((o) => o.isCorrect).length;
    if (correctCount != 1) return false;

    if (isTrueFalse) {
      return active.length == 2;
    }

    if (active.length < 2) return false;
    if (active.any((o) => o.label.trim().isEmpty)) return false;

    return true;
  }

  bool get hasChanges {
    if (isCreating) return true;

    final orig = _original;
    if (orig == null) return false;

    if (_prompt.trim() != orig.prompt.trim()) return true;
    if (_isCreatingNewCategory) return true;
    if (_categoryId != orig.categoryId) return true;
    if (_difficulty != orig.difficulty) return true;
    if (_kind != orig.kind) return true;

    final active = _activeOptions;
    if (active.length != orig.options.length) return true;

    for (var i = 0; i < active.length; i++) {
      if (active[i].label.trim() != orig.options[i].label.trim()) return true;
      if (active[i].role != orig.options[i].role) return true;
    }

    return false;
  }

  bool get canSave => !_isLoading && !_isSaving && isValid && hasChanges;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    final categoriesFuture = _categoryRepository.watchAll().first;
    final questionFuture = questionId != null
        ? _questionRepository.getById(questionId!)
        : Future<QuizQuestion?>.value(null);

    final results = await Future.wait([questionFuture, categoriesFuture]);

    final question = results[0] as QuizQuestion?;
    _original = question;
    _categories = List<QuizCategory>.of(results[1] as List<QuizCategory>)
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    if (question != null) {
      _prompt = question.prompt;
      _categoryId = question.categoryId;
      _difficulty = question.difficulty;
      _kind = question.kind;

      if (question.kind == QuestionKind.trueFalse) {
        final falseIsCorrect =
            question.options.length > 1 &&
            question.options[1].role == OptionRole.correct;

        _trueFalseOptions = [
          EditableQuestionOption(
            keyId: 'tf_true',
            label: trueOptionLabel,
            role: falseIsCorrect ? OptionRole.distractor : OptionRole.correct,
          ),
          EditableQuestionOption(
            keyId: 'tf_false',
            label: falseOptionLabel,
            role: falseIsCorrect ? OptionRole.correct : OptionRole.distractor,
          ),
        ];

        _multipleChoiceOptions = _defaultMultipleChoiceOptions();
      } else {
        _multipleChoiceOptions = [
          for (final o in question.options)
            EditableQuestionOption(
              keyId: 'opt_${_nextKeyCounter++}',
              label: o.label,
              role: o.role,
            ),
        ];

        _trueFalseOptions = _defaultTrueFalseOptions();
      }
    } else {
      _prompt = '';
      _categoryId = null;
      _newCategoryName = '';
      _isCreatingNewCategory = _categories.isEmpty;
      _difficulty = QuestionDifficulty.medium;
      _kind = QuestionKind.multipleChoice;
      _multipleChoiceOptions = _defaultMultipleChoiceOptions();
      _trueFalseOptions = _defaultTrueFalseOptions();
    }

    _isLoading = false;
    notifyListeners();
  }

  List<EditableQuestionOption> _defaultMultipleChoiceOptions() => [
    EditableQuestionOption(
      keyId: 'opt_${_nextKeyCounter++}',
      label: '',
      role: OptionRole.correct,
    ),
    EditableQuestionOption(
      keyId: 'opt_${_nextKeyCounter++}',
      label: '',
      role: OptionRole.distractor,
    ),
  ];

  List<EditableQuestionOption> _defaultTrueFalseOptions() => const [
    EditableQuestionOption(
      keyId: 'tf_true',
      label: trueOptionLabel,
      role: OptionRole.correct,
    ),
    EditableQuestionOption(
      keyId: 'tf_false',
      label: falseOptionLabel,
      role: OptionRole.distractor,
    ),
  ];

  void updatePrompt(String value) {
    _prompt = value;
    notifyListeners();
  }

  void setCategoryMode({required bool isNew}) {
    if (_isCreatingNewCategory == isNew) return;
    if (!isNew && _categories.isEmpty) return;
    _isCreatingNewCategory = isNew;
    notifyListeners();
  }

  void updateCategory(String? categoryId) {
    _categoryId = categoryId;
    notifyListeners();
  }

  void updateNewCategoryName(String value) {
    _newCategoryName = value;
    notifyListeners();
  }

  void updateDifficulty(QuestionDifficulty difficulty) {
    _difficulty = difficulty;
    notifyListeners();
  }

  void updateKind(QuestionKind newKind) {
    if (_kind == newKind) return;
    _kind = newKind;
    notifyListeners();
  }

  void updateOptionLabel(int index, String label) {
    if (isTrueFalse) return;
    if (index < 0 || index >= _multipleChoiceOptions.length) return;

    final updated = List<EditableQuestionOption>.of(_multipleChoiceOptions);
    updated[index] = updated[index].copyWith(label: label);
    _multipleChoiceOptions = updated;
    notifyListeners();
  }

  void selectCorrectOption(int index) {
    if (isTrueFalse) {
      if (index < 0 || index >= _trueFalseOptions.length) return;
      _trueFalseOptions = [
        for (var i = 0; i < _trueFalseOptions.length; i++)
          _trueFalseOptions[i].copyWith(
            role: i == index ? OptionRole.correct : OptionRole.distractor,
          ),
      ];
    } else {
      if (index < 0 || index >= _multipleChoiceOptions.length) return;
      _multipleChoiceOptions = [
        for (var i = 0; i < _multipleChoiceOptions.length; i++)
          _multipleChoiceOptions[i].copyWith(
            role: i == index ? OptionRole.correct : OptionRole.distractor,
          ),
      ];
    }
    notifyListeners();
  }

  void addOption() {
    if (isTrueFalse) return;
    _multipleChoiceOptions = [
      ..._multipleChoiceOptions,
      EditableQuestionOption(
        keyId: 'opt_${_nextKeyCounter++}',
        label: '',
        role: OptionRole.distractor,
      ),
    ];
    notifyListeners();
  }

  void removeOption(int index) {
    if (isTrueFalse || _multipleChoiceOptions.length <= 2) return;
    if (index < 0 || index >= _multipleChoiceOptions.length) return;

    final updated = List<EditableQuestionOption>.of(_multipleChoiceOptions)
      ..removeAt(index);
    if (!updated.any((o) => o.isCorrect)) {
      updated[0] = updated[0].copyWith(role: OptionRole.correct);
    }
    _multipleChoiceOptions = updated;
    notifyListeners();
  }

  Future<String?> _resolveCategoryIdForSave() async {
    if (!_isCreatingNewCategory) {
      return _categoryId;
    }

    final trimmed = _newCategoryName.trim();
    final existing = _categories.where(
      (c) => c.name.trim().toLowerCase() == trimmed.toLowerCase(),
    );
    if (existing.isNotEmpty) {
      return existing.first.id;
    }

    final created = await _categoryRepository.getOrCreate(trimmed);
    return created.id;
  }

  Future<bool> save() async {
    if (!canSave) return false;

    _isSaving = true;
    notifyListeners();

    try {
      final resolvedCategoryId = await _resolveCategoryIdForSave();
      final selectedOptions = isTrueFalse
          ? _trueFalseOptions
          : _multipleChoiceOptions;

      final draft = QuestionDraft(
        categoryId: resolvedCategoryId,
        sourceDocId: _original?.sourceDocId,
        kind: _kind,
        difficulty: _difficulty,
        origin: _original?.origin ?? QuestionOrigin.manual,
        prompt: _prompt.trim(),
        explanation: _original?.explanation,
        options: [
          for (final o in selectedOptions)
            (label: o.label.trim(), role: o.role),
        ],
      );

      final existingId = questionId;
      if (existingId == null) {
        await _questionRepository.create(draft);
      } else {
        await _questionRepository.update(existingId, draft);
      }
      return true;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}

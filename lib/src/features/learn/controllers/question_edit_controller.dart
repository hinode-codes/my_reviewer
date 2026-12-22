import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/question_constraints.dart';
import 'package:my_reviewer/src/features/learn/models/question_dedupe_key.dart';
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
    this.blankLabel = '',
  });

  final String keyId;
  final String label;
  final OptionRole role;
  final String blankLabel;

  bool get isCorrect => role == OptionRole.correct;

  EditableQuestionOption copyWith({
    String? label,
    OptionRole? role,
    String? blankLabel,
  }) {
    return EditableQuestionOption(
      keyId: keyId,
      label: label ?? this.label,
      role: role ?? this.role,
      blankLabel: blankLabel ?? this.blankLabel,
    );
  }
}

class QuestionEditController extends ChangeNotifier {
  QuestionEditController({
    this.questionId,
    required this._questionRepository,
    required this._categoryRepository,
  });

  List<EditableQuestionOption> _multipleChoiceOptions = [];
  List<EditableQuestionOption> _trueFalseOptions = [];
  List<EditableQuestionOption> _identificationOptions = [];
  List<EditableQuestionOption> _fillInTheBlankOptions = [];

  bool get isMultipleChoice => _kind == QuestionKind.multipleChoice;
  bool get isTrueFalse => _kind == QuestionKind.trueFalse;
  bool get isIdentification => _kind == QuestionKind.identification;
  bool get isFillInTheBlank => _kind == QuestionKind.fillInTheBlank;

  bool get canEditOptionLabels => !isTrueFalse;
  bool get canSelectCorrectOption => isMultipleChoice || isTrueFalse;
  bool get canAddOption => isMultipleChoice || isFillInTheBlank;
  bool get canRemoveOption => switch (_kind) {
    QuestionKind.multipleChoice =>
      _multipleChoiceOptions.length >
          QuestionConstraints.minMultipleChoiceOptionCount,
    QuestionKind.fillInTheBlank =>
      _fillInTheBlankOptions.length >
          QuestionConstraints.minFillInTheBlankOptionCount,
    QuestionKind.trueFalse || QuestionKind.identification => false,
  };
  bool get canReorderBlanks =>
      isFillInTheBlank && _fillInTheBlankOptions.length > 1;

  List<EditableQuestionOption> get _activeOptions => switch (_kind) {
    QuestionKind.multipleChoice => _multipleChoiceOptions,
    QuestionKind.trueFalse => _trueFalseOptions,
    QuestionKind.identification => _identificationOptions,
    QuestionKind.fillInTheBlank => _fillInTheBlankOptions,
  };

  set _activeOptions(List<EditableQuestionOption> value) {
    switch (_kind) {
      case QuestionKind.multipleChoice:
        _multipleChoiceOptions = value;
      case QuestionKind.trueFalse:
        _trueFalseOptions = value;
      case QuestionKind.identification:
        _identificationOptions = value;
      case QuestionKind.fillInTheBlank:
        _fillInTheBlankOptions = value;
    }
  }

  static String? _normalizeBlankLabel(String? raw) {
    final trimmed = raw?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }

  bool _hasUniqueNormalizedLabels(List<EditableQuestionOption> options) {
    final seen = <String>{};
    for (final o in options) {
      if (!seen.add(QuestionDedupeKey.normalizeText(o.label))) {
        return false;
      }
    }
    return true;
  }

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

    return switch (_kind) {
      QuestionKind.multipleChoice =>
        active.length >= QuestionConstraints.minMultipleChoiceOptionCount &&
            correctCount == QuestionConstraints.correctOptionCount &&
            active.every((o) => o.label.trim().isNotEmpty) &&
            _hasUniqueNormalizedLabels(active),
      QuestionKind.trueFalse =>
        active.length == QuestionConstraints.trueFalseOptionCount &&
            correctCount == QuestionConstraints.correctOptionCount,
      QuestionKind.identification =>
        active.length == QuestionConstraints.identificationOptionCount &&
            correctCount == QuestionConstraints.correctOptionCount &&
            active.first.label.trim().isNotEmpty,
      QuestionKind.fillInTheBlank =>
        active.length >= QuestionConstraints.minFillInTheBlankOptionCount &&
            correctCount == active.length &&
            active.every((o) => o.label.trim().isNotEmpty),
    };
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
      if (isFillInTheBlank &&
          _normalizeBlankLabel(active[i].blankLabel) !=
              _normalizeBlankLabel(orig.options[i].blankLabel)) {
        return true;
      }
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

    _multipleChoiceOptions = _defaultMultipleChoiceOptions();
    _trueFalseOptions = _defaultTrueFalseOptions();
    _identificationOptions = _defaultIdentificationOptions();
    _fillInTheBlankOptions = _defaultFillInTheBlankOptions();

    if (question != null) {
      _prompt = question.prompt;
      _categoryId = question.categoryId;
      _difficulty = question.difficulty;
      _kind = question.kind;

      switch (question.kind) {
        case QuestionKind.trueFalse:
          var falseIsCorrect =
              question.options.length > 1 &&
              question.options[1].role == OptionRole.correct;
          for (final o in question.options) {
            if (o.label.trim().toLowerCase() ==
                falseOptionLabel.toLowerCase()) {
              falseIsCorrect = o.role == OptionRole.correct;
              break;
            }
          }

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
        case QuestionKind.multipleChoice:
          if (question.options.isNotEmpty) {
            _multipleChoiceOptions = [
              for (final o in question.options)
                EditableQuestionOption(
                  keyId: 'opt_${_nextKeyCounter++}',
                  label: o.label,
                  role: o.role,
                ),
            ];
          }
        case QuestionKind.identification:
          if (question.options.isNotEmpty) {
            var answer = question.options.first;
            for (final o in question.options) {
              if (o.role == OptionRole.correct) {
                answer = o;
                break;
              }
            }
            _identificationOptions = [
              EditableQuestionOption(
                keyId: 'id_answer',
                label: answer.label,
                role: OptionRole.correct,
              ),
            ];
          }
        case QuestionKind.fillInTheBlank:
          if (question.options.isNotEmpty) {
            _fillInTheBlankOptions = [
              for (final o in question.options)
                EditableQuestionOption(
                  keyId: 'blank_${_nextKeyCounter++}',
                  label: o.label,
                  role: OptionRole.correct,
                  blankLabel: o.blankLabel ?? '',
                ),
            ];
          }
      }
    } else {
      _prompt = '';
      _categoryId = null;
      _newCategoryName = '';
      _isCreatingNewCategory = _categories.isEmpty;
      _difficulty = QuestionDifficulty.medium;
      _kind = QuestionKind.multipleChoice;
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

  List<EditableQuestionOption> _defaultIdentificationOptions() => const [
    EditableQuestionOption(
      keyId: 'id_answer',
      label: '',
      role: OptionRole.correct,
    ),
  ];

  List<EditableQuestionOption> _defaultFillInTheBlankOptions() => [
    EditableQuestionOption(
      keyId: 'blank_${_nextKeyCounter++}',
      label: '',
      role: OptionRole.correct,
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
    if (!canEditOptionLabels) return;
    final active = _activeOptions;
    if (index < 0 || index >= active.length) return;

    final updated = List<EditableQuestionOption>.of(active);
    updated[index] = updated[index].copyWith(label: label);
    _activeOptions = updated;
    notifyListeners();
  }

  void updateOptionBlankLabel(int index, String blankLabel) {
    if (!isFillInTheBlank) return;
    if (index < 0 || index >= _fillInTheBlankOptions.length) return;

    final updated = List<EditableQuestionOption>.of(_fillInTheBlankOptions);
    updated[index] = updated[index].copyWith(blankLabel: blankLabel);
    _fillInTheBlankOptions = updated;
    notifyListeners();
  }

  void selectCorrectOption(int index) {
    if (!canSelectCorrectOption) return;
    final active = _activeOptions;
    if (index < 0 || index >= active.length) return;

    _activeOptions = [
      for (var i = 0; i < active.length; i++)
        active[i].copyWith(
          role: i == index ? OptionRole.correct : OptionRole.distractor,
        ),
    ];
    notifyListeners();
  }

  void addOption() {
    switch (_kind) {
      case QuestionKind.multipleChoice:
        _multipleChoiceOptions = [
          ..._multipleChoiceOptions,
          EditableQuestionOption(
            keyId: 'opt_${_nextKeyCounter++}',
            label: '',
            role: OptionRole.distractor,
          ),
        ];
        notifyListeners();
      case QuestionKind.fillInTheBlank:
        _fillInTheBlankOptions = [
          ..._fillInTheBlankOptions,
          EditableQuestionOption(
            keyId: 'blank_${_nextKeyCounter++}',
            label: '',
            role: OptionRole.correct,
          ),
        ];
        notifyListeners();
      case QuestionKind.trueFalse || QuestionKind.identification:
        return;
    }
  }

  void removeOption(int index) {
    switch (_kind) {
      case QuestionKind.multipleChoice:
        if (_multipleChoiceOptions.length <=
            QuestionConstraints.minMultipleChoiceOptionCount) {
          return;
        }
        if (index < 0 || index >= _multipleChoiceOptions.length) return;

        final updated = List<EditableQuestionOption>.of(_multipleChoiceOptions)
          ..removeAt(index);
        if (!updated.any((o) => o.isCorrect)) {
          updated[0] = updated[0].copyWith(role: OptionRole.correct);
        }
        _multipleChoiceOptions = updated;
        notifyListeners();
      case QuestionKind.fillInTheBlank:
        if (_fillInTheBlankOptions.length <=
            QuestionConstraints.minFillInTheBlankOptionCount) {
          return;
        }
        if (index < 0 || index >= _fillInTheBlankOptions.length) return;

        _fillInTheBlankOptions = List<EditableQuestionOption>.of(
          _fillInTheBlankOptions,
        )..removeAt(index);
        notifyListeners();
      case QuestionKind.trueFalse || QuestionKind.identification:
        return;
    }
  }

  void reorderBlank(int oldIndex, int newIndex) {
    if (!isFillInTheBlank) return;
    if (oldIndex < 0 || oldIndex >= _fillInTheBlankOptions.length) return;
    if (newIndex < 0 || newIndex > _fillInTheBlankOptions.length) return;
    if (oldIndex < newIndex) newIndex -= 1;
    if (oldIndex == newIndex) return;

    final updated = List<EditableQuestionOption>.of(_fillInTheBlankOptions);
    final moved = updated.removeAt(oldIndex);
    updated.insert(newIndex, moved);
    _fillInTheBlankOptions = updated;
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
      final draft = QuestionDraft(
        categoryId: resolvedCategoryId,
        sourceDocId: _original?.sourceDocId,
        kind: _kind,
        difficulty: _difficulty,
        origin: _original?.origin ?? QuestionOrigin.manual,
        prompt: _prompt.trim(),
        explanation: _original?.explanation,
        options: [
          for (final o in _activeOptions)
            (
              label: o.label.trim(),
              role: isIdentification || isFillInTheBlank
                  ? OptionRole.correct
                  : o.role,
              blankLabel: isFillInTheBlank
                  ? _normalizeBlankLabel(o.blankLabel)
                  : null,
            ),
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

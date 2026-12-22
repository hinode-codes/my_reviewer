import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/math_text.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/quiz_prompt_text.dart';
import 'package:my_reviewer/src/features/learn/utils/quiz_answer_matcher.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class MissedQuestionsPracticeSheet extends StatefulWidget {
  const MissedQuestionsPracticeSheet({super.key, required this.questions});

  final List<QuizQuestion> questions;

  static Future<void> show(
    BuildContext context, {
    required List<QuizQuestion> questions,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => MissedQuestionsPracticeSheet(questions: questions),
    );
  }

  @override
  State<MissedQuestionsPracticeSheet> createState() =>
      _MissedQuestionsPracticeSheetState();
}

class _MissedQuestionsPracticeSheetState
    extends State<MissedQuestionsPracticeSheet> {
  final TextEditingController _idController = TextEditingController();
  List<TextEditingController> _blankControllers = [];
  List<FocusNode> _blankFocusNodes = [];
  Listenable _blankListenable = const AlwaysStoppedAnimation<int>(0);

  int _index = 0;
  int _correctCount = 0;
  late final int _totalScoreItems;

  bool _hasAnswered = false;
  String? _selectedOptionId;
  String? _submittedTextAnswer;
  List<_PracticeBlankResult> _blankResults = const [];

  QuizQuestion get _current => widget.questions[_index];
  bool get _isLast => _index >= widget.questions.length - 1;
  bool get _isTypedKind =>
      _current.kind == QuestionKind.identification ||
      _current.kind == QuestionKind.fillInTheBlank;

  @override
  void initState() {
    super.initState();
    _totalScoreItems = widget.questions.fold<int>(
      0,
      (sum, q) => sum + _scoreItemsFor(q),
    );
    _syncInputsForCurrent();
  }

  @override
  void dispose() {
    _idController.dispose();
    _disposeBlankInputs();
    super.dispose();
  }

  void _disposeBlankInputs() {
    for (final c in _blankControllers) {
      c.dispose();
    }
    for (final f in _blankFocusNodes) {
      f.dispose();
    }
    _blankControllers = [];
    _blankFocusNodes = [];
    _blankListenable = const AlwaysStoppedAnimation<int>(0);
  }

  List<QuestionOption> _orderedBlanks(QuizQuestion question) => [
    for (final option in question.options)
      if (option.role == OptionRole.correct) option,
  ]..sort((a, b) => a.position.compareTo(b.position));

  int _scoreItemsFor(QuizQuestion question) {
    if (question.kind == QuestionKind.fillInTheBlank) {
      final count = _orderedBlanks(question).length;
      return count == 0 ? 1 : count;
    }
    return 1;
  }

  String _expectedIdentificationAnswer(QuizQuestion question) =>
      question.options
          .where((o) => o.role == OptionRole.correct)
          .firstOrNull
          ?.label ??
      '';

  bool _matchesExpected(String response, String expected) =>
      response.isNotEmpty && QuizAnswerMatcher.matches(response, expected);

  void _syncInputsForCurrent() {
    _idController.clear();
    _disposeBlankInputs();
    if (widget.questions.isEmpty) return;

    if (_current.kind == QuestionKind.fillInTheBlank) {
      final blanks = _orderedBlanks(_current);
      _blankControllers = [
        for (var i = 0; i < blanks.length; i++) TextEditingController(),
      ];
      _blankFocusNodes = [for (var i = 0; i < blanks.length; i++) FocusNode()];
      _blankListenable = Listenable.merge(_blankControllers);
    }
  }

  bool get _canSubmitTyped => switch (_current.kind) {
    QuestionKind.identification => _idController.text.trim().isNotEmpty,
    QuestionKind.fillInTheBlank => _blankControllers.any(
      (c) => c.text.trim().isNotEmpty,
    ),
    QuestionKind.multipleChoice || QuestionKind.trueFalse => false,
  };

  void _selectOption(String optionId) {
    if (_hasAnswered) return;
    final isCorrect = _current.options.any(
      (o) => o.id == optionId && o.role == OptionRole.correct,
    );
    setState(() {
      _hasAnswered = true;
      _selectedOptionId = optionId;
      if (isCorrect) _correctCount++;
    });
  }

  void _submitIdentification() {
    if (_hasAnswered) return;
    final typed = _idController.text.trim();
    if (typed.isEmpty) return;
    FocusScope.of(context).unfocus();

    final isCorrect = _matchesExpected(
      typed,
      _expectedIdentificationAnswer(_current),
    );
    setState(() {
      _hasAnswered = true;
      _submittedTextAnswer = typed;
      if (isCorrect) _correctCount++;
    });
  }

  void _submitFillInTheBlank() {
    if (_hasAnswered) return;
    final responses = [for (final c in _blankControllers) c.text.trim()];
    if (!responses.any((r) => r.isNotEmpty)) return;
    FocusScope.of(context).unfocus();

    final blanks = _orderedBlanks(_current);
    final results = <_PracticeBlankResult>[
      for (var i = 0; i < blanks.length; i++)
        _PracticeBlankResult(
          label: () {
            final trimmed = blanks[i].blankLabel?.trim();
            return (trimmed != null && trimmed.isNotEmpty)
                ? trimmed
                : t.learn.quizSession.blankFallback(number: i + 1);
          }(),
          response: i < responses.length ? responses[i] : '',
          correctAnswer: blanks[i].label,
          isCorrect:
              i < responses.length &&
              _matchesExpected(responses[i], blanks[i].label),
        ),
    ];

    final earned = results.where((r) => r.isCorrect).length;
    setState(() {
      _hasAnswered = true;
      _blankResults = results;
      _correctCount += earned;
    });
  }

  void _next() {
    if (_isLast) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _index++;
      _hasAnswered = false;
      _selectedOptionId = null;
      _submittedTextAnswer = null;
      _blankResults = const [];
      _syncInputsForCurrent();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final strings = t.learn.main.focusArea;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppPadding.all,
        0,
        AppPadding.all,
        AppPadding.all + bottomInset,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconButton(
                tooltip: t.common.actions.close,
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: Text(
                  strings.practiceProgress(
                    current: _index + 1,
                    total: widget.questions.length,
                  ),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Text(
                strings.practiceScore(
                  correct: _correctCount,
                  total: _totalScoreItems,
                ),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    strings.reviewDisclaimer,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Flexible(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  QuizPromptText(
                    _current.prompt,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  switch (_current.kind) {
                    QuestionKind.multipleChoice ||
                    QuestionKind.trueFalse => _buildChoiceList(),
                    QuestionKind.identification => _buildIdentification(),
                    QuestionKind.fillInTheBlank => _buildFillInTheBlank(),
                  },
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (!_hasAnswered && _isTypedKind)
            ListenableBuilder(
              listenable: _current.kind == QuestionKind.identification
                  ? _idController
                  : _blankListenable,
              builder: (context, _) => FilledButton(
                onPressed: _canSubmitTyped
                    ? (_current.kind == QuestionKind.identification
                          ? _submitIdentification
                          : _submitFillInTheBlank)
                    : null,
                child: Text(strings.checkAnswer),
              ),
            )
          else
            FilledButton(
              onPressed: _hasAnswered ? _next : null,
              child: Text(
                _isLast ? t.common.actions.close : strings.nextQuestionAction,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChoiceList() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < _current.options.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _OptionChoiceTile(
            label: _current.options[i].label,
            isSelected: _current.options[i].id == _selectedOptionId,
            isCorrect: _current.options[i].role == OptionRole.correct,
            revealResult: _hasAnswered,
            onTap: () => _selectOption(_current.options[i].id),
          ),
        ],
      ],
    );
  }

  Widget _buildIdentification() {
    final quizStrings = t.learn.quizSession;

    if (!_hasAnswered) {
      return TextField(
        controller: _idController,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: quizStrings.identificationHint,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (_) => _submitIdentification(),
      );
    }

    final expected = _expectedIdentificationAnswer(_current);
    final typed = _submittedTextAnswer ?? '';
    return _TypedAnswerFeedbackCard(
      badge: quizStrings.yourAnswerBadge,
      userResponse: typed,
      correctAnswer: expected,
      isCorrect: _matchesExpected(typed, expected),
    );
  }

  Widget _buildFillInTheBlank() {
    final quizStrings = t.learn.quizSession;

    if (!_hasAnswered) {
      final blanks = _orderedBlanks(_current);
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < blanks.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            TextField(
              controller: _blankControllers[i],
              focusNode: _blankFocusNodes[i],
              textInputAction: i == blanks.length - 1
                  ? TextInputAction.done
                  : TextInputAction.next,
              decoration: InputDecoration(
                labelText: () {
                  final trimmed = blanks[i].blankLabel?.trim();
                  return (trimmed != null && trimmed.isNotEmpty)
                      ? trimmed
                      : quizStrings.blankFallback(number: i + 1);
                }(),
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (_) {
                if (i == blanks.length - 1) {
                  _submitFillInTheBlank();
                } else {
                  _blankFocusNodes[i + 1].requestFocus();
                }
              },
            ),
          ],
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < _blankResults.length; i++) ...[
          if (i > 0) const SizedBox(height: 8),
          _TypedAnswerFeedbackCard(
            badge: _blankResults[i].label,
            userResponse: _blankResults[i].response,
            correctAnswer: _blankResults[i].correctAnswer,
            isCorrect: _blankResults[i].isCorrect,
          ),
        ],
      ],
    );
  }
}

class _PracticeBlankResult {
  const _PracticeBlankResult({
    required this.label,
    required this.response,
    required this.correctAnswer,
    required this.isCorrect,
  });

  final String label;
  final String response;
  final String correctAnswer;
  final bool isCorrect;
}

class _TypedAnswerFeedbackCard extends StatelessWidget {
  const _TypedAnswerFeedbackCard({
    required this.badge,
    required this.userResponse,
    required this.correctAnswer,
    required this.isCorrect,
  });

  final String badge;
  final String userResponse;
  final String correctAnswer;
  final bool isCorrect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final quizStrings = t.learn.quizSession;

    final bgColor = isCorrect
        ? colorScheme.tertiaryContainer
        : colorScheme.errorContainer;
    final fgColor = isCorrect
        ? colorScheme.onTertiaryContainer
        : colorScheme.onErrorContainer;
    final showCanonicalAnswer =
        !isCorrect || userResponse.trim() != correctAnswer.trim();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  badge,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: fgColor.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                size: 20,
                color: fgColor,
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Render raw typed input with Text so malformed partial LaTeX cannot crash.
          Text(
            userResponse.isEmpty ? quizStrings.noAnswer : userResponse,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: fgColor,
              fontWeight: FontWeight.w600,
              fontStyle: userResponse.isEmpty ? FontStyle.italic : null,
            ),
          ),
          if (showCanonicalAnswer) ...[
            const SizedBox(height: 8),
            Divider(height: 1, color: fgColor.withValues(alpha: 0.25)),
            const SizedBox(height: 8),
            Text(
              quizStrings.correctAnswerLabel,
              style: theme.textTheme.labelSmall?.copyWith(
                color: fgColor.withValues(alpha: 0.85),
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            MathText(
              correctAnswer,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: fgColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OptionChoiceTile extends StatelessWidget {
  const _OptionChoiceTile({
    required this.label,
    required this.isSelected,
    required this.isCorrect,
    required this.revealResult,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isCorrect;
  final bool revealResult;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    Color? backgroundColor;
    Color? foregroundColor;
    IconData? trailingIcon;

    if (revealResult) {
      if (isCorrect) {
        backgroundColor = colorScheme.tertiaryContainer;
        foregroundColor = colorScheme.onTertiaryContainer;
        trailingIcon = Icons.check_circle_rounded;
      } else if (isSelected) {
        backgroundColor = colorScheme.errorContainer;
        foregroundColor = colorScheme.onErrorContainer;
        trailingIcon = Icons.cancel_rounded;
      }
    }

    return Material(
      color: backgroundColor ?? colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: revealResult ? null : onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: MathText(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: foregroundColor,
                    fontWeight: revealResult && (isCorrect || isSelected)
                        ? FontWeight.w600
                        : null,
                  ),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                Icon(trailingIcon, size: 20, color: foregroundColor),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

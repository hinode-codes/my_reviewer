import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_session_controller.dart';
import 'package:my_reviewer/src/features/learn/models/question_dedupe_key.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_session_stats.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_session/inverse_question_card.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_session/quiz_option_tile.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/math_text.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class QuizQuestionSceneSnapshot {
  const QuizQuestionSceneSnapshot({
    required this.isRetryRound,
    required this.currentIndex,
    required this.queueLength,
    required this.question,
    required this.isAnswered,
    required this.selectedOptionId,
    required this.submittedTextAnswer,
    required this.submittedBlankResults,
  });

  static QuizQuestionSceneSnapshot? maybeFromController(
    QuizSessionController c,
  ) {
    final question = c.currentQuestion;
    if (c.scene != QuizScene.question || question == null) {
      return null;
    }
    return QuizQuestionSceneSnapshot(
      isRetryRound: c.isRetryRound,
      currentIndex: c.currentIndex,
      queueLength: c.queueLength,
      question: question,
      isAnswered: c.isCurrentAnswered,
      selectedOptionId: c.selectedOptionId,
      submittedTextAnswer: c.submittedTextAnswer,
      submittedBlankResults: c.submittedBlankResults,
    );
  }

  final bool isRetryRound;
  final int currentIndex;
  final int queueLength;
  final QuizSessionQuestion question;
  final bool isAnswered;
  final String? selectedOptionId;
  final String? submittedTextAnswer;
  final List<QuizBlankResult> submittedBlankResults;

  (bool, int, String) get slotKey => (isRetryRound, currentIndex, question.id);

  static bool _listEquals<T>(List<T> a, List<T> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is QuizQuestionSceneSnapshot &&
        other.isRetryRound == isRetryRound &&
        other.currentIndex == currentIndex &&
        other.queueLength == queueLength &&
        other.question == question &&
        other.isAnswered == isAnswered &&
        other.selectedOptionId == selectedOptionId &&
        other.submittedTextAnswer == submittedTextAnswer &&
        _listEquals(other.submittedBlankResults, submittedBlankResults);
  }

  @override
  int get hashCode => Object.hash(
    isRetryRound,
    currentIndex,
    queueLength,
    question,
    isAnswered,
    selectedOptionId,
    submittedTextAnswer,
    Object.hashAll(submittedBlankResults),
  );
}

class QuizQuestionScene extends StatefulWidget {
  const QuizQuestionScene({super.key, this.snapshot});

  /// Immutable snapshot used by the slide switcher so exiting questions stay
  /// frozen instead of rebuilding with the next question's controller state.
  final QuizQuestionSceneSnapshot? snapshot;

  @override
  State<QuizQuestionScene> createState() => _QuizQuestionSceneState();
}

class _QuizQuestionSceneState extends State<QuizQuestionScene> {
  String? _boundQuestionId;
  final TextEditingController _idController = TextEditingController();
  List<TextEditingController> _blankControllers = [];
  List<FocusNode> _blankFocusNodes = [];
  Listenable _blankListenable = const AlwaysStoppedAnimation<int>(0);

  @override
  void initState() {
    super.initState();
    final snapshot = widget.snapshot;
    if (snapshot != null) {
      _syncInputs(snapshot.question);
    }
  }

  @override
  void didUpdateWidget(covariant QuizQuestionScene oldWidget) {
    super.didUpdateWidget(oldWidget);
    final snapshot = widget.snapshot;
    if (snapshot != null) {
      _syncInputs(snapshot.question);
    }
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

  void _syncInputs(QuizSessionQuestion question) {
    final expectedBlanks = question.kind == QuestionKind.fillInTheBlank
        ? question.options.length
        : 0;

    if (_boundQuestionId == question.id &&
        _blankControllers.length == expectedBlanks) {
      return;
    }

    _boundQuestionId = question.id;
    _idController.clear();
    _disposeBlankInputs();

    if (expectedBlanks > 0) {
      _blankControllers = [
        for (var i = 0; i < expectedBlanks; i++) TextEditingController(),
      ];
      _blankFocusNodes = [for (var i = 0; i < expectedBlanks; i++) FocusNode()];
      _blankListenable = Listenable.merge(_blankControllers);
    }
  }

  bool _canSubmit(QuizSessionQuestion question) => switch (question.kind) {
    QuestionKind.identification => _idController.text.trim().isNotEmpty,
    QuestionKind.fillInTheBlank => _blankControllers.any(
      (c) => c.text.trim().isNotEmpty,
    ),
    QuestionKind.multipleChoice || QuestionKind.trueFalse => false,
  };

  void _submitIdentification(QuizSessionController controller) {
    if (_idController.text.trim().isEmpty) return;
    FocusScope.of(context).unfocus();
    unawaited(controller.submitIdentification(_idController.text));
  }

  void _submitFillInTheBlank(QuizSessionController controller) {
    final values = [for (final c in _blankControllers) c.text];
    if (!values.any((v) => v.trim().isNotEmpty)) return;
    FocusScope.of(context).unfocus();
    unawaited(controller.submitFillInTheBlank(values));
  }

  ButtonStyle _compactActionStyle(BuildContext context) {
    final theme = Theme.of(context);

    return ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, 36)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      textStyle: WidgetStatePropertyAll(
        theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = widget.snapshot;
    final QuizSessionQuestion? sessionQuestion;
    final int currentIndex;
    final int totalCount;
    final bool isAnswered;
    final String? selectedOptionId;
    final String? submittedTextAnswer;
    final List<QuizBlankResult> submittedBlankResults;

    if (snapshot != null) {
      sessionQuestion = snapshot.question;
      currentIndex = snapshot.currentIndex;
      totalCount = snapshot.queueLength;
      isAnswered = snapshot.isAnswered;
      selectedOptionId = snapshot.selectedOptionId;
      submittedTextAnswer = snapshot.submittedTextAnswer;
      submittedBlankResults = snapshot.submittedBlankResults;
    } else {
      sessionQuestion = context
          .select<QuizSessionController, QuizSessionQuestion?>(
            (c) => c.currentQuestion,
          );
      currentIndex = context.select<QuizSessionController, int>(
        (c) => c.currentIndex,
      );
      totalCount = context.select<QuizSessionController, int>(
        (c) => c.queueLength,
      );
      isAnswered = context.select<QuizSessionController, bool>(
        (c) => c.isCurrentAnswered,
      );
      selectedOptionId = context.select<QuizSessionController, String?>(
        (c) => c.selectedOptionId,
      );
      submittedTextAnswer = context.select<QuizSessionController, String?>(
        (c) => c.submittedTextAnswer,
      );
      submittedBlankResults = context
          .select<QuizSessionController, List<QuizBlankResult>>(
            (c) => c.submittedBlankResults,
          );
    }

    if (sessionQuestion == null) {
      return const SizedBox.shrink();
    }

    if (snapshot == null) {
      _syncInputs(sessionQuestion);
    }

    final controller = context.read<QuizSessionController>();
    final strings = t.learn.quizSession;
    final actionStyle = _compactActionStyle(context);
    final isTypedKind =
        sessionQuestion.kind == QuestionKind.identification ||
        sessionQuestion.kind == QuestionKind.fillInTheBlank;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.sm,
        AppSpacing.xs,
      ),
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      InverseQuestionCard(
                        currentNumber: currentIndex + 1,
                        totalCount: totalCount,
                        prompt: sessionQuestion.prompt,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      switch (sessionQuestion.kind) {
                        QuestionKind.multipleChoice ||
                        QuestionKind.trueFalse => _buildChoiceOptions(
                          controller: controller,
                          options: sessionQuestion.options,
                          isAnswered: isAnswered,
                          selectedOptionId: selectedOptionId,
                        ),
                        QuestionKind.identification => _buildIdentification(
                          controller: controller,
                          question: sessionQuestion,
                          isAnswered: isAnswered,
                          submittedTextAnswer: submittedTextAnswer,
                        ),
                        QuestionKind.fillInTheBlank => _buildFillInTheBlank(
                          controller: controller,
                          question: sessionQuestion,
                          isAnswered: isAnswered,
                          submittedBlankResults: submittedBlankResults,
                        ),
                      },
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xs),
            child: Align(
              alignment: Alignment.centerRight,
              child: isAnswered
                  ? FilledButton.icon(
                      style: actionStyle,
                      onPressed: () => unawaited(controller.goToNextQuestion()),
                      icon: const Icon(Icons.arrow_forward_rounded, size: 24),
                      label: Text(strings.nextAction),
                    )
                  : isTypedKind
                  ? Wrap(
                      alignment: WrapAlignment.end,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        OutlinedButton.icon(
                          style: actionStyle,
                          onPressed: () {
                            FocusScope.of(context).unfocus();
                            unawaited(controller.skipCurrentQuestion());
                          },
                          icon: const Icon(Icons.skip_next_rounded, size: 24),
                          label: Text(strings.skipAction),
                        ),
                        ListenableBuilder(
                          listenable:
                              sessionQuestion.kind ==
                                  QuestionKind.identification
                              ? _idController
                              : _blankListenable,
                          builder: (context, _) => FilledButton.icon(
                            style: actionStyle,
                            onPressed: _canSubmit(sessionQuestion!)
                                ? () =>
                                      sessionQuestion!.kind ==
                                          QuestionKind.identification
                                      ? _submitIdentification(controller)
                                      : _submitFillInTheBlank(controller)
                                : null,
                            icon: const Icon(Icons.check_rounded, size: 20),
                            label: Text(strings.submitAction),
                          ),
                        ),
                      ],
                    )
                  : OutlinedButton.icon(
                      style: actionStyle,
                      onPressed: () =>
                          unawaited(controller.skipCurrentQuestion()),
                      icon: const Icon(Icons.skip_next_rounded, size: 24),
                      label: Text(strings.skipAction),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChoiceOptions({
    required QuizSessionController controller,
    required List<QuestionOption> options,
    required bool isAnswered,
    required String? selectedOptionId,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < options.length; index++) ...[
          if (index > 0) const SizedBox(height: AppSpacing.md),
          QuizOptionTile(
            index: index,
            option: options[index],
            isAnswered: isAnswered,
            isChosen: options[index].id == selectedOptionId,
            onTap: () => unawaited(controller.selectOption(options[index])),
          ),
        ],
      ],
    );
  }

  Widget _buildIdentification({
    required QuizSessionController controller,
    required QuizSessionQuestion question,
    required bool isAnswered,
    required String? submittedTextAnswer,
  }) {
    final strings = t.learn.quizSession;

    if (!isAnswered) {
      return TextField(
        controller: _idController,
        autofocus: false,
        textInputAction: TextInputAction.done,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          hintText: strings.identificationHint,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (_) => _submitIdentification(controller),
      );
    }

    final expected = question.question.correctOption.label;
    final typed = submittedTextAnswer ?? '';
    final isCorrect =
        typed.isNotEmpty &&
        QuestionDedupeKey.normalizeText(typed) ==
            QuestionDedupeKey.normalizeText(expected);

    return _TypedAnswerFeedbackCard(
      badge: strings.yourAnswerBadge,
      userResponse: typed,
      correctAnswer: expected,
      isCorrect: isCorrect,
    );
  }

  Widget _buildFillInTheBlank({
    required QuizSessionController controller,
    required QuizSessionQuestion question,
    required bool isAnswered,
    required List<QuizBlankResult> submittedBlankResults,
  }) {
    final strings = t.learn.quizSession;
    final blanks = question.options;

    if (!isAnswered) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var index = 0; index < blanks.length; index++) ...[
            if (index > 0) const SizedBox(height: AppSpacing.md),
            Builder(
              builder: (context) {
                final blank = blanks[index];
                final trimmedLabel = blank.blankLabel?.trim();
                final fieldLabel =
                    (trimmedLabel != null && trimmedLabel.isNotEmpty)
                    ? trimmedLabel
                    : strings.blankFallback(number: index + 1);
                final isLast = index == blanks.length - 1;

                return TextField(
                  controller: _blankControllers[index],
                  focusNode: _blankFocusNodes[index],
                  textInputAction: isLast
                      ? TextInputAction.done
                      : TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: fieldLabel,
                    border: const OutlineInputBorder(),
                  ),
                  onSubmitted: (_) {
                    if (isLast) {
                      _submitFillInTheBlank(controller);
                    } else {
                      _blankFocusNodes[index + 1].requestFocus();
                    }
                  },
                );
              },
            ),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < submittedBlankResults.length; index++) ...[
          if (index > 0) const SizedBox(height: AppSpacing.md),
          Builder(
            builder: (context) {
              final result = submittedBlankResults[index];
              final trimmedLabel = result.blankLabel?.trim();
              final badgeLabel =
                  (trimmedLabel != null && trimmedLabel.isNotEmpty)
                  ? trimmedLabel
                  : strings.blankFallback(number: index + 1);

              return _TypedAnswerFeedbackCard(
                badge: badgeLabel,
                userResponse: result.response,
                correctAnswer: result.correctAnswer,
                isCorrect: result.isCorrect,
              );
            },
          ),
        ],
      ],
    );
  }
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
    final isDark = theme.brightness == Brightness.dark;
    final strings = t.learn.quizSession;

    final Color bgColor;
    final Color borderColor;
    final Color fgColor;

    if (isCorrect) {
      bgColor = isDark ? const Color(0xFF14532D) : const Color(0xFFDCFCE7);
      borderColor = isDark ? const Color(0xFF4ADE80) : const Color(0xFF16A34A);
      fgColor = isDark ? const Color(0xFFF0FDF4) : const Color(0xFF052E16);
    } else {
      bgColor = isDark ? const Color(0xFF7F1D1D) : const Color(0xFFFEE2E2);
      borderColor = isDark ? const Color(0xFFF87171) : const Color(0xFFDC2626);
      fgColor = isDark ? const Color(0xFFFEF2F2) : const Color(0xFF450A0A);
    }

    final showCanonicalAnswer =
        !isCorrect || userResponse.trim() != correctAnswer.trim();

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 2),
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
                    color: fgColor.withValues(alpha: 0.8),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(
                isCorrect ? Icons.check_circle_rounded : Icons.cancel_rounded,
                size: 20,
                color: borderColor,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          // Render raw user input with Text so malformed partial LaTeX never crashes.
          Text(
            userResponse.isEmpty ? strings.noAnswer : userResponse,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: fgColor,
              fontWeight: FontWeight.w600,
              fontStyle: userResponse.isEmpty ? FontStyle.italic : null,
            ),
          ),
          if (showCanonicalAnswer) ...[
            const SizedBox(height: AppSpacing.sm),
            Divider(height: 1, color: borderColor.withValues(alpha: 0.35)),
            const SizedBox(height: AppSpacing.sm),
            Text(
              strings.correctAnswerLabel,
              style: theme.textTheme.labelSmall?.copyWith(
                color: fgColor.withValues(alpha: 0.8),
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

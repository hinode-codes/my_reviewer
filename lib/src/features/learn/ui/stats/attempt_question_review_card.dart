import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_stats_models.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/math_text.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/quiz_prompt_text.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class AttemptQuestionReviewCard extends StatelessWidget {
  const AttemptQuestionReviewCard({super.key, required this.review});

  final AttemptQuestionReview review;

  static const Color _correctGreen = Color(0xFF16A34A);

  String _expectedIdentificationAnswer() {
    for (final option in review.options) {
      if (option.isCorrect) return option.label;
    }
    return review.options.firstOrNull?.label ?? '';
  }

  Widget? _buildAnswerReview() {
    final kind = review.kind;
    final isSkipped = review.outcome == AnswerOutcome.skipped;

    if (kind == QuestionKind.fillInTheBlank ||
        (kind == null && review.blankResults.isNotEmpty)) {
      if (review.blankResults.isEmpty) return null;
      final quizStrings = t.learn.quizSession;

      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < review.blankResults.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.xs),
            _TypedAnswerReviewCard(
              badge: () {
                final trimmed = review.blankResults[i].blankLabel?.trim();
                return (trimmed != null && trimmed.isNotEmpty)
                    ? trimmed
                    : quizStrings.blankFallback(number: i + 1);
              }(),
              userResponse: review.blankResults[i].response,
              correctAnswer: review.blankResults[i].correctAnswer,
              isCorrect: !isSkipped && review.blankResults[i].isCorrect,
              isSkipped: isSkipped,
            ),
          ],
        ],
      );
    }

    if (kind == QuestionKind.identification) {
      return _TypedAnswerReviewCard(
        badge: t.learn.quizSession.yourAnswerBadge,
        userResponse: review.textAnswer ?? '',
        correctAnswer: _expectedIdentificationAnswer(),
        isCorrect: review.outcome == AnswerOutcome.correct,
        isSkipped: isSkipped,
      );
    }

    if (review.options.isEmpty) return null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < review.options.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.xs),
          _OptionReviewRow(option: review.options[i]),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final qStrings = t.learn.main.stats.attemptDetail.questions;

    final (
      String outcomeLabel,
      IconData outcomeIcon,
      Color outcomeBg,
      Color outcomeFg,
    ) = switch (review.outcome) {
      AnswerOutcome.correct => (
        qStrings.outcomeCorrect,
        Icons.check_circle_rounded,
        _correctGreen.withValues(alpha: 0.14),
        _correctGreen,
      ),
      AnswerOutcome.incorrect => (
        qStrings.outcomeIncorrect,
        Icons.cancel_rounded,
        colorScheme.errorContainer,
        colorScheme.onErrorContainer,
      ),
      _ => (
        qStrings.outcomeSkipped,
        Icons.skip_next_rounded,
        colorScheme.surfaceContainerHighest,
        colorScheme.onSurfaceVariant,
      ),
    };

    final hasExplanation =
        review.explanation != null && review.explanation!.trim().isNotEmpty;
    final answerReview = review.isDeletedQuestion ? null : _buildAnswerReview();

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colorScheme.outlineVariant, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Text(
                  qStrings.questionNumber(n: review.index),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: outcomeBg,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(outcomeIcon, size: 14, color: outcomeFg),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      outcomeLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: outcomeFg,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              if (review.timeMs > 0)
                Text(
                  QuizMathStats.formatDurationCompact(review.timeMs),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          if (review.isDeletedQuestion)
            Text(
              qStrings.deletedQuestion,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
                color: colorScheme.onSurfaceVariant,
              ),
            )
          else ...[
            QuizPromptText(
              review.prompt!,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            if (answerReview != null) ...[
              const SizedBox(height: AppSpacing.sm),
              answerReview,
            ],
            if (hasExplanation) ...[
              const SizedBox(height: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.6,
                  ),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      qStrings.explanationLabel,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    QuizPromptText(
                      review.explanation!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _TypedAnswerReviewCard extends StatelessWidget {
  const _TypedAnswerReviewCard({
    required this.badge,
    required this.userResponse,
    required this.correctAnswer,
    required this.isCorrect,
    required this.isSkipped,
  });

  final String badge;
  final String userResponse;
  final String correctAnswer;
  final bool isCorrect;
  final bool isSkipped;

  static const Color _correctGreen = Color(0xFF16A34A);
  static const Color _wrongRed = Color(0xFFDC2626);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final quizStrings = t.learn.quizSession;

    final Color bg;
    final Color borderColor;
    final IconData icon;
    final Color iconColor;

    if (isSkipped) {
      bg = colorScheme.surface;
      borderColor = colorScheme.outlineVariant;
      icon = Icons.skip_next_rounded;
      iconColor = colorScheme.onSurfaceVariant;
    } else if (isCorrect) {
      bg = _correctGreen.withValues(alpha: 0.12);
      borderColor = _correctGreen;
      icon = Icons.check_circle_rounded;
      iconColor = _correctGreen;
    } else {
      bg = _wrongRed.withValues(alpha: 0.10);
      borderColor = _wrongRed;
      icon = Icons.cancel_rounded;
      iconColor = _wrongRed;
    }

    final showCanonicalAnswer =
        correctAnswer.trim().isNotEmpty &&
        (isSkipped ||
            !isCorrect ||
            userResponse.trim() != correctAnswer.trim());

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: borderColor, width: isSkipped ? 1 : 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  badge,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: isSkipped ? colorScheme.onSurfaceVariant : iconColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(icon, size: 18, color: iconColor),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          // Render raw typed input with Text so partial LaTeX cannot crash.
          Text(
            userResponse.isEmpty ? quizStrings.noAnswer : userResponse,
            style: theme.textTheme.bodySmall?.copyWith(
              color: userResponse.isEmpty
                  ? colorScheme.onSurfaceVariant
                  : colorScheme.onSurface,
              fontWeight: FontWeight.w600,
              fontStyle: userResponse.isEmpty ? FontStyle.italic : null,
            ),
          ),
          if (showCanonicalAnswer) ...[
            const SizedBox(height: AppSpacing.xs),
            Divider(height: 1, color: borderColor.withValues(alpha: 0.35)),
            const SizedBox(height: AppSpacing.xs),
            Text(
              quizStrings.correctAnswerLabel,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            MathText(
              correctAnswer,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OptionReviewRow extends StatelessWidget {
  const _OptionReviewRow({required this.option});

  final AttemptOptionReview option;

  static const Color _correctGreen = Color(0xFF16A34A);
  static const Color _wrongRed = Color(0xFFDC2626);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final qStrings = t.learn.main.stats.attemptDetail.questions;

    final isWrongPick = option.isSelected && !option.isCorrect;

    final Color bg;
    final Color borderColor;
    final IconData icon;
    final Color iconColor;

    if (option.isCorrect) {
      bg = _correctGreen.withValues(alpha: 0.12);
      borderColor = _correctGreen;
      icon = Icons.check_circle_rounded;
      iconColor = _correctGreen;
    } else if (isWrongPick) {
      bg = _wrongRed.withValues(alpha: 0.10);
      borderColor = _wrongRed;
      icon = Icons.cancel_rounded;
      iconColor = _wrongRed;
    } else {
      bg = colorScheme.surface;
      borderColor = colorScheme.outlineVariant;
      icon = Icons.radio_button_unchecked_rounded;
      iconColor = colorScheme.onSurfaceVariant;
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(
          color: borderColor,
          width: (option.isCorrect || isWrongPick) ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: MathText(
              option.label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: (option.isCorrect || option.isSelected)
                    ? FontWeight.w700
                    : FontWeight.w500,
              ),
            ),
          ),
          if (option.isSelected) ...[
            const SizedBox(width: AppSpacing.xs),
            _OptionTag(
              label: qStrings.yourChoiceBadge,
              color: option.isCorrect ? _correctGreen : _wrongRed,
            ),
          ] else if (option.isCorrect) ...[
            const SizedBox(width: AppSpacing.xs),
            _OptionTag(
              label: qStrings.correctAnswerBadge,
              color: _correctGreen,
            ),
          ],
        ],
      ),
    );
  }
}

class _OptionTag extends StatelessWidget {
  const _OptionTag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

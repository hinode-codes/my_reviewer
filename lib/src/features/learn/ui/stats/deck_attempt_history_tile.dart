import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_stats_models.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class DeckAttemptHistoryTile extends StatelessWidget {
  const DeckAttemptHistoryTile({
    super.key,
    required this.attempt,
    required this.deckAverageAccuracy,
    required this.showDelta,
    required this.isPersonalBest,
    required this.onTap,
  });

  final CompletedQuizAttemptRecord attempt;
  final int deckAverageAccuracy;
  final bool showDelta;
  final bool isPersonalBest;
  final VoidCallback onTap;

  static const Color _bestGreen = Color(0xFF16A34A);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final historyStrings = t.learn.main.stats.deckDetail.history;

    final timestamp = QuizMathStats.formatAttemptTimestamp(
      attempt.completedAt,
      todayLabel: historyStrings.today,
      yesterdayLabel: historyStrings.yesterday,
      shortMonths: historyStrings.months,
    );
    final delta = attempt.roundedAccuracy - deckAverageAccuracy;
    final avgPaceMs = attempt.totalQuestions == 0
        ? 0
        : (attempt.timeMs / attempt.totalQuestions).round();

    return Material(
      color: colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: colorScheme.outlineVariant, width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          timestamp,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          historyStrings.scoreLine(
                            correct: attempt.correctCount,
                            total: attempt.totalQuestions,
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    '${attempt.roundedAccuracy}%',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Icon(
                    Icons.chevron_right_rounded,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  if (isPersonalBest)
                    _HistoryChip(
                      label: historyStrings.bestBadge,
                      icon: Icons.emoji_events_rounded,
                      backgroundColor: _bestGreen.withValues(alpha: 0.14),
                      foregroundColor: _bestGreen,
                    ),
                  if (showDelta && delta != 0)
                    _HistoryChip(
                      label: delta > 0
                          ? historyStrings.deltaAbove(delta: delta)
                          : historyStrings.deltaBelow(delta: delta.abs()),
                      backgroundColor: delta > 0
                          ? _bestGreen.withValues(alpha: 0.14)
                          : colorScheme.errorContainer,
                      foregroundColor: delta > 0
                          ? _bestGreen
                          : colorScheme.onErrorContainer,
                    ),
                  _HistoryChip(
                    label: QuizMathStats.formatDurationCompact(attempt.timeMs),
                    icon: Icons.timer_outlined,
                  ),
                  if (attempt.totalQuestions > 0)
                    _HistoryChip(
                      label: '${QuizMathStats.formatPaceSeconds(avgPaceMs)}/q',
                    ),
                  if (attempt.skippedCount > 0)
                    _HistoryChip(
                      label: historyStrings.skippedCount(
                        count: attempt.skippedCount,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryChip extends StatelessWidget {
  const _HistoryChip({
    required this.label,
    this.icon,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String label;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final fg = foregroundColor ?? colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppRadius.sm),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

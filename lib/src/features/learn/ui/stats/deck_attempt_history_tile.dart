import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/stats_card_models.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/segmented_outcome_bar.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_badge.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_ui_mapper.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class DeckAttemptHistoryTile extends StatelessWidget {
  const DeckAttemptHistoryTile({
    super.key,
    required this.model,
    required this.onTap,
    this.isSelectionActive = false,
  });

  final AttemptHistoryCardModel model;
  final VoidCallback? onTap;
  final bool isSelectionActive;

  static const double _badgeReserveWidth = AppSpacing.lg + AppSpacing.sm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final historyStrings = t.learn.main.stats.deckDetail.history;
    final mapper = StatsUiMapper(colorScheme);
    final badges = mapper.attemptBadges(model);
    final effectiveOnTap = isSelectionActive ? null : onTap;

    return Material(
      color: colorScheme.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: effectiveOnTap,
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
                    child: Text(
                      historyStrings.attemptNumber(n: model.attemptNumber),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  if (isSelectionActive)
                    const SizedBox(width: _badgeReserveWidth)
                  else if (onTap != null) ...[
                    const SizedBox(width: AppSpacing.lg),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ],
                ],
              ),
              Text(
                mapper.formatTimeRange(context, model.timeRange),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              SegmentedOutcomeTrack(
                breakdown: model.outcomes,
                semanticsLabel: mapper.attemptTrackSemantics(model.outcomes),
              ),
              const SizedBox(height: AppSpacing.sm),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.md,
                runSpacing: AppSpacing.xs,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final (i, segment)
                          in model.outcomes.allSegments.indexed) ...[
                        if (i > 0) const SizedBox(width: AppSpacing.md),
                        OutcomeCountItem(
                          icon: mapper.outcomeIcon(segment.kind),
                          count: segment.count,
                          color: mapper.outcomeColor(segment.kind),
                          semanticLabel: mapper.outcomeSemanticsLabel(segment),
                        ),
                      ],
                    ],
                  ),
                  InlineMetaItem(
                    icon: Icons.timer_outlined,
                    label: mapper.attemptDurationPaceLabel(model),
                    textStyle: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              if (badges.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.md),
                StatsBadgeWrap(badges: badges),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

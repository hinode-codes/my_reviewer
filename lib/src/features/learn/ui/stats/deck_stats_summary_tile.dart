import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_stats_models.dart';
import 'package:my_reviewer/src/features/learn/models/stats_card_models.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/segmented_outcome_bar.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_badge.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_ui_mapper.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

class DeckStatsSummaryTile extends StatelessWidget {
  const DeckStatsSummaryTile({
    super.key,
    required this.summary,
    required this.onTap,
    this.isSelectionActive = false,
  });

  final DeckQuizStatsSummary summary;
  final VoidCallback? onTap;
  final bool isSelectionActive;

  static const double _badgeReserveWidth = AppSpacing.lg + AppSpacing.sm;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final deckStrings = t.learn.main.stats.decks;
    final model = DeckSummaryCardModel.fromSummary(summary);
    final mapper = StatsUiMapper(colorScheme);
    final badges = mapper.deckBadges(model);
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
                      mapper.deckTitle(model.deckName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  if (isSelectionActive)
                    const SizedBox(width: _badgeReserveWidth)
                  else if (onTap != null) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ],
                ],
              ),
              if (!model.hasAttempts) ...[
                const SizedBox(height: AppSpacing.lg),
                Text(
                  deckStrings.noAttempts,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ] else ...[
                const SizedBox(height: AppSpacing.lg),
                SegmentedOutcomeTrack(
                  breakdown: model.outcomes,
                  semanticsLabel: mapper.deckTrackSemantics(model.outcomes),
                ),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  children: [
                    InlineMetaItem(
                      icon: Icons.quiz_outlined,
                      label: deckStrings.attemptCount(n: model.attemptCount),
                    ),
                    InlineMetaItem(
                      icon: Icons.speed_rounded,
                      label: mapper.deckPaceLabel(model.avgTimePerQuestionMs),
                    ),
                    if (model.lastAttemptAt case final lastAt?)
                      InlineMetaItem(
                        icon: Icons.schedule_rounded,
                        label: mapper.formatAttemptTimestamp(lastAt),
                      ),
                  ],
                ),
                if (badges.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.md),
                  StatsBadgeWrap(badges: badges),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

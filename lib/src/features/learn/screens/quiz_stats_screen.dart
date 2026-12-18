import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_stats_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_stats_models.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/session_stat_card.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/deck_stats_summary_tile.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/quiz_accuracy_trend_chart.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_selection_actions.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_selection_header.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_selection_ui_mapper.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/ui/selection/selection_pop_scope.dart';
import 'package:my_reviewer/src/shared/ui/selection/selection_tile.dart';
import 'package:provider/provider.dart';

class QuizStatsScreen extends StatelessWidget {
  const QuizStatsScreen({super.key, required this.onSelectDeck});

  final ValueChanged<String> onSelectDeck;

  static const double _maxContentWidth = 720;
  static const Color _correctGreen = Color(0xFF16A34A);
  static const Color _wrongRed = Color(0xFFDC2626);

  String _consistencyText(ScoreConsistency level) {
    final strings = t.learn.main.stats.consistency;
    return switch (level) {
      ScoreConsistency.verySteady => strings.verySteady,
      ScoreConsistency.fairlySteady => strings.fairlySteady,
      ScoreConsistency.upAndDown => strings.upAndDown,
      ScoreConsistency.notEnoughData => strings.notEnoughData,
    };
  }

  void _deleteSelectedDecks(BuildContext context) {
    final controller = context.read<QuizStatsController>();
    final selected = controller.selection.selectedItems;
    if (selected.isEmpty) return;

    unawaited(
      confirmAndDeleteStats<int>(
        context,
        prompt: StatsSelectionUiMapper.deleteDecksPrompt(selected),
        buildTask: () => controller.prepareDeleteSelectedTask(selected),
        onSucceeded: controller.selection.exitSelectionMode,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<QuizStatsController, bool>(
      (c) => c.isLoading,
    );
    final stats = context.select<QuizStatsController, GlobalQuizStats>(
      (c) => c.stats,
    );
    final selection = context.read<QuizStatsController>().selection;

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final strings = t.learn.main.stats;
    final consistency = ScoreConsistency.fromStdDev(
      attemptCount: stats.totalAttempts,
      stdDevPercent: stats.stdDevAccuracy,
    );
    final hasHighlights =
        stats.strongestCategory != null || stats.weakestCategory != null;

    return SelectionPopScope(
      selection: selection,
      child: Scaffold(
        appBar: AppBar(title: Text(strings.title)),
        body: isLoading
            ? const Center(child: CircularProgressIndicator())
            : stats.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.bar_chart_rounded,
                          size: 56,
                          color: colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: AppSpacing.md),
                        Text(
                          strings.emptyTitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          strings.emptySubtitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        FilledButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          child: Text(strings.backToLearn),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : LayoutBuilder(
                builder: (context, constraints) {
                  final horizontalPadding = math.max(
                    AppPadding.all,
                    (constraints.maxWidth - _maxContentWidth) / 2,
                  );

                  return CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                          vertical: AppPadding.all,
                        ),
                        sliver: SliverMainAxisGroup(
                          slivers: [
                            SliverToBoxAdapter(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  _OverviewCardGrid(
                                    cards: [
                                      SessionStatCard(
                                        watermarkIcon: Icon(
                                          Icons.insights_rounded,
                                          size: 72,
                                          color: colorScheme.primary,
                                        ),
                                        label: strings.overview.avgScore,
                                        value: '${stats.averageAccuracy}%',
                                      ),
                                      SessionStatCard(
                                        watermarkIcon: Icon(
                                          Icons.task_alt_rounded,
                                          size: 72,
                                          color: colorScheme.secondary,
                                        ),
                                        label: strings.overview.quizzesTaken,
                                        value: '${stats.totalAttempts}',
                                      ),
                                      SessionStatCard(
                                        watermarkIcon: const Icon(
                                          Icons.tune_rounded,
                                          size: 72,
                                          color: _correctGreen,
                                        ),
                                        label: strings.overview.consistency,
                                        value: _consistencyText(consistency),
                                        subtitle:
                                            consistency ==
                                                ScoreConsistency.notEnoughData
                                            ? strings.overview.notEnoughQuizzes
                                            : strings.overview.swingSubtitle(
                                                swing: stats.stdDevAccuracy,
                                              ),
                                      ),
                                      SessionStatCard(
                                        watermarkIcon: Icon(
                                          Icons.timer_rounded,
                                          size: 72,
                                          color: colorScheme.tertiary,
                                        ),
                                        label: strings.overview.studyTime,
                                        value:
                                            QuizMathStats.formatDurationCompact(
                                              stats.totalTimeMs,
                                            ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  QuizAccuracyTrendChart(
                                    scores: [
                                      for (final a
                                          in stats.recentAttemptsChronological)
                                        a.accuracyPercent,
                                    ],
                                    averagePercent: stats.averageAccuracy,
                                    trendDelta: stats.recentTrendDelta,
                                  ),
                                  if (hasHighlights) ...[
                                    const SizedBox(height: AppSpacing.md),
                                    IntrinsicHeight(
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          if (stats.strongestCategory != null)
                                            Expanded(
                                              child: _CategoryHighlightCard(
                                                title: strings
                                                    .categories
                                                    .strongestLabel,
                                                categoryName:
                                                    stats
                                                        .strongestCategory!
                                                        .categoryName ??
                                                    strings
                                                        .categories
                                                        .uncategorized,
                                                accuracy:
                                                    ((stats
                                                                    .strongestCategory!
                                                                    .correct /
                                                                stats
                                                                    .strongestCategory!
                                                                    .answered) *
                                                            100)
                                                        .round(),
                                                accentColor: _correctGreen,
                                              ),
                                            ),
                                          if (stats.strongestCategory != null &&
                                              stats.weakestCategory != null)
                                            const SizedBox(
                                              width: AppSpacing.sm,
                                            ),
                                          if (stats.weakestCategory != null)
                                            Expanded(
                                              child: _CategoryHighlightCard(
                                                title: strings
                                                    .categories
                                                    .weakestLabel,
                                                categoryName:
                                                    stats
                                                        .weakestCategory!
                                                        .categoryName ??
                                                    strings
                                                        .categories
                                                        .uncategorized,
                                                accuracy:
                                                    ((stats
                                                                    .weakestCategory!
                                                                    .correct /
                                                                stats
                                                                    .weakestCategory!
                                                                    .answered) *
                                                            100)
                                                        .round(),
                                                accentColor: _wrongRed,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            if (stats.deckSummaries.isNotEmpty) ...[
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    top: AppSpacing.lg,
                                    bottom: AppSpacing.sm,
                                  ),
                                  child: StatsSelectionHeader(
                                    title: strings.decks.sectionTitle,
                                    selection: selection,
                                    onDeletePressed: () =>
                                        _deleteSelectedDecks(context),
                                  ),
                                ),
                              ),
                              ListenableBuilder(
                                listenable: selection,
                                builder: (context, _) {
                                  final isSelectionActive =
                                      selection.mode.isActive;

                                  return SliverList.separated(
                                    itemCount: stats.deckSummaries.length,
                                    separatorBuilder: (context, index) =>
                                        const SizedBox(height: AppSpacing.sm),
                                    itemBuilder: (context, index) {
                                      final summary =
                                          stats.deckSummaries[index];
                                      if (!summary.hasAttempts) {
                                        return AnimatedOpacity(
                                          duration: AnimationConstants.md,
                                          opacity: isSelectionActive
                                              ? SelectionConstants
                                                    .unselectedOpacity
                                              : SelectionConstants
                                                    .selectedOpacity,
                                          child: DeckStatsSummaryTile(
                                            summary: summary,
                                            onTap: null,
                                          ),
                                        );
                                      }

                                      return SelectionTile(
                                        selection: selection.selectionOf(
                                          summary,
                                        ),
                                        padding: EdgeInsets.zero,
                                        overlayBorder: true,
                                        badgeTop: AppSpacing.md,
                                        badgeRight: AppSpacing.md,
                                        handleTapWhenUnavailable: false,
                                        onTap: () => selection.tap(summary),
                                        onLongPress: () =>
                                            selection.longPress(summary),
                                        child: DeckStatsSummaryTile(
                                          summary: summary,
                                          isSelectionActive: isSelectionActive,
                                          onTap: summary.canOpenDetails
                                              ? () => onSelectDeck(
                                                  summary.deckId!,
                                                )
                                              : null,
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}

class _OverviewCardGrid extends StatelessWidget {
  const _OverviewCardGrid({required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 640 ? 4 : 2;
        final rowCount = (cards.length / columns).ceil();

        return Column(
          children: [
            for (var r = 0; r < rowCount; r++) ...[
              if (r > 0) const SizedBox(height: AppSpacing.sm),
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var c = 0; c < columns; c++) ...[
                      if (c > 0) const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: r * columns + c < cards.length
                            ? cards[r * columns + c]
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _CategoryHighlightCard extends StatelessWidget {
  const _CategoryHighlightCard({
    required this.title,
    required this.categoryName,
    required this.accuracy,
    required this.accentColor,
  });

  final String title;
  final String categoryName;
  final int accuracy;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: colorScheme.outlineVariant, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.labelSmall?.copyWith(
              color: accentColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  categoryName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '$accuracy%',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: accentColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/deck_stats_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_session_stats.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_stats_models.dart';
import 'package:my_reviewer/src/features/learn/models/stats_card_models.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/outcome_breakdown_card.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/session_stat_card.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/deck_attempt_history_tile.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/quiz_accuracy_trend_chart.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_card_grid.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_selection_actions.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_selection_header.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_selection_ui_mapper.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/ui/selection/selection_pop_scope.dart';
import 'package:my_reviewer/src/shared/ui/selection/selection_tile.dart';
import 'package:provider/provider.dart';

class DeckStatsScreen extends StatelessWidget {
  const DeckStatsScreen({super.key, required this.onSelectAttempt});

  final ValueChanged<String> onSelectAttempt;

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

  String _difficultyLabel(QuestionDifficulty difficulty) {
    final labels = t.learn.quizSession.results.difficulty;
    return switch (difficulty) {
      QuestionDifficulty.easy => labels.easy,
      QuestionDifficulty.medium => labels.medium,
      QuestionDifficulty.hard => labels.hard,
    };
  }

  String _avgSubtitle(DeckQuizStats stats) {
    final overview = t.learn.main.stats.deckDetail.overview;
    final delta = stats.firstToLatestDelta;
    if (delta == null) return overview.firstQuiz;
    if (delta > 0) return overview.upFromFirst(delta: delta);
    if (delta < 0) return overview.downFromFirst(delta: delta.abs());
    return overview.sameAsFirst;
  }

  void _deleteSelectedAttempts(BuildContext context) {
    final controller = context.read<DeckStatsController>();
    final selected = controller.selection.selectedItems;
    if (selected.isEmpty) return;

    unawaited(
      confirmAndDeleteStats<int>(
        context,
        prompt: StatsSelectionUiMapper.deleteAttemptsPrompt(selected.length),
        buildTask: () => controller.prepareDeleteSelectedTask(selected),
        onSucceeded: controller.selection.exitSelectionMode,
      ),
    );
  }

  void _deleteAllDeckAttempts(BuildContext context) {
    final controller = context.read<DeckStatsController>();
    final attempts = controller.stats.attemptsNewestFirst;
    if (attempts.isEmpty) return;

    final deleteDialog = t.learn.main.stats.selection.deleteDialog;
    unawaited(
      confirmAndDeleteStats<int>(
        context,
        prompt: DeletePromptCopy(
          title: deleteDialog.title(n: attempts.length),
          message: deleteDialog.decksMessage(n: 1),
        ),
        buildTask: () => controller.prepareDeleteSelectedTask(attempts),
        onSucceeded: () {
          if (!context.mounted) return;
          controller.selection.exitSelectionMode();
          Navigator.of(context).pop();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<DeckStatsController, bool>(
      (c) => c.isLoading,
    );
    final stats = context.select<DeckStatsController, DeckQuizStats>(
      (c) => c.stats,
    );
    final selection = context.read<DeckStatsController>().selection;

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mainStrings = t.learn.main.stats;
    final deckStrings = mainStrings.deckDetail;
    final resultStrings = t.learn.quizSession.results;

    final title = (stats.deckName == null || stats.deckName!.trim().isEmpty)
        ? mainStrings.deletedDeck
        : "${stats.deckName!} Stats";

    final consistency = ScoreConsistency.fromStdDev(
      attemptCount: stats.totalAttempts,
      stdDevPercent: stats.stdDevAccuracy,
    );
    final hasMultipleAttempts = stats.totalAttempts >= 2;
    final attemptCards = AttemptHistoryCardModel.listFromDeckStats(stats);
    final attemptsById = {
      for (final attempt in stats.attemptsNewestFirst)
        attempt.attemptId: attempt,
    };

    return SelectionPopScope(
      selection: selection,
      child: Scaffold(
        appBar: AppBar(
          title: Text(isLoading ? mainStrings.title : title),
          actions: [
            if (!isLoading && !stats.isEmpty)
              ListenableBuilder(
                listenable: selection,
                builder: (context, _) {
                  if (selection.mode.isActive) {
                    return const SizedBox.shrink();
                  }

                  return IconButton(
                    onPressed: () => _deleteAllDeckAttempts(context),
                    icon: const Icon(Icons.delete_outline),
                    color: colorScheme.error,
                    tooltip: t.common.actions.delete,
                  );
                },
              ),
          ],
        ),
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
                          deckStrings.emptyTitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          deckStrings.emptySubtitle,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        FilledButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          child: Text(deckStrings.backAction),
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
                                  Text(
                                    deckStrings.metaSummary(
                                      n: stats.totalAttempts,
                                      pace: QuizMathStats.formatPaceSeconds(
                                        stats.avgTimePerQuestionMs,
                                      ),
                                      totalTime:
                                          QuizMathStats.formatDurationCompact(
                                            stats.totalTimeMs,
                                          ),
                                    ),
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  StatsCardGrid(
                                    cards: [
                                      SessionStatCard(
                                        watermarkIcon: Icon(
                                          Icons.insights_rounded,
                                          size: 72,
                                          color: colorScheme.primary,
                                        ),
                                        label: mainStrings.overview.avgScore,
                                        value: '${stats.averageAccuracy}%',
                                        subtitle: _avgSubtitle(stats),
                                      ),
                                      SessionStatCard(
                                        watermarkIcon: const Icon(
                                          Icons.emoji_events_rounded,
                                          size: 72,
                                          color: _correctGreen,
                                        ),
                                        label: deckStrings.overview.highest,
                                        value: '${stats.highestAccuracy}%',
                                      ),
                                      SessionStatCard(
                                        watermarkIcon: const Icon(
                                          Icons.trending_down_rounded,
                                          size: 72,
                                          color: _wrongRed,
                                        ),
                                        label: deckStrings.overview.lowest,
                                        value: hasMultipleAttempts
                                            ? '${stats.lowestAccuracy}%'
                                            : mainStrings
                                                  .consistency
                                                  .notEnoughData,
                                        subtitle: hasMultipleAttempts
                                            ? null
                                            : mainStrings
                                                  .overview
                                                  .notEnoughQuizzes,
                                      ),
                                      SessionStatCard(
                                        watermarkIcon: Icon(
                                          Icons.tune_rounded,
                                          size: 72,
                                          color: colorScheme.tertiary,
                                        ),
                                        label: mainStrings.overview.consistency,
                                        value: _consistencyText(consistency),
                                        subtitle:
                                            consistency ==
                                                ScoreConsistency.notEnoughData
                                            ? mainStrings
                                                  .overview
                                                  .notEnoughQuizzes
                                            : mainStrings.overview
                                                  .swingSubtitle(
                                                    swing: stats.stdDevAccuracy,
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
                                ],
                              ),
                            ),
                            if (stats.showCategoryBreakdown) ...[
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    top: AppSpacing.md,
                                  ),
                                  child: OutcomeBreakdownCard(
                                    title:
                                        deckStrings.breakdowns.byCategoryTitle,
                                    collapsible: true,
                                    initiallyExpanded: false,
                                    buckets: [
                                      for (final c in stats.categoryBreakdowns)
                                        QuizBreakdownBucket(
                                          label:
                                              (c.categoryName == null ||
                                                  c.categoryName!
                                                      .trim()
                                                      .isEmpty)
                                              ? deckStrings
                                                    .breakdowns
                                                    .uncategorized
                                              : c.categoryName!,
                                          correct: c.correct,
                                          incorrect: c.incorrect,
                                          skipped: c.skipped,
                                        ),
                                    ],
                                    correctLabel: resultStrings.correctLabel,
                                    skippedLabel: resultStrings.skippedLabel,
                                    incorrectLabel:
                                        resultStrings.incorrectLabel,
                                  ),
                                ),
                              ),
                            ],
                            if (stats.difficultyBreakdowns.isNotEmpty)
                              SliverToBoxAdapter(
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    top: AppSpacing.md,
                                  ),
                                  child: OutcomeBreakdownCard(
                                    title: deckStrings
                                        .breakdowns
                                        .byDifficultyTitle,
                                    buckets: [
                                      for (final d
                                          in stats.difficultyBreakdowns)
                                        QuizBreakdownBucket(
                                          label: _difficultyLabel(d.difficulty),
                                          correct: d.correct,
                                          incorrect: d.incorrect,
                                          skipped: d.skipped,
                                        ),
                                    ],
                                    collapsible: true,
                                    initiallyExpanded: false,
                                    correctLabel: resultStrings.correctLabel,
                                    skippedLabel: resultStrings.skippedLabel,
                                    incorrectLabel:
                                        resultStrings.incorrectLabel,
                                  ),
                                ),
                              ),
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  top: AppSpacing.lg,
                                  bottom: AppSpacing.sm,
                                ),
                                child: StatsSelectionHeader(
                                  title: deckStrings.history.sectionTitle,
                                  selection: selection,
                                  onDeletePressed: () =>
                                      _deleteSelectedAttempts(context),
                                ),
                              ),
                            ),
                            ListenableBuilder(
                              listenable: selection,
                              builder: (context, _) {
                                final isSelectionActive =
                                    selection.mode.isActive;

                                return SliverList.separated(
                                  itemCount: attemptCards.length,
                                  separatorBuilder: (context, index) =>
                                      const SizedBox(height: AppSpacing.sm),
                                  itemBuilder: (context, index) {
                                    final cardModel = attemptCards[index];
                                    final attempt =
                                        attemptsById[cardModel.attemptId];

                                    if (attempt == null) {
                                      return DeckAttemptHistoryTile(
                                        model: cardModel,
                                        isSelectionActive: isSelectionActive,
                                        onTap: () => onSelectAttempt(
                                          cardModel.attemptId,
                                        ),
                                      );
                                    }

                                    return SelectionTile(
                                      selection: selection.selectionOf(attempt),
                                      padding: EdgeInsets.zero,
                                      overlayBorder: true,
                                      badgeTop: AppSpacing.md,
                                      badgeRight: AppSpacing.md,
                                      handleTapWhenUnavailable: false,
                                      onTap: () => selection.tap(attempt),
                                      onLongPress: () =>
                                          selection.longPress(attempt),
                                      child: DeckAttemptHistoryTile(
                                        model: cardModel,
                                        isSelectionActive: isSelectionActive,
                                        onTap: () => onSelectAttempt(
                                          cardModel.attemptId,
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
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

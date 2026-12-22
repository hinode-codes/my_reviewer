import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/attempt_stats_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_session_stats.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_stats_models.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/outcome_breakdown_card.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/segmented_outcome_bar.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/session_stat_card.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/attempt_question_review_card.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_card_grid.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_selection_actions.dart';
import 'package:my_reviewer/src/features/learn/ui/stats/stats_selection_ui_mapper.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class AttemptStatsScreen extends StatelessWidget {
  const AttemptStatsScreen({super.key, this.allowDelete = true});

  final bool allowDelete;

  static const double _maxContentWidth = 720;
  static const Color _correctGreen = Color(0xFF16A34A);
  static const Color _skippedGray = Color(0xFF6B7280);
  static const Color _wrongRed = Color(0xFFDC2626);

  String _difficultyLabel(QuestionDifficulty difficulty) {
    final labels = t.learn.quizSession.results.difficulty;
    return switch (difficulty) {
      QuestionDifficulty.easy => labels.easy,
      QuestionDifficulty.medium => labels.medium,
      QuestionDifficulty.hard => labels.hard,
    };
  }

  String _comparisonValue(AttemptQuizStats stats) {
    final overview = t.learn.main.stats.attemptDetail.overview;
    if (stats.hasDeletedDeck) return overview.deletedDeckValue;
    final delta = stats.deltaVsDeckAverage;
    if (delta == null) return overview.onlyAttemptValue;
    if (delta > 0) return overview.aboveDeckAvg(delta: delta);
    if (delta < 0) return overview.belowDeckAvg(delta: delta.abs());
    return overview.sameAsDeckAvg;
  }

  String _comparisonSubtitle(AttemptQuizStats stats) {
    final overview = t.learn.main.stats.attemptDetail.overview;
    if (stats.hasDeletedDeck) return overview.deletedDeckSubtitle;
    if (stats.deltaVsDeckAverage == null || stats.deckAverageAccuracy == null) {
      return overview.onlyAttemptSubtitle;
    }
    return overview.deckAvgSubtitle(avg: stats.deckAverageAccuracy!);
  }

  void _deleteAttempt(BuildContext context) {
    final controller = context.read<AttemptStatsController>();
    unawaited(
      confirmAndDeleteStats<int>(
        context,
        prompt: StatsSelectionUiMapper.deleteAttemptsPrompt(1),
        buildTask: controller.prepareDeleteAttemptTask,
        onSucceeded: () {
          if (context.mounted) {
            Navigator.of(context).pop();
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.select<AttemptStatsController, bool>(
      (c) => c.isLoading,
    );
    final stats = context.select<AttemptStatsController, AttemptQuizStats?>(
      (c) => c.stats,
    );

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final mainStrings = t.learn.main.stats;
    final attemptStrings = mainStrings.attemptDetail;
    final resultStrings = t.learn.quizSession.results;
    final historyStrings = mainStrings.deckDetail.history;

    final deckTitle =
        (stats?.deckName == null || stats!.deckName!.trim().isEmpty)
        ? mainStrings.deletedDeck
        : stats.deckName!;

    return Scaffold(
      appBar: AppBar(
        title: Text(attemptStrings.title),
        actions: [
          if (allowDelete && !isLoading && stats != null)
            IconButton(
              onPressed: () => _deleteAttempt(context),
              icon: const Icon(Icons.delete_outline),
              color: colorScheme.error,
              tooltip: mainStrings.selection.deleteAttemptTooltip,
            ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : stats == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.search_off_rounded,
                        size: 56,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        attemptStrings.notFoundTitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        attemptStrings.notFoundSubtitle,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      FilledButton(
                        onPressed: () => Navigator.of(context).maybePop(),
                        child: Text(attemptStrings.backAction),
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
                final totalOutcomeItems =
                    stats.correctCount +
                    stats.incorrectCount +
                    stats.skippedCount;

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
                                  deckTitle,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  QuizMathStats.formatAttemptTimestamp(
                                    stats.completedAt,
                                    todayLabel: historyStrings.today,
                                    yesterdayLabel: historyStrings.yesterday,
                                    shortMonths: historyStrings.months,
                                  ),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                StatsCardGrid(
                                  cards: [
                                    SessionStatCard(
                                      watermarkIcon: Icon(
                                        Icons.insights_rounded,
                                        size: 72,
                                        color: colorScheme.primary,
                                      ),
                                      label: attemptStrings.overview.score,
                                      value: '${stats.roundedAccuracy}%',
                                      subtitle: attemptStrings.overview
                                          .scoreSubtitle(
                                            correct: stats.correctCount,
                                            total: totalOutcomeItems,
                                          ),
                                    ),
                                    SessionStatCard(
                                      watermarkIcon: Icon(
                                        Icons.timer_rounded,
                                        size: 72,
                                        color: colorScheme.tertiary,
                                      ),
                                      label: attemptStrings.overview.timeTaken,
                                      value:
                                          QuizMathStats.formatDurationCompact(
                                            stats.totalTimeMs,
                                          ),
                                      subtitle: attemptStrings.overview
                                          .paceSubtitle(
                                            pace:
                                                QuizMathStats.formatPaceSeconds(
                                                  stats.avgTimePerQuestionMs,
                                                ),
                                          ),
                                    ),
                                    SessionStatCard(
                                      watermarkIcon: const Icon(
                                        Icons.local_fire_department_rounded,
                                        size: 72,
                                        color: _correctGreen,
                                      ),
                                      label: attemptStrings.overview.bestStreak,
                                      value: '${stats.bestStreak}',
                                      subtitle: attemptStrings.overview
                                          .streakSubtitle(n: stats.bestStreak),
                                    ),
                                    SessionStatCard(
                                      watermarkIcon: Icon(
                                        Icons.compare_arrows_rounded,
                                        size: 72,
                                        color: colorScheme.secondary,
                                      ),
                                      label: attemptStrings.overview.vsDeckAvg,
                                      value: _comparisonValue(stats),
                                      subtitle: _comparisonSubtitle(stats),
                                    ),
                                  ],
                                ),
                                if (stats.totalQuestions > 0) ...[
                                  const SizedBox(height: AppSpacing.md),
                                  SegmentedOutcomeBar(
                                    title: attemptStrings.breakdownTitle,
                                    correctCount: stats.correctCount,
                                    skippedCount: stats.skippedCount,
                                    incorrectCount: stats.incorrectCount,
                                    correctLabel: resultStrings.correctLabel,
                                    skippedLabel: resultStrings.skippedLabel,
                                    incorrectLabel:
                                        resultStrings.incorrectLabel,
                                    correctColor: _correctGreen,
                                    skippedColor: _skippedGray,
                                    incorrectColor: _wrongRed,
                                  ),
                                ],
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
                                  title: attemptStrings.byCategoryTitle,
                                  collapsible: true,
                                  initiallyExpanded: false,
                                  correctLabel: resultStrings.correctLabel,
                                  skippedLabel: resultStrings.skippedLabel,
                                  incorrectLabel: resultStrings.incorrectLabel,
                                  buckets: [
                                    for (final c in stats.categoryBreakdowns)
                                      QuizBreakdownBucket(
                                        label:
                                            (c.categoryName == null ||
                                                c.categoryName!.trim().isEmpty)
                                            ? attemptStrings.uncategorized
                                            : c.categoryName!,
                                        correct: c.correct,
                                        incorrect: c.incorrect,
                                        skipped: c.skipped,
                                      ),
                                  ],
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
                                  title: attemptStrings.byDifficultyTitle,
                                  buckets: [
                                    for (final d in stats.difficultyBreakdowns)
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
                                  incorrectLabel: resultStrings.incorrectLabel,
                                ),
                              ),
                            ),
                          if (stats.questionReviews.isNotEmpty) ...[
                            SliverToBoxAdapter(
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  top: AppSpacing.lg,
                                  bottom: AppSpacing.md,
                                ),
                                child: Text(
                                  attemptStrings.questions.sectionTitle(
                                    count: stats.questionReviews.length,
                                  ),
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                            SliverList.separated(
                              itemCount: stats.questionReviews.length,
                              separatorBuilder: (context, index) =>
                                  const SizedBox(height: AppSpacing.sm),
                              itemBuilder: (context, index) =>
                                  AttemptQuestionReviewCard(
                                    review: stats.questionReviews[index],
                                  ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

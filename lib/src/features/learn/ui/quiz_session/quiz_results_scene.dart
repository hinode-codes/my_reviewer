import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_session_controller.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_session_stats.dart';
import 'package:my_reviewer/src/features/learn/ui/quiz_session/quiz_result_hero_banner.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/outcome_breakdown_card.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/segmented_outcome_bar.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/session_stat_card.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/streak_flame_icon.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/ui/live_elapsed_text.dart';
import 'package:provider/provider.dart';

class QuizResultsScene extends StatelessWidget {
  const QuizResultsScene({
    super.key,
    required this.onTryAgain,
    required this.onSeeStats,
  });

  final VoidCallback onTryAgain;
  final VoidCallback onSeeStats;

  static const Color _correctGreen = Color(0xFF16A34A);
  static const Color _skippedGray = Color(0xFF6B7280);
  static const Color _wrongRed = Color(0xFFDC2626);

  @override
  Widget build(BuildContext context) {
    final summary = context.select<QuizSessionController, QuizSessionSummary?>(
      (c) => c.summary,
    );
    final headline = context.select<QuizSessionController, String>(
      (c) => c.resultHeadline,
    );

    if (summary == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final strings = t.learn.quizSession.results;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppPadding.all),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              QuizResultHeroBanner(
                headline: headline,
                onTryAgain: onTryAgain,
                onSeeStats: onSeeStats,
              ),
              const SizedBox(height: AppSpacing.lg),
              SegmentedOutcomeBar(
                title: strings.accuracyTitle,
                correctCount: summary.correctCount,
                skippedCount: summary.skippedCount,
                incorrectCount: summary.incorrectCount,
                correctLabel: strings.correctLabel,
                skippedLabel: strings.skippedLabel,
                incorrectLabel: strings.incorrectLabel,
                correctColor: _correctGreen,
                skippedColor: _skippedGray,
                incorrectColor: _wrongRed,
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                strings.performanceStatsTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SessionStatCard(
                watermarkIcon: const Icon(
                  Icons.check_circle_rounded,
                  size: 96,
                  color: _correctGreen,
                ),
                label: strings.correctLabel,
                value: '${summary.correctCount}',
              ),
              const SizedBox(height: AppSpacing.md),
              SessionStatCard(
                watermarkIcon: const Icon(
                  Icons.cancel_rounded,
                  size: 96,
                  color: _wrongRed,
                ),
                label: strings.incorrectLabel,
                value: '${summary.incorrectCount}',
              ),
              const SizedBox(height: AppSpacing.md),
              SessionStatCard(
                watermarkIcon: const Icon(
                  Icons.skip_next_rounded,
                  size: 96,
                  color: _skippedGray,
                ),
                label: strings.skippedLabel,
                value: '${summary.skippedCount}',
              ),
              const SizedBox(height: AppSpacing.md),
              SessionStatCard(
                watermarkIcon: Icon(
                  Icons.timer_rounded,
                  size: 96,
                  color: colorScheme.primary,
                ),
                label: strings.timeTakenLabel,
                valueChild: LiveElapsedText(
                  isRunning: false,
                  finalElapsedMs: summary.totalTimeMs,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SessionStatCard(
                watermarkIcon: StreakFlameIcon(
                  isLit: summary.bestStreak > 3,
                  size: 96,
                ),
                label: strings.bestStreakLabel,
                value: '${summary.bestStreak}',
              ),
              const SizedBox(height: AppSpacing.lg),
              if (summary.categoryBreakdowns.isNotEmpty) ...[
                OutcomeBreakdownCard(
                  title: strings.byCategoryTitle,
                  buckets: summary.categoryBreakdowns,
                  correctLabel: strings.correctLabel,
                  skippedLabel: strings.skippedLabel,
                  incorrectLabel: strings.incorrectLabel,
                  correctColor: _correctGreen,
                  skippedColor: _skippedGray,
                  incorrectColor: _wrongRed,
                ),
                const SizedBox(height: AppSpacing.md),
              ],
              if (summary.difficultyBreakdowns.isNotEmpty)
                OutcomeBreakdownCard(
                  title: strings.byDifficultyTitle,
                  buckets: summary.difficultyBreakdowns,
                  correctLabel: strings.correctLabel,
                  skippedLabel: strings.skippedLabel,
                  incorrectLabel: strings.incorrectLabel,
                  correctColor: _correctGreen,
                  skippedColor: _skippedGray,
                  incorrectColor: _wrongRed,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

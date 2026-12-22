import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/quiz_session_controller.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/session_metadata_chip.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/session_progress_bar.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/streak_flame_icon.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/ui/live_elapsed_text.dart';
import 'package:provider/provider.dart';

class QuizSessionHeader extends StatelessWidget {
  const QuizSessionHeader({super.key, this.initialElapsedMs});

  final int? initialElapsedMs;

  @override
  Widget build(BuildContext context) {
    final progress = context.select<QuizSessionController, double>(
      (c) => c.progress,
    );
    final correctCount = context.select<QuizSessionController, int>(
      (c) => c.correctCount,
    );
    final incorrectCount = context.select<QuizSessionController, int>(
      (c) => c.incorrectCount,
    );
    final currentStreak = context.select<QuizSessionController, int>(
      (c) => c.currentStreak,
    );
    final isTimerRunning = context.select<QuizSessionController, bool>(
      (c) => c.isTimerRunning,
    );
    final finalElapsedMs = context.select<QuizSessionController, int?>(
      (c) => c.finalElapsedMs,
    );

    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasFireStreak = currentStreak > 3;
    final scoredCount = correctCount + incorrectCount;
    final accuracyPercent = scoredCount == 0
        ? 0
        : ((correctCount / scoredCount) * 100).round();

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppPadding.all,
        vertical: AppSpacing.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SessionProgressBar(progress: progress),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: [
                SessionMetadataChip(
                  icon: Icon(
                    Icons.track_changes_outlined,
                    size: 16,
                    color: colorScheme.primary,
                  ),
                  label:
                      '${t.learn.quizSession.accuracyChip(correct: correctCount, answered: scoredCount)} ($accuracyPercent%)',
                ),
                SessionMetadataChip(
                  highlighted: hasFireStreak,
                  icon: StreakFlameIcon(isLit: hasFireStreak, size: 16),
                  label: '$currentStreak',
                ),
                SessionMetadataChip(
                  icon: Icon(
                    Icons.timer_outlined,
                    size: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  child: LiveElapsedText(
                    isRunning: isTimerRunning,
                    initialElapsedMs: initialElapsedMs ?? 0,
                    finalElapsedMs: finalElapsedMs,
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

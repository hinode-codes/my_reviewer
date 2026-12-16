import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/learn_main_controller.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_db_constants.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_activity.dart';
import 'package:my_reviewer/src/features/learn/models/streak_calculator.dart';
import 'package:my_reviewer/src/features/settings/controllers/settings_controller.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';

class DailyProgressCard extends StatelessWidget {
  const DailyProgressCard({super.key});

  @override
  Widget build(BuildContext context) {
    final dailyGoal = context.select<SettingsController, int>(
      (c) => c.dailyGoal,
    );
    final today = context.select<LearnMainController, DailyQuizActivity>(
      (c) => c.todayActivity,
    );
    final recentDays = context
        .select<LearnMainController, List<DailyQuizActivity>>(
          (c) => c.recentDays,
        );
    final streak = context.select<LearnMainController, StreakSummary>(
      (c) => c.streak,
    );

    final progress = dailyGoal <= 0
        ? 0.0
        : (today.answered / dailyGoal).clamp(0.0, 1.0);
    final goalMet = today.answered >= dailyGoal;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final strings = t.learn.main.progress;

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(AppPadding.all),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SizedBox(
                  width: 64,
                  height: 64,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 8,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                        color: goalMet
                            ? colorScheme.tertiary
                            : colorScheme.primary,
                      ),
                      Text(
                        '${today.answered}/$dailyGoal',
                        style: textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goalMet ? strings.goalCompleted : strings.todayGoal,
                        style: textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        strings.answeredSummary(
                          answered: today.answered,
                          goal: dailyGoal,
                        ),
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                _StreakBadge(streak: streak),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: List.generate(recentDays.length, (index) {
                final day = recentDays[index];
                return Expanded(
                  child: _DayMiniRing(
                    activity: day,
                    dailyGoal: dailyGoal,
                    isToday: day.day == today.day,
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakBadge extends StatelessWidget {
  const _StreakBadge({required this.streak});

  final StreakSummary streak;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final active = streak.currentStreak > 0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: active
            ? colorScheme.tertiaryContainer
            : colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department_rounded,
            size: 20,
            color: active
                ? colorScheme.onTertiaryContainer
                : colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            '${streak.currentStreak}',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: active
                  ? colorScheme.onTertiaryContainer
                  : colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _DayMiniRing extends StatelessWidget {
  const _DayMiniRing({
    required this.activity,
    required this.dailyGoal,
    required this.isToday,
  });

  final DailyQuizActivity activity;
  final int dailyGoal;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    // Past days' rings use today's goal.
    final progress = dailyGoal <= 0
        ? 0.0
        : (activity.answered / dailyGoal).clamp(0.0, 1.0);
    final weekdayIndex = QuizDay.parse(activity.day)
        .weekday; // 1 = Mon .. 7 = Sun
    final weekdayLabels = t.learn.main.progress.weekdays;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            value: progress,
            strokeWidth: 4,
            backgroundColor: colorScheme.surfaceContainerHighest,
            color: progress >= 1.0 ? colorScheme.tertiary : colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          weekdayLabels[weekdayIndex - 1],
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
            color: isToday ? colorScheme.primary : colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

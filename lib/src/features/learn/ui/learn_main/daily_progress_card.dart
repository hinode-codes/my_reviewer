import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/controllers/learn_main_controller.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_db_constants.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_activity.dart';
import 'package:my_reviewer/src/features/learn/models/streak_calculator.dart';
import 'package:my_reviewer/src/features/learn/ui/learn_main/monthly_streak_calendar_sheet.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/streak_fire_ring.dart';
import 'package:my_reviewer/src/features/learn/ui/shared/streak_flame_icon.dart';
import 'package:my_reviewer/src/features/learn/utils/streak_calculator.dart';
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
    final controllerDailyGoal = context.select<LearnMainController, int>(
      (c) => c.dailyGoal,
    );
    final today = context.select<LearnMainController, DailyQuizActivity>(
      (c) => c.todayActivity,
    );
    final recentDays = context
        .select<LearnMainController, List<DailyQuizActivity>>(
          (c) => c.recentDays,
        );
    final storedStreak = context.select<LearnMainController, StreakSummary>(
      (c) => c.streak,
    );

    if (controllerDailyGoal != dailyGoal) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          context.read<LearnMainController>().syncDailyGoal(dailyGoal);
        }
      });
    }

    final effectiveStreak = controllerDailyGoal == dailyGoal
        ? storedStreak
        : StreakCalculator.calculateFromActivities(
            recentDays,
            dailyGoal: dailyGoal,
            today: today.day,
          );

    final progress = dailyGoal <= 0
        ? 0.0
        : (today.answered / dailyGoal).clamp(0.0, 1.0);
    final goalMet = dailyGoal > 0 && today.answered >= dailyGoal;
    final isFireLit = goalMet && effectiveStreak.currentStreak > 0;
    final remaining = dailyGoal <= 0
        ? 0
        : (dailyGoal - today.answered).clamp(0, dailyGoal);

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final strings = t.learn.main.progress;

    final statusSubtitle = goalMet
        ? (isFireLit ? strings.goalCompleteStreakLit : strings.goalCompleted)
        : (effectiveStreak.currentStreak > 0
              ? strings.remainingToIgniteStreak(count: remaining)
              : strings.remainingToStartStreak(count: remaining));

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              children: [
                StreakFireRing(
                  progress: progress,
                  hasActiveStreak: isFireLit,
                  size: 64,
                  strokeWidth: 4,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${today.answered}/$dailyGoal',
                      style: textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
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
                        statusSubtitle,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _StreakBadge(streak: effectiveStreak, isLit: isFireLit),
                    if (effectiveStreak.bestStreak > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        strings.bestStreak(days: effectiveStreak.bestStreak),
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: List.generate(recentDays.length, (index) {
                final day = recentDays[index];
                return Expanded(
                  child: _DayMiniRing(
                    activity: day,
                    dailyGoal: dailyGoal,
                    isToday: day.day == today.day,
                    onTap: () => unawaited(
                      MonthlyStreakCalendarSheet.show(
                        context,
                        initialSelectedDay: day.day,
                      ),
                    ),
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
  const _StreakBadge({required this.streak, required this.isLit});

  final StreakSummary streak;
  final bool isLit;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isLit
            ? colorScheme.tertiaryContainer
            : colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          StreakFlameIcon(isLit: isLit, size: 24),
          const SizedBox(width: 4),
          Text(
            '${streak.currentStreak}',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: isLit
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
    this.onTap,
  });

  final DailyQuizActivity activity;
  final int dailyGoal;
  final bool isToday;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final progress = dailyGoal <= 0
        ? 0.0
        : (activity.answered / dailyGoal).clamp(0.0, 1.0);
    final goalMet = dailyGoal > 0 && activity.answered >= dailyGoal;
    final parsed = QuizDay.parse(activity.day);
    final weekdayIndex = parsed.weekday; // 1 = Mon .. 7 = Sun
    final weekdayLabels = t.learn.main.progress.weekdays;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StreakFireRing(
              progress: progress,
              hasActiveStreak: goalMet,
              size: 32,
              strokeWidth: 2,
              innerPadding: 4,
              child: Text(
                '${parsed.day}',
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 12,
                  fontWeight: goalMet || isToday
                      ? FontWeight.w700
                      : FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              weekdayLabels[weekdayIndex - 1],
              style: textTheme.labelSmall?.copyWith(
                fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                color: isToday
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

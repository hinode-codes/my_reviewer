import 'package:my_reviewer/src/features/learn/db/quiz_db_constants.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_activity.dart';
import 'package:my_reviewer/src/features/learn/models/streak_calculator.dart';

abstract final class StreakCalculator {
  /// Calculates streaks strictly from days where [dailyGoal] was reached.
  static StreakSummary calculateFromActivities(
    Iterable<DailyQuizActivity> activities, {
    required int dailyGoal,
    String? today,
  }) {
    if (dailyGoal <= 0) {
      return StreakSummary.empty;
    }

    final qualifiedDays = [
      for (final activity in activities)
        if (activity.answered >= dailyGoal) activity.day,
    ];

    return calculate(qualifiedDays, today: today);
  }

  /// Calculates current and all-time best streaks from `yyyy-MM-dd` goal-met
  /// days (newest first).
  static StreakSummary calculate(
    List<String> qualifiedDaysDesc, {
    String? today,
  }) {
    if (qualifiedDaysDesc.isEmpty) {
      return StreakSummary.empty;
    }

    final resolvedToday = today ?? QuizDay.today();
    final yesterday = QuizDay.addDays(resolvedToday, -1);

    // Ignore any future-dated entries, deduplicate, and sort newest first.
    final uniqueDesc = [
      for (final day in qualifiedDaysDesc.toSet())
        if (day.compareTo(resolvedToday) <= 0) day,
    ]..sort((a, b) => b.compareTo(a));

    if (uniqueDesc.isEmpty) {
      return StreakSummary.empty;
    }

    final goalMetToday = uniqueDesc.first == resolvedToday;

    // Best streak across all recorded history.
    var bestStreak = 1;
    var run = 1;
    for (var i = 1; i < uniqueDesc.length; i++) {
      final expectedPrev = QuizDay.addDays(uniqueDesc[i - 1], -1);
      if (uniqueDesc[i] == expectedPrev) {
        run++;
        if (run > bestStreak) bestStreak = run;
      } else {
        run = 1;
      }
    }

    // Current streak stays alive if the latest goal-met day is today or yesterday.
    final latest = uniqueDesc.first;
    if (latest != resolvedToday && latest != yesterday) {
      return StreakSummary(
        currentStreak: 0,
        bestStreak: bestStreak,
        practisedToday: false,
      );
    }

    var currentStreak = 1;
    for (var i = 1; i < uniqueDesc.length; i++) {
      final expectedPrev = QuizDay.addDays(uniqueDesc[i - 1], -1);
      if (uniqueDesc[i] == expectedPrev) {
        currentStreak++;
      } else {
        break;
      }
    }

    return StreakSummary(
      currentStreak: currentStreak,
      bestStreak: bestStreak,
      practisedToday: goalMetToday,
    );
  }
}

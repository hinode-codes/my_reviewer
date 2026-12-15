// utils/streak_calculator.dart
import 'dart:math' as math;

import 'package:my_reviewer/src/features/learn/db/quiz_db_constants.dart';

typedef StreakSummary = ({int current, int longest});

abstract final class StreakCalculator {
  /// [activeDays] are `yyyy-MM-dd`, any order. The current streak stays
  /// alive through today until the day ends: it counts if the last active
  /// day is today or yesterday.
  static StreakSummary compute(
    Iterable<String> activeDays, {
    required String today,
  }) {
    final days = {for (final d in activeDays) QuizDay.parse(d)}.toList()
      ..sort();

    if (days.isEmpty) {
      return (current: 0, longest: 0);
    }

    var run = 1;
    var longest = 1;
    for (var i = 1; i < days.length; i++) {
      run = days[i].difference(days[i - 1]) == const Duration(days: 1)
          ? run + 1
          : 1;
      longest = math.max(longest, run);
    }

    // `run` now ends at the last active day.
    final daysSinceActive = QuizDay.parse(today).difference(days.last).inDays;
    final isAlive = daysSinceActive <= 1;

    return (current: isAlive ? run : 0, longest: longest);
  }
}

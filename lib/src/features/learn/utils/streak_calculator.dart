import "package:my_reviewer/src/features/learn/db/quiz_db_constants.dart";
import "package:my_reviewer/src/features/learn/models/streak_calculator.dart";

abstract final class StreakCalculator {
  /// Calculates current and all-time best streaks from `yyyy-MM-dd` active
  /// days (newest first, as returned by [QuizActivityRepository.watchActiveDays]).
  static StreakSummary calculate(List<String> activeDaysDesc, {String? today}) {
    if (activeDaysDesc.isEmpty) {
      return StreakSummary.empty;
    }

    final resolvedToday = today ?? QuizDay.today();
    final yesterday = QuizDay.addDays(resolvedToday, -1);

    // Deduplicate and sort descending in case caller passes unsorted input.
    final uniqueDesc = activeDaysDesc.toSet().toList()
      ..sort((a, b) => b.compareTo(a));

    final practisedToday = uniqueDesc.first == resolvedToday;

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

    // Current streak is alive if the latest active day is today or yesterday.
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
      practisedToday: practisedToday,
    );
  }
}

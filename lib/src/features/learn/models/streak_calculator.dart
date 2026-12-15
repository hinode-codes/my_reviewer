class StreakSummary {
  const StreakSummary({
    required this.currentStreak,
    required this.bestStreak,
    required this.practisedToday,
  });

  static const empty = StreakSummary(
    currentStreak: 0,
    bestStreak: 0,
    practisedToday: false,
  );

  final int currentStreak;
  final int bestStreak;
  final bool practisedToday;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StreakSummary &&
          runtimeType == other.runtimeType &&
          currentStreak == other.currentStreak &&
          bestStreak == other.bestStreak &&
          practisedToday == other.practisedToday;

  @override
  int get hashCode => Object.hash(currentStreak, bestStreak, practisedToday);
}
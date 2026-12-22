import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/learn/models/stats/quiz_stats_shared_models.dart';

/// Shared summary metrics computed across a newest-first list of completed
/// quiz attempts (used by GlobalQuizStats, DeckQuizStats, and AttemptQuizStats).
@immutable
class AttemptScoreAggregate {
  const AttemptScoreAggregate({
    required this.totalCorrect,
    required this.totalIncorrect,
    required this.totalSkipped,
    required this.totalTimeMs,
    required this.totalQuestions,
    required this.scoredAttemptCount,
    required this.averageAccuracy,
    required this.stdDevAccuracy,
    required this.highestAccuracy,
    required this.lowestAccuracy,
    required this.recentTrendDelta,
    required this.latestVsAverageDelta,
    required this.firstToLatestDelta,
  });

  static const empty = AttemptScoreAggregate(
    totalCorrect: 0,
    totalIncorrect: 0,
    totalSkipped: 0,
    totalTimeMs: 0,
    totalQuestions: 0,
    scoredAttemptCount: 0,
    averageAccuracy: 0,
    stdDevAccuracy: 0,
    highestAccuracy: 0,
    lowestAccuracy: 0,
    recentTrendDelta: null,
    latestVsAverageDelta: null,
    firstToLatestDelta: null,
  );

  final int totalCorrect;
  final int totalIncorrect;
  final int totalSkipped;
  final int totalTimeMs;
  final int totalQuestions;

  /// Number of attempts with at least one scored item (correct + incorrect > 0).
  final int scoredAttemptCount;
  final int averageAccuracy;
  final int stdDevAccuracy;
  final int highestAccuracy;
  final int lowestAccuracy;

  /// Mean of latest up-to-window scored attempts minus overall mean (null if < 2).
  final int? recentTrendDelta;

  /// Latest scored attempt accuracy minus overall mean (null if < 2).
  final int? latestVsAverageDelta;

  /// Latest scored attempt accuracy minus oldest scored attempt (null if < 2).
  final int? firstToLatestDelta;
}

abstract final class QuizMathStats {
  static const int defaultTrendWindowSize = 5;
  static const int defaultChartPointLimit = 10;

  /// Zero-safe accuracy ratio in `[0.0, 1.0]`.
  static double accuracyRatio(int correct, int scoredCount) =>
      scoredCount <= 0 ? 0.0 : correct / scoredCount;

  /// Zero-safe accuracy percentage in `[0.0, 100.0]`.
  static double accuracyPercent(int correct, int scoredCount) =>
      accuracyRatio(correct, scoredCount) * 100;

  static int averagePaceMs(int totalTimeMs, int totalQuestions) {
    if (totalQuestions <= 0 || totalTimeMs <= 0) return 0;
    return (totalTimeMs / totalQuestions).round();
  }

  /// Aggregates totals and accuracy distribution from [attemptsNewestFirst].
  /// Skipped-only attempts (`scoredCount == 0`) contribute to totals and pace
  /// but are excluded from accuracy averages, min/max, std dev, and deltas.
  static AttemptScoreAggregate aggregateAttempts(
    List<CompletedQuizAttemptRecord> attemptsNewestFirst, {
    int trendWindowSize = defaultTrendWindowSize,
  }) {
    if (attemptsNewestFirst.isEmpty) {
      return AttemptScoreAggregate.empty;
    }

    var totalCorrect = 0;
    var totalIncorrect = 0;
    var totalSkipped = 0;
    var totalTimeMs = 0;
    var totalQuestions = 0;
    final scores = <double>[];

    for (final attempt in attemptsNewestFirst) {
      totalCorrect += attempt.correctCount;
      totalIncorrect += attempt.incorrectCount;
      totalSkipped += attempt.skippedCount;
      totalTimeMs += attempt.timeMs;
      totalQuestions += attempt.questionCount;

      if (attempt.scoredCount > 0) {
        scores.add(attempt.accuracyPercent);
      }
    }

    final avg = mean(scores);
    final sd = standardDeviation(scores, knownMean: avg);
    final highest = scores.isEmpty ? 0 : scores.reduce(math.max).round();
    final lowest = scores.isEmpty ? 0 : scores.reduce(math.min).round();

    int? recentTrendDelta;
    int? latestVsAverageDelta;
    int? firstToLatestDelta;
    if (scores.length >= 2) {
      final recentWindow = scores
          .take(trendWindowSize)
          .toList(growable: false);
      recentTrendDelta = (mean(recentWindow) - avg).round();
      latestVsAverageDelta = (scores.first - avg).round();
      firstToLatestDelta = (scores.first - scores.last).round();
    }

    return AttemptScoreAggregate(
      totalCorrect: totalCorrect,
      totalIncorrect: totalIncorrect,
      totalSkipped: totalSkipped,
      totalTimeMs: totalTimeMs,
      totalQuestions: totalQuestions,
      scoredAttemptCount: scores.length,
      averageAccuracy: avg.round(),
      stdDevAccuracy: sd.round(),
      highestAccuracy: highest,
      lowestAccuracy: lowest,
      recentTrendDelta: recentTrendDelta,
      latestVsAverageDelta: latestVsAverageDelta,
      firstToLatestDelta: firstToLatestDelta,
    );
  }

  /// Takes up to [limit] newest attempts and returns them oldest -> newest.
  static List<CompletedQuizAttemptRecord> recentChronological(
    List<CompletedQuizAttemptRecord> attemptsNewestFirst, {
    int limit = defaultChartPointLimit,
  }) => attemptsNewestFirst
      .take(limit)
      .toList(growable: false)
      .reversed
      .toList(growable: false);

  static double mean(List<double> values) {
    if (values.isEmpty) return 0;
    var sum = 0.0;
    for (final v in values) {
      sum += v;
    }
    return sum / values.length;
  }

  static double standardDeviation(List<double> values, {double? knownMean}) {
    if (values.length < 2) return 0;
    final avg = knownMean ?? mean(values);
    var squaredDiffSum = 0.0;
    for (final v in values) {
      final diff = v - avg;
      squaredDiffSum += diff * diff;
    }
    return math.sqrt(squaredDiffSum / values.length);
  }

  static String formatPaceSeconds(int msPerQuestion) {
    final seconds = (msPerQuestion / 1000).round();
    if (seconds < 60) return '${seconds}s';
    final minutes = seconds ~/ 60;
    final rem = seconds % 60;
    return rem == 0 ? '${minutes}m' : '${minutes}m ${rem}s';
  }

  static String formatAttemptTimestamp(
    DateTime dateTime, {
    required String todayLabel,
    required String yesterdayLabel,
    required List<String> shortMonths,
    DateTime? now,
  }) {
    final local = dateTime.toLocal();
    final ref = (now ?? DateTime.now()).toLocal();
    final todayDate = DateTime(ref.year, ref.month, ref.day);
    final attemptDate = DateTime(local.year, local.month, local.day);
    final diffDays = todayDate.difference(attemptDate).inDays;

    final hour24 = local.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = local.minute.toString().padLeft(2, '0');
    final timePart = '$hour12:$minute $period';

    if (diffDays == 0) return '$todayLabel, $timePart';
    if (diffDays == 1) return '$yesterdayLabel, $timePart';

    final month = shortMonths[local.month - 1];
    final yearPart = local.year == ref.year ? '' : ', ${local.year}';
    return '$month ${local.day}$yearPart • $timePart';
  }

  static String formatDurationCompact(int totalMs) {
    final totalSeconds = (totalMs / 1000).round();
    if (totalSeconds < 60) return '${totalSeconds}s';
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    if (minutes < 60) {
      return seconds == 0 ? '${minutes}m' : '${minutes}m ${seconds}s';
    }
    final hours = minutes ~/ 60;
    final remMinutes = minutes % 60;
    return remMinutes == 0 ? '${hours}h' : '${hours}h ${remMinutes}m';
  }
}

enum ScoreConsistency {
  notEnoughData,
  verySteady,
  fairlySteady,
  upAndDown;

  static ScoreConsistency fromStdDev({
    required int attemptCount,
    required int stdDevPercent,
  }) {
    if (attemptCount < 2) return ScoreConsistency.notEnoughData;
    if (stdDevPercent <= 8) return ScoreConsistency.verySteady;
    if (stdDevPercent <= 15) return ScoreConsistency.fairlySteady;
    return ScoreConsistency.upAndDown;
  }
}

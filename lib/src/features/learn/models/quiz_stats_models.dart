import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_activity.dart';

@immutable
class CompletedQuizAttemptRecord {
  const CompletedQuizAttemptRecord({
    required this.attemptId,
    required this.deckId,
    required this.deckName,
    required this.startedAt,
    required this.finishedAt,
    required this.correctCount,
    required this.incorrectCount,
    required this.skippedCount,
    required this.timeMs,
  });

  final String attemptId;
  final String? deckId;
  final String? deckName;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final int correctCount;
  final int incorrectCount;
  final int skippedCount;
  final int timeMs;

  DateTime get completedAt => finishedAt ?? startedAt;

  int get totalQuestions => correctCount + incorrectCount + skippedCount;

  /// Accuracy across all items in the attempt (0..100).
  double get accuracyPercent =>
      totalQuestions == 0 ? 0 : (correctCount / totalQuestions) * 100;

  int get roundedAccuracy => accuracyPercent.round();
}

@immutable
class DeckQuizStatsSummary {
  const DeckQuizStatsSummary({
    required this.deckId,
    required this.deckName,
    required this.attemptCount,
    required this.averageAccuracy,
    required this.highestAccuracy,
    required this.lowestAccuracy,
    required this.stdDevAccuracy,
    required this.recentDeltaPercent,
    required this.lastAttemptAt,
  });

  final String? deckId;
  final String? deckName;
  final int attemptCount;
  final int averageAccuracy;
  final int highestAccuracy;
  final int lowestAccuracy;
  final int stdDevAccuracy;

  /// Latest attempt accuracy minus overall deck average (null if < 2 attempts).
  final int? recentDeltaPercent;
  final DateTime? lastAttemptAt;

  bool get hasAttempts => attemptCount > 0;
  bool get canOpenDetails => hasAttempts && deckId != null;
}

@immutable
class GlobalQuizStats {
  const GlobalQuizStats({
    required this.totalAttempts,
    required this.totalCorrect,
    required this.totalIncorrect,
    required this.totalSkipped,
    required this.totalTimeMs,
    required this.averageAccuracy,
    required this.stdDevAccuracy,
    required this.highestAccuracy,
    required this.lowestAccuracy,
    required this.recentTrendDelta,
    required this.recentAttemptsChronological,
    required this.strongestCategory,
    required this.weakestCategory,
    required this.deckSummaries,
  });

  static const empty = GlobalQuizStats(
    totalAttempts: 0,
    totalCorrect: 0,
    totalIncorrect: 0,
    totalSkipped: 0,
    totalTimeMs: 0,
    averageAccuracy: 0,
    stdDevAccuracy: 0,
    highestAccuracy: 0,
    lowestAccuracy: 0,
    recentTrendDelta: null,
    recentAttemptsChronological: [],
    strongestCategory: null,
    weakestCategory: null,
    deckSummaries: [],
  );

  final int totalAttempts;
  final int totalCorrect;
  final int totalIncorrect;
  final int totalSkipped;
  final int totalTimeMs;
  final int averageAccuracy;
  final int stdDevAccuracy;
  final int highestAccuracy;
  final int lowestAccuracy;

  /// Mean of the latest up-to-5 attempts minus all-time mean (null if < 2).
  final int? recentTrendDelta;

  /// Up to 10 most recent completed quiz attempts, ordered oldest -> newest.
  final List<CompletedQuizAttemptRecord> recentAttemptsChronological;

  final CategoryPerformance? strongestCategory;
  final CategoryPerformance? weakestCategory;
  final List<DeckQuizStatsSummary> deckSummaries;

  bool get isEmpty => totalAttempts == 0;

  static const int _trendWindowSize = 5;
  static const int _chartPointLimit = 10;
  static const int _minCategoryAnswers = 3;
  static const String _deletedDeckGroupKey = '__deleted_deck__';

  static GlobalQuizStats compute({
    required List<CompletedQuizAttemptRecord> attemptsNewestFirst,
    required Map<String, String> activeDeckNamesById,
    required List<CategoryPerformance> categoryAccuracies,
  }) {
    if (attemptsNewestFirst.isEmpty && activeDeckNamesById.isEmpty) {
      return empty;
    }

    var totalCorrect = 0;
    var totalIncorrect = 0;
    var totalSkipped = 0;
    var totalTimeMs = 0;
    final scores = <double>[];
    final byDeck = <String, List<CompletedQuizAttemptRecord>>{};

    for (final attempt in attemptsNewestFirst) {
      totalCorrect += attempt.correctCount;
      totalIncorrect += attempt.incorrectCount;
      totalSkipped += attempt.skippedCount;
      totalTimeMs += attempt.timeMs;
      scores.add(attempt.accuracyPercent);
      final groupKey = attempt.deckId ?? _deletedDeckGroupKey;
      (byDeck[groupKey] ??= []).add(attempt);
    }

    final mean = QuizMathStats.mean(scores);
    final sd = QuizMathStats.standardDeviation(scores, knownMean: mean);
    final highest = scores.isEmpty ? 0 : scores.reduce(math.max).round();
    final lowest = scores.isEmpty ? 0 : scores.reduce(math.min).round();

    int? recentTrendDelta;
    if (scores.length >= 2) {
      final recentWindow = scores
          .take(_trendWindowSize)
          .toList(growable: false);
      final recentMean = QuizMathStats.mean(recentWindow);
      recentTrendDelta = (recentMean - mean).round();
    }

    final recentChartAttempts = attemptsNewestFirst
        .take(_chartPointLimit)
        .toList(growable: false)
        .reversed
        .toList(growable: false);

    // Category highlights (require at least 3 graded answers).
    CategoryPerformance? strongest;
    CategoryPerformance? weakest;
    var bestCatAcc = -1.0;
    var worstCatAcc = 2.0;

    for (final cat in categoryAccuracies) {
      if (cat.answered < _minCategoryAnswers) continue;
      final acc = cat.correct / cat.answered;
      if (acc > bestCatAcc) {
        bestCatAcc = acc;
        strongest = cat;
      }
      if (acc < worstCatAcc) {
        worstCatAcc = acc;
        weakest = cat;
      }
    }
    if (strongest != null &&
        weakest != null &&
        (strongest.categoryId == weakest.categoryId ||
            (bestCatAcc - worstCatAcc).abs() < 1e-9)) {
      strongest = null;
      weakest = null;
    }
    final allGroupKeys = <String>{...activeDeckNamesById.keys, ...byDeck.keys};

    final deckSummaries = <DeckQuizStatsSummary>[];
    for (final groupKey in allGroupKeys) {
      final isDeletedDeck = groupKey == _deletedDeckGroupKey;
      final actualDeckId = isDeletedDeck ? null : groupKey;
      final deckAttempts = byDeck[groupKey] ?? const [];
      final resolvedName = isDeletedDeck
          ? null
          : (activeDeckNamesById[groupKey] ??
                (deckAttempts.isNotEmpty ? deckAttempts.first.deckName : null));

      if (deckAttempts.isEmpty) {
        deckSummaries.add(
          DeckQuizStatsSummary(
            deckId: actualDeckId,
            deckName: resolvedName,
            attemptCount: 0,
            averageAccuracy: 0,
            highestAccuracy: 0,
            lowestAccuracy: 0,
            stdDevAccuracy: 0,
            recentDeltaPercent: null,
            lastAttemptAt: null,
          ),
        );
        continue;
      }

      final deckScores = [for (final a in deckAttempts) a.accuracyPercent];
      final deckMean = QuizMathStats.mean(deckScores);
      final deckSd = QuizMathStats.standardDeviation(
        deckScores,
        knownMean: deckMean,
      );
      final deckHigh = deckScores.reduce(math.max).round();
      final deckLow = deckScores.reduce(math.min).round();
      final deckDelta = deckScores.length >= 2
          ? (deckScores.first - deckMean).round()
          : null;

      deckSummaries.add(
        DeckQuizStatsSummary(
          deckId: actualDeckId,
          deckName: resolvedName,
          attemptCount: deckAttempts.length,
          averageAccuracy: deckMean.round(),
          highestAccuracy: deckHigh,
          lowestAccuracy: deckLow,
          stdDevAccuracy: deckSd.round(),
          recentDeltaPercent: deckDelta,
          lastAttemptAt: deckAttempts.first.completedAt,
        ),
      );
    }

    // Sort decks with recent attempts first, then unattempted decks alphabetically.
    deckSummaries.sort((a, b) {
      if (a.hasAttempts != b.hasAttempts) {
        return a.hasAttempts ? -1 : 1;
      }
      if (a.lastAttemptAt != null && b.lastAttemptAt != null) {
        return b.lastAttemptAt!.compareTo(a.lastAttemptAt!);
      }
      return (a.deckName ?? '').compareTo(b.deckName ?? '');
    });

    return GlobalQuizStats(
      totalAttempts: attemptsNewestFirst.length,
      totalCorrect: totalCorrect,
      totalIncorrect: totalIncorrect,
      totalSkipped: totalSkipped,
      totalTimeMs: totalTimeMs,
      averageAccuracy: mean.round(),
      stdDevAccuracy: sd.round(),
      highestAccuracy: highest,
      lowestAccuracy: lowest,
      recentTrendDelta: recentTrendDelta,
      recentAttemptsChronological: recentChartAttempts,
      strongestCategory: strongest,
      weakestCategory: weakest,
      deckSummaries: List.unmodifiable(deckSummaries),
    );
  }
}

abstract final class QuizMathStats {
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

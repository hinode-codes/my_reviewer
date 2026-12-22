import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_activity.dart';
import 'package:my_reviewer/src/features/learn/models/stats/quiz_math_stats.dart';
import 'package:my_reviewer/src/features/learn/models/stats/quiz_stats_shared_models.dart';

@immutable
class DeckQuizStatsSummary {
  const DeckQuizStatsSummary({
    required this.deckId,
    required this.deckName,
    required this.attemptCount,
    required this.totalCorrect,
    required this.totalIncorrect,
    required this.totalSkipped,
    required this.totalTimeMs,
    required this.averageAccuracy,
    required this.highestAccuracy,
    required this.lowestAccuracy,
    required this.stdDevAccuracy,
    required this.recentDeltaPercent,
    required this.recentTrendDelta,
    required this.lastAttemptAt,
    required this.totalQuestions,
  });

  static const String deletedDeckKey = '__deleted_deck__';

  String get groupKey => deckId ?? deletedDeckKey;
  final String? deckId;
  final String? deckName;
  final int attemptCount;
  final int totalCorrect;
  final int totalIncorrect;
  final int totalSkipped;
  final int totalTimeMs;
  final int averageAccuracy;
  final int highestAccuracy;
  final int lowestAccuracy;
  final int stdDevAccuracy;
  final int totalQuestions;

  /// Latest attempt accuracy minus overall deck average (null if < 2 scored).
  final int? recentDeltaPercent;

  /// Mean of latest up-to-5 scored attempts minus deck average (null if < 2).
  final int? recentTrendDelta;
  final DateTime? lastAttemptAt;

  int get scoredCount => totalCorrect + totalIncorrect;
  int get totalItems => totalCorrect + totalIncorrect + totalSkipped;

  int get avgTimePerQuestionMs =>
      QuizMathStats.averagePaceMs(totalTimeMs, totalQuestions);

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
    required this.totalQuestions,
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
    totalQuestions: 0,
  );

  final int totalAttempts;
  final int totalCorrect;
  final int totalIncorrect;
  final int totalSkipped;
  final int totalTimeMs;
  final int totalQuestions;
  final int averageAccuracy;
  final int stdDevAccuracy;
  final int highestAccuracy;
  final int lowestAccuracy;

  /// Mean of the latest up-to-5 scored attempts minus all-time mean (null if < 2).
  final int? recentTrendDelta;

  /// Up to 10 most recent completed quiz attempts, ordered oldest -> newest.
  final List<CompletedQuizAttemptRecord> recentAttemptsChronological;

  final CategoryPerformance? strongestCategory;
  final CategoryPerformance? weakestCategory;
  final List<DeckQuizStatsSummary> deckSummaries;

  int get scoredCount => totalCorrect + totalIncorrect;
  int get totalItems => totalCorrect + totalIncorrect + totalSkipped;
  bool get isEmpty => totalAttempts == 0;

  static const int _minCategoryAnswers = 3;
  static const String _deletedDeckGroupKey =
      DeckQuizStatsSummary.deletedDeckKey;

  static GlobalQuizStats compute({
    required List<CompletedQuizAttemptRecord> attemptsNewestFirst,
    required Map<String, String> activeDeckNamesById,
    required List<CategoryPerformance> categoryAccuracies,
  }) {
    if (attemptsNewestFirst.isEmpty && activeDeckNamesById.isEmpty) {
      return empty;
    }

    final globalAgg = QuizMathStats.aggregateAttempts(attemptsNewestFirst);
    final byDeck = <String, List<CompletedQuizAttemptRecord>>{};

    for (final attempt in attemptsNewestFirst) {
      final groupKey = attempt.deckId ?? _deletedDeckGroupKey;
      (byDeck[groupKey] ??= []).add(attempt);
    }

    final recentChartAttempts = QuizMathStats.recentChronological(
      attemptsNewestFirst,
    );

    // Category highlights (require at least 3 graded answers).
    CategoryPerformance? strongest;
    CategoryPerformance? weakest;
    var bestCatAcc = -1.0;
    var worstCatAcc = 2.0;

    for (final cat in categoryAccuracies) {
      if (cat.answered < _minCategoryAnswers || cat.scoredCount == 0) continue;
      final acc = cat.accuracy;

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
            totalCorrect: 0,
            totalIncorrect: 0,
            totalSkipped: 0,
            totalTimeMs: 0,
            averageAccuracy: 0,
            highestAccuracy: 0,
            lowestAccuracy: 0,
            stdDevAccuracy: 0,
            recentDeltaPercent: null,
            recentTrendDelta: null,
            lastAttemptAt: null,
            totalQuestions: 0,
          ),
        );
        continue;
      }

      final deckAgg = QuizMathStats.aggregateAttempts(deckAttempts);
      deckSummaries.add(
        DeckQuizStatsSummary(
          deckId: actualDeckId,
          deckName: resolvedName,
          attemptCount: deckAttempts.length,
          totalCorrect: deckAgg.totalCorrect,
          totalIncorrect: deckAgg.totalIncorrect,
          totalSkipped: deckAgg.totalSkipped,
          totalTimeMs: deckAgg.totalTimeMs,
          averageAccuracy: deckAgg.averageAccuracy,
          highestAccuracy: deckAgg.highestAccuracy,
          lowestAccuracy: deckAgg.lowestAccuracy,
          stdDevAccuracy: deckAgg.stdDevAccuracy,
          recentDeltaPercent: deckAgg.latestVsAverageDelta,
          recentTrendDelta: deckAgg.recentTrendDelta,
          lastAttemptAt: deckAttempts.first.completedAt,
          totalQuestions: deckAgg.totalQuestions,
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
      totalCorrect: globalAgg.totalCorrect,
      totalIncorrect: globalAgg.totalIncorrect,
      totalSkipped: globalAgg.totalSkipped,
      totalTimeMs: globalAgg.totalTimeMs,
      averageAccuracy: globalAgg.averageAccuracy,
      stdDevAccuracy: globalAgg.stdDevAccuracy,
      highestAccuracy: globalAgg.highestAccuracy,
      lowestAccuracy: globalAgg.lowestAccuracy,
      recentTrendDelta: globalAgg.recentTrendDelta,
      recentAttemptsChronological: recentChartAttempts,
      strongestCategory: strongest,
      weakestCategory: weakest,
      deckSummaries: List.unmodifiable(deckSummaries),
      totalQuestions: globalAgg.totalQuestions,
    );
  }
}

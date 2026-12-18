import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_activity.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';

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

  /// Latest attempt accuracy minus overall deck average (null if < 2 attempts).
  final int? recentDeltaPercent;

  /// Mean of latest up-to-5 attempts minus overall deck average (null if < 2).
  final int? recentTrendDelta;
  final DateTime? lastAttemptAt;

  int get totalQuestions => totalCorrect + totalIncorrect + totalSkipped;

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
          ),
        );
        continue;
      }

      var deckCorrect = 0;
      var deckIncorrect = 0;
      var deckSkipped = 0;
      var deckTimeMs = 0;
      final deckScores = <double>[];

      for (final attempt in deckAttempts) {
        deckCorrect += attempt.correctCount;
        deckIncorrect += attempt.incorrectCount;
        deckSkipped += attempt.skippedCount;
        deckTimeMs += attempt.timeMs;
        deckScores.add(attempt.accuracyPercent);
      }

      final deckMean = QuizMathStats.mean(deckScores);
      final deckSd = QuizMathStats.standardDeviation(
        deckScores,
        knownMean: deckMean,
      );
      final deckHigh = deckScores.reduce(math.max).round();
      final deckLow = deckScores.reduce(math.min).round();

      int? deckDelta;
      int? deckRecentTrendDelta;
      if (deckScores.length >= 2) {
        deckDelta = (deckScores.first - deckMean).round();
        final recentWindow = deckScores
            .take(_trendWindowSize)
            .toList(growable: false);
        deckRecentTrendDelta = (QuizMathStats.mean(recentWindow) - deckMean)
            .round();
      }

      deckSummaries.add(
        DeckQuizStatsSummary(
          deckId: actualDeckId,
          deckName: resolvedName,
          attemptCount: deckAttempts.length,
          totalCorrect: deckCorrect,
          totalIncorrect: deckIncorrect,
          totalSkipped: deckSkipped,
          totalTimeMs: deckTimeMs,
          averageAccuracy: deckMean.round(),
          highestAccuracy: deckHigh,
          lowestAccuracy: deckLow,
          stdDevAccuracy: deckSd.round(),
          recentDeltaPercent: deckDelta,
          recentTrendDelta: deckRecentTrendDelta,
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
  static int averagePaceMs(int totalTimeMs, int totalQuestions) {
    if (totalQuestions <= 0 || totalTimeMs <= 0) return 0;
    return (totalTimeMs / totalQuestions).round();
  }

  static double mean(List<double> values) {
    if (values.isEmpty) return 0;
    var sum = 0.0;
    for (final v in values) {
      sum += v;
    }
    return sum / values.length;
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

@immutable
class CategoryOutcomeStats {
  const CategoryOutcomeStats({
    required this.categoryId,
    required this.categoryName,
    required this.correct,
    required this.incorrect,
    required this.skipped,
  });

  final String? categoryId;
  final String? categoryName;
  final int correct;
  final int incorrect;
  final int skipped;

  int get total => correct + incorrect + skipped;
  double get accuracy => total == 0 ? 0 : correct / total;
}

@immutable
class DifficultyOutcomeStats {
  const DifficultyOutcomeStats({
    required this.difficulty,
    required this.correct,
    required this.incorrect,
    required this.skipped,
  });

  final QuestionDifficulty difficulty;
  final int correct;
  final int incorrect;
  final int skipped;

  int get total => correct + incorrect + skipped;
}

@immutable
class DeckQuizStats {
  const DeckQuizStats({
    required this.deckId,
    required this.deckName,
    required this.attemptsNewestFirst,
    required this.recentAttemptsChronological,
    required this.totalCorrect,
    required this.totalIncorrect,
    required this.totalSkipped,
    required this.totalTimeMs,
    required this.averageAccuracy,
    required this.stdDevAccuracy,
    required this.highestAccuracy,
    required this.lowestAccuracy,
    required this.recentTrendDelta,
    required this.firstToLatestDelta,
    required this.avgTimePerQuestionMs,
    required this.personalBestAttemptIds,
    required this.categoryBreakdowns,
    required this.difficultyBreakdowns,
  });

  static const empty = DeckQuizStats(
    deckId: '',
    deckName: null,
    attemptsNewestFirst: [],
    recentAttemptsChronological: [],
    totalCorrect: 0,
    totalIncorrect: 0,
    totalSkipped: 0,
    totalTimeMs: 0,
    averageAccuracy: 0,
    stdDevAccuracy: 0,
    highestAccuracy: 0,
    lowestAccuracy: 0,
    recentTrendDelta: null,
    firstToLatestDelta: null,
    avgTimePerQuestionMs: 0,
    personalBestAttemptIds: {},
    categoryBreakdowns: [],
    difficultyBreakdowns: [],
  );

  final String deckId;
  final String? deckName;

  /// Ordered latest -> oldest.
  final List<CompletedQuizAttemptRecord> attemptsNewestFirst;

  /// Up to 10 most recent attempts ordered oldest -> newest for trend chart.
  final List<CompletedQuizAttemptRecord> recentAttemptsChronological;

  final int totalCorrect;
  final int totalIncorrect;
  final int totalSkipped;
  final int totalTimeMs;
  final int averageAccuracy;
  final int stdDevAccuracy;
  final int highestAccuracy;
  final int lowestAccuracy;

  /// Mean of latest up-to-5 attempts minus overall deck average (null if < 2).
  final int? recentTrendDelta;

  /// Latest attempt accuracy minus oldest attempt accuracy (null if < 2).
  final int? firstToLatestDelta;

  final int avgTimePerQuestionMs;

  /// Empty when < 2 attempts or when all scores are identical.
  final Set<String> personalBestAttemptIds;

  final List<CategoryOutcomeStats> categoryBreakdowns;
  final List<DifficultyOutcomeStats> difficultyBreakdowns;

  int get totalAttempts => attemptsNewestFirst.length;
  int get totalQuestions => totalCorrect + totalIncorrect + totalSkipped;
  bool get isEmpty => attemptsNewestFirst.isEmpty;

  /// Hides a lone "Uncategorized" bucket that would repeat overall counts.
  bool get showCategoryBreakdown =>
      categoryBreakdowns.length >= 2 ||
      (categoryBreakdowns.length == 1 &&
          categoryBreakdowns.first.categoryName != null &&
          categoryBreakdowns.first.categoryName!.trim().isNotEmpty);

  static const int _trendWindowSize = 5;
  static const int _chartPointLimit = 10;

  static DeckQuizStats compute({
    required String deckId,
    required String? activeDeckName,
    required List<CompletedQuizAttemptRecord> attemptsNewestFirst,
    required List<CategoryOutcomeStats> categoryOutcomes,
    required List<DifficultyOutcomeStats> difficultyOutcomes,
  }) {
    final resolvedDeckName =
        activeDeckName ??
        (attemptsNewestFirst.isNotEmpty
            ? attemptsNewestFirst.first.deckName
            : null);

    if (attemptsNewestFirst.isEmpty) {
      return DeckQuizStats(
        deckId: deckId,
        deckName: resolvedDeckName,
        attemptsNewestFirst: const [],
        recentAttemptsChronological: const [],
        totalCorrect: 0,
        totalIncorrect: 0,
        totalSkipped: 0,
        totalTimeMs: 0,
        averageAccuracy: 0,
        stdDevAccuracy: 0,
        highestAccuracy: 0,
        lowestAccuracy: 0,
        recentTrendDelta: null,
        firstToLatestDelta: null,
        avgTimePerQuestionMs: 0,
        personalBestAttemptIds: const {},
        categoryBreakdowns: const [],
        difficultyBreakdowns: const [],
      );
    }

    var totalCorrect = 0;
    var totalIncorrect = 0;
    var totalSkipped = 0;
    var totalTimeMs = 0;
    final scores = <double>[];

    for (final attempt in attemptsNewestFirst) {
      totalCorrect += attempt.correctCount;
      totalIncorrect += attempt.incorrectCount;
      totalSkipped += attempt.skippedCount;
      totalTimeMs += attempt.timeMs;
      scores.add(attempt.accuracyPercent);
    }

    final totalQuestions = totalCorrect + totalIncorrect + totalSkipped;
    final mean = QuizMathStats.mean(scores);
    final sd = QuizMathStats.standardDeviation(scores, knownMean: mean);
    final highest = scores.reduce(math.max).round();
    final lowest = scores.reduce(math.min).round();

    int? recentTrendDelta;
    int? firstToLatestDelta;
    if (scores.length >= 2) {
      final recentWindow = scores
          .take(_trendWindowSize)
          .toList(growable: false);
      recentTrendDelta = (QuizMathStats.mean(recentWindow) - mean).round();
      firstToLatestDelta = (scores.first - scores.last).round();
    }

    final personalBestIds = <String>{
      if (attemptsNewestFirst.length >= 2 && highest > lowest)
        for (final a in attemptsNewestFirst)
          if (a.roundedAccuracy == highest) a.attemptId,
    };

    final recentChartAttempts = attemptsNewestFirst
        .take(_chartPointLimit)
        .toList(growable: false)
        .reversed
        .toList(growable: false);

    // Weakest topics first so areas needing practice appear at the top.
    final sortedCategories =
        [
          for (final c in categoryOutcomes)
            if (c.total > 0) c,
        ]..sort((a, b) {
          final byAcc = a.accuracy.compareTo(b.accuracy);
          if (byAcc != 0) return byAcc;
          final byTotal = b.total.compareTo(a.total);
          if (byTotal != 0) return byTotal;
          return (a.categoryName ?? '').compareTo(b.categoryName ?? '');
        });

    // Natural difficulty order: easy -> medium -> hard.
    final sortedDifficulties = [
      for (final d in difficultyOutcomes)
        if (d.total > 0) d,
    ]..sort((a, b) => a.difficulty.index.compareTo(b.difficulty.index));

    return DeckQuizStats(
      deckId: deckId,
      deckName: resolvedDeckName,
      attemptsNewestFirst: List.unmodifiable(attemptsNewestFirst),
      recentAttemptsChronological: List.unmodifiable(recentChartAttempts),
      totalCorrect: totalCorrect,
      totalIncorrect: totalIncorrect,
      totalSkipped: totalSkipped,
      totalTimeMs: totalTimeMs,
      averageAccuracy: mean.round(),
      stdDevAccuracy: sd.round(),
      highestAccuracy: highest,
      lowestAccuracy: lowest,
      recentTrendDelta: recentTrendDelta,
      firstToLatestDelta: firstToLatestDelta,
      avgTimePerQuestionMs: totalQuestions == 0
          ? 0
          : (totalTimeMs / totalQuestions).round(),
      personalBestAttemptIds: Set.unmodifiable(personalBestIds),
      categoryBreakdowns: List.unmodifiable(sortedCategories),
      difficultyBreakdowns: List.unmodifiable(sortedDifficulties),
    );
  }
}

@immutable
class AttemptHeader {
  const AttemptHeader({
    required this.attemptId,
    required this.deckId,
    required this.deckName,
    required this.startedAt,
    required this.finishedAt,
  });

  final String attemptId;
  final String? deckId;
  final String? deckName;
  final DateTime startedAt;
  final DateTime? finishedAt;

  DateTime get completedAt => finishedAt ?? startedAt;
}

@immutable
class AttemptAnswerDetail {
  const AttemptAnswerDetail({
    required this.answerId,
    required this.questionId,
    required this.selectedOptionId,
    required this.outcome,
    required this.timeMs,
    required this.answeredAt,
    required this.prompt,
    required this.explanation,
    required this.difficulty,
    required this.categoryId,
    required this.categoryName,
  });

  final String answerId;
  final String? questionId;
  final String? selectedOptionId;
  final AnswerOutcome outcome;
  final int timeMs;
  final DateTime answeredAt;
  final String? prompt;
  final String? explanation;
  final QuestionDifficulty? difficulty;
  final String? categoryId;
  final String? categoryName;
}

@immutable
class AttemptQuestionOption {
  const AttemptQuestionOption({
    required this.optionId,
    required this.questionId,
    required this.position,
    required this.label,
    required this.role,
  });

  final String optionId;
  final String questionId;
  final int position;
  final String label;
  final OptionRole role;
}

@immutable
class AttemptOptionReview {
  const AttemptOptionReview({
    required this.optionId,
    required this.label,
    required this.isCorrect,
    required this.isSelected,
  });

  final String optionId;
  final String label;
  final bool isCorrect;
  final bool isSelected;
}

@immutable
class AttemptQuestionReview {
  const AttemptQuestionReview({
    required this.index,
    required this.questionId,
    required this.prompt,
    required this.explanation,
    required this.difficulty,
    required this.categoryName,
    required this.outcome,
    required this.timeMs,
    required this.options,
  });

  final int index;
  final String? questionId;
  final String? prompt;
  final String? explanation;
  final QuestionDifficulty? difficulty;
  final String? categoryName;
  final AnswerOutcome outcome;
  final int timeMs;
  final List<AttemptOptionReview> options;

  bool get isDeletedQuestion => questionId == null || prompt == null;
}

@immutable
class AttemptQuizStats {
  const AttemptQuizStats({
    required this.attemptId,
    required this.deckId,
    required this.deckName,
    required this.completedAt,
    required this.correctCount,
    required this.incorrectCount,
    required this.skippedCount,
    required this.totalTimeMs,
    required this.bestStreak,
    required this.deckAverageAccuracy,
    required this.deckAttemptCount,
    required this.categoryBreakdowns,
    required this.difficultyBreakdowns,
    required this.questionReviews,
  });

  final String attemptId;
  final String? deckId;
  final String? deckName;
  final DateTime completedAt;
  final int correctCount;
  final int incorrectCount;
  final int skippedCount;
  final int totalTimeMs;
  final int bestStreak;
  final int? deckAverageAccuracy;
  final int deckAttemptCount;
  final List<CategoryOutcomeStats> categoryBreakdowns;
  final List<DifficultyOutcomeStats> difficultyBreakdowns;
  final List<AttemptQuestionReview> questionReviews;

  int get totalQuestions => correctCount + incorrectCount + skippedCount;

  double get accuracyPercent =>
      totalQuestions == 0 ? 0 : (correctCount / totalQuestions) * 100;

  int get roundedAccuracy => accuracyPercent.round();

  int get avgTimePerQuestionMs =>
      totalQuestions == 0 ? 0 : (totalTimeMs / totalQuestions).round();

  bool get hasDeletedDeck => deckId == null;

  /// Accuracy minus deck average (null if deck deleted or < 2 attempts).
  int? get deltaVsDeckAverage =>
      (deckId == null || deckAverageAccuracy == null || deckAttemptCount < 2)
      ? null
      : roundedAccuracy - deckAverageAccuracy!;

  /// Hides a lone "Uncategorized" bucket that would repeat overall counts.
  bool get showCategoryBreakdown =>
      categoryBreakdowns.length >= 2 ||
      (categoryBreakdowns.length == 1 &&
          categoryBreakdowns.first.categoryName != null &&
          categoryBreakdowns.first.categoryName!.trim().isNotEmpty);

  static AttemptQuizStats compute({
    required AttemptHeader header,
    required List<AttemptAnswerDetail> answersChronological,
    required Map<String, List<AttemptQuestionOption>> optionsByQuestionId,
    required List<CompletedQuizAttemptRecord> deckAttempts,
  }) {
    var correct = 0;
    var incorrect = 0;
    var skipped = 0;
    var totalTimeMs = 0;
    var currentStreak = 0;
    var bestStreak = 0;

    final categoryCounts =
        <String?, ({String? name, int correct, int incorrect, int skipped})>{};
    final difficultyCounts =
        <QuestionDifficulty, ({int correct, int incorrect, int skipped})>{};
    final reviews = <AttemptQuestionReview>[];

    for (var i = 0; i < answersChronological.length; i++) {
      final row = answersChronological[i];
      totalTimeMs += row.timeMs;

      final isCorrect = row.outcome == AnswerOutcome.correct;
      final isIncorrect = row.outcome == AnswerOutcome.incorrect;
      final isSkipped = row.outcome == AnswerOutcome.skipped;

      if (isCorrect) {
        correct++;
        currentStreak++;
        if (currentStreak > bestStreak) bestStreak = currentStreak;
      } else {
        if (isIncorrect) incorrect++;
        if (isSkipped) skipped++;
        currentStreak = 0;
      }

      if (row.questionId != null && row.prompt != null) {
        final prevCat =
            categoryCounts[row.categoryId] ??
            (name: row.categoryName, correct: 0, incorrect: 0, skipped: 0);
        categoryCounts[row.categoryId] = (
          name: prevCat.name ?? row.categoryName,
          correct: prevCat.correct + (isCorrect ? 1 : 0),
          incorrect: prevCat.incorrect + (isIncorrect ? 1 : 0),
          skipped: prevCat.skipped + (isSkipped ? 1 : 0),
        );

        if (row.difficulty != null) {
          final prevDiff =
              difficultyCounts[row.difficulty!] ??
              (correct: 0, incorrect: 0, skipped: 0);
          difficultyCounts[row.difficulty!] = (
            correct: prevDiff.correct + (isCorrect ? 1 : 0),
            incorrect: prevDiff.incorrect + (isIncorrect ? 1 : 0),
            skipped: prevDiff.skipped + (isSkipped ? 1 : 0),
          );
        }
      }

      final rawOptions = row.questionId == null
          ? const <AttemptQuestionOption>[]
          : (optionsByQuestionId[row.questionId!] ?? const []);

      reviews.add(
        AttemptQuestionReview(
          index: i + 1,
          questionId: row.questionId,
          prompt: row.prompt,
          explanation: row.explanation,
          difficulty: row.difficulty,
          categoryName: row.categoryName,
          outcome: row.outcome,
          timeMs: row.timeMs,
          options: [
            for (final opt in rawOptions)
              AttemptOptionReview(
                optionId: opt.optionId,
                label: opt.label,
                isCorrect: opt.role == OptionRole.correct,
                isSelected: opt.optionId == row.selectedOptionId,
              ),
          ],
        ),
      );
    }

    int? deckAverage;
    if (header.deckId != null && deckAttempts.isNotEmpty) {
      final scores = [for (final a in deckAttempts) a.accuracyPercent];
      deckAverage = QuizMathStats.mean(scores).round();
    }

    // Weakest topics first.
    final sortedCategories =
        [
          for (final entry in categoryCounts.entries)
            CategoryOutcomeStats(
              categoryId: entry.key,
              categoryName: entry.value.name,
              correct: entry.value.correct,
              incorrect: entry.value.incorrect,
              skipped: entry.value.skipped,
            ),
        ]..sort((a, b) {
          final byAcc = a.accuracy.compareTo(b.accuracy);
          if (byAcc != 0) return byAcc;
          final byTotal = b.total.compareTo(a.total);
          if (byTotal != 0) return byTotal;
          return (a.categoryName ?? '').compareTo(b.categoryName ?? '');
        });

    // Natural difficulty order: easy -> medium -> hard.
    final sortedDifficulties = [
      for (final entry in difficultyCounts.entries)
        DifficultyOutcomeStats(
          difficulty: entry.key,
          correct: entry.value.correct,
          incorrect: entry.value.incorrect,
          skipped: entry.value.skipped,
        ),
    ]..sort((a, b) => a.difficulty.index.compareTo(b.difficulty.index));

    return AttemptQuizStats(
      attemptId: header.attemptId,
      deckId: header.deckId,
      deckName: header.deckName,
      completedAt: header.completedAt,
      correctCount: correct,
      incorrectCount: incorrect,
      skippedCount: skipped,
      totalTimeMs: totalTimeMs,
      bestStreak: bestStreak,
      deckAverageAccuracy: deckAverage,
      deckAttemptCount: deckAttempts.length,
      categoryBreakdowns: List.unmodifiable(sortedCategories),
      difficultyBreakdowns: List.unmodifiable(sortedDifficulties),
      questionReviews: List.unmodifiable(reviews),
    );
  }
}

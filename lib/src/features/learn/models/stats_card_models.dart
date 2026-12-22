import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_stats_models.dart';

enum OutcomeKind { correct, skipped, incorrect }

enum ScoreTrend {
  improving,
  steady,
  declining;

  static const int defaultThreshold = 2;

  static ScoreTrend? tryFromDelta(
    int? delta, {
    int threshold = defaultThreshold,
  }) {
    if (delta == null) return null;
    if (delta > threshold) return ScoreTrend.improving;
    if (delta < -threshold) return ScoreTrend.declining;
    return ScoreTrend.steady;
  }
}

enum ScoreDelta {
  above,
  same,
  below;

  factory ScoreDelta.fromValue(int delta) {
    return switch (delta) {
      > 0 => ScoreDelta.above,
      < 0 => ScoreDelta.below,
      _ => ScoreDelta.same,
    };
  }
}

enum PaceComparison {
  faster,
  same,
  slower;

  static PaceComparison? tryFromDeltaSeconds(int? deltaSeconds) {
    if (deltaSeconds == null) return null;
    return switch (deltaSeconds) {
      < 0 => PaceComparison.faster,
      > 0 => PaceComparison.slower,
      _ => PaceComparison.same,
    };
  }
}

enum BestBadgeKind {
  none,
  best,
  newBest;

  factory BestBadgeKind.resolve({
    required bool isPersonalBest,
    required bool isNewestAttempt,
    required int personalBestCount,
    required bool hasMultipleAttempts,
  }) {
    if (!isPersonalBest) return BestBadgeKind.none;

    final isSoleNewRecord =
        isNewestAttempt && personalBestCount == 1 && hasMultipleAttempts;
    if (isSoleNewRecord) return BestBadgeKind.newBest;

    return BestBadgeKind.best;
  }
}

enum DayRelation {
  today,
  yesterday,
  thisYear,
  otherYear;

  factory DayRelation.resolve(DateTime date, DateTime now) {
    final localDate = date.toLocal();
    final localNow = now.toLocal();
    final todayUtc = DateTime.utc(localNow.year, localNow.month, localNow.day);
    final targetUtc = DateTime.utc(
      localDate.year,
      localDate.month,
      localDate.day,
    );

    return switch (todayUtc.difference(targetUtc).inDays) {
      0 => DayRelation.today,
      1 => DayRelation.yesterday,
      _ when localDate.year == localNow.year => DayRelation.thisYear,
      _ => DayRelation.otherYear,
    };
  }
}

@immutable
class OutcomeSegment {
  const OutcomeSegment({
    required this.kind,
    required this.count,
    required this.percent,
  });

  final OutcomeKind kind;
  final int count;
  final int percent;
}

@immutable
class OutcomeBreakdown {
  const OutcomeBreakdown({
    required this.correct,
    required this.skipped,
    required this.incorrect,
    this.displayPercent,
  });

  static const List<OutcomeKind> displayOrder = [
    OutcomeKind.correct,
    OutcomeKind.skipped,
    OutcomeKind.incorrect,
  ];

  final int correct;
  final int skipped;
  final int incorrect;
  int get total => correct + skipped + incorrect;
  int get scoredCount => correct + incorrect;
  bool get isEmpty => total <= 0;

  /// Optional override for the floating pill (e.g., unweighted deck average).
  final int? displayPercent;

  double get correctRatio {
    if (isEmpty) return 0;
    return correct / total;
  }

  int get correctPercent => _percentOf(correct);
  int get skippedPercent => _percentOf(skipped);
  int get incorrectPercent => _percentOf(incorrect);
  int get accuracyPercent =>
      scoredCount == 0 ? 0 : ((correct / scoredCount) * 100).round();
  int get pillPercent => displayPercent ?? accuracyPercent;

  int countFor(OutcomeKind kind) {
    return switch (kind) {
      OutcomeKind.correct => correct,
      OutcomeKind.skipped => skipped,
      OutcomeKind.incorrect => incorrect,
    };
  }

  int percentFor(OutcomeKind kind) {
    return switch (kind) {
      OutcomeKind.correct => correctPercent,
      OutcomeKind.skipped => skippedPercent,
      OutcomeKind.incorrect => incorrectPercent,
    };
  }

  List<OutcomeSegment> get allSegments => [
    for (final kind in displayOrder)
      OutcomeSegment(
        kind: kind,
        count: countFor(kind),
        percent: percentFor(kind),
      ),
  ];

  List<OutcomeSegment> get nonEmptySegments => [
    for (final segment in allSegments)
      if (segment.count > 0) segment,
  ];

  double pillLeftOffset({
    required double trackWidth,
    required double pillWidth,
  }) {
    final maxLeft = math.max(0.0, trackWidth - pillWidth);
    final centered = trackWidth * correctRatio - pillWidth / 2;
    return centered.clamp(0.0, maxLeft).toDouble();
  }

  int _percentOf(int count) {
    if (isEmpty) return 0;
    return ((count / total) * 100).round();
  }
}

@immutable
class AttemptTimeRange {
  const AttemptTimeRange({required this.start, required this.end});

  factory AttemptTimeRange.fromRecord(CompletedQuizAttemptRecord attempt) {
    final localStart = attempt.startedAt.toLocal();
    final localEnd = attempt.completedAt.toLocal();
    if (localEnd.isBefore(localStart)) {
      return AttemptTimeRange(start: localStart, end: localStart);
    }
    return AttemptTimeRange(start: localStart, end: localEnd);
  }

  final DateTime start;
  final DateTime end;

  bool get isSameDay =>
      start.year == end.year &&
      start.month == end.month &&
      start.day == end.day;
}

@immutable
class DeckSummaryCardModel {
  const DeckSummaryCardModel({
    required this.deckName,
    required this.hasAttempts,
    required this.attemptCount,
    required this.averageAccuracy,
    required this.highestAccuracy,
    required this.avgTimePerQuestionMs,
    required this.lastAttemptAt,
    required this.outcomes,
    required this.consistency,
    required this.trendDelta,
    required this.trend,
  });

  final String? deckName;
  final bool hasAttempts;
  final int attemptCount;
  final int averageAccuracy;
  final int highestAccuracy;
  final int avgTimePerQuestionMs;
  final DateTime? lastAttemptAt;
  final OutcomeBreakdown outcomes;
  final ScoreConsistency consistency;
  final int? trendDelta;
  final ScoreTrend? trend;

  bool get canShowBadges => attemptCount >= 2;

  factory DeckSummaryCardModel.fromSummary(DeckQuizStatsSummary summary) {
    final trendDelta = summary.recentTrendDelta;

    return DeckSummaryCardModel(
      deckName: summary.deckName,
      hasAttempts: summary.hasAttempts,
      attemptCount: summary.attemptCount,
      averageAccuracy: summary.averageAccuracy,
      highestAccuracy: summary.highestAccuracy,
      avgTimePerQuestionMs: summary.avgTimePerQuestionMs,
      lastAttemptAt: summary.lastAttemptAt,
      outcomes: OutcomeBreakdown(
        correct: summary.totalCorrect,
        skipped: summary.totalSkipped,
        incorrect: summary.totalIncorrect,
        displayPercent: summary.averageAccuracy,
      ),
      consistency: ScoreConsistency.fromStdDev(
        attemptCount: summary.attemptCount,
        stdDevPercent: summary.stdDevAccuracy,
      ),
      trendDelta: trendDelta,
      trend: ScoreTrend.tryFromDelta(trendDelta),
    );
  }
}

@immutable
class AttemptHistoryCardModel {
  const AttemptHistoryCardModel({
    required this.attemptId,
    required this.attemptNumber,
    required this.timeRange,
    required this.outcomes,
    required this.hasQuestions,
    required this.timeMs,
    required this.avgPaceMs,
    required this.showScoreDelta,
    required this.scoreDelta,
    required this.scoreComparison,
    required this.paceDeltaSeconds,
    required this.paceComparison,
    required this.bestBadge,
  });

  final String attemptId;
  final int attemptNumber;
  final AttemptTimeRange timeRange;
  final OutcomeBreakdown outcomes;
  final bool hasQuestions;
  final int timeMs;
  final int avgPaceMs;
  final bool showScoreDelta;
  final int scoreDelta;
  final ScoreDelta scoreComparison;
  final int? paceDeltaSeconds;
  final PaceComparison? paceComparison;
  final BestBadgeKind bestBadge;

  static List<AttemptHistoryCardModel> listFromDeckStats(DeckQuizStats stats) {
    final attempts = stats.attemptsNewestFirst;
    final hasMultipleAttempts = stats.totalAttempts >= 2;
    final personalBestIds = stats.personalBestAttemptIds;

    return [
      for (final (index, attempt) in attempts.indexed)
        AttemptHistoryCardModel.fromAttempt(
          attempt: attempt,
          attemptNumber: attempts.length - index,
          deckAverageAccuracy: stats.averageAccuracy,
          deckAvgTimePerQuestionMs: stats.avgTimePerQuestionMs,
          hasMultipleAttempts: hasMultipleAttempts,
          isPersonalBest: personalBestIds.contains(attempt.attemptId),
          isNewestAttempt: index == 0,
          personalBestCount: personalBestIds.length,
        ),
    ];
  }

  factory AttemptHistoryCardModel.fromAttempt({
    required CompletedQuizAttemptRecord attempt,
    required int attemptNumber,
    required int deckAverageAccuracy,
    required int? deckAvgTimePerQuestionMs,
    required bool hasMultipleAttempts,
    required bool isPersonalBest,
    required bool isNewestAttempt,
    required int personalBestCount,
  }) {
    final safeTimeMs = math.max(0, attempt.timeMs);
    final hasScoredItems = attempt.scoredCount > 0;
    final scoreDelta = attempt.roundedAccuracy - deckAverageAccuracy;
    final avgPaceMs = QuizMathStats.averagePaceMs(
      safeTimeMs,
      attempt.questionCount,
    );
    final paceDeltaSeconds = _computePaceDeltaSeconds(
      showComparison: hasMultipleAttempts,
      attemptPaceMs: avgPaceMs,
      deckAvgPaceMs: deckAvgTimePerQuestionMs,
      questionCount: attempt.questionCount,
    );

    return AttemptHistoryCardModel(
      attemptId: attempt.attemptId,
      attemptNumber: attemptNumber,
      timeRange: AttemptTimeRange.fromRecord(attempt),
      outcomes: OutcomeBreakdown(
        correct: attempt.correctCount,
        skipped: attempt.skippedCount,
        incorrect: attempt.incorrectCount,
        displayPercent: attempt.roundedAccuracy,
      ),
      hasQuestions: attempt.questionCount > 0,
      timeMs: safeTimeMs,
      avgPaceMs: avgPaceMs,
      showScoreDelta: hasMultipleAttempts && hasScoredItems,
      scoreDelta: scoreDelta,
      scoreComparison: ScoreDelta.fromValue(scoreDelta),
      paceDeltaSeconds: paceDeltaSeconds,
      paceComparison: PaceComparison.tryFromDeltaSeconds(paceDeltaSeconds),
      bestBadge: BestBadgeKind.resolve(
        isPersonalBest: isPersonalBest,
        isNewestAttempt: isNewestAttempt,
        personalBestCount: personalBestCount,
        hasMultipleAttempts: hasMultipleAttempts,
      ),
    );
  }

  static int? _computePaceDeltaSeconds({
    required bool showComparison,
    required int attemptPaceMs,
    required int? deckAvgPaceMs,
    required int questionCount,
  }) {
    if (!showComparison || deckAvgPaceMs == null || questionCount <= 0) {
      return null;
    }
    return ((attemptPaceMs - deckAvgPaceMs) / 1000).round();
  }
}

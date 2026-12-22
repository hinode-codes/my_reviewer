import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/learn/models/stats/quiz_math_stats.dart';
import 'package:my_reviewer/src/features/learn/models/stats/quiz_stats_shared_models.dart';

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
    required this.totalQuestions,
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
    totalQuestions: 0,
  );

  final String deckId;
  final String? deckName;

  /// Ordered latest -> oldest.
  final List<CompletedQuizAttemptRecord> attemptsNewestFirst;

  /// Up to 10 most recent attempts ordered oldest -> newest for trend chart.
  final List<CompletedQuizAttemptRecord> recentAttemptsChronological;

  final int totalQuestions;
  final int totalCorrect;
  final int totalIncorrect;
  final int totalSkipped;
  final int totalTimeMs;
  final int averageAccuracy;
  final int stdDevAccuracy;
  final int highestAccuracy;
  final int lowestAccuracy;

  /// Mean of latest up-to-5 scored attempts minus deck average (null if < 2).
  final int? recentTrendDelta;

  /// Latest scored attempt minus oldest scored attempt (null if < 2).
  final int? firstToLatestDelta;

  final int avgTimePerQuestionMs;

  /// Empty when < 2 scored attempts or when all scores are identical.
  final Set<String> personalBestAttemptIds;

  final List<CategoryOutcomeStats> categoryBreakdowns;
  final List<DifficultyOutcomeStats> difficultyBreakdowns;

  int get scoredCount => totalCorrect + totalIncorrect;
  int get totalItems => totalCorrect + totalIncorrect + totalSkipped;
  int get totalAttempts => attemptsNewestFirst.length;
  bool get isEmpty => attemptsNewestFirst.isEmpty;

  /// Hides a lone "Uncategorized" bucket that would repeat overall counts.
  bool get showCategoryBreakdown =>
      CategoryOutcomeStats.shouldShowBreakdown(categoryBreakdowns);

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
        totalQuestions: 0,
      );
    }

    final agg = QuizMathStats.aggregateAttempts(attemptsNewestFirst);

    final personalBestIds = <String>{
      if (agg.scoredAttemptCount >= 2 &&
          agg.highestAccuracy > agg.lowestAccuracy)
        for (final a in attemptsNewestFirst)
          if (a.scoredCount > 0 && a.roundedAccuracy == agg.highestAccuracy)
            a.attemptId,
    };

    return DeckQuizStats(
      deckId: deckId,
      deckName: resolvedDeckName,
      attemptsNewestFirst: List.unmodifiable(attemptsNewestFirst),
      recentAttemptsChronological: QuizMathStats.recentChronological(
        attemptsNewestFirst,
      ),
      totalCorrect: agg.totalCorrect,
      totalIncorrect: agg.totalIncorrect,
      totalSkipped: agg.totalSkipped,
      totalTimeMs: agg.totalTimeMs,
      averageAccuracy: agg.averageAccuracy,
      stdDevAccuracy: agg.stdDevAccuracy,
      highestAccuracy: agg.highestAccuracy,
      lowestAccuracy: agg.lowestAccuracy,
      recentTrendDelta: agg.recentTrendDelta,
      firstToLatestDelta: agg.firstToLatestDelta,
      avgTimePerQuestionMs: QuizMathStats.averagePaceMs(
        agg.totalTimeMs,
        agg.totalQuestions,
      ),
      personalBestAttemptIds: Set.unmodifiable(personalBestIds),
      categoryBreakdowns: CategoryOutcomeStats.sortWeakestFirst(
        categoryOutcomes,
      ),
      difficultyBreakdowns: DifficultyOutcomeStats.sortByDifficulty(
        difficultyOutcomes,
      ),
      totalQuestions: agg.totalQuestions,
    );
  }
}

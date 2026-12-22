import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/stats/quiz_math_stats.dart';

@immutable
class CompletedQuizAttemptRecord {
  const CompletedQuizAttemptRecord({
    required this.attemptId,
    required this.deckId,
    required this.deckName,
    required this.startedAt,
    required this.finishedAt,
    required this.questionCount,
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

  /// Question-level count (used for average pace).
  final int questionCount;

  /// Granular counts (per blank for fill-in-the-blank submissions;
  /// 1 skipped per zero-input skip).
  final int correctCount;
  final int incorrectCount;
  final int skippedCount;
  final int timeMs;

  DateTime get completedAt => finishedAt ?? startedAt;

  int get scoredCount => correctCount + incorrectCount;
  int get totalItems => correctCount + incorrectCount + skippedCount;

  /// Accuracy across scored items only (0..100).
  double get accuracyPercent =>
      QuizMathStats.accuracyPercent(correctCount, scoredCount);

  int get roundedAccuracy => accuracyPercent.round();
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

  int get scoredCount => correct + incorrect;
  int get total => correct + incorrect + skipped;
  double get accuracy => QuizMathStats.accuracyRatio(correct, scoredCount);

  /// Hides a lone "Uncategorized" bucket that would repeat overall counts.
  static bool shouldShowBreakdown(List<CategoryOutcomeStats> breakdowns) =>
      breakdowns.length >= 2 ||
      (breakdowns.length == 1 &&
          breakdowns.first.categoryName != null &&
          breakdowns.first.categoryName!.trim().isNotEmpty);

  /// Weakest topics first, breaking ties by highest volume then name.
  static List<CategoryOutcomeStats> sortWeakestFirst(
    Iterable<CategoryOutcomeStats> outcomes,
  ) {
    final sorted = [
      for (final c in outcomes)
        if (c.total > 0) c,
    ]..sort((a, b) {
        final byAcc = a.accuracy.compareTo(b.accuracy);
        if (byAcc != 0) return byAcc;
        final byTotal = b.total.compareTo(a.total);
        if (byTotal != 0) return byTotal;
        return (a.categoryName ?? '').compareTo(b.categoryName ?? '');
      });
    return List.unmodifiable(sorted);
  }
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

  int get scoredCount => correct + incorrect;
  int get total => correct + incorrect + skipped;
  double get accuracy => QuizMathStats.accuracyRatio(correct, scoredCount);

  /// Natural difficulty order: easy -> medium -> hard.
  static List<DifficultyOutcomeStats> sortByDifficulty(
    Iterable<DifficultyOutcomeStats> outcomes,
  ) {
    final sorted = [
      for (final d in outcomes)
        if (d.total > 0) d,
    ]..sort((a, b) => a.difficulty.index.compareTo(b.difficulty.index));
    return List.unmodifiable(sorted);
  }
}

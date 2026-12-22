import 'package:my_reviewer/src/features/learn/models/quiz_attempt.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/stats/quiz_math_stats.dart';

class DailyQuizActivity {
  const DailyQuizActivity({
    required this.day,
    required this.answered,
    required this.correct,
    required this.incorrect,
    required this.skipped,
    required this.timeMs,
  });

  factory DailyQuizActivity.empty(String day) => DailyQuizActivity(
    day: day,
    answered: 0,
    correct: 0,
    incorrect: 0,
    skipped: 0,
    timeMs: 0,
  );

  final String day;

  /// Question-level count (daily goal, streak, and heatmap).
  final int answered;

  /// Granular outcome counts (per blank on fill-in-the-blank submissions;
  /// 1 skipped per zero-input skip).
  final int correct;
  final int incorrect;
  final int skipped;
  final int timeMs;

  int get scoredCount => correct + incorrect;

  double get accuracy => QuizMathStats.accuracyRatio(correct, scoredCount);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyQuizActivity &&
          runtimeType == other.runtimeType &&
          day == other.day &&
          answered == other.answered &&
          correct == other.correct &&
          incorrect == other.incorrect &&
          skipped == other.skipped &&
          timeMs == other.timeMs;

  @override
  int get hashCode =>
      Object.hash(day, answered, correct, incorrect, skipped, timeMs);
}

class AttemptDayEntry {
  const AttemptDayEntry({
    required this.attempt,
    this.deck,
    required this.answered,
    required this.correct,
    required this.incorrect,
    required this.skipped,
    required this.timeMs,
  });

  final QuizAttempt attempt;

  /// Null if the deck was deleted after the attempt.
  final QuizDeck? deck;

  /// Question-level count (matches `answeredSummary`).
  final int answered;

  /// Granular outcome counts (quiz mode only; 0 for flashcards).
  final int correct;
  final int incorrect;
  final int skipped;
  final int timeMs;

  int get scoredCount => correct + incorrect;

  double get accuracy => QuizMathStats.accuracyRatio(correct, scoredCount);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AttemptDayEntry &&
          runtimeType == other.runtimeType &&
          attempt == other.attempt &&
          deck == other.deck &&
          answered == other.answered &&
          correct == other.correct &&
          incorrect == other.incorrect &&
          skipped == other.skipped &&
          timeMs == other.timeMs;

  @override
  int get hashCode =>
      Object.hash(attempt, deck, answered, correct, incorrect, skipped, timeMs);
}

class CategoryPerformance {
  const CategoryPerformance({
    this.categoryId,
    this.categoryName,
    required this.answered,
    required this.correct,
    required this.incorrect,
    required this.skipped,
  });

  final String? categoryId;
  final String? categoryName;

  /// Question-level count.
  final int answered;

  /// Granular outcome counts.
  final int correct;
  final int incorrect;
  final int skipped;

  int get scoredCount => correct + incorrect;

  double get accuracy => QuizMathStats.accuracyRatio(correct, scoredCount);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryPerformance &&
          runtimeType == other.runtimeType &&
          categoryId == other.categoryId &&
          categoryName == other.categoryName &&
          answered == other.answered &&
          correct == other.correct &&
          incorrect == other.incorrect &&
          skipped == other.skipped;

  @override
  int get hashCode => Object.hash(
    categoryId,
    categoryName,
    answered,
    correct,
    incorrect,
    skipped,
  );
}

class MostMissedQuestion {
  const MostMissedQuestion({
    required this.questionId,
    required this.prompt,
    required this.missCount,
  });

  final String questionId;
  final String prompt;
  final int missCount;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MostMissedQuestion &&
          runtimeType == other.runtimeType &&
          questionId == other.questionId &&
          prompt == other.prompt &&
          missCount == other.missCount;

  @override
  int get hashCode => Object.hash(questionId, prompt, missCount);
}

// lib/src/features/learn/models/quiz_activity.dart
import 'package:my_reviewer/src/features/learn/models/quiz_attempt.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';

class DailyQuizActivity {
  const DailyQuizActivity({
    required this.day,
    required this.answered,
    required this.correct,
    required this.timeMs,
  });

  factory DailyQuizActivity.empty(String day) =>
      DailyQuizActivity(day: day, answered: 0, correct: 0, timeMs: 0);

  final String day;
  final int answered;
  final int correct;
  final int timeMs;

  double get accuracy => answered == 0 ? 0.0 : correct / answered;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DailyQuizActivity &&
          runtimeType == other.runtimeType &&
          day == other.day &&
          answered == other.answered &&
          correct == other.correct &&
          timeMs == other.timeMs;

  @override
  int get hashCode => Object.hash(day, answered, correct, timeMs);
}

class AttemptDayEntry {
  const AttemptDayEntry({
    required this.attempt,
    this.deck,
    required this.answered,
    required this.correct,
    required this.timeMs,
  });

  final QuizAttempt attempt;

  /// Null if the deck was deleted after the attempt.
  final QuizDeck? deck;
  final int answered;
  final int correct;
  final int timeMs;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AttemptDayEntry &&
          runtimeType == other.runtimeType &&
          attempt == other.attempt &&
          deck == other.deck &&
          answered == other.answered &&
          correct == other.correct &&
          timeMs == other.timeMs;

  @override
  int get hashCode => Object.hash(attempt, deck, answered, correct, timeMs);
}

class CategoryPerformance {
  const CategoryPerformance({
    this.categoryId,
    this.categoryName,
    required this.answered,
    required this.correct,
  });

  final String? categoryId;
  final String? categoryName;
  final int answered;
  final int correct;

  double get accuracy => answered == 0 ? 0.0 : correct / answered;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryPerformance &&
          runtimeType == other.runtimeType &&
          categoryId == other.categoryId &&
          categoryName == other.categoryName &&
          answered == other.answered &&
          correct == other.correct;

  @override
  int get hashCode => Object.hash(categoryId, categoryName, answered, correct);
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

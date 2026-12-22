import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

@immutable
class QuizSessionQuestion {
  const QuizSessionQuestion({
    required this.question,
    required this.options,
    required this.categoryName,
  });

  final QuizQuestion question;
  final List<QuestionOption> options;
  final String categoryName;
  QuestionKind get kind => question.kind;
  String get id => question.id;
  String get prompt => question.prompt;
  QuestionDifficulty get difficulty => question.difficulty;
}

@immutable
class QuizQuestionResult {
  const QuizQuestionResult({
    required this.question,
    required this.outcome,
    required this.selectedOptionId,
    this.textAnswer,
    this.blankResults = const [],
    required this.timeMs,
  });

  final QuizSessionQuestion question;
  final AnswerOutcome outcome;
  final String? selectedOptionId;
  final String? textAnswer;
  final List<QuizBlankResult> blankResults;
  final int timeMs;

  bool get isCorrect => outcome == AnswerOutcome.correct;
  bool get isSkipped => outcome == AnswerOutcome.skipped;
  bool get isIncorrect => outcome == AnswerOutcome.incorrect;

  /// Question-level answered rule: true whenever submitted (even if 0/N).
  bool get countsAsAnswered => outcome != AnswerOutcome.skipped;

  String? get blankAnswersJson => blankResults.isEmpty
      ? null
      : jsonEncode([for (final b in blankResults) b.toJson()]);

  ({int correct, int incorrect, int skipped}) get outcomeCounts {
    if (outcome == AnswerOutcome.skipped) {
      return (correct: 0, incorrect: 0, skipped: 1);
    }
    if (blankResults.isNotEmpty) {
      var correct = 0;
      var incorrect = 0;
      for (final b in blankResults) {
        if (b.isCorrect) {
          correct++;
        } else {
          incorrect++;
        }
      }
      return (correct: correct, incorrect: incorrect, skipped: 0);
    }
    return switch (outcome) {
      AnswerOutcome.correct => (correct: 1, incorrect: 0, skipped: 0),
      AnswerOutcome.incorrect => (correct: 0, incorrect: 1, skipped: 0),
      _ => (correct: 0, incorrect: 0, skipped: 0),
    };
  }
}

@immutable
class QuizBreakdownBucket {
  const QuizBreakdownBucket({
    required this.label,
    required this.correct,
    required this.incorrect,
    required this.skipped,
  });

  int get scoredCount => correct + incorrect;
  double get accuracy => scoredCount == 0 ? 0 : correct / scoredCount;

  final String label;
  final int correct;
  final int incorrect;
  final int skipped;

  int get total => correct + incorrect + skipped;
}

@immutable
class QuizSessionSummary {
  const QuizSessionSummary({
    required this.totalQuestions,
    required this.correctCount,
    required this.incorrectCount,
    required this.skippedCount,
    required this.bestStreak,
    required this.totalTimeMs,
    required this.categoryBreakdowns,
    required this.difficultyBreakdowns,
  });

  factory QuizSessionSummary.compute({
    required List<QuizSessionQuestion> questions,
    required Map<String, QuizQuestionResult> resultsByQuestionId,
    required int bestStreak,
    required int totalTimeMs,
  }) {
    var correct = 0;
    var incorrect = 0;
    var skipped = 0;

    final categoryStats = <String, ({int c, int i, int s})>{};
    final difficultyStats = <QuestionDifficulty, ({int c, int i, int s})>{
      for (final d in QuestionDifficulty.values) d: (c: 0, i: 0, s: 0),
    };

    for (final q in questions) {
      final result = resultsByQuestionId[q.id];
      final counts = result == null
          ? (correct: 0, incorrect: 0, skipped: 1)
          : result.outcomeCounts;

      correct += counts.correct;
      incorrect += counts.incorrect;
      skipped += counts.skipped;

      final prevCat = categoryStats[q.categoryName] ?? (c: 0, i: 0, s: 0);
      categoryStats[q.categoryName] = (
        c: prevCat.c + counts.correct,
        i: prevCat.i + counts.incorrect,
        s: prevCat.s + counts.skipped,
      );

      final prevDiff = difficultyStats[q.difficulty]!;
      difficultyStats[q.difficulty] = (
        c: prevDiff.c + counts.correct,
        i: prevDiff.i + counts.incorrect,
        s: prevDiff.s + counts.skipped,
      );
    }

    final diffStrings = t.learn.quizSession.results.difficulty;
    String difficultyLabel(QuestionDifficulty d) => switch (d) {
      QuestionDifficulty.easy => diffStrings.easy,
      QuestionDifficulty.medium => diffStrings.medium,
      QuestionDifficulty.hard => diffStrings.hard,
    };

    return QuizSessionSummary(
      totalQuestions: questions.length,
      correctCount: correct,
      incorrectCount: incorrect,
      skippedCount: skipped,
      bestStreak: bestStreak,
      totalTimeMs: totalTimeMs,
      categoryBreakdowns: [
        for (final entry in categoryStats.entries)
          QuizBreakdownBucket(
            label: entry.key,
            correct: entry.value.c,
            incorrect: entry.value.i,
            skipped: entry.value.s,
          ),
      ],
      difficultyBreakdowns: [
        for (final d in QuestionDifficulty.values)
          if (difficultyStats[d]!.c +
                  difficultyStats[d]!.i +
                  difficultyStats[d]!.s >
              0)
            QuizBreakdownBucket(
              label: difficultyLabel(d),
              correct: difficultyStats[d]!.c,
              incorrect: difficultyStats[d]!.i,
              skipped: difficultyStats[d]!.s,
            ),
      ],
    );
  }

  final int totalQuestions;
  final int correctCount;
  final int incorrectCount;
  final int skippedCount;
  final int bestStreak;
  final int totalTimeMs;
  final List<QuizBreakdownBucket> categoryBreakdowns;
  final List<QuizBreakdownBucket> difficultyBreakdowns;

  int get scoredCount => correctCount + incorrectCount;
  int get totalItems => correctCount + incorrectCount + skippedCount;

  /// Accuracy over scored items only (excludes skipped).
  double get accuracyPercent =>
      scoredCount == 0 ? 0 : (correctCount / scoredCount) * 100;

  double get correctPercent =>
      totalItems == 0 ? 0 : (correctCount / totalItems) * 100;

  double get skippedPercent =>
      totalItems == 0 ? 0 : (skippedCount / totalItems) * 100;

  double get incorrectPercent =>
      totalItems == 0 ? 0 : (incorrectCount / totalItems) * 100;
}

class QuizPerformanceHeadline {
  const QuizPerformanceHeadline._();

  static String pick(double accuracyPercent, math.Random random) {
    final titles = t.learn.quizSession.results.titles;
    final pool = switch (accuracyPercent) {
      > 90 => titles.amazing,
      > 80 => titles.wellDone,
      > 60 => titles.reviewMore,
      > 40 => titles.getToWork,
      _ => titles.uhOh,
    };
    return pool[random.nextInt(pool.length)];
  }
}

@immutable
class QuizBlankResult {
  const QuizBlankResult({
    required this.optionId,
    required this.position,
    required this.blankLabel,
    required this.response,
    required this.correctAnswer,
    required this.isCorrect,
  });

  final String optionId;
  final int position;
  final String? blankLabel;
  final String response;
  final String correctAnswer;
  final bool isCorrect;

  Map<String, Object?> toJson() => {
    'optionId': optionId,
    'position': position,
    'blankLabel': blankLabel,
    'response': response,
    'correctAnswer': correctAnswer,
    'isCorrect': isCorrect,
  };
}

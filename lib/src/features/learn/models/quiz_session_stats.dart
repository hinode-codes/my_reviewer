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
    required this.timeMs,
  });

  final QuizSessionQuestion question;
  final AnswerOutcome outcome;
  final String? selectedOptionId;
  final int timeMs;

  bool get isCorrect => outcome == AnswerOutcome.correct;
  bool get isSkipped => outcome == AnswerOutcome.skipped;
  bool get isIncorrect => outcome == AnswerOutcome.incorrect;
}

@immutable
class QuizBreakdownBucket {
  const QuizBreakdownBucket({
    required this.label,
    required this.correct,
    required this.incorrect,
    required this.skipped,
  });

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
      final outcome =
          resultsByQuestionId[q.id]?.outcome ?? AnswerOutcome.skipped;

      if (outcome == AnswerOutcome.correct) {
        correct++;
      } else if (outcome == AnswerOutcome.incorrect) {
        incorrect++;
      } else {
        skipped++;
      }

      final prevCat = categoryStats[q.categoryName] ?? (c: 0, i: 0, s: 0);
      categoryStats[q.categoryName] = (
        c: prevCat.c + (outcome == AnswerOutcome.correct ? 1 : 0),
        i: prevCat.i + (outcome == AnswerOutcome.incorrect ? 1 : 0),
        s: prevCat.s + (outcome == AnswerOutcome.skipped ? 1 : 0),
      );

      final prevDiff = difficultyStats[q.difficulty]!;
      difficultyStats[q.difficulty] = (
        c: prevDiff.c + (outcome == AnswerOutcome.correct ? 1 : 0),
        i: prevDiff.i + (outcome == AnswerOutcome.incorrect ? 1 : 0),
        s: prevDiff.s + (outcome == AnswerOutcome.skipped ? 1 : 0),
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

  double get correctPercent =>
      totalQuestions == 0 ? 0 : (correctCount / totalQuestions) * 100;

  double get skippedPercent =>
      totalQuestions == 0 ? 0 : (skippedCount / totalQuestions) * 100;

  double get incorrectPercent =>
      totalQuestions == 0 ? 0 : (incorrectCount / totalQuestions) * 100;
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

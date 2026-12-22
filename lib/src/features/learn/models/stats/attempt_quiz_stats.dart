import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_attempt.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/stats/quiz_math_stats.dart';
import 'package:my_reviewer/src/features/learn/models/stats/quiz_stats_shared_models.dart';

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
    required this.kind,
    required this.textAnswer,
    required this.blankAnswersJson,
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
  final QuestionKind? kind;
  final String? textAnswer;
  final String? blankAnswersJson;
}

@immutable
class AttemptQuestionOption {
  const AttemptQuestionOption({
    required this.optionId,
    required this.questionId,
    required this.position,
    required this.label,
    required this.role,
    required this.blankLabel,
  });

  final String optionId;
  final String questionId;
  final int position;
  final String label;
  final OptionRole role;
  final String? blankLabel;
}

@immutable
class AttemptOptionReview {
  const AttemptOptionReview({
    required this.optionId,
    required this.label,
    required this.isCorrect,
    required this.isSelected,
    this.blankLabel,
  });

  final String optionId;
  final String label;
  final bool isCorrect;
  final bool isSelected;
  final String? blankLabel;
}

@immutable
class AttemptBlankReview {
  const AttemptBlankReview({
    this.optionId,
    required this.position,
    this.blankLabel,
    required this.response,
    required this.correctAnswer,
    required this.isCorrect,
  });

  final String? optionId;
  final int position;
  final String? blankLabel;
  final String response;
  final String correctAnswer;
  final bool isCorrect;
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
    this.kind,
    this.textAnswer,
    this.blankResults = const [],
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
  final QuestionKind? kind;
  final String? textAnswer;
  final List<AttemptBlankReview> blankResults;

  bool get isDeletedQuestion => questionId == null || prompt == null;
}

@immutable
class AttemptQuizStats {
  const AttemptQuizStats({
    required this.attemptId,
    required this.deckId,
    required this.deckName,
    required this.completedAt,
    required this.questionCount,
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

  /// Question-level count (used for average pace).
  final int questionCount;

  /// Granular counts (per blank for fill-in-the-blank submissions;
  /// 1 skipped per zero-input skip).
  final int correctCount;
  final int incorrectCount;
  final int skippedCount;
  final int totalTimeMs;
  final int bestStreak;
  final int? deckAverageAccuracy;

  /// Number of scored completed attempts in the deck.
  final int deckAttemptCount;
  final List<CategoryOutcomeStats> categoryBreakdowns;
  final List<DifficultyOutcomeStats> difficultyBreakdowns;
  final List<AttemptQuestionReview> questionReviews;

  int get totalQuestions => questionCount;
  int get scoredCount => correctCount + incorrectCount;
  int get totalItems => correctCount + incorrectCount + skippedCount;

  double get accuracyPercent =>
      QuizMathStats.accuracyPercent(correctCount, scoredCount);

  int get roundedAccuracy => accuracyPercent.round();

  int get avgTimePerQuestionMs =>
      QuizMathStats.averagePaceMs(totalTimeMs, questionCount);

  bool get hasDeletedDeck => deckId == null;

  /// Accuracy minus deck average (null if deck deleted, < 2 scored attempts,
  /// or this attempt has no scored items).
  int? get deltaVsDeckAverage =>
      (deckId == null ||
          deckAverageAccuracy == null ||
          deckAttemptCount < 2 ||
          scoredCount == 0)
      ? null
      : roundedAccuracy - deckAverageAccuracy!;

  /// Hides a lone "Uncategorized" bucket that would repeat overall counts.
  bool get showCategoryBreakdown =>
      CategoryOutcomeStats.shouldShowBreakdown(categoryBreakdowns);

  static AttemptQuizStats compute({
    required AttemptHeader header,
    required List<AttemptAnswerDetail> answersChronological,
    required Map<String, List<AttemptQuestionOption>> optionsByQuestionId,
    required List<CompletedQuizAttemptRecord> deckAttempts,
  }) {
    var questionCount = 0;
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

      final isQuizOutcome =
          row.outcome == AnswerOutcome.correct ||
          row.outcome == AnswerOutcome.incorrect ||
          row.outcome == AnswerOutcome.skipped;
      final counts = isQuizOutcome
          ? countGranularOutcomes(
              outcome: row.outcome,
              blankAnswersJson: row.blankAnswersJson,
            )
          : (correct: 0, incorrect: 0, skipped: 0);

      if (isQuizOutcome) {
        questionCount++;
        correct += counts.correct;
        incorrect += counts.incorrect;
        skipped += counts.skipped;
      }

      if (row.outcome == AnswerOutcome.correct) {
        currentStreak++;
        if (currentStreak > bestStreak) bestStreak = currentStreak;
      } else {
        currentStreak = 0;
      }

      if (isQuizOutcome && row.questionId != null && row.prompt != null) {
        final prevCat =
            categoryCounts[row.categoryId] ??
            (name: row.categoryName, correct: 0, incorrect: 0, skipped: 0);
        categoryCounts[row.categoryId] = (
          name: prevCat.name ?? row.categoryName,
          correct: prevCat.correct + counts.correct,
          incorrect: prevCat.incorrect + counts.incorrect,
          skipped: prevCat.skipped + counts.skipped,
        );

        if (row.difficulty != null) {
          final prevDiff =
              difficultyCounts[row.difficulty!] ??
              (correct: 0, incorrect: 0, skipped: 0);
          difficultyCounts[row.difficulty!] = (
            correct: prevDiff.correct + counts.correct,
            incorrect: prevDiff.incorrect + counts.incorrect,
            skipped: prevDiff.skipped + counts.skipped,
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
          kind: row.kind,
          textAnswer: row.textAnswer,
          blankResults: _decodeBlankReviews(row, rawOptions),
          options: [
            for (final opt in rawOptions)
              AttemptOptionReview(
                optionId: opt.optionId,
                label: opt.label,
                isCorrect: opt.role == OptionRole.correct,
                isSelected: opt.optionId == row.selectedOptionId,
                blankLabel: opt.blankLabel,
              ),
          ],
        ),
      );
    }

    int? deckAverage;
    var scoredDeckAttemptCount = 0;
    if (header.deckId != null && deckAttempts.isNotEmpty) {
      final deckAgg = QuizMathStats.aggregateAttempts(deckAttempts);
      scoredDeckAttemptCount = deckAgg.scoredAttemptCount;
      if (deckAgg.scoredAttemptCount > 0) {
        deckAverage = deckAgg.averageAccuracy;
      }
    }

    final sortedCategories = CategoryOutcomeStats.sortWeakestFirst([
      for (final entry in categoryCounts.entries)
        CategoryOutcomeStats(
          categoryId: entry.key,
          categoryName: entry.value.name,
          correct: entry.value.correct,
          incorrect: entry.value.incorrect,
          skipped: entry.value.skipped,
        ),
    ]);

    final sortedDifficulties = DifficultyOutcomeStats.sortByDifficulty([
      for (final entry in difficultyCounts.entries)
        DifficultyOutcomeStats(
          difficulty: entry.key,
          correct: entry.value.correct,
          incorrect: entry.value.incorrect,
          skipped: entry.value.skipped,
        ),
    ]);

    return AttemptQuizStats(
      attemptId: header.attemptId,
      deckId: header.deckId,
      deckName: header.deckName,
      completedAt: header.completedAt,
      questionCount: questionCount,
      correctCount: correct,
      incorrectCount: incorrect,
      skippedCount: skipped,
      totalTimeMs: totalTimeMs,
      bestStreak: bestStreak,
      deckAverageAccuracy: deckAverage,
      deckAttemptCount: scoredDeckAttemptCount,
      categoryBreakdowns: sortedCategories,
      difficultyBreakdowns: sortedDifficulties,
      questionReviews: List.unmodifiable(reviews),
    );
  }

  static List<AttemptBlankReview> _decodeBlankReviews(
    AttemptAnswerDetail row,
    List<AttemptQuestionOption> rawOptions,
  ) {
    final jsonStr = row.blankAnswersJson;
    if (jsonStr != null && jsonStr.isNotEmpty) {
      try {
        final decoded = jsonDecode(jsonStr);
        if (decoded is List) {
          final parsed = <AttemptBlankReview>[
            for (final (i, item) in decoded.indexed)
              if (item is Map)
                AttemptBlankReview(
                  optionId: item['optionId'] as String?,
                  position: (item['position'] as num?)?.toInt() ?? i,
                  blankLabel: item['blankLabel'] as String?,
                  response: (item['response'] as String?) ?? '',
                  correctAnswer: (item['correctAnswer'] as String?) ?? '',
                  isCorrect: item['isCorrect'] == true,
                ),
          ]..sort((a, b) => a.position.compareTo(b.position));
          if (parsed.isNotEmpty) return List.unmodifiable(parsed);
        }
      } on FormatException {
        // Fall through to option-based fallback for malformed rows.
      }
    }

    // Skipped fill-in-the-blank rows store blankAnswersJson = null; rebuild
    // expected blanks from the question's correct options so they still show.
    if (row.kind == QuestionKind.fillInTheBlank) {
      final correctOptions = [
        for (final opt in rawOptions)
          if (opt.role == OptionRole.correct) opt,
      ]..sort((a, b) => a.position.compareTo(b.position));

      return List.unmodifiable([
        for (final opt in correctOptions)
          AttemptBlankReview(
            optionId: opt.optionId,
            position: opt.position,
            blankLabel: opt.blankLabel,
            response: '',
            correctAnswer: opt.label,
            isCorrect: false,
          ),
      ]);
    }

    return const [];
  }
}

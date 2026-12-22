import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_db_constants.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';

class QuizAttempt {
  const QuizAttempt({
    required this.id,
    this.deckId,
    required this.mode,
    required this.status,
    required this.startedAt,
    this.finishedAt,
    required this.utcOffsetMinutes,
    this.questionIds = const [],
  });

  final String id;

  /// Null if the source deck was deleted; attempt history remains intact.
  final String? deckId;
  final AttemptMode mode;
  final AttemptStatus status;
  final DateTime startedAt;
  final DateTime? finishedAt;
  final int utcOffsetMinutes;

  /// Ordered snapshot of question IDs queued when this attempt started.
  /// Empty for legacy attempts or modes that don't persist a fixed queue.
  final List<String> questionIds;

  String get localDay =>
      QuizDay.fromDateTime(startedAt, utcOffsetMinutes: utcOffsetMinutes);

  bool get isInProgress => status == AttemptStatus.inProgress;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QuizAttempt &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          deckId == other.deckId &&
          mode == other.mode &&
          status == other.status &&
          startedAt == other.startedAt &&
          finishedAt == other.finishedAt &&
          utcOffsetMinutes == other.utcOffsetMinutes &&
          listEquals(questionIds, other.questionIds);

  @override
  int get hashCode => Object.hash(
    id,
    deckId,
    mode,
    status,
    startedAt,
    finishedAt,
    utcOffsetMinutes,
    Object.hashAll(questionIds),
  );
}

class AttemptAnswer {
  const AttemptAnswer({
    required this.id,
    required this.attemptId,
    this.questionId,
    this.selectedOptionId,
    required this.outcome,
    required this.timeMs,
    required this.answeredAt,
    this.textAnswer,
    this.blankAnswersJson,
  });

  final String id;
  final String attemptId;

  /// Null if the question was deleted; streak & day activity remain intact.
  final String? questionId;
  final String? selectedOptionId;
  final AnswerOutcome outcome;
  final int timeMs;
  final DateTime answeredAt;

  /// Raw typed response for identification questions (null otherwise/skipped).
  final String? textAnswer;

  /// JSON array of per-blank results for fill-in-the-blank submissions
  /// (null otherwise or when skipped).
  final String? blankAnswersJson;

  bool get countsTowardActivity =>
      outcome == AnswerOutcome.correct || outcome == AnswerOutcome.incorrect;

  ({int correct, int incorrect, int skipped}) get outcomeCounts =>
      countGranularOutcomes(
        outcome: outcome,
        blankAnswersJson: blankAnswersJson,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AttemptAnswer &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          attemptId == other.attemptId &&
          questionId == other.questionId &&
          selectedOptionId == other.selectedOptionId &&
          outcome == other.outcome &&
          timeMs == other.timeMs &&
          answeredAt == other.answeredAt &&
          textAnswer == other.textAnswer &&
          blankAnswersJson == other.blankAnswersJson;

  @override
  int get hashCode => Object.hash(
    id,
    attemptId,
    questionId,
    selectedOptionId,
    outcome,
    timeMs,
    answeredAt,
    textAnswer,
    blankAnswersJson,
  );
}

class AttemptSession {
  const AttemptSession({required this.attempt, required this.answers});

  final QuizAttempt attempt;
  final List<AttemptAnswer> answers;

  Set<String> get answeredQuestionIds => {
    for (final a in answers)
      if (a.questionId != null) a.questionId!,
  };

  int get correctCount =>
      answers.fold(0, (sum, a) => sum + a.outcomeCounts.correct);

  int get incorrectCount =>
      answers.fold(0, (sum, a) => sum + a.outcomeCounts.incorrect);

  int get skippedCount =>
      answers.fold(0, (sum, a) => sum + a.outcomeCounts.skipped);

  int get scoredCount => correctCount + incorrectCount;

  int get totalTimeMs => answers.fold(0, (sum, a) => sum + a.timeMs);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AttemptSession &&
          runtimeType == other.runtimeType &&
          attempt == other.attempt &&
          listEquals(answers, other.answers);

  @override
  int get hashCode => Object.hash(attempt, Object.hashAll(answers));
}

/// Computes granular outcome counts for a single persisted answer row.
///
/// Skipped rows always count as 1 skipped (never per blank). For submitted
/// `fillInTheBlank` answers, [blankAnswersJson] supplies per-blank
/// `correct`/`incorrect` counts (left-blank items count as `incorrect`).
({int correct, int incorrect, int skipped}) countGranularOutcomes({
  required AnswerOutcome outcome,
  required String? blankAnswersJson,
}) {
  if (outcome == AnswerOutcome.skipped) {
    return (correct: 0, incorrect: 0, skipped: 1);
  }

  if (blankAnswersJson != null && blankAnswersJson.isNotEmpty) {
    try {
      final decoded = jsonDecode(blankAnswersJson);
      if (decoded is List && decoded.isNotEmpty) {
        var correct = 0;
        var incorrect = 0;
        for (final item in decoded) {
          if (item is Map && item['isCorrect'] == true) {
            correct++;
          } else {
            incorrect++;
          }
        }
        return (correct: correct, incorrect: incorrect, skipped: 0);
      }
    } on FormatException {
      // Fall back to the parent row's outcome if legacy/corrupt JSON is hit.
    }
  }

  return switch (outcome) {
    AnswerOutcome.correct => (correct: 1, incorrect: 0, skipped: 0),
    AnswerOutcome.incorrect => (correct: 0, incorrect: 1, skipped: 0),
    _ => (correct: 0, incorrect: 0, skipped: 0),
  };
}

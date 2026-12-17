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
  });

  final String id;
  final String attemptId;

  /// Null if the question was deleted; streak & day activity remain intact.
  final String? questionId;
  final String? selectedOptionId;
  final AnswerOutcome outcome;
  final int timeMs;
  final DateTime answeredAt;

  bool get countsTowardActivity =>
      outcome == AnswerOutcome.correct || outcome == AnswerOutcome.incorrect;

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
          answeredAt == other.answeredAt;

  @override
  int get hashCode => Object.hash(
    id,
    attemptId,
    questionId,
    selectedOptionId,
    outcome,
    timeMs,
    answeredAt,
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
      answers.where((a) => a.outcome == AnswerOutcome.correct).length;

  int get incorrectCount =>
      answers.where((a) => a.outcome == AnswerOutcome.incorrect).length;

  int get skippedCount =>
      answers.where((a) => a.outcome == AnswerOutcome.skipped).length;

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

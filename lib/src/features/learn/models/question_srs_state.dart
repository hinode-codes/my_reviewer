import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';

class QuestionSrsState {
  const QuestionSrsState({
    required this.questionId,
    required this.state,
    required this.repetitions,
    required this.intervalMinutes,
    required this.easeFactor,
    required this.lapses,
    required this.dueAt,
    this.lastReviewedAt,
  });

  factory QuestionSrsState.initial(String questionId, {DateTime? now}) {
    return QuestionSrsState(
      questionId: questionId,
      state: SrsCardState.newCard,
      repetitions: 0,
      intervalMinutes: 0,
      easeFactor: 2.5,
      lapses: 0,
      dueAt: now ?? DateTime.now(),
      lastReviewedAt: null,
    );
  }

  final String questionId;
  final SrsCardState state;
  final int repetitions;
  final int intervalMinutes;
  final double easeFactor;
  final int lapses;
  final DateTime dueAt;
  final DateTime? lastReviewedAt;

  bool isDueAt(DateTime timestamp) =>
      state == SrsCardState.newCard || !dueAt.isAfter(timestamp);
}

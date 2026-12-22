// lib/src/features/learn/repositories/quiz_attempt_repository.dart
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/learn/db/dao/quiz_attempt_dao.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_db_constants.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_attempt.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/repositories/learn_row_mappers.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';
import 'package:my_reviewer/src/shared/utils/strings.dart';

extension AttemptSessionProgress on AttemptSession {
  /// Whether the user has acted on at least one question or card in this
  /// session.
  bool get hasProgress => answers.isNotEmpty;
}

class QuizAttemptRepository {
  QuizAttemptRepository(this._attemptDao);

  final QuizAttemptDao _attemptDao;

  Future<int> deleteCompletedQuizAttemptsByIds(List<String> attemptIds) =>
      _attemptDao.deleteCompletedQuizAttemptsByIds(attemptIds);

  Future<int> deleteCompletedQuizAttemptsForDecks({
    required List<String> deckIds,
    required bool includeDeletedDeck,
  }) => _attemptDao.deleteCompletedQuizAttemptsForDecks(
    deckIds: deckIds,
    includeDeletedDeck: includeDeletedDeck,
  );

  /// Starts a new attempt attributed to the calendar day at [startedAt] using
  /// [QuizDay.utcOffsetMinutes].
  Future<QuizAttempt> startAttempt({
    required String deckId,
    required AttemptMode mode,
    List<String> questionIds = const [],
    DateTime? startedAt,
    int? utcOffsetMinutes,
  }) async {
    final id = generateId();
    final start = startedAt ?? DateTime.now();
    final offset = utcOffsetMinutes ?? QuizDay.utcOffsetMinutes;
    final frozenQuestionIds = List<String>.unmodifiable(questionIds);

    await _attemptDao.insertAttempt(
      AttemptsDbModelCompanion.insert(
        id: Value(id),
        deckId: Value(deckId),
        mode: mode,
        startedAt: start,
        utcOffsetMinutes: offset,
        questionIdsJson: Value(jsonEncode(frozenQuestionIds)),
      ),
    );

    return QuizAttempt(
      id: id,
      deckId: deckId,
      mode: mode,
      status: AttemptStatus.inProgress,
      startedAt: start,
      utcOffsetMinutes: offset,
      questionIds: frozenQuestionIds,
    );
  }

  /// Resumes an existing in-progress session with progress for [deckId] +
  /// [mode] or starts a fresh one.
  Future<AttemptSession> startOrResumeSession({
    required String deckId,
    required AttemptMode mode,
    List<String> questionIds = const [],
  }) async {
    final existing = await getResumableSession(deckId, mode);
    if (existing != null) return existing;

    final attempt = await startAttempt(
      deckId: deckId,
      mode: mode,
      questionIds: questionIds,
    );
    return AttemptSession(attempt: attempt, answers: const []);
  }

  /// Loads the latest in-progress session for [deckId] and [mode], if any.
  Future<AttemptSession?> getInProgressSession(
    String deckId,
    AttemptMode mode,
  ) async {
    final row = await _attemptDao.getInProgress(deckId, mode);
    if (row == null) return null;

    final answers = await getAnswers(row.id);
    return AttemptSession(attempt: row.toDomain(), answers: answers);
  }

  /// Loads an in-progress session for [deckId] and [mode] only if the user has
  /// already acted on at least one item (`answers.isNotEmpty`).
  ///
  /// Untouched attempts with zero recorded actions are silently abandoned
  /// (reset) and `null` is returned so callers start fresh without prompting.
  Future<AttemptSession?> getResumableSession(
    String deckId,
    AttemptMode mode,
  ) async {
    final session = await getInProgressSession(deckId, mode);
    if (session == null) return null;

    if (!session.hasProgress) {
      await abandonAttempt(session.attempt.id);
      return null;
    }

    return session;
  }

  /// Records a single question outcome for [attemptId]. Note: skipped outcomes
  /// are persisted for session progress but excluded from activity and streaks.
  Future<AttemptAnswer> recordAnswer({
    required String attemptId,
    required String questionId,
    String? selectedOptionId,
    String? textAnswer,
    String? blankAnswersJson,
    required AnswerOutcome outcome,
    int timeMs = 0,
    DateTime? answeredAt,
  }) async {
    final id = generateId();
    final timestamp = answeredAt ?? DateTime.now();

    await _attemptDao.recordAnswer(
      AttemptAnswersDbModelCompanion.insert(
        id: Value(id),
        attemptId: attemptId,
        questionId: Value(questionId),
        selectedOptionId: Value(selectedOptionId),
        textAnswer: Value(textAnswer),
        blankAnswersJson: Value(blankAnswersJson),
        outcome: outcome,
        timeMs: Value(timeMs),
        answeredAt: timestamp,
      ),
    );

    return AttemptAnswer(
      id: id,
      attemptId: attemptId,
      questionId: questionId,
      selectedOptionId: selectedOptionId,
      textAnswer: textAnswer,
      blankAnswersJson: blankAnswersJson,
      outcome: outcome,
      timeMs: timeMs,
      answeredAt: timestamp,
    );
  }

  Future<AttemptAnswer> upsertAnswer({
    required String attemptId,
    required String questionId,
    String? selectedOptionId,
    String? textAnswer,
    String? blankAnswersJson,
    required AnswerOutcome outcome,
    int timeMs = 0,
    DateTime? answeredAt,
  }) async {
    final id = generateId();
    final timestamp = answeredAt ?? DateTime.now();

    await _attemptDao.upsertAnswer(
      AttemptAnswersDbModelCompanion.insert(
        id: Value(id),
        attemptId: attemptId,
        questionId: Value(questionId),
        selectedOptionId: Value(selectedOptionId),
        textAnswer: Value(textAnswer),
        blankAnswersJson: Value(blankAnswersJson),
        outcome: outcome,
        timeMs: Value(timeMs),
        answeredAt: timestamp,
      ),
    );

    return AttemptAnswer(
      id: id,
      attemptId: attemptId,
      questionId: questionId,
      selectedOptionId: selectedOptionId,
      textAnswer: textAnswer,
      blankAnswersJson: blankAnswersJson,
      outcome: outcome,
      timeMs: timeMs,
      answeredAt: timestamp,
    );
  }

  Future<List<AttemptAnswer>> getAnswers(String attemptId) async {
    final rows = await _attemptDao.getAnswers(attemptId);
    return [for (final row in rows) row.toDomain()];
  }

  Future<bool> completeAttempt(String attemptId, {DateTime? finishedAt}) async {
    final updated = await _attemptDao.closeAttempt(
      attemptId,
      status: AttemptStatus.completed,
      finishedAt: finishedAt ?? DateTime.now(),
    );
    return updated > 0;
  }

  Future<bool> abandonAttempt(String attemptId, {DateTime? finishedAt}) async {
    final updated = await _attemptDao.closeAttempt(
      attemptId,
      status: AttemptStatus.abandoned,
      finishedAt: finishedAt ?? DateTime.now(),
    );
    return updated > 0;
  }
}

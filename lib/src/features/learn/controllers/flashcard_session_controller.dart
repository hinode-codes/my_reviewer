import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/question_srs_state.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_attempt.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/repositories/deck_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/question_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/question_srs_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_attempt_repository.dart';
import 'package:my_reviewer/src/features/learn/services/anki_sm2_scheduler.dart';
import 'package:my_reviewer/src/features/learn/utils/fisher_yates_shuffle.dart';

class FlashcardSessionController extends ChangeNotifier {
  FlashcardSessionController({
    required this.deckId,
    required this._deckRepository,
    required this._questionRepository,
    required this._attemptRepository,
    required this._srsRepository,
    this._scheduler = const AnkiSm2Scheduler(),
  });

  final String deckId;
  final DeckRepository _deckRepository;
  final QuestionRepository _questionRepository;
  final QuizAttemptRepository _attemptRepository;
  final QuestionSrsRepository _srsRepository;
  final AnkiSm2Scheduler _scheduler;

  QuizDeck? _deck;
  QuizAttempt? _activeAttempt;
  AttemptSession? _pendingResumeSession;
  List<QuizQuestion> _allDeckQuestions = [];
  Map<String, QuestionSrsState> _srsByQuestionId = {};
  List<QuizQuestion> _remainingQuestions = [];
  final Set<String> _retriedQuestionIds = {};
  int _totalSessionQuestions = 0;
  DateTime? _nextDueAt;
  bool _isLoading = true;
  bool _isFlipped = false;
  int _reviewSequence = 0;
  DateTime? _cardShownAt;

  bool get isCurrentCardRetried {
    final question = currentQuestion;
    if (question == null) return false;
    return _retriedQuestionIds.contains(question.id);
  }

  QuizDeck? get deck => _deck;
  AttemptSession? get pendingResumeSession => _pendingResumeSession;
  List<QuizQuestion> get remainingQuestions =>
      List.unmodifiable(_remainingQuestions);
  QuizQuestion? get currentQuestion =>
      _remainingQuestions.isEmpty ? null : _remainingQuestions.first;

  int get cardsLeft => _remainingQuestions.length;
  int get totalSessionQuestions => _totalSessionQuestions;
  int get reviewedCount => (_totalSessionQuestions - _remainingQuestions.length)
      .clamp(0, _totalSessionQuestions);
  int get reviewSequence => _reviewSequence;

  double get progress => _totalSessionQuestions == 0
      ? 1.0
      : reviewedCount / _totalSessionQuestions;

  DateTime? get nextDueAt => _nextDueAt;
  bool get hasDeckQuestions => _allDeckQuestions.isNotEmpty;
  bool get isAllCaughtUp =>
      !_isLoading &&
      _pendingResumeSession == null &&
      _allDeckQuestions.isNotEmpty &&
      _totalSessionQuestions == 0;

  bool get isLoading => _isLoading;
  bool get isFlipped => _isFlipped;
  bool get canRestart =>
      !_isLoading &&
      _pendingResumeSession == null &&
      _allDeckQuestions.isNotEmpty;
  bool get isComplete =>
      !_isLoading &&
      _pendingResumeSession == null &&
      _totalSessionQuestions > 0 &&
      _remainingQuestions.isEmpty;

  Map<FlashcardRating, String> get currentIntervalPreviews {
    final question = currentQuestion;
    if (question == null) return const {};
    final srs =
        _srsByQuestionId[question.id] ?? QuestionSrsState.initial(question.id);
    return _scheduler.previewIntervals(srs);
  }

  List<QuizQuestion> _resolveRemainingForSession(
    AttemptSession session,
    DateTime now,
  ) {
    final answeredIds = session.answeredQuestionIds;
    final savedIds = session.attempt.questionIds;

    // Keep _nextDueAt fresh in case remaining is empty and the UI shows caught-up.
    final dueNow = _selectDueQuestions(now);

    if (savedIds.isEmpty) {
      // Fallback for legacy attempts without a persisted queue.
      return [
        for (final q in dueNow)
          if (!answeredIds.contains(q.id)) q,
      ];
    }

    final byId = {for (final q in _allDeckQuestions) q.id: q};
    return [
      for (final id in savedIds)
        if (!answeredIds.contains(id)) ?byId[id],
    ];
  }

  Future<void> initialize() async {
    _isLoading = true;
    _reviewSequence++;
    _isFlipped = false;
    _pendingResumeSession = null;
    _retriedQuestionIds.clear();
    notifyListeners();

    final results = await Future.wait([
      _deckRepository.getById(deckId),
      _questionRepository.watchByDeckId(deckId).first,
      _srsRepository.getByDeckId(deckId),
      _attemptRepository.getResumableSession(deckId, AttemptMode.flashcards),
    ]);

    _deck = results[0] as QuizDeck?;
    _allDeckQuestions = List<QuizQuestion>.of(results[1] as List<QuizQuestion>);
    _srsByQuestionId = results[2] as Map<String, QuestionSrsState>;
    final resumableSession = results[3] as AttemptSession?;

    if (_allDeckQuestions.isEmpty) {
      _remainingQuestions = const [];
      _totalSessionQuestions = 0;
      _nextDueAt = null;
      _isLoading = false;
      notifyListeners();
      return;
    }

    if (resumableSession != null) {
      final remaining = _resolveRemainingForSession(
        resumableSession,
        DateTime.now(),
      );

      // Guard against stale attempts where every card was already answered
      // (e.g., app closed between recordAnswer and completeAttempt). Remove this
      // block if you prefer showing the completion screen instead.
      if (remaining.isEmpty) {
        await _attemptRepository.completeAttempt(resumableSession.attempt.id);
        await _startFreshAttempt(includeNonDue: false);
        return;
      }

      _pendingResumeSession = resumableSession;
      _totalSessionQuestions =
          resumableSession.answeredQuestionIds.length + remaining.length;
      _isLoading = false;
      notifyListeners();
      return;
    }

    await _startFreshAttempt(includeNonDue: false);
  }

  List<QuizQuestion> _selectDueQuestions(DateTime now) {
    final overdueReview = <QuizQuestion>[];
    final brandNew = <QuizQuestion>[];
    DateTime? earliestFutureDue;

    for (final q in _allDeckQuestions) {
      final srs = _srsByQuestionId[q.id];
      if (srs == null || srs.state == SrsCardState.newCard) {
        brandNew.add(q);
      } else if (srs.isDueAt(now)) {
        overdueReview.add(q);
      } else if (earliestFutureDue == null ||
          srs.dueAt.isBefore(earliestFutureDue)) {
        earliestFutureDue = srs.dueAt;
      }
    }

    _nextDueAt = earliestFutureDue;
    return [
      ...fisherYatesShuffle(overdueReview),
      ...fisherYatesShuffle(brandNew),
    ];
  }

  Future<void> resumeExistingSession() async {
    final session = _pendingResumeSession;
    if (session == null) return;

    _reviewSequence++;
    _isLoading = true;
    _pendingResumeSession = null;
    _retriedQuestionIds.clear();
    notifyListeners();

    final remaining = _resolveRemainingForSession(session, DateTime.now());
    _activeAttempt = session.attempt;
    _totalSessionQuestions =
        session.answeredQuestionIds.length + remaining.length;
    _remainingQuestions = remaining;
    _isFlipped = false;
    _cardShownAt = _remainingQuestions.isNotEmpty ? DateTime.now() : null;

    if (_remainingQuestions.isEmpty) {
      await _attemptRepository.completeAttempt(session.attempt.id);
      _activeAttempt = null;
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> restartExistingSession() async {
    final session = _pendingResumeSession;
    _reviewSequence++;
    _isLoading = true;
    _pendingResumeSession = null;
    _retriedQuestionIds.clear();
    notifyListeners();

    if (session != null) {
      await _attemptRepository.abandonAttempt(session.attempt.id);
    }

    await _reloadDeckAndSrs();
    await _startFreshAttempt(includeNonDue: false);
  }

  /// Reloads deck questions and SRS schedules, abandons any active attempt,
  /// and starts a fresh due-card session.
  Future<void> restart() async {
    _isLoading = true;
    _isFlipped = false;
    _pendingResumeSession = null;
    _retriedQuestionIds.clear();
    notifyListeners();

    final currentAttempt = _activeAttempt;
    if (currentAttempt != null) {
      await _attemptRepository.abandonAttempt(currentAttempt.id);
      _activeAttempt = null;
    }

    await _reloadDeckAndSrs();
    await _startFreshAttempt(includeNonDue: false);
  }

  /// Starts a review-all session even when no cards are currently due.
  Future<void> studyAhead() async {
    _isLoading = true;
    _isFlipped = false;
    _pendingResumeSession = null;
    _retriedQuestionIds.clear();
    notifyListeners();

    final currentAttempt = _activeAttempt;
    if (currentAttempt != null) {
      await _attemptRepository.abandonAttempt(currentAttempt.id);
      _activeAttempt = null;
    }

    await _reloadDeckAndSrs();
    await _startFreshAttempt(includeNonDue: true);
  }

  Future<void> _reloadDeckAndSrs() async {
    final results = await Future.wait([
      _deckRepository.getById(deckId),
      _questionRepository.watchByDeckId(deckId).first,
      _srsRepository.getByDeckId(deckId),
    ]);

    _deck = results[0] as QuizDeck?;
    _allDeckQuestions = List<QuizQuestion>.of(results[1] as List<QuizQuestion>);
    _srsByQuestionId = results[2] as Map<String, QuestionSrsState>;
  }

  Future<void> _startFreshAttempt({required bool includeNonDue}) async {
    final now = DateTime.now();
    final queue = includeNonDue
        ? fisherYatesShuffle(_allDeckQuestions)
        : _selectDueQuestions(now);

    if (queue.isEmpty) {
      _remainingQuestions = const [];
      _totalSessionQuestions = 0;
      _activeAttempt = null;
      _isFlipped = false;
      _cardShownAt = null;
      _isLoading = false;
      notifyListeners();
      return;
    }

    _reviewSequence++;
    _activeAttempt = await _attemptRepository.startAttempt(
      deckId: deckId,
      mode: AttemptMode.flashcards,
      questionIds: [for (final q in queue) q.id],
    );
    _totalSessionQuestions = queue.length;
    _remainingQuestions = queue;
    _isFlipped = false;
    _cardShownAt = now;
    _isLoading = false;
    notifyListeners();
  }

  void flipCurrentCard() {
    if (_isFlipped || _remainingQuestions.isEmpty) return;
    _isFlipped = true;
    notifyListeners();
  }

  /// Rates the flipped card using Anki SM-2:
  /// - First [FlashcardRating.again] in a session: updates SM-2 lapse state and
  ///   re-queues the card once after up to 3 cards for active reinforcement.
  /// - Subsequent [FlashcardRating.again] or [hard] / [good] / [easy]: updates
  ///   SM-2 interval, removes the card from the active stack, and logs
  ///   [AnswerOutcome.reviewed].
  Future<void> rateCurrentCard(FlashcardRating rating) async {
    if (_remainingQuestions.isEmpty) return;

    _reviewSequence++;
    final card = _remainingQuestions.first;
    final attempt = _activeAttempt;
    final now = DateTime.now();
    final elapsedMs = _cardShownAt == null
        ? 0
        : now.difference(_cardShownAt!).inMilliseconds.clamp(0, 3600000);

    final tail = _remainingQuestions.sublist(1);
    final shouldRequeueOnce =
        rating == FlashcardRating.again &&
        !_retriedQuestionIds.contains(card.id);

    final currentSrs =
        _srsByQuestionId[card.id] ??
        QuestionSrsState.initial(card.id, now: now);
    final scheduledSrs = _scheduler.schedule(currentSrs, rating, now: now);
    final updatedSrs = shouldRequeueOnce
        ? QuestionSrsState(
            questionId: scheduledSrs.questionId,
            state: scheduledSrs.state,
            repetitions: scheduledSrs.repetitions,
            intervalMinutes: 0,
            easeFactor: scheduledSrs.easeFactor,
            lapses: scheduledSrs.lapses,
            dueAt: now,
            lastReviewedAt: scheduledSrs.lastReviewedAt,
          )
        : scheduledSrs;
    _srsByQuestionId = {..._srsByQuestionId, card.id: updatedSrs};

    if (shouldRequeueOnce) {
      _retriedQuestionIds.add(card.id);
      final insertIndex = math.min(3, tail.length);
      _remainingQuestions = [
        ...tail.sublist(0, insertIndex),
        card,
        ...tail.sublist(insertIndex),
      ];
    } else {
      _remainingQuestions = tail;
    }

    _isFlipped = false;
    _cardShownAt = _remainingQuestions.isNotEmpty ? now : null;
    notifyListeners();

    await _srsRepository.save(updatedSrs);

    if (!shouldRequeueOnce && attempt != null) {
      await _attemptRepository.recordAnswer(
        attemptId: attempt.id,
        questionId: card.id,
        selectedOptionId: null,
        outcome: AnswerOutcome.reviewed,
        timeMs: elapsedMs,
        answeredAt: now,
      );

      if (_remainingQuestions.isEmpty) {
        await _attemptRepository.completeAttempt(attempt.id, finishedAt: now);
        _activeAttempt = null;
      }
    }
  }
}

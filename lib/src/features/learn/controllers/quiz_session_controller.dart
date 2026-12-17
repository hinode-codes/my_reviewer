import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_attempt.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_enums.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_session_stats.dart';
import 'package:my_reviewer/src/features/learn/repositories/deck_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/question_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_attempt_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_category_repository.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';

enum QuizScene { loading, empty, resumePrompt, question, retryPrompt, results }

class QuizSessionController extends ChangeNotifier {
  QuizSessionController({
    required this.deckId,
    required this._deckRepository,
    required this._questionRepository,
    required this._categoryRepository,
    required this._attemptRepository,
  });

  final String deckId;
  final DeckRepository _deckRepository;
  final QuestionRepository _questionRepository;
  final QuizCategoryRepository _categoryRepository;
  final QuizAttemptRepository _attemptRepository;

  final math.Random _random = math.Random();
  final Stopwatch _sessionStopwatch = Stopwatch();
  final Stopwatch _questionStopwatch = Stopwatch();

  QuizScene _scene = QuizScene.loading;
  QuizScene get scene => _scene;

  String _deckTitle = '';
  String get deckTitle => _deckTitle;

  String? _attemptId;
  String? _completedAttemptId;
  String? get completedAttemptId => _completedAttemptId;

  AttemptSession? _resumableSession;
  List<QuizQuestion> _rawQuestions = const [];
  Map<String, String> _categoryNames = const {};

  List<QuizSessionQuestion> _allQuestions = const [];
  List<QuizSessionQuestion> _activeQueue = const [];
  final Map<String, QuizQuestionResult> _resultsByQuestionId = {};

  int get totalDeckQuestions => _allQuestions.length;

  int get resumableAnsweredCount {
    final pending = _resumableSession;
    if (pending == null) return 0;
    final currentIds = {for (final q in _allQuestions) q.id};
    return {
      for (final a in pending.answers)
        if (a.questionId != null && currentIds.contains(a.questionId))
          a.questionId!,
    }.length;
  }

  int _currentIndex = 0;
  int get currentIndex => _currentIndex;
  int get queueLength => _activeQueue.length;

  QuizSessionQuestion? get currentQuestion =>
      _currentIndex >= 0 && _currentIndex < _activeQueue.length
      ? _activeQueue[_currentIndex]
      : null;

  String? _selectedOptionId;
  String? get selectedOptionId => _selectedOptionId;

  bool _isCurrentAnswered = false;
  bool get isCurrentAnswered => _isCurrentAnswered;

  bool _isRetryRound = false;
  bool get isRetryRound => _isRetryRound;

  int _currentStreak = 0;
  int get currentStreak => _currentStreak;

  int _bestStreak = 0;
  int get bestStreak => _bestStreak;

  int _initialElapsedMs = 0;
  int get initialElapsedMs => _initialElapsedMs;

  int? _finalElapsedMs;
  int? get finalElapsedMs => _finalElapsedMs;

  bool get isTimerRunning =>
      _scene == QuizScene.question && _finalElapsedMs == null;

  String _resultHeadline = '';
  String get resultHeadline => _resultHeadline;

  QuizSessionSummary? _summary;
  QuizSessionSummary? get summary => _summary;

  bool _disposed = false;

  int get answeredCount => _resultsByQuestionId.values
      .where((r) => r.outcome != AnswerOutcome.skipped)
      .length;

  int get correctCount =>
      _resultsByQuestionId.values.where((r) => r.isCorrect).length;

  double get progress {
    if (_activeQueue.isEmpty) return 0;
    final completed = _currentIndex + (_isCurrentAnswered ? 1 : 0);
    return (completed / _activeQueue.length).clamp(0.0, 1.0);
  }

  List<QuizSessionQuestion> get missedOrSkippedQuestions => [
    for (final q in _allQuestions)
      if (!(_resultsByQuestionId[q.id]?.isCorrect ?? false)) q,
  ];

  Future<void> initialize() async {
    _scene = QuizScene.loading;
    _notify();

    final deck = await _deckRepository.getById(deckId);
    _deckTitle = deck?.name ?? t.learn.quizSession.title;

    final questions = await _questionRepository.watchByDeckId(deckId).first;
    if (questions.isEmpty) {
      _rawQuestions = const [];
      _allQuestions = const [];
      _scene = QuizScene.empty;
      _notify();
      return;
    }

    final categories = await _categoryRepository.watchAll().first;
    _rawQuestions = questions;
    _categoryNames = {for (final c in categories) c.id: c.name};
    _allQuestions = _buildShuffledSessionQuestions();

    final resumable = await _attemptRepository.getResumableSession(
      deckId,
      AttemptMode.quiz,
    );
    if (resumable != null) {
      final currentIds = {for (final q in _allQuestions) q.id};
      final hasLiveAnswer = resumable.answers.any(
        (a) => a.questionId != null && currentIds.contains(a.questionId),
      );
      if (hasLiveAnswer) {
        _resumableSession = resumable;
        _scene = QuizScene.resumePrompt;
        _notify();
        return;
      }
      await _attemptRepository.abandonAttempt(resumable.attempt.id);
    }

    await _startNewAttempt();
  }

  Future<void> resetAndStartFresh() async {
    final pending = _resumableSession;
    _resumableSession = null;
    if (pending != null) {
      await _attemptRepository.abandonAttempt(pending.attempt.id);
    }
    await _startNewAttempt();
  }

  Future<void> continueSavedSession() async {
    final pending = _resumableSession;
    if (pending == null) {
      await _startNewAttempt();
      return;
    }

    _resumableSession = null;
    _attemptId = pending.attempt.id;
    _completedAttemptId = null;
    _allQuestions = _buildShuffledSessionQuestions();
    _resultsByQuestionId.clear();

    final questionsById = {for (final q in _allQuestions) q.id: q};
    var streak = 0;
    var bestStreak = 0;
    var accruedMs = 0;

    for (final answer in pending.answers) {
      final qId = answer.questionId;
      if (qId == null) continue;
      final sessionQuestion = questionsById[qId];
      if (sessionQuestion == null) continue;

      _resultsByQuestionId[qId] = QuizQuestionResult(
        question: sessionQuestion,
        outcome: answer.outcome,
        selectedOptionId: answer.selectedOptionId,
        timeMs: answer.timeMs,
      );

      accruedMs += answer.timeMs;
      if (answer.outcome == AnswerOutcome.correct) {
        streak++;
        if (streak > bestStreak) bestStreak = streak;
      } else {
        streak = 0;
      }
    }

    _currentStreak = streak;
    _bestStreak = bestStreak;
    _initialElapsedMs = accruedMs;
    _finalElapsedMs = null;
    _isRetryRound = false;
    _selectedOptionId = null;
    _isCurrentAnswered = false;
    _summary = null;
    _resultHeadline = '';

    final alreadyCompleted = [
      for (final q in _allQuestions)
        if (_resultsByQuestionId.containsKey(q.id)) q,
    ];
    final remaining = [
      for (final q in _allQuestions)
        if (!_resultsByQuestionId.containsKey(q.id)) q,
    ]..shuffle(_random);

    _sessionStopwatch
      ..reset()
      ..start();

    if (remaining.isNotEmpty) {
      _activeQueue = [...alreadyCompleted, ...remaining];
      _currentIndex = alreadyCompleted.length;
      _questionStopwatch
        ..reset()
        ..start();
      _scene = QuizScene.question;
      _notify();
      return;
    }

    _sessionStopwatch.stop();
    if (missedOrSkippedQuestions.isNotEmpty) {
      _scene = QuizScene.retryPrompt;
      _notify();
      return;
    }

    await finishAndShowResults();
  }

  Future<void> restartQuiz() async {
    if (_rawQuestions.isEmpty) return;
    await _startNewAttempt();
  }

  List<QuizSessionQuestion> _buildShuffledSessionQuestions() {
    final uncategorized = t.learn.quizSession.results.uncategorized;
    final list = [
      for (final q in _rawQuestions)
        QuizSessionQuestion(
          question: q,
          options: List.unmodifiable(List.of(q.options)..shuffle(_random)),
          categoryName: q.categoryId != null
              ? (_categoryNames[q.categoryId] ?? uncategorized)
              : uncategorized,
        ),
    ]..shuffle(_random);
    return list;
  }

  Future<void> _startNewAttempt() async {
    final attempt = await _attemptRepository.startAttempt(
      deckId: deckId,
      mode: AttemptMode.quiz,
    );
    _attemptId = attempt.id;
    _completedAttemptId = null;

    _allQuestions = _buildShuffledSessionQuestions();
    _resultsByQuestionId.clear();
    _activeQueue = List.of(_allQuestions);
    _currentIndex = 0;
    _selectedOptionId = null;
    _isCurrentAnswered = false;
    _isRetryRound = false;
    _currentStreak = 0;
    _bestStreak = 0;
    _initialElapsedMs = 0;
    _finalElapsedMs = null;
    _summary = null;
    _resultHeadline = '';

    _sessionStopwatch
      ..reset()
      ..start();
    _questionStopwatch
      ..reset()
      ..start();

    _scene = QuizScene.question;
    _notify();
  }

  Future<void> selectOption(QuestionOption option) async {
    if (_scene != QuizScene.question || _isCurrentAnswered) return;
    final current = currentQuestion;
    if (current == null) return;

    _isCurrentAnswered = true;
    _selectedOptionId = option.id;

    final isCorrect = option.role == OptionRole.correct;
    final outcome = isCorrect ? AnswerOutcome.correct : AnswerOutcome.incorrect;

    if (isCorrect) {
      _currentStreak++;
      if (_currentStreak > _bestStreak) {
        _bestStreak = _currentStreak;
      }
    } else {
      _currentStreak = 0;
    }

    final elapsedQuestionMs = _questionStopwatch.elapsedMilliseconds;
    _questionStopwatch.stop();

    final totalQuestionMs =
        (_resultsByQuestionId[current.id]?.timeMs ?? 0) + elapsedQuestionMs;

    _resultsByQuestionId[current.id] = QuizQuestionResult(
      question: current,
      outcome: outcome,
      selectedOptionId: option.id,
      timeMs: totalQuestionMs,
    );

    _notify();

    await _persistAnswer(
      questionId: current.id,
      selectedOptionId: option.id,
      outcome: outcome,
      timeMs: totalQuestionMs,
    );
  }

  Future<void> skipCurrentQuestion() async {
    if (_scene != QuizScene.question || _isCurrentAnswered) return;
    final current = currentQuestion;
    if (current == null) return;

    _currentStreak = 0;
    final elapsedQuestionMs = _questionStopwatch.elapsedMilliseconds;
    final totalQuestionMs =
        (_resultsByQuestionId[current.id]?.timeMs ?? 0) + elapsedQuestionMs;

    _resultsByQuestionId[current.id] = QuizQuestionResult(
      question: current,
      outcome: AnswerOutcome.skipped,
      selectedOptionId: null,
      timeMs: totalQuestionMs,
    );

    await _persistAnswer(
      questionId: current.id,
      selectedOptionId: null,
      outcome: AnswerOutcome.skipped,
      timeMs: totalQuestionMs,
    );

    await _advanceOrComplete();
  }

  Future<void> goToNextQuestion() async {
    if (_scene != QuizScene.question || !_isCurrentAnswered) return;
    await _advanceOrComplete();
  }

  Future<void> _advanceOrComplete() async {
    if (_currentIndex + 1 < _activeQueue.length) {
      _currentIndex++;
      _selectedOptionId = null;
      _isCurrentAnswered = false;
      _questionStopwatch
        ..reset()
        ..start();
      _notify();
      return;
    }

    _sessionStopwatch.stop();
    _questionStopwatch.stop();

    if (!_isRetryRound && missedOrSkippedQuestions.isNotEmpty) {
      _scene = QuizScene.retryPrompt;
      _notify();
      return;
    }

    await finishAndShowResults();
  }

  void startRetryRound() {
    if (_scene != QuizScene.retryPrompt || _isRetryRound) return;
    final toRetry = missedOrSkippedQuestions..shuffle(_random);
    if (toRetry.isEmpty) {
      unawaited(finishAndShowResults());
      return;
    }

    _isRetryRound = true;
    _activeQueue = [
      for (final q in toRetry)
        QuizSessionQuestion(
          question: q.question,
          options: List.unmodifiable(List.of(q.options)..shuffle(_random)),
          categoryName: q.categoryName,
        ),
    ];
    _currentIndex = 0;
    _selectedOptionId = null;
    _isCurrentAnswered = false;
    _scene = QuizScene.question;

    _sessionStopwatch.start();
    _questionStopwatch
      ..reset()
      ..start();

    _notify();
  }

  Future<void> finishAndShowResults() async {
    _sessionStopwatch.stop();
    _questionStopwatch.stop();

    final totalMs = _initialElapsedMs + _sessionStopwatch.elapsedMilliseconds;
    _finalElapsedMs = totalMs;

    final computed = QuizSessionSummary.compute(
      questions: _allQuestions,
      resultsByQuestionId: _resultsByQuestionId,
      bestStreak: _bestStreak,
      totalTimeMs: totalMs,
    );
    _summary = computed;
    _resultHeadline = QuizPerformanceHeadline.pick(
      computed.correctPercent,
      _random,
    );

    final attemptId = _attemptId;
    if (attemptId != null) {
      _completedAttemptId = attemptId;
      _attemptId = null;
    }

    _scene = QuizScene.results;
    _notify();

    if (attemptId != null) {
      await _attemptRepository.completeAttempt(attemptId);
    }
  }

  Future<void> _persistAnswer({
    required String questionId,
    required String? selectedOptionId,
    required AnswerOutcome outcome,
    required int timeMs,
  }) async {
    final attemptId = _attemptId;
    if (attemptId == null) return;

    await _attemptRepository.upsertAnswer(
      attemptId: attemptId,
      questionId: questionId,
      selectedOptionId: selectedOptionId,
      outcome: outcome,
      timeMs: timeMs,
    );
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _sessionStopwatch.stop();
    _questionStopwatch.stop();
    super.dispose();
  }
}

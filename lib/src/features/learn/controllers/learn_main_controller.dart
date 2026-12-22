import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_db_constants.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_activity.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_question.dart';
import 'package:my_reviewer/src/features/learn/models/streak_calculator.dart';
import 'package:my_reviewer/src/features/learn/repositories/deck_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/question_srs_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_activity_repository.dart';
import 'package:my_reviewer/src/features/learn/utils/streak_calculator.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LearnMainController extends ChangeNotifier {
  LearnMainController({
    int initialDailyGoal = 10,
    String? initialDismissedFocusAttemptId,
    this._onDismissFocusAttempt,
  }) : _dailyGoal = initialDailyGoal,
       _dismissedFocusAttemptId = initialDismissedFocusAttemptId,
       _hasLoadedDismissedId = initialDismissedFocusAttemptId != null,
       _deckRepo = getIt<DeckRepository>(),
       _activityRepo = getIt<QuizActivityRepository>(),
       _srsRepo = getIt<QuestionSrsRepository>() {
    if (!_hasLoadedDismissedId) {
      unawaited(_loadDismissedFocusAttempt());
    }
    _subscribe();
  }

  static const int _recentDaysCount = 7;
  static const int _deckLimit = 100;
  static const int _missedLimit = 20;
  static const int _minCategoryAnswersForWeakness = 3;
  static const double _weakCategoryThreshold = 0.80;
  static const String _historyStartDay = '1970-01-01';
  static const String _dismissedFocusAttemptKey =
      'learn_dismissed_focus_attempt_id';

  final DeckRepository _deckRepo;
  final QuizActivityRepository _activityRepo;
  final QuestionSrsRepository _srsRepo;
  final ValueChanged<String>? _onDismissFocusAttempt;

  StreamSubscription<List<DailyQuizActivity>>? _dailySub;
  StreamSubscription<List<DeckSummary>>? _decksSub;
  StreamSubscription<Map<String, int>>? _dueCountsSub;
  StreamSubscription<List<MostMissedQuestion>>? _missedSub;
  StreamSubscription<List<CategoryPerformance>>? _categoryAccuracySub;
  StreamSubscription<String?>? _latestAttemptSub;

  bool _disposed = false;
  bool _isLoadingDecks = true;
  bool get isLoadingDecks => _isLoadingDecks;

  int _dailyGoal;
  int get dailyGoal => _dailyGoal;

  List<DailyQuizActivity> _allDailyActivities = const [];

  DailyQuizActivity _todayActivity = DailyQuizActivity.empty(QuizDay.today());
  DailyQuizActivity get todayActivity => _todayActivity;

  List<DailyQuizActivity> _recentDays = _buildEmptyWindow(QuizDay.today());
  List<DailyQuizActivity> get recentDays => _recentDays;

  StreakSummary _streak = StreakSummary.empty;
  StreakSummary get streak => _streak;

  List<DeckSummary> _decks = const [];
  List<DeckSummary> get decks => _decks;

  Map<String, int> _dueCountsByDeck = const {};
  int dueCountForDeck(String deckId) => _dueCountsByDeck[deckId] ?? 0;

  List<MostMissedQuestion> _missedQuestions = const [];
  List<MostMissedQuestion> get missedQuestions => _missedQuestions;
  int get missedQuestionCount => _missedQuestions.length;

  CategoryPerformance? _weakestCategory;
  CategoryPerformance? get weakestCategory => _weakestCategory;

  String? _latestCompletedAttemptId;
  String? _dismissedFocusAttemptId;
  bool _hasLoadedDismissedId;

  bool get showFocusArea {
    if (!_hasLoadedDismissedId || _missedQuestions.isEmpty) return false;
    final latestId = _latestCompletedAttemptId;
    if (latestId == null) return false;
    return latestId != _dismissedFocusAttemptId;
  }

  Future<void> _loadDismissedFocusAttempt() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (_disposed) return;
      _dismissedFocusAttemptId ??= prefs.getString(_dismissedFocusAttemptKey);
    } on Exception catch (err) {
      logger.error('Failed loading dismissed focus attempt: $err');
    } finally {
      _hasLoadedDismissedId = true;
      if (!_disposed) notifyListeners();
    }
  }

  Future<void> dismissFocusArea() async {
    final attemptId =
        _latestCompletedAttemptId ??
        await _activityRepo.watchLatestCompletedQuizAttemptId().first;
    if (attemptId == null || _dismissedFocusAttemptId == attemptId) return;

    _latestCompletedAttemptId ??= attemptId;
    _dismissedFocusAttemptId = attemptId;
    _hasLoadedDismissedId = true;
    if (!_disposed) notifyListeners();

    if (_onDismissFocusAttempt != null) {
      _onDismissFocusAttempt(attemptId);
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_dismissedFocusAttemptKey, attemptId);
    } on Exception catch (err) {
      logger.error('Failed saving dismissed focus attempt: $err');
    }
  }

  void syncDailyGoal(int goal) {
    if (_dailyGoal == goal) return;
    _dailyGoal = goal;
    _recomputeStreak();
    notifyListeners();
  }

  void _recomputeStreak() {
    _streak = StreakCalculator.calculateFromActivities(
      _allDailyActivities,
      dailyGoal: _dailyGoal,
      today: QuizDay.today(),
    );
  }

  void _subscribe() {
    final today = QuizDay.today();

    _dailySub = _activityRepo
        .watchDailyActivity(fromDay: _historyStartDay, toDay: today)
        .listen(
          (rows) {
            if (_disposed) return;
            final currentToday = QuizDay.today();
            _allDailyActivities = List.unmodifiable(rows);
            final byDay = {for (final r in rows) r.day: r};

            _todayActivity =
                byDay[currentToday] ?? DailyQuizActivity.empty(currentToday);
            _recentDays = List.unmodifiable([
              for (var i = _recentDaysCount - 1; i >= 0; i--)
                () {
                  final day = QuizDay.addDays(currentToday, -i);
                  return byDay[day] ?? DailyQuizActivity.empty(day);
                }(),
            ]);
            _recomputeStreak();
            notifyListeners();
          },
          onError: (Object err) =>
              logger.error('Failed watching daily activity: $err'),
        );

    _decksSub = _deckRepo
        .watchDecks(limit: _deckLimit)
        .listen(
          (items) {
            if (_disposed) return;
            _isLoadingDecks = false;
            _decks = List.unmodifiable(items);
            notifyListeners();
          },
          onError: (Object err) {
            if (_disposed) return;
            _isLoadingDecks = false;
            logger.error('Failed watching decks: $err');
            notifyListeners();
          },
        );

    _dueCountsSub = _srsRepo.watchDueCountsByDeck().listen(
      (counts) {
        if (_disposed) return;
        _dueCountsByDeck = Map.unmodifiable(counts);
        notifyListeners();
      },
      onError: (Object err) =>
          logger.error('Failed watching due flashcard counts: $err'),
    );

    _missedSub = _activityRepo.watchMostMissed(limit: _missedLimit).listen(
      (items) {
        if (_disposed) return;
        _missedQuestions = List.unmodifiable(items);
        notifyListeners();
      },
      onError: (Object err) =>
          logger.error('Failed watching missed questions: $err'),
    );

    _latestAttemptSub = _activityRepo
        .watchLatestCompletedQuizAttemptId()
        .listen(
          (attemptId) {
            if (_disposed || _latestCompletedAttemptId == attemptId) return;
            _latestCompletedAttemptId = attemptId;
            notifyListeners();
          },
          onError: (Object err) =>
              logger.error('Failed watching latest quiz attempt: $err'),
        );

    _categoryAccuracySub = _activityRepo.watchCategoryAccuracy().listen(
      (categories) {
        if (_disposed) return;
        CategoryPerformance? weakest;
        var lowestAccuracy = _weakCategoryThreshold;

        for (final category in categories) {
          final scored = category.correct + category.incorrect;
          if (category.answered < _minCategoryAnswersForWeakness ||
              scored == 0) {
            continue;
          }
          final accuracy = category.correct / scored;
          if (accuracy < lowestAccuracy) {
            lowestAccuracy = accuracy;
            weakest = category;
          }
        }

        _weakestCategory = weakest;
        notifyListeners();
      },
      onError: (Object err) =>
          logger.error('Failed watching category accuracy: $err'),
    );
  }

  Future<List<QuizQuestion>> loadMissedQuestions() {
    return _activityRepo.getMissedQuestions(limit: _missedLimit);
  }

  /// Deletes a deck while preserving its historical attempts and streak days.
  Future<void> deleteDeck(String deckId) async {
    await _deckRepo.delete(deckId);
  }

  static List<DailyQuizActivity> _buildEmptyWindow(String today) =>
      List.unmodifiable([
        for (var i = _recentDaysCount - 1; i >= 0; i--)
          DailyQuizActivity.empty(QuizDay.addDays(today, -i)),
      ]);

  @override
  void dispose() {
    _disposed = true;
    unawaited(_dailySub?.cancel());
    unawaited(_decksSub?.cancel());
    unawaited(_dueCountsSub?.cancel());
    unawaited(_missedSub?.cancel());
    unawaited(_latestAttemptSub?.cancel());
    unawaited(_categoryAccuracySub?.cancel());
    super.dispose();
  }
}

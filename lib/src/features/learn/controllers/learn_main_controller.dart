import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/features/learn/db/quiz_db_constants.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_activity.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/streak_calculator.dart';
import 'package:my_reviewer/src/features/learn/repositories/deck_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_activity_repository.dart';
import 'package:my_reviewer/src/features/learn/utils/streak_calculator.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';

class LearnMainController extends ChangeNotifier {
  LearnMainController()
    : _deckRepo = getIt<DeckRepository>(),
      _activityRepo = getIt<QuizActivityRepository>() {
    _subscribe();
  }

  static const int _recentDaysCount = 7;
  static const int _deckLimit = 100;

  final DeckRepository _deckRepo;
  final QuizActivityRepository _activityRepo;

  StreamSubscription<List<DailyQuizActivity>>? _dailySub;
  StreamSubscription<List<String>>? _activeDaysSub;
  StreamSubscription<List<DeckSummary>>? _decksSub;

  bool _disposed = false;
  bool _isLoadingDecks = true;
  bool get isLoadingDecks => _isLoadingDecks;

  DailyQuizActivity _todayActivity = DailyQuizActivity.empty(QuizDay.today());
  DailyQuizActivity get todayActivity => _todayActivity;

  List<DailyQuizActivity> _recentDays = _buildEmptyWindow(QuizDay.today());
  List<DailyQuizActivity> get recentDays => _recentDays;

  StreakSummary _streak = StreakSummary.empty;
  StreakSummary get streak => _streak;

  List<DeckSummary> _decks = const [];
  List<DeckSummary> get decks => _decks;

  void _subscribe() {
    final today = QuizDay.today();
    final fromDay = QuizDay.addDays(today, -(_recentDaysCount - 1));

    _dailySub = _activityRepo
        .watchDailyActivity(fromDay: fromDay, toDay: today)
        .listen(
          (rows) {
            if (_disposed) return;
            final currentToday = QuizDay.today();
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
            notifyListeners();
          },
          onError: (Object err) =>
              logger.error('Failed watching daily activity: $err'),
        );

    _activeDaysSub = _activityRepo.watchActiveDays().listen(
      (days) {
        if (_disposed) return;
        _streak = StreakCalculator.calculate(days);
        notifyListeners();
      },
      onError: (Object err) =>
          logger.error('Failed watching active days: $err'),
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
    unawaited(_activeDaysSub?.cancel());
    unawaited(_decksSub?.cancel());
    super.dispose();
  }
}

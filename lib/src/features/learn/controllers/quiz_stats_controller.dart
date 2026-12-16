import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_activity.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_stats_models.dart';
import 'package:my_reviewer/src/features/learn/repositories/deck_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_activity_repository.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';

class QuizStatsController extends ChangeNotifier {
  QuizStatsController({
    QuizActivityRepository? activityRepository,
    DeckRepository? deckRepository,
  }) : _activityRepo = activityRepository ?? getIt<QuizActivityRepository>(),
       _deckRepo = deckRepository ?? getIt<DeckRepository>() {
    _subscribe();
  }

  static const int _deckLimit = 100;

  final QuizActivityRepository _activityRepo;
  final DeckRepository _deckRepo;

  StreamSubscription<List<CompletedQuizAttemptRecord>>? _attemptsSub;
  StreamSubscription<List<DeckSummary>>? _decksSub;
  StreamSubscription<List<CategoryPerformance>>? _categoriesSub;

  bool _disposed = false;
  bool _loadedAttempts = false;
  bool _loadedDecks = false;

  bool get isLoading => !_loadedAttempts || !_loadedDecks;

  List<CompletedQuizAttemptRecord> _attempts = const [];
  Map<String, String> _activeDeckNames = const {};
  List<CategoryPerformance> _categories = const [];

  GlobalQuizStats _stats = GlobalQuizStats.empty;
  GlobalQuizStats get stats => _stats;

  void _subscribe() {
    _attemptsSub = _activityRepo.watchCompletedQuizAttempts().listen(
      (rows) {
        if (_disposed) return;
        _loadedAttempts = true;
        _attempts = rows;
        _recompute();
      },
      onError: (Object err) {
        if (_disposed) return;
        _loadedAttempts = true;
        logger.error('Failed watching completed quiz attempts: $err');
        notifyListeners();
      },
    );

    _decksSub = _deckRepo
        .watchDecks(limit: _deckLimit)
        .listen(
          (decks) {
            if (_disposed) return;
            _loadedDecks = true;
            _activeDeckNames = {for (final d in decks) d.deck.id: d.deck.name};
            _recompute();
          },
          onError: (Object err) {
            if (_disposed) return;
            _loadedDecks = true;
            logger.error('Failed watching decks for stats: $err');
            notifyListeners();
          },
        );

    _categoriesSub = _activityRepo.watchCategoryAccuracy().listen(
      (categories) {
        if (_disposed) return;
        _categories = categories;
        _recompute();
      },
      onError: (Object err) =>
          logger.error('Failed watching category accuracy for stats: $err'),
    );
  }

  void _recompute() {
    _stats = GlobalQuizStats.compute(
      attemptsNewestFirst: _attempts,
      activeDeckNamesById: _activeDeckNames,
      categoryAccuracies: _categories,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_attemptsSub?.cancel());
    unawaited(_decksSub?.cancel());
    unawaited(_categoriesSub?.cancel());
    super.dispose();
  }
}

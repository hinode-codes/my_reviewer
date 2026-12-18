import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/features/learn/controllers/stats_selection_feed.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_stats_models.dart';
import 'package:my_reviewer/src/features/learn/repositories/deck_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_activity_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_attempt_repository.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/controllers/selection/selectable_items.dart';
import 'package:my_reviewer/src/shared/controllers/task_controller.dart';
import 'package:my_reviewer/src/shared/models/dialogs/task.dart';

class DeckStatsController extends ChangeNotifier {
  DeckStatsController({
    required this.deckId,
    QuizActivityRepository? activityRepository,
    DeckRepository? deckRepository,
    QuizAttemptRepository? attemptRepository,
  }) : _activityRepo = activityRepository ?? getIt<QuizActivityRepository>(),
       _deckRepo = deckRepository ?? getIt<DeckRepository>(),
       _attemptRepo = attemptRepository ?? getIt<QuizAttemptRepository>() {
    _subscribe();
  }

  static const int _deckLimit = 100;

  final String deckId;
  final QuizActivityRepository _activityRepo;
  final DeckRepository _deckRepo;
  final QuizAttemptRepository _attemptRepo;

  final StatsSelectionFeed<CompletedQuizAttemptRecord> _selectionFeed =
      StatsSelectionFeed<CompletedQuizAttemptRecord>(keyOf: (a) => a.attemptId);

  SelectableItems<CompletedQuizAttemptRecord> get selection =>
      _selectionFeed.selection;

  TaskController<int>? _deleteTask;

  StreamSubscription<List<CompletedQuizAttemptRecord>>? _attemptsSub;
  StreamSubscription<List<DeckSummary>>? _decksSub;
  StreamSubscription<List<CategoryOutcomeStats>>? _categoriesSub;
  StreamSubscription<List<DifficultyOutcomeStats>>? _difficultiesSub;

  bool _disposed = false;
  bool _loadedAttempts = false;
  bool _loadedDecks = false;
  bool _loadedCategories = false;
  bool _loadedDifficulties = false;

  bool get isLoading =>
      !_loadedAttempts ||
      !_loadedDecks ||
      !_loadedCategories ||
      !_loadedDifficulties;

  String? _activeDeckName;
  List<CompletedQuizAttemptRecord> _attempts = const [];
  List<CategoryOutcomeStats> _categoryOutcomes = const [];
  List<DifficultyOutcomeStats> _difficultyOutcomes = const [];

  DeckQuizStats _stats = DeckQuizStats.empty;
  DeckQuizStats get stats => _stats;

  void _subscribe() {
    _attemptsSub = _activityRepo
        .watchCompletedQuizAttemptsForDeck(deckId)
        .listen(
          (rows) {
            if (_disposed) return;
            _loadedAttempts = true;
            _attempts = rows;
            _recompute();
            _selectionFeed.update(rows);
          },
          onError: (Object err) {
            if (_disposed) return;
            _loadedAttempts = true;
            logger.error('Failed watching deck quiz attempts ($deckId): $err');
            notifyListeners();
          },
        );

    _decksSub = _deckRepo
        .watchDecks(limit: _deckLimit)
        .listen(
          (decks) {
            if (_disposed) return;
            _loadedDecks = true;
            String? found;
            for (final d in decks) {
              if (d.deck.id == deckId) {
                found = d.deck.name;
                break;
              }
            }
            _activeDeckName = found;
            _recompute();
          },
          onError: (Object err) {
            if (_disposed) return;
            _loadedDecks = true;
            logger.error('Failed watching decks for deck stats: $err');
            notifyListeners();
          },
        );

    _categoriesSub = _activityRepo
        .watchCategoryOutcomesForDeck(deckId)
        .listen(
          (rows) {
            if (_disposed) return;
            _loadedCategories = true;
            _categoryOutcomes = rows;
            _recompute();
          },
          onError: (Object err) {
            if (_disposed) return;
            _loadedCategories = true;
            logger.error('Failed watching category stats ($deckId): $err');
            notifyListeners();
          },
        );

    _difficultiesSub = _activityRepo
        .watchDifficultyOutcomesForDeck(deckId)
        .listen(
          (rows) {
            if (_disposed) return;
            _loadedDifficulties = true;
            _difficultyOutcomes = rows;
            _recompute();
          },
          onError: (Object err) {
            if (_disposed) return;
            _loadedDifficulties = true;
            logger.error('Failed watching difficulty stats ($deckId): $err');
            notifyListeners();
          },
        );
  }

  TaskController<int> prepareDeleteSelectedTask(
    List<CompletedQuizAttemptRecord> selected,
  ) {
    final attemptIds = [for (final attempt in selected) attempt.attemptId];

    _deleteTask?.dispose();
    final task = TaskController<int>((onProgress) async {
      onProgress(const TaskProgress.preparing());
      final deleted = await _attemptRepo.deleteCompletedQuizAttemptsByIds(
        attemptIds,
      );
      onProgress(const TaskProgress.finishing());
      return deleted;
    });
    _deleteTask = task;
    return task;
  }

  void _recompute() {
    _stats = DeckQuizStats.compute(
      deckId: deckId,
      activeDeckName: _activeDeckName,
      attemptsNewestFirst: _attempts,
      categoryOutcomes: _categoryOutcomes,
      difficultyOutcomes: _difficultyOutcomes,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _deleteTask?.dispose();
    _selectionFeed.dispose();
    unawaited(_attemptsSub?.cancel());
    unawaited(_decksSub?.cancel());
    unawaited(_categoriesSub?.cancel());
    unawaited(_difficultiesSub?.cancel());
    super.dispose();
  }
}

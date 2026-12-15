// lib/src/features/learn/controllers/learn_main_controller.dart
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_activity.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_day.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_deck.dart';
import 'package:my_reviewer/src/features/learn/models/streak_calculator.dart';
import 'package:my_reviewer/src/features/learn/repositories/deck_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_activity_repository.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_read_repository.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_write_repository.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_commander.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_type.dart';

class LearnMainController extends ChangeNotifier {
  LearnMainController()  : _deckRepo = getIt<DeckRepository>(),
        _activityRepo =  getIt<QuizActivityRepository>(),
        _jobReadRepo =  getIt<IJobReadRepository>(),
        _jobWriteRepo = getIt<IJobWriteRepository>(),
        _commander =  getIt<ForegroundTaskCommander>() {
    _subscribe();
  }

  static const int _recentDaysCount = 7;
  static const int _deckLimit = 100;

  final DeckRepository _deckRepo;
  final QuizActivityRepository _activityRepo;
  final IJobReadRepository _jobReadRepo;
  final IJobWriteRepository _jobWriteRepo;
  final ForegroundTaskCommander _commander;

  StreamSubscription<List<DailyQuizActivity>>? _dailySub;
  StreamSubscription<List<String>>? _activeDaysSub;
  StreamSubscription<List<DeckSummary>>? _decksSub;
  StreamSubscription<List<JobModel>>? _jobsSub;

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

  List<JobModel> _generationJobs = const [];
  List<JobModel> get generationJobs => _generationJobs;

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
      onError: (Object err) => logger.error('Failed watching daily activity: $err'),
    );

    _activeDaysSub = _activityRepo.watchActiveDays().listen(
      (days) {
        if (_disposed) return;
        _streak = StreakCalculator.calculate(days);
        notifyListeners();
      },
      onError: (Object err) => logger.error('Failed watching active days: $err'),
    );

    _decksSub = _deckRepo.watchDecks(limit: _deckLimit).listen(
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

    _jobsSub = _jobReadRepo.watchByType(JobType.quizGeneration).listen(
      (jobs) {
        if (_disposed) return;
        _generationJobs = List.unmodifiable(
          jobs.where((j) => j.status != JobStatus.cancelled),
        );
        notifyListeners();
      },
      onError: (Object err) =>
          logger.error('Failed watching quiz generation jobs: $err'),
    );
  }

  /// Deletes a deck while preserving its historical attempts and streak days.
  Future<void> deleteDeck(String deckId) async {
    await _deckRepo.delete(deckId);
  }

  Future<void> retryGenerationJob(String jobId) async {
    final requeued = await _jobWriteRepo.requeueJob(jobId);
    if (requeued) {
      await _commander.startWithPermission(ForegroundTaskType.quizGeneration);
    }
  }

  Future<void> cancelGenerationJob(String jobId) async {
    await _jobWriteRepo.cancelById(jobId);
  }

  Future<void> dismissGenerationJob(String jobId) async {
    await _jobWriteRepo.deleteJob(jobId);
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
    unawaited(_jobsSub?.cancel());
    super.dispose();
  }
}
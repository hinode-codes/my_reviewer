import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_stats_models.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_activity_repository.dart';
import 'package:my_reviewer/src/features/learn/repositories/quiz_attempt_repository.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/controllers/task_controller.dart';
import 'package:my_reviewer/src/shared/models/dialogs/task.dart';

class AttemptStatsController extends ChangeNotifier {
  AttemptStatsController({
    required this.attemptId,
    QuizActivityRepository? activityRepository,
    QuizAttemptRepository? attemptRepository,
  }) : _activityRepo = activityRepository ?? getIt<QuizActivityRepository>(),
       _attemptRepo = attemptRepository ?? getIt<QuizAttemptRepository>() {
    _subscribe();
  }

  final String attemptId;
  final QuizActivityRepository _activityRepo;
  final QuizAttemptRepository _attemptRepo;

  TaskController<int>? _deleteTask;

  StreamSubscription<AttemptHeader?>? _headerSub;
  StreamSubscription<List<AttemptAnswerDetail>>? _answersSub;
  StreamSubscription<List<CompletedQuizAttemptRecord>>? _deckAttemptsSub;

  bool _disposed = false;
  bool _loadedHeader = false;
  bool _loadedAnswers = false;
  bool _loadedOptions = false;
  bool _loadedDeckAttempts = false;
  int _optionsRequestToken = 0;

  String? _subscribedDeckId;
  AttemptHeader? _header;
  List<AttemptAnswerDetail> _answers = const [];
  Map<String, List<AttemptQuestionOption>> _optionsByQuestionId = const {};
  List<CompletedQuizAttemptRecord> _deckAttempts = const [];

  bool get isLoading =>
      !_loadedHeader ||
      !_loadedAnswers ||
      !_loadedOptions ||
      !_loadedDeckAttempts;

  AttemptQuizStats? _stats;
  AttemptQuizStats? get stats => _stats;

  TaskController<int> prepareDeleteAttemptTask() {
    _deleteTask?.dispose();
    final task = TaskController<int>((onProgress) async {
      onProgress(const TaskProgress.preparing());
      final deleted = await _attemptRepo.deleteCompletedQuizAttemptsByIds([
        attemptId,
      ]);
      onProgress(const TaskProgress.finishing());
      return deleted;
    });
    _deleteTask = task;
    return task;
  }

  void _subscribe() {
    _headerSub = _activityRepo
        .watchAttemptHeader(attemptId)
        .listen(
          (header) {
            if (_disposed) return;
            _loadedHeader = true;
            _header = header;
            _syncDeckSubscription(header?.deckId);
            _recompute();
          },
          onError: (Object err) {
            if (_disposed) return;
            _loadedHeader = true;
            _loadedDeckAttempts = true;
            logger.error('Failed watching attempt header ($attemptId): $err');
            notifyListeners();
          },
        );

    _answersSub = _activityRepo
        .watchAttemptAnswerDetails(attemptId)
        .listen(
          (answers) {
            if (_disposed) return;
            _loadedAnswers = true;
            _answers = answers;
            unawaited(_loadOptions(answers));
            _recompute();
          },
          onError: (Object err) {
            if (_disposed) return;
            _loadedAnswers = true;
            _loadedOptions = true;
            logger.error('Failed watching attempt answers ($attemptId): $err');
            notifyListeners();
          },
        );
  }

  void _syncDeckSubscription(String? deckId) {
    if (deckId == null) {
      if (_subscribedDeckId != null) {
        unawaited(_deckAttemptsSub?.cancel());
        _deckAttemptsSub = null;
        _subscribedDeckId = null;
      }
      _deckAttempts = const [];
      _loadedDeckAttempts = true;
      return;
    }

    if (_subscribedDeckId == deckId) return;
    _subscribedDeckId = deckId;
    unawaited(_deckAttemptsSub?.cancel());
    _deckAttempts = const [];
    _loadedDeckAttempts = false;

    _deckAttemptsSub = _activityRepo
        .watchCompletedQuizAttemptsForDeck(deckId)
        .listen(
          (rows) {
            if (_disposed) return;
            _loadedDeckAttempts = true;
            _deckAttempts = rows;
            _recompute();
          },
          onError: (Object err) {
            if (_disposed) return;
            _loadedDeckAttempts = true;
            logger.error('Failed watching deck attempts ($deckId): $err');
            notifyListeners();
          },
        );
  }

  Future<void> _loadOptions(List<AttemptAnswerDetail> answers) async {
    final token = ++_optionsRequestToken;
    final questionIds = <String>{
      for (final a in answers)
        if (a.questionId != null) a.questionId!,
    }.toList(growable: false);

    try {
      final map = await _activityRepo.getOptionsByQuestionIds(questionIds);
      if (_disposed || token != _optionsRequestToken) return;
      _loadedOptions = true;
      _optionsByQuestionId = map;
      _recompute();
    } catch (err) {
      if (_disposed || token != _optionsRequestToken) return;
      _loadedOptions = true;
      logger.error('Failed loading options for attempt ($attemptId): $err');
      notifyListeners();
    }
  }

  void _recompute() {
    final header = _header;
    if (header == null) {
      _stats = null;
      notifyListeners();
      return;
    }

    _stats = AttemptQuizStats.compute(
      header: header,
      answersChronological: _answers,
      optionsByQuestionId: _optionsByQuestionId,
      deckAttempts: _deckAttempts,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _deleteTask?.dispose();
    unawaited(_headerSub?.cancel());
    unawaited(_answersSub?.cancel());
    unawaited(_deckAttemptsSub?.cancel());
    super.dispose();
  }
}

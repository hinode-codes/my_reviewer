import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_read_repository.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_write_repository.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_commander.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_type.dart';

enum JobFilter { all, active, failed, completed }

class JobsController extends ChangeNotifier {
  JobsController()
    : _jobReadRepo = getIt<IJobReadRepository>(),
      _jobWriteRepo = getIt<IJobWriteRepository>(),
      _commander = getIt<ForegroundTaskCommander>() {
    _subscribe();
  }

  final IJobReadRepository _jobReadRepo;
  final IJobWriteRepository _jobWriteRepo;
  final ForegroundTaskCommander _commander;

  StreamSubscription<List<JobModel>>? _jobsSub;
  bool _disposed = false;

  bool _isLoading = true;
  bool get isLoading => _isLoading;

  JobFilter _filter = JobFilter.all;
  JobFilter get filter => _filter;

  List<JobModel> _allJobs = const [];
  List<JobModel> get allJobs => _allJobs;

  Set<String> _expandedJobIds = const {};
  Set<String> get expandedJobIds => _expandedJobIds;

  List<JobModel> get filteredJobs => switch (_filter) {
    JobFilter.all => _allJobs,
    JobFilter.active => List.unmodifiable(_allJobs.where((j) => j.isActive)),
    JobFilter.failed => List.unmodifiable(
      _allJobs.where((j) => j.status == JobStatus.dead),
    ),
    JobFilter.completed => List.unmodifiable(
      _allJobs.where(
        (j) =>
            j.status == JobStatus.succeeded || j.status == JobStatus.cancelled,
      ),
    ),
  };

  bool get hasFinishedJobs => _allJobs.any(
    (j) =>
        j.status == JobStatus.succeeded ||
        j.status == JobStatus.dead ||
        j.status == JobStatus.cancelled,
  );

  int countFor(JobFilter value) => switch (value) {
    JobFilter.all => _allJobs.length,
    JobFilter.active => _allJobs.where((j) => j.isActive).length,
    JobFilter.failed =>
      _allJobs.where((j) => j.status == JobStatus.dead).length,
    JobFilter.completed =>
      _allJobs
          .where(
            (j) =>
                j.status == JobStatus.succeeded ||
                j.status == JobStatus.cancelled,
          )
          .length,
  };

  bool isExpanded(String jobId) => _expandedJobIds.contains(jobId);

  void setFilter(JobFilter value) {
    if (_filter == value) return;
    _filter = value;
    notifyListeners();
  }

  void toggleExpanded(String jobId) {
    final next = {..._expandedJobIds};
    if (!next.remove(jobId)) {
      next.add(jobId);
    }
    _expandedJobIds = Set.unmodifiable(next);
    notifyListeners();
  }

  void _subscribe() {
    _jobsSub = _jobReadRepo.watchAll().listen(
      (jobs) {
        if (_disposed) return;
        _isLoading = false;
        _allJobs = List.unmodifiable(jobs);
        notifyListeners();
      },
      onError: (Object err) {
        if (_disposed) return;
        _isLoading = false;
        logger.error('Failed watching jobs: $err');
        notifyListeners();
      },
    );
  }

  Future<void> cancelJob(String jobId) async {
    await _jobWriteRepo.cancelById(jobId);
  }

  Future<void> retryJob(JobModel job) async {
    if ((await getIt.getAsync<AppSettingsService>()).effectiveAiToken.isEmpty) {
      throw StateError("AI Token is empty. Cannot generate.");
    }
    final requeued = await _jobWriteRepo.requeueJob(job.id);
    if (requeued) {
      final taskType = switch (job.type) {
        JobType.ocr => ForegroundTaskType.ocr,
        JobType.quizGeneration => ForegroundTaskType.quizGeneration,
      };
      await _commander.startWithPermission(taskType);
    }
  }

  Future<void> removeJob(String jobId) async {
    await _jobWriteRepo.deleteJob(jobId);
  }

  Future<void> clearFinishedJobs() async {
    await _jobWriteRepo.deleteFinished();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_jobsSub?.cancel());
    super.dispose();
  }
}

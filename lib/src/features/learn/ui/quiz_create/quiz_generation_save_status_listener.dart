import 'dart:async';

import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_job_payload.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_read_repository.dart';

/// Watches quiz-generation jobs in the DB and surfaces a SnackBar when a
/// quick-scan job with "Save documents as well" finishes saving (or fails).
class QuizGenerationSaveStatusListener extends StatefulWidget {
  const QuizGenerationSaveStatusListener({
    super.key,
    required this.child,
    this.jobReadRepository,
  });

  final Widget child;
  final IJobReadRepository? jobReadRepository;

  @override
  State<QuizGenerationSaveStatusListener> createState() =>
      _QuizGenerationSaveStatusListenerState();
}

class _QuizGenerationSaveStatusListenerState
    extends State<QuizGenerationSaveStatusListener> {
  final Map<String, JobStatus> _lastStatusByJobId = {};
  StreamSubscription<List<JobModel>>? _subscription;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final repo = widget.jobReadRepository ?? getIt<IJobReadRepository>();
    _subscription = repo
        .watchByType(JobType.quizGeneration)
        .listen(_onJobsUpdated);
  }

  void _onJobsUpdated(List<JobModel> jobs) {
    final seenIds = <String>{};

    for (final job in jobs) {
      seenIds.add(job.id);
      final previousStatus = _lastStatusByJobId[job.id];
      _lastStatusByJobId[job.id] = job.status;

      if (!_initialized) continue;

      final justSucceeded =
          previousStatus != JobStatus.succeeded &&
          job.status == JobStatus.succeeded;
      if (justSucceeded) {
        _notifyIfRequestedSave(job);
      }
    }

    _lastStatusByJobId.removeWhere((id, _) => !seenIds.contains(id));
    _initialized = true;
  }

  void _notifyIfRequestedSave(JobModel job) {
    if (!mounted) return;

    final QuizGenerationJobPayload payload;
    try {
      payload = QuizGenerationJobPayload.fromRawJson(job.payload);
    } catch (error) {
      logger.error('Failed parsing quiz payload for job ${job.id}: $error');
      return;
    }

    if (!payload.saveScannedDocuments || payload.tempImagePaths.isEmpty) {
      return;
    }

    // LocalJobWriteRepository.markSucceeded currently stores finalOutput inside
    // partialOutput, so check finalOutput first and fall back to partialOutput.
    final rawResult = (job.finalOutput != null && job.finalOutput!.isNotEmpty)
        ? job.finalOutput
        : job.partialOutput;

    QuizGenerationJobResult? result;
    if (rawResult != null && rawResult.isNotEmpty) {
      try {
        result = QuizGenerationJobResult.fromRawJson(rawResult);
      } catch (error) {
        logger.error('Failed parsing quiz result for job ${job.id}: $error');
      }
    }

    final copy = t.learn.create.quickScan;
    final String message;

    if (result != null && result.savedDocuments) {
      final groupName =
          result.savedGroupName ?? payload.deckName ?? 'Generated Quiz';
      message = result.saveDocumentsError != null
          ? copy.savedWithIssues(
              name: groupName,
              error: result.saveDocumentsError!,
            )
          : copy.savedToDocuments(name: groupName);
    } else {
      final reason = result?.saveDocumentsError;
      message = (reason != null && reason.isNotEmpty)
          ? copy.saveFailedWithReason(error: reason)
          : copy.saveFailed;
    }

    ScaffoldMessenger.maybeOf(context)
        ?.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    unawaited(_subscription?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/features/learn/models/quiz_generation_job_payload.dart';
import 'package:my_reviewer/src/features/learn/repositories/i_quiz_job_queue.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_write_repository.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_commander.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_type.dart';

class QuizJobQueue implements IQuizJobQueue {
  QuizJobQueue({
    required this._jobWriteRepository,
    ForegroundTaskCommander? commander,
  }) : _commander = commander ?? ForegroundTaskCommander();

  final IJobWriteRepository _jobWriteRepository;
  final ForegroundTaskCommander _commander;

  @override
  Future<void> enqueue(QuizGenerationJobPayload payload) async {
    if ((await getIt.getAsync<AppSettingsService>()).effectiveAiToken.isEmpty) {
      throw StateError("AI Token is empty. Cannot generate.");
    }

    await _jobWriteRepository.enqueue(
      type: JobType.quizGeneration,
      payload: payload.toRawJson(),
    );

    final outcome = await _commander.startWithPermission(
      ForegroundTaskType.quizGeneration,
    );

    if (outcome == ForegroundTaskStartOutcome.failed) {
      // Not thrown: the job is safely queued and runs the next time the
      // worker starts (for example, on the next transcription). Throwing
      // would invite a retry that queues a second deck.
      logger.error('Quiz job queued, but the background worker did not start');
    }
  }
}

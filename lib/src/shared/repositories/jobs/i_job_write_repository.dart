import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';

abstract interface class IJobWriteRepository {
  Future<void> enqueue({
    JobType type = JobType.ocr,
    required String payload,
    DateTime? runAfter,
    int maxAttempts = 3,
  });

  /// Reclaims `running` jobs whose [heartbeatAt] is older than [staleThreshold].
  /// Jobs at `attempts >= maxAttempts` move to [JobStatus.dead] (DLQ); others
  /// return to [JobStatus.queued] with [partialOutput] and [elapsedMs] intact.
  /// Returns the count of recovered jobs.
  Future<int> recoverStaleJobs({
    required Duration staleThreshold,
    String crashReason = 'Worker lease expired before completion',
  });

  /// Atomically claims the next eligible `queued` job (`runAfter <= now`),
  /// transitions it to `running`, increments `attempts`, and sets `heartbeatAt`.
  Future<JobModel?> claimNextJob();

  /// Updates `heartbeatAt` and persists streamed [partialOutput] + cumulative
  /// [elapsedMs]. Returns `false` if the job was cancelled or preempted while
  /// running so the worker can abort immediately.
  Future<bool> checkpoint({
    required String jobId,
    String? partialOutput,
    int? elapsedMs,
  });

  /// Marks a `running` job as `succeeded` and clears its lease.
  Future<bool> markSucceeded(
    String jobId, {
    String? finalOutput,
    int? elapsedMs,
  });

  /// Records an execution failure, preserving [partialOutput] and [elapsedMs].
  /// Moves to [JobStatus.dead] if `attempts >= maxAttempts`, or re-queues after
  /// [retryDelay]. Returns the resulting [JobStatus].
  Future<JobStatus> recordFailure({
    required String jobId,
    required String errorMessage,
    Duration retryDelay = const Duration(seconds: 5),
    String? partialOutput,
    int? elapsedMs,
  });

  /// Cancels a `queued` or `running` job by its [jobId].
  Future<bool> cancelById(String jobId);

  /// Cancels all `queued` or `running` jobs for [groupId].
  Future<int> cancelByGroupId(String groupId);

  /// Cancels all `queued` or `running` jobs matching [docIds].
  Future<int> cancelByDocIds(Iterable<String> docIds);

  /// Re-queues a `dead` DLQ job with `attempts = 0`. Set [resetProgress] to
  /// `true` to discard [partialOutput] and restart from token 0.
  Future<bool> requeueJob(String jobId, {bool resetProgress = false});

  Future<int> deleteFinished();

  Future<bool> savePartialOutput({
    required String jobId,
    required String partialOutput,
    int? elapsedMs,
  });
  Future<int> deleteByDocIds(Iterable<String> docIds);
  Future<void> deleteJob(String id);

  /// Deletes all jobs matching [docId], regardless of status.
  /// Returns the count of deleted rows.
  Future<int> deleteByDocId(String docId);

  /// Deletes all jobs matching [groupId], regardless of status.
  /// Returns the count of deleted rows.
  Future<int> deleteByGroupId(String groupId);
}

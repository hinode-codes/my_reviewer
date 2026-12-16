import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';

abstract interface class IJobReadRepository {
  Future<JobModel?> getById(String id);
  Future<JobModel?> getActiveByDocId(String docId);

  Future<List<JobModel>> getByStatus(JobStatus status);
  Stream<List<JobModel>> watchByStatus(JobStatus status);

  Stream<List<JobModel>> watchActiveByGroupId(String groupId);
  Stream<DateTime?> watchNextRunAfter();
  Stream<JobStatus?> watchJobStatus(String jobId);

  Stream<List<JobModel>> watchByGroupId(String groupId);

  Stream<List<JobModel>> watchJobsForDocs(Iterable<String> docIds);

  Stream<int> watchQueuedCount();

  /// Convenience stream for inspecting the Dead-Letter Queue.
  Stream<List<JobModel>> watchDeadJobs();
  Stream<List<JobModel>> watchByType(JobType type);
  Stream<List<JobModel>> watchAll();

  /// One-shot version of [watchNextRunAfter].
  Future<DateTime?> getNextRunAfter();

  /// Number of queued jobs, including ones whose `runAfter` is still in the
  /// future.
  Future<int> countQueued();
}

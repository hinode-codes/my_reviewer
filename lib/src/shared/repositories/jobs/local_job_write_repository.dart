import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/ocr_job_payload.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';
import 'package:my_reviewer/src/shared/db/dao/jobs_dao.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';
import 'package:my_reviewer/src/shared/utils/log.dart';

import 'i_job_write_repository.dart';
import 'job_row_mapper.dart';

class LocalJobWriteRepository implements IJobWriteRepository {
  const LocalJobWriteRepository({required this.db, required this.dao})
    : _mapper = const JobRowMapper();

  final AppDatabase db;
  final JobDao dao;
  final JobRowMapper _mapper;

  @override
  Future<int> deleteFinished() => dao.deleteFinished();

  @override
  Future<bool> cancelById(String jobId) async {
    final updated = await dao.updateJobWhereStatus(
      jobId,
      currentStatuses: const [JobStatus.queued, JobStatus.running],
      changes: JobsDbModelCompanion(
        status: const Value(JobStatus.cancelled),
        heartbeatAt: const Value(null),
        updatedAt: Value(DateTime.now()),
      ),
    );

    return updated > 0;
  }

  @override
  Future<void> enqueue({
    JobType type = JobType.ocr,
    required String payload,
    DateTime? runAfter,
    int maxAttempts = 3,
  }) {
    return debugTimed(
      'jobs/enqueue transaction',
      () => db.transaction(() async {
        final now = DateTime.now();

        if (type == JobType.ocr) {
          final docId = OcrJobPayload.fromRawJson(payload).docId;
          if (docId.isNotEmpty) {
            await dao.deleteByDocId(docId);
          }
        }

        await dao.insertJob(
          JobsDbModelCompanion.insert(
            type: Value(type),
            payload: payload,
            maxAttempts: Value(maxAttempts),
            runAfter: runAfter ?? now,
            createdAt: Value(now),
          ),
        );
      }),
    );
  }

  @override
  Future<int> deleteByDocId(String docId) {
    return dao.deleteByDocId(docId);
  }

  @override
  Future<int> deleteByDocIds(Iterable<String> docIds) {
    return dao.deleteByDocIds(docIds);
  }

  @override
  Future<int> deleteByGroupId(String groupId) {
    return dao.deleteByGroupId(groupId);
  }

  @override
  Future<int> recoverStaleJobs({
    required Duration staleThreshold,
    String crashReason =
        'The transcription job has gone on for too long. Please retry.',
  }) {
    return db.transaction(() async {
      final now = DateTime.now();
      final heartbeatCutoff = now.subtract(staleThreshold);

      // Same outcome per row as before (attempts >= maxAttempts -> dead,
      // otherwise back to queued), but as two bulk UPDATEs instead of one
      // SELECT plus one UPDATE per stale row. The two conditions are
      // disjoint, and both only touch rows that are still running.
      JobsDbModelCompanion changesFor(JobStatus status) {
        return JobsDbModelCompanion(
          status: Value(status),
          heartbeatAt: const Value(null),
          runAfter: Value(now.add(Duration(seconds: 1))),
          attempts: Value(0),
          elapsedMs: Value(0),
          lastError: Value(crashReason),
          updatedAt: Value(now),
        );
      }

      final exhaustedCount = await dao.updateStaleRunningExhausted(
        heartbeatCutoff,
        changesFor(JobStatus.dead),
      );
      final requeuedCount = await dao.updateStaleRunningRetryable(
        heartbeatCutoff,
        changesFor(JobStatus.queued),
      );

      return exhaustedCount + requeuedCount;
    });
  }

  @override
  Future<JobModel?> claimNextJob() {
    return db.transaction(() async {
      final now = DateTime.now();
      final candidate = await dao.getNextRunnable(now);

      if (candidate == null) {
        return null;
      }

      final updated = await dao.updateJobWhereStatus(
        candidate.id,
        currentStatuses: const [JobStatus.queued],
        changes: JobsDbModelCompanion(
          status: const Value(JobStatus.running),
          attempts: Value(candidate.attempts + 1),
          heartbeatAt: Value(now),
          updatedAt: Value(now),
        ),
      );

      if (updated == 0) {
        return null;
      }

      return _mapper.maybeModel(await dao.getById(candidate.id));
    });
  }

  @override
  Future<bool> checkpoint({
    required String jobId,
    String? partialOutput,
    int? elapsedMs,
  }) async {
    final now = DateTime.now();

    final updated = await dao.updateJobWhereStatus(
      jobId,
      currentStatuses: const [JobStatus.running],
      changes: JobsDbModelCompanion(
        heartbeatAt: Value(now),
        partialOutput: partialOutput != null
            ? Value(partialOutput)
            : const Value.absent(),
        elapsedMs: elapsedMs != null ? Value(elapsedMs) : const Value.absent(),
        updatedAt: Value(now),
      ),
    );

    return updated > 0;
  }

  @override
  Future<bool> markSucceeded(
    String jobId, {
    String? finalOutput,
    int? elapsedMs,
  }) async {
    final now = DateTime.now();
    final updated = await dao.updateJobWhereStatus(
      jobId,
      currentStatuses: const [JobStatus.running],
      changes: JobsDbModelCompanion(
        status: const Value(JobStatus.succeeded),
        heartbeatAt: const Value(null),
        partialOutput: finalOutput != null
            ? Value(finalOutput)
            : const Value.absent(),
        elapsedMs: elapsedMs != null ? Value(elapsedMs) : const Value.absent(),
        lastError: const Value(null),
        updatedAt: Value(now),
      ),
    );

    return updated > 0;
  }

  /// Saves progress even if the job was cancelled while the last chunk was
  /// in flight. Never changes status or heartbeat.
  @override
  Future<bool> savePartialOutput({
    required String jobId,
    required String partialOutput,
    int? elapsedMs,
  }) async {
    final updated = await dao.updateJobWhereStatus(
      jobId,
      currentStatuses: const [JobStatus.running, JobStatus.cancelled],
      changes: JobsDbModelCompanion(
        partialOutput: Value(partialOutput),
        elapsedMs: elapsedMs != null ? Value(elapsedMs) : const Value.absent(),
        updatedAt: Value(DateTime.now()),
      ),
    );

    return updated > 0;
  }

  @override
  Future<JobStatus> recordFailure({
    required String jobId,
    required String errorMessage,
    Duration retryDelay = const Duration(seconds: 5),
    String? partialOutput,
    int? elapsedMs,
  }) {
    return db.transaction(() async {
      final row = await dao.getById(jobId);

      if (row == null || row.status != JobStatus.running) {
        return row?.status ?? JobStatus.cancelled;
      }

      final now = DateTime.now();
      final nextStatus = row.attempts >= row.maxAttempts
          ? JobStatus.dead
          : JobStatus.queued;

      await dao.updateJobWhereStatus(
        jobId,
        currentStatuses: const [JobStatus.running],
        changes: JobsDbModelCompanion(
          attempts: Value(row.attempts),
          status: Value(nextStatus),
          heartbeatAt: const Value(null),
          runAfter: nextStatus == JobStatus.queued
              ? Value(now.add(retryDelay))
              : Value.absent(),
          partialOutput: partialOutput != null
              ? Value(partialOutput)
              : const Value.absent(),
          elapsedMs: elapsedMs != null
              ? Value(elapsedMs)
              : const Value.absent(),
          lastError: Value(errorMessage),
          updatedAt: Value(now),
        ),
      );

      return nextStatus;
    });
  }

  @override
  Future<int> cancelByGroupId(String groupId) {
    return dao.updateActiveByGroupId(
      groupId,
      JobsDbModelCompanion(
        status: const Value(JobStatus.cancelled),
        heartbeatAt: const Value(null),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<int> cancelByDocIds(Iterable<String> docIds) {
    // cancelByDocIds
    return debugTimed(
      'jobs/cancelByDocIds',
      () => dao.updateActiveByDocIds(
        docIds,
        JobsDbModelCompanion(
          status: const Value(JobStatus.cancelled),
          heartbeatAt: const Value(null),
          updatedAt: Value(DateTime.now()),
        ),
      ),
    );
  }

  @override
  Future<bool> requeueJob(String jobId, {bool resetProgress = false}) async {
    final now = DateTime.now();

    final updated = await debugTimed(
      'jobs/requeueJob',
      () => dao.updateJobWhereStatus(
        jobId,
        currentStatuses: const [
          JobStatus.dead,
          JobStatus.cancelled,
          JobStatus.succeeded,
        ],
        changes: JobsDbModelCompanion(
          status: const Value(JobStatus.queued),
          attempts: const Value(0),
          runAfter: Value(now.add(Duration(seconds: 1))),
          heartbeatAt: const Value(null),
          lastError: const Value(null),
          partialOutput: resetProgress
              ? const Value(null)
              : const Value.absent(),
          elapsedMs: resetProgress ? const Value(0) : const Value.absent(),
          updatedAt: Value(now),
        ),
      ),
    );

    return updated > 0;
  }

  @override
  Future<void> deleteJob(String id) async {
    await dao.deleteJob(id);
  }
}

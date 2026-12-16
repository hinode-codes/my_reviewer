import 'package:drift/drift.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';

part 'jobs_dao.g.dart';

@DriftAccessor(tables: [JobsDbModel])
class JobDao extends DatabaseAccessor<AppDatabase> with _$JobDaoMixin {
  JobDao(super.db);

  Future<JobsDbModelData?> getById(String id) {
    return (select(
      jobsDbModel,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Stream<List<JobsDbModelData>> watchByType(JobType type) {
    return (select(jobsDbModel)
          ..where((t) => t.type.equalsValue(type))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Stream<List<JobsDbModelData>> watchActiveByType(JobType type) {
    return (select(jobsDbModel)
          ..where(
            (t) =>
                t.type.equalsValue(type) &
                t.status.isInValues([JobStatus.queued, JobStatus.running]),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  Future<int> cancelById(String id, JobsDbModelCompanion changes) {
    return (update(jobsDbModel)..where(
          (t) =>
              t.id.equals(id) &
              t.status.isInValues([JobStatus.queued, JobStatus.running]),
        ))
        .write(changes);
  }

  Stream<List<JobsDbModelData>> watchByGroupId(String groupId) {
    return (select(jobsDbModel)
          ..where((t) => _groupId(t).isNotNull() & _groupId(t).equals(groupId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  Future<int> deleteByDocId(String docId) {
    return (delete(jobsDbModel)..where((t) => _docId(t).equals(docId))).go();
  }

  Future<int> deleteByDocIds(Iterable<String> docIds) {
    final ids = docIds.toSet();
    if (ids.isEmpty) return Future.value(0);

    return (delete(jobsDbModel)..where((t) => _docId(t).isIn(ids))).go();
  }

  Future<int> deleteByGroupId(String groupId) {
    return (delete(
      jobsDbModel,
    )..where((t) => _groupId(t).equals(groupId))).go();
  }

  Future<JobsDbModelData?> getActiveByDocId(String docId) {
    return (select(jobsDbModel)
          ..where(
            (t) =>
                _docId(t).equals(docId) &
                t.status.isInValues([JobStatus.queued, JobStatus.running]),
          )
          ..limit(1))
        .getSingleOrNull();
  }

  Stream<JobStatus?> watchStatus(String id) {
    return (select(jobsDbModel)..where((t) => t.id.equals(id)))
        .watchSingleOrNull()
        .map((row) => row?.status);
  }

  Future<JobsDbModelData?> getNextRunnable(DateTime now) {
    return (select(jobsDbModel)
          ..where(
            (t) =>
                t.status.equalsValue(JobStatus.queued) &
                t.runAfter.isSmallerOrEqualValue(now),
          )
          ..orderBy([
            (t) => OrderingTerm.asc(t.runAfter),
            (t) => OrderingTerm.asc(t.createdAt),
            (t) => OrderingTerm.asc(t.id),
          ])
          ..limit(1))
        .getSingleOrNull();
  }

  /// Earliest [runAfter] among queued jobs, or null when nothing is queued.
  ///
  /// Used as a cheap wake-up signal for the worker: it carries one value
  /// instead of full rows (payload, partialOutput), so a checkpoint write on
  /// the running job re-runs a tiny aggregate rather than a full-row select.
  /// Pair the stream with `.distinct()` so unchanged values do not emit.
  Stream<DateTime?> watchNextRunAfter() => _nextRunAfterQuery().watchSingle();

  Future<DateTime?> getNextRunAfter() => _nextRunAfterQuery().getSingle();

  // An aggregate select without GROUP BY always yields exactly one row
  // (null when no job is queued), so the *Single variants are safe.
  Selectable<DateTime?> _nextRunAfterQuery() {
    final earliest = jobsDbModel.runAfter.min();
    final query = selectOnly(jobsDbModel)
      ..addColumns([earliest])
      ..where(jobsDbModel.status.equalsValue(JobStatus.queued));
    return query.map((row) => row.read(earliest));
  }

  /// Number of queued jobs, including ones whose [runAfter] is still in the
  /// future. Replaces taking `.length` of a full watched list.
  Future<int> countQueued() {
    final total = countAll();
    final query = selectOnly(jobsDbModel)
      ..addColumns([total])
      ..where(
        jobsDbModel.status.isInValues([JobStatus.queued, JobStatus.running]),
      );
    return query.map((row) => row.read(total)!).getSingle();
  }

  /// Jobs for any of [docIds], oldest first, so when a page has several jobs
  /// (retried or re-queued) the last one per doc is the latest.
  Stream<List<JobsDbModelData>> watchByDocIds(Iterable<String> docIds) {
    final ids = docIds.toSet();
    if (ids.isEmpty) return Stream.value(const []);

    return (select(jobsDbModel)
          ..where((t) => _docId(t).isIn(ids))
          ..orderBy([
            (t) => OrderingTerm.asc(t.createdAt),
            (t) => OrderingTerm.asc(t.runAfter),
          ]))
        .watch();
  }

  /// Returns each job matching [docIds] paired with its 1-based queue position
  /// (null when the job is not currently queued).
  Stream<List<({JobsDbModelData job, int? queueNumber})>>
  watchByDocIdsWithQueuePosition(Iterable<String> docIds) {
    final ids = docIds.toSet();
    if (ids.isEmpty) return Stream.value(const []);

    final ahead = alias(jobsDbModel, 'ahead');

    final queuePosExpr = subqueryExpression<int>(
      selectOnly(ahead)
        ..addColumns([ahead.id.count() + const Constant(1)])
        ..where(
          ahead.status.equalsValue(JobStatus.queued) &
              (ahead.runAfter.isSmallerThan(jobsDbModel.runAfter) |
                  (ahead.runAfter.equalsExp(jobsDbModel.runAfter) &
                      (ahead.createdAt.isSmallerThan(jobsDbModel.createdAt) |
                          (ahead.createdAt.equalsExp(jobsDbModel.createdAt) &
                              ahead.id.isSmallerThan(jobsDbModel.id))))),
        ),
    );

    final query = select(jobsDbModel).addColumns([queuePosExpr])
      ..where(_docId(jobsDbModel).isIn(ids))
      ..orderBy([
        OrderingTerm.asc(jobsDbModel.createdAt),
        OrderingTerm.asc(jobsDbModel.runAfter),
        OrderingTerm.asc(jobsDbModel.id),
      ]);

    return query.watch().map((rows) {
      return [
        for (final row in rows)
          () {
            final job = row.readTable(jobsDbModel);
            final pos = job.status == JobStatus.queued
                ? row.read(queuePosExpr)
                : null;
            return (job: job, queueNumber: pos);
          }(),
      ];
    });
  }

  Future<List<JobsDbModelData>> getStaleRunning(DateTime heartbeatCutoff) {
    return (select(jobsDbModel)..where(
          (t) =>
              t.status.equalsValue(JobStatus.running) &
              (t.heartbeatAt.isNull() |
                  t.heartbeatAt.isSmallerThanValue(heartbeatCutoff)),
        ))
        .get();
  }

  Future<List<JobsDbModelData>> getByStatus(JobStatus status) {
    return (select(jobsDbModel)
          ..where((t) => t.status.equalsValue(status))
          ..orderBy([(t) => OrderingTerm.asc(t.updatedAt)]))
        .get();
  }

  Stream<List<JobsDbModelData>> watchByStatus(JobStatus status) {
    return (select(jobsDbModel)
          ..where((t) => t.status.equalsValue(status))
          ..orderBy([
            (t) => OrderingTerm.asc(t.updatedAt),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .watch();
  }

  Stream<List<JobsDbModelData>> watchAll() {
    return (select(jobsDbModel)..orderBy([
          (t) => OrderingTerm.desc(t.createdAt),
          (t) => OrderingTerm.desc(t.id),
        ]))
        .watch();
  }

  Future<int> deleteFinished() {
    return (delete(jobsDbModel)..where(
          (t) => t.status.isInValues([
            JobStatus.succeeded,
            JobStatus.dead,
            JobStatus.cancelled,
          ]),
        ))
        .go();
  }

  Stream<int> watchQueuedCount() {
    return jobsDbModel
        .count(
          where: (t) =>
              t.status.isInValues([JobStatus.queued, JobStatus.running]),
        )
        .watchSingle();
  }

  Stream<List<JobsDbModelData>> watchActiveByGroupId(String groupId) {
    return (select(jobsDbModel)
          ..where(
            (t) =>
                _groupId(t).equals(groupId) &
                t.status.isInValues([JobStatus.queued, JobStatus.running]),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .watch();
  }

  Future<void> insertJob(JobsDbModelCompanion entry) {
    return into(jobsDbModel).insert(entry);
  }

  /// Conditional update by [id] and expected [currentStatuses] (for optimistic
  /// locking on claim, checkpoint, completion, or cancellation).
  /// Returns the number of rows affected (0 or 1).
  Future<int> updateJobWhereStatus(
    String id, {
    required List<JobStatus> currentStatuses,
    required JobsDbModelCompanion changes,
  }) {
    return (update(
          jobsDbModel,
        )..where((t) => t.id.equals(id) & t.status.isInValues(currentStatuses)))
        .write(changes);
  }

  /// Bulk update for running jobs whose heartbeat is missing or older than
  /// [heartbeatCutoff] and that have used up all their attempts.
  /// Disjoint from [updateStaleRunningRetryable]. Returns rows affected.
  Future<int> updateStaleRunningExhausted(
    DateTime heartbeatCutoff,
    JobsDbModelCompanion changes,
  ) {
    return (update(jobsDbModel)..where(
          (t) =>
              t.status.equalsValue(JobStatus.running) &
              (t.heartbeatAt.isNull() |
                  t.heartbeatAt.isSmallerThanValue(heartbeatCutoff)) &
              t.attempts.isBiggerOrEqual(t.maxAttempts),
        ))
        .write(changes);
  }

  /// Bulk update for stale running jobs that still have attempts left.
  /// Disjoint from [updateStaleRunningExhausted]. Returns rows affected.
  Future<int> updateStaleRunningRetryable(
    DateTime heartbeatCutoff,
    JobsDbModelCompanion changes,
  ) {
    return (update(jobsDbModel)..where(
          (t) =>
              t.status.equalsValue(JobStatus.running) &
              (t.heartbeatAt.isNull() |
                  t.heartbeatAt.isSmallerThanValue(heartbeatCutoff)) &
              t.attempts.isSmallerThan(t.maxAttempts),
        ))
        .write(changes);
  }

  Future<int> updateActiveByGroupId(
    String groupId,
    JobsDbModelCompanion changes,
  ) {
    return (update(jobsDbModel)..where(
          (t) =>
              _groupId(t).equals(groupId) &
              t.status.isInValues([JobStatus.queued, JobStatus.running]),
        ))
        .write(changes);
  }

  /// Points every job for [docId], whatever its status, at [groupId].
  ///
  /// The payload is the source of truth for a job's group (see
  /// [JobPayloadPaths]), so a page that changes group must rewrite it, or
  /// group-scoped queries, cancellation and the worker's save path all keep
  /// using the old group. Does not touch updatedAt: status lists are ordered
  /// by it, and a move is not a status change. The expression indexes on the
  /// payload update with the row.
  Future<int> updateGroupIdByDocId(String docId, String groupId) {
    return (update(jobsDbModel)..where((t) => _docId(t).equals(docId))).write(
      JobsDbModelCompanion.custom(
        payload: FunctionCallExpression<String>('json_set', [
          jobsDbModel.payload,
          Constant<String>(JobPayloadPaths.groupId),
          Variable<String>(groupId),
        ]),
      ),
    );
  }

  Future<int> updateActiveByDocIds(
    Iterable<String> docIds,
    JobsDbModelCompanion changes,
  ) {
    final ids = docIds.toSet();
    if (ids.isEmpty) return Future.value(0);

    return (update(jobsDbModel)..where(
          (t) =>
              _docId(t).isIn(ids) &
              t.status.isInValues([JobStatus.queued, JobStatus.running]),
        ))
        .write(changes);
  }

  Future<int> deleteJob(String id) {
    return (delete(jobsDbModel)..where((t) => t.id.equals(id))).go();
  }

  /// `docId` from the payload JSON, or SQL NULL when the payload has none.
  ///
  /// The path is written as a literal ([Constant]), not a bound [Variable], on
  /// purpose: SQLite only picks the expression index
  /// ([JobIndexNames.docIdStatus]) when the expression text matches exactly,
  /// and a bound `?` would not match.
  Expression<String> _docId(JobsDbModel t) =>
      _payloadField(t, JobPayloadPaths.docId);

  /// `groupId` from the payload JSON, or SQL NULL when the payload has none.
  /// Literal path for the same index reason as [_docId]
  /// ([JobIndexNames.groupIdStatus]).
  Expression<String> _groupId(JobsDbModel t) =>
      _payloadField(t, JobPayloadPaths.groupId);

  Expression<String> _payloadField(JobsDbModel t, String path) =>
      FunctionCallExpression<String>('json_extract', [
        t.payload,
        Constant<String>(path),
      ]);
}

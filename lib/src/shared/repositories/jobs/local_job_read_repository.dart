import 'package:my_reviewer/src/shared/db/dao/jobs_dao.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';

import 'i_job_read_repository.dart';
import 'job_row_mapper.dart';

class LocalJobReadRepository implements IJobReadRepository {
  const LocalJobReadRepository({required this.dao})
    : _mapper = const JobRowMapper();

  final JobDao dao;
  final JobRowMapper _mapper;

  @override
  Future<JobModel?> getById(String id) async =>
      _mapper.maybeModel(await dao.getById(id));

  @override
  Stream<List<JobModel>> watchByGroupId(String groupId) {
    return dao.watchByGroupId(groupId).map(_mapper.models);
  }

  @override
  Stream<List<JobModel>> watchByType(JobType type) =>
      dao.watchByType(type).map(_mapper.models);

  @override
  Stream<List<JobModel>> watchAll() => dao.watchAll().map(_mapper.models);

  @override
  Future<JobModel?> getActiveByDocId(String docId) async =>
      _mapper.maybeModel(await dao.getActiveByDocId(docId));
  @override
  Stream<DateTime?> watchNextRunAfter() => dao.watchNextRunAfter().distinct();

  @override
  Stream<List<JobModel>> watchJobsForDocs(Iterable<String> docIds) {
    return dao
        .watchByDocIdsWithQueuePosition(docIds)
        .map(_mapper.modelsWithQueuePosition);
  }

  @override
  Stream<int> watchQueuedCount() => dao.watchQueuedCount();

  @override
  Stream<JobStatus?> watchJobStatus(String jobId) =>
      dao.watchStatus(jobId).distinct();

  @override
  Future<List<JobModel>> getByStatus(JobStatus status) async =>
      _mapper.models(await dao.getByStatus(status));

  @override
  Stream<List<JobModel>> watchByStatus(JobStatus status) =>
      dao.watchByStatus(status).map(_mapper.models);

  @override
  Stream<List<JobModel>> watchActiveByGroupId(String groupId) =>
      dao.watchActiveByGroupId(groupId).map(_mapper.models);

  @override
  Stream<List<JobModel>> watchDeadJobs() => watchByStatus(JobStatus.dead);

  @override
  Future<DateTime?> getNextRunAfter() => dao.getNextRunAfter();

  @override
  Future<int> countQueued() => dao.countQueued();
}

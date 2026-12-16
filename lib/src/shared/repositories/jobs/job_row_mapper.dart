import 'package:my_reviewer/src/shared/db/app_database.dart';
import 'package:my_reviewer/src/shared/models/job/job_model.dart';

class JobRowMapper {
  const JobRowMapper();

  JobModel? maybeModel(JobsDbModelData? row) => row == null ? null : model(row);

  JobModel model(JobsDbModelData row, {int? queueNumber}) {
    return JobModel(
      id: row.id,
      type: row.type,
      payload: row.payload,
      status: row.status,
      attempts: row.attempts,
      maxAttempts: row.maxAttempts,
      runAfter: row.runAfter,
      heartbeatAt: row.heartbeatAt,
      partialOutput: row.partialOutput,
      finalOutput: row.finalOutput,
      elapsedMs: row.elapsedMs,
      lastError: row.lastError,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
      queueNumber: queueNumber,
    );
  }

  List<JobModel> models(List<JobsDbModelData> rows) => [
    for (final row in rows) model(row),
  ];

  List<JobModel> modelsWithQueuePosition(
    List<({JobsDbModelData job, int? queueNumber})> rows,
  ) => [
    for (final entry in rows) model(entry.job, queueNumber: entry.queueNumber),
  ];
}

import 'package:drift/drift.dart';
import 'package:my_reviewer/src/shared/db/models/date_metadata_mixin.dart';
import 'package:my_reviewer/src/shared/db/models/id_metadata_mixin.dart';

enum JobType { ocr, quizGeneration }

enum JobStatus { queued, running, succeeded, dead, cancelled }

abstract final class JobPayloadPaths {
  static const docId = r'$.docId';
  static const groupId = r'$.groupId';
}

abstract final class JobIndexNames {
  static const docIdStatus = 'jobs_doc_id_status_idx';
  static const groupIdStatus = 'jobs_group_id_status_idx';
}

@TableIndex(
  name: 'jobs_runnable_idx',
  columns: {#status, #runAfter, #createdAt},
)
@TableIndex(name: 'jobs_type_status_idx', columns: {#type, #status, #createdAt})
class JobsDbModel extends Table with IdMetadataMixin, DateMetadataMixin {
  TextColumn get type =>
      textEnum<JobType>().withDefault(Constant(JobType.ocr.name))();

  TextColumn get payload => text()();

  TextColumn get status =>
      textEnum<JobStatus>().withDefault(Constant(JobStatus.queued.name))();

  IntColumn get attempts => integer().withDefault(const Constant(0))();
  IntColumn get maxAttempts => integer().withDefault(const Constant(3))();

  DateTimeColumn get runAfter => dateTime()();
  DateTimeColumn get heartbeatAt => dateTime().nullable()();

  TextColumn get partialOutput => text().nullable()();
  IntColumn get elapsedMs => integer().withDefault(const Constant(0))();
  TextColumn get lastError => text().nullable()();

  /// Optional JSON summary written on completion (e.g. generated deck/question IDs).
  TextColumn get finalOutput => text().nullable()();
}

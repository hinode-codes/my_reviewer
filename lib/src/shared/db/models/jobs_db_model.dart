import 'package:drift/drift.dart';
import 'package:my_reviewer/src/shared/db/models/date_metadata_mixin.dart';
import 'package:my_reviewer/src/shared/db/models/id_metadata_mixin.dart';

enum JobStatus { queued, running, succeeded, dead, cancelled }

/// JSON paths into [JobsDbModel.payload] (the serialized `OcrJobPayload`).
///
/// These must match the keys `OcrJobPayload.toJson` writes. They are shared by
/// the DAO's `json_extract` calls and by the expression indexes created in
/// the database migration. SQLite only uses an expression index when the
/// query's expression is textually identical to the indexed one, so keep both
/// sides on these constants.
abstract final class JobPayloadPaths {
  static const docId = r'$.docId';
  static const groupId = r'$.groupId';
}

/// Index names for the expression indexes over [JobPayloadPaths].
///
/// Drift's `@TableIndex` only supports plain columns, so these are created by
/// hand with `customStatement` in `AppDatabase`'s migration.
abstract final class JobIndexNames {
  static const docIdStatus = 'jobs_doc_id_status_idx';
  static const groupIdStatus = 'jobs_group_id_status_idx';
}

@TableIndex(
  name: 'jobs_runnable_idx',
  columns: {#status, #runAfter, #createdAt},
)
class JobsDbModel extends Table with IdMetadataMixin, DateMetadataMixin {
  /// Serialized job input (`OcrJobPayload` JSON). `docId` (deduplication /
  /// lookup key for the target document) and `groupId` (logical bucket for
  /// batch cancellation) are read straight from here with `json_extract`, see
  /// [JobPayloadPaths].
  TextColumn get payload => text()();

  TextColumn get status =>
      textEnum<JobStatus>().withDefault(Constant(JobStatus.queued.name))();

  /// for DLQ
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  IntColumn get maxAttempts => integer().withDefault(const Constant(3))();

  DateTimeColumn get runAfter => dateTime()();
  DateTimeColumn get heartbeatAt => dateTime().nullable()();

  /// Checkpointed partial output (e.g., streamed OCR text for Qwen-VL prefill
  /// resumption after an interruption or app restart).
  TextColumn get partialOutput => text().nullable()();

  /// Cumulative active execution time in milliseconds across attempts.
  IntColumn get elapsedMs => integer().withDefault(const Constant(0))();

  TextColumn get lastError => text().nullable()();
}

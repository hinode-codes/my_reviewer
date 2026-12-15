import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';

class JobModel {
  const JobModel({
    required this.id,
    this.type = JobType.ocr,
    required this.payload,
    required this.status,
    required this.attempts,
    required this.maxAttempts,
    required this.runAfter,
    required this.createdAt,
    this.heartbeatAt,
    this.partialOutput,
    this.finalOutput,
    this.elapsedMs = 0,
    this.lastError,
    this.updatedAt,
    this.queueNumber,
  });

  final String id;
  final JobType type;
  final String payload;
  final JobStatus status;
  final int attempts;
  final int maxAttempts;
  final DateTime runAfter;
  final DateTime? heartbeatAt;
  final String? partialOutput;
  final String? finalOutput;
  final int elapsedMs;
  final String? lastError;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final int? queueNumber;

  bool get isActive =>
      status == JobStatus.queued || status == JobStatus.running;

  bool get canResumeFromPrefill =>
      partialOutput != null && partialOutput!.isNotEmpty;
}

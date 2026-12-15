// lib/src/shared/services/foreground_tasks/foreground_task_type.dart
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/online_ocr_foreground_task.dart';

enum ForegroundTaskType {
  ocr(serviceId: 1001, callback: startOcrForegroundTask),
  quizGeneration(serviceId: 1001, callback: startOcrForegroundTask);

  const ForegroundTaskType({required this.serviceId, required this.callback});

  final int serviceId;
  final void Function() callback;

  String get notificationTitle => switch (this) {
    ForegroundTaskType.ocr => t.jobs.transcription.title,
    ForegroundTaskType.quizGeneration => 'Generating Quiz',
  };

  String get notificationText => switch (this) {
    ForegroundTaskType.ocr => t.jobs.transcription.message,
    ForegroundTaskType.quizGeneration => 'Preparing study questions...',
  };
}

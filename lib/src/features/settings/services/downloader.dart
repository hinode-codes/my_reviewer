import 'package:background_downloader/background_downloader.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/shared/constants/ai_model.dart';

const String modelGroup = 'qwen_models';

/// [requiresWiFi] defaults to true, the previous hardcoded behaviour, so
/// callers that only inspect the tasks (ids, filenames) are unaffected.
List<DownloadTask> buildQwenModelTasks({bool requiresWiFi = true}) {
  final headers = hfToken.isNotEmpty
      ? {'Authorization': 'Bearer $hfToken'}
      : <String, String>{};

  return [
    DownloadTask(
      taskId: 'qwen3_vl_2b_base_$qwenCommitHash',
      url: baseModelUrl,
      filename: baseModelFileName,
      directory: modelsDir,
      baseDirectory: BaseDirectory.applicationSupport,
      group: modelGroup,
      headers: headers,
      allowPause: true,
      transferHints: {TransferHint.largeFile},
      updates: Updates.statusAndProgress,
      requiresWiFi: requiresWiFi,
    ),
    DownloadTask(
      taskId: 'qwen3_vl_adapter_$adapterCommitHash',
      url: adapterModelUrl,
      filename: adapterModelFileName,
      directory: modelsDir,
      baseDirectory: BaseDirectory.applicationSupport,
      group: modelGroup,
      headers: headers,
      allowPause: true,
      transferHints: {TransferHint.largeFile},
      updates: Updates.statusAndProgress,
      requiresWiFi: requiresWiFi,
    ),
    DownloadTask(
      taskId: 'qwen3_vl_2b_mmproj_$qwenCommitHash',
      url: mmprojUrl,
      filename: mmprojFileName,
      directory: modelsDir,
      baseDirectory: BaseDirectory.applicationSupport,
      group: modelGroup,
      headers: headers,
      allowPause: true,
      transferHints: {TransferHint.largeFile},
      updates: Updates.statusAndProgress,
      requiresWiFi: requiresWiFi,
    ),
  ];
}

/// Required on purpose: every caller must pass the user's Wi-Fi-only setting.
Future<void> startOrResumeModelDownloads({required bool requiresWiFi}) async {
  // 1. Request notification permission in context when user taps Download/Resume
  final status = await FileDownloader().permissions.status(
    PermissionType.notifications,
  );
  if (status != PermissionStatus.granted) {
    await FileDownloader().permissions.request(PermissionType.notifications);
  }

  // 2. Configure group notifications
  FileDownloader().configureNotificationForGroup(
    modelGroup,
    running: const TaskNotification(
      'Download {filename}',
      'File: {filename} - {progress} - speed {networkSpeed} and {timeRemaining} remaining',
    ),
    complete: const TaskNotification(
      '{displayName} download {filename}',
      'Download complete',
    ),
    error: const TaskNotification('Download {filename}', 'Download failed'),
    paused: const TaskNotification(
      'Download {filename}',
      'Paused with metadata {metadata}',
    ),
    canceled: const TaskNotification('Download {filename}', 'Canceled'),
    progressBar: true,
  );

  // 3. Ensure downloader is started & rehydrated
  await FileDownloader().start(
    doRescheduleKilledTasks: true,
    autoCleanDatabase: false,
  );
  await FileDownloader().transfers.rehydrateFromDatabase(group: modelGroup);

  final tasks = buildQwenModelTasks(requiresWiFi: requiresWiFi);

  // 4. Start missing tasks OR re-attach to existing ones (re-enqueuing any failed tasks)
  final transfers = await FileDownloader().transfers.startOrGetAll(
    tasks,
    reEnqueueIfFailed: true,
    onProgress: (succeeded, failed) {
      logger.info(
        'Model batch: $succeeded/${tasks.length} done ($failed failed)',
      );
    },
  );

  // 5. Explicitly resume any transfer left in a paused state
  for (final transfer in transfers) {
    if (transfer.status == TaskStatus.paused) {
      await transfer.resume();
    }
  }
}

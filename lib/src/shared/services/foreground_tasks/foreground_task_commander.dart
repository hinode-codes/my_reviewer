import 'dart:io';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_type.dart';

enum ForegroundTaskStartOutcome { started, alreadyRunning, failed }

class ForegroundTaskCommander {
  ForegroundTaskCommander._internal() {
    logger.info("Created ForegroundTaskCommander");
  }

  static final ForegroundTaskCommander _instance =
      ForegroundTaskCommander._internal();

  factory ForegroundTaskCommander() {
    return _instance;
  }

  Future<void> initSetup() async {
    logger.info("Called initSetup() in ForegroundTaskCommander");

    FlutterForegroundTask.initCommunicationPort();

    final NotificationPermission notificationPermission =
        await FlutterForegroundTask.checkNotificationPermission();

    if (notificationPermission != NotificationPermission.granted) {
      await FlutterForegroundTask.requestNotificationPermission();
    }

    if (Platform.isAndroid) {
      // Android 12+, there are restrictions on starting a foreground service.
      //
      // To restart the service on device reboot or unexpected problem, you need to allow below permission.
      if (!await FlutterForegroundTask.isIgnoringBatteryOptimizations) {
        // This function requires `android.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` permission.
        await FlutterForegroundTask.requestIgnoreBatteryOptimization();
      }
    }
  }

  void init() {
    logger.info("Called init() in ForegroundTaskCommander");

    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'my_reviewer',
        channelName: 'MyReviewer Background Worker',
        channelDescription: 'MyReviewer is performing some long tasks',
      ),
      iosNotificationOptions: const IOSNotificationOptions(
        showNotification: false,
        playSound: false,
      ),
      foregroundTaskOptions: ForegroundTaskOptions(
        eventAction: ForegroundTaskEventAction.nothing(),
        autoRunOnBoot: true,
        autoRunOnMyPackageReplaced: true,
        allowWakeLock: true,
      ),
    );
  }

  Future<ForegroundTaskStartOutcome> start(ForegroundTaskType type) async {
    logger.info("Called start($type) in ForegroundTaskCommander");

    final bool isRunning = await FlutterForegroundTask.isRunningService;

    if (isRunning) {
      return ForegroundTaskStartOutcome.alreadyRunning;
    }

    final ServiceRequestResult result =
        await FlutterForegroundTask.startService(
          serviceId: type.serviceId,
          notificationTitle: type.notificationTitle,
          notificationText: type.notificationText,
          callback: type.callback,
          serviceTypes: [ForegroundServiceTypes.dataSync],
        );

    if (result is ServiceRequestSuccess) {
      return ForegroundTaskStartOutcome.started;
    }

    return ForegroundTaskStartOutcome.failed;
  }

  Future<void> stop() async {
    await FlutterForegroundTask.stopService();
  }
}

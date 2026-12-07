import 'dart:io';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_type.dart';
import 'package:my_reviewer/src/shared/utils/log.dart';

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

  /// Fast, non-blocking startup initialization (no OS permission dialogs).
  void initCommunication() {
    logger.info("Called initCommunication() in ForegroundTaskCommander");
    FlutterForegroundTask.initCommunicationPort();
    init();
  }

  /// Requests notification & battery optimization permissions if not yet granted.
  Future<void> requestPermissions() async {
    logger.info("Called requestPermissions() in ForegroundTaskCommander");

    final NotificationPermission notificationPermission =
        await FlutterForegroundTask.checkNotificationPermission();

    if (notificationPermission != NotificationPermission.granted) {
      await FlutterForegroundTask.requestNotificationPermission();
    }

    if (Platform.isAndroid) {
      if (!await FlutterForegroundTask.isIgnoringBatteryOptimizations) {
        await FlutterForegroundTask.requestIgnoreBatteryOptimization();
      }
    }
  }

  /// Requests permissions in context if the service isn't already running,
  /// then starts the foreground service.
  Future<ForegroundTaskStartOutcome> startWithPermission(
    ForegroundTaskType type,
  ) async {
    logger.info("Called startWithPermission($type) in ForegroundTaskCommander");

    if (await FlutterForegroundTask.isRunningService) {
      return ForegroundTaskStartOutcome.alreadyRunning;
    }

    await debugTimed('fg/requestPermissions', requestPermissions);
    return start(type);
  }

  void init() {
    logger.info("Called init() in ForegroundTaskCommander");

    FlutterForegroundTask.init(
      androidNotificationOptions: AndroidNotificationOptions(
        channelId: 'my_reviewer',
        channelName: 'MyReviewer Background Worker',
        channelDescription: 'MyReviewer is performing some long tasks',
      ),
      iosNotificationOptions: const IOSNotificationOptions(playSound: false),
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

    final bool isRunning = await debugTimed(
      'fg/isRunningService (start)',
      () => FlutterForegroundTask.isRunningService,
    );

    logger.info("Is ForegroundTask already running: $isRunning");

    if (isRunning) {
      return ForegroundTaskStartOutcome.alreadyRunning;
    }

    final ServiceRequestResult result = await debugTimed(
      'fg/startService',
      () => FlutterForegroundTask.startService(
        serviceId: type.serviceId,
        notificationTitle: type.notificationTitle,
        notificationText: type.notificationText,
        callback: type.callback,
        serviceTypes: [ForegroundServiceTypes.dataSync],
      ),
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

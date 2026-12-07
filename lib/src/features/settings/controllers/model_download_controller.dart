import 'dart:async';

import 'package:background_downloader/background_downloader.dart';
import 'package:flutter/foundation.dart';
import 'package:my_reviewer/src/features/settings/models/downloader.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/features/settings/services/downloader.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';

class ModelDownloadController extends ChangeNotifier {
  ModelDownloadState? _state;
  ModelDownloadState? get state => _state;

  StreamSubscription<TaskUpdate>? _updateSub;
  final Map<String, double> _liveProgress = {};
  int _refreshGeneration = 0;

  Future<void> initialize() async {
    _updateSub ??= FileDownloader().updates.listen(_onUpdate);
    await refreshStatus();
  }

  void _onUpdate(TaskUpdate update) {
    if (update.task.group != modelGroup) return;

    if (update is TaskProgressUpdate) {
      if (update.progress < 0) return;

      _liveProgress[update.task.taskId] = update.progress;
      final current = _state;
      if (current != null) {
        _state = current.withInFlightProgress(_liveProgress.values);
        notifyListeners();
      }
    } else if (update is TaskStatusUpdate) {
      _liveProgress.remove(update.task.taskId);
      unawaited(refreshStatus());
    }
  }

  Future<void> refreshStatus() async {
    final generation = ++_refreshGeneration;
    final latest = await getQwenModelStatus();
    if (generation != _refreshGeneration) return;
    _state = latest;
    notifyListeners();
  }

  Future<void> startOrResume() async {
    final settings = await getIt.getAsync<AppSettingsService>();

    await startOrResumeModelDownloads(
      requiresWiFi: await settings.isWifiOnlyDownloads(),
    );
    await refreshStatus();
  }

  @override
  void dispose() {
    _updateSub?.cancel();
    super.dispose();
  }
}

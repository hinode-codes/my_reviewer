import 'dart:async';

import 'package:background_downloader/background_downloader.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/settings/models/downloader.dart';
import 'package:my_reviewer/src/features/settings/services/downloader.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:settings_ui/settings_ui.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  ModelDownloadState _modelState = ModelDownloadState.notStarted();
  StreamSubscription<TaskUpdate>? _updateSub;

  /// Latest progress per in-flight task, keyed by task id. This is what
  /// makes the percent move on every update.
  final Map<String, double> _liveProgress = {};

  /// Tags each refresh so a slow, older one cannot overwrite a newer one.
  int _refreshGeneration = 0;

  @override
  void initState() {
    super.initState();
    _refreshStatus();
    _updateSub = FileDownloader().updates.listen(_onUpdate);
  }

  void _onUpdate(TaskUpdate update) {
    if (update.task.group != modelGroup) return;

    if (update is TaskProgressUpdate) {
      // Negative values mean failed or cancelled; the status update that
      // follows handles those.
      if (update.progress < 0) return;

      _liveProgress[update.task.taskId] = update.progress;
      setState(
        () => _modelState = _modelState.withInFlightProgress(
          _liveProgress.values,
        ),
      );
    } else if (update is TaskStatusUpdate) {
      // A file finished, paused or failed: counts and status need the real
      // read. Dropping its live entry first avoids counting it twice.
      _liveProgress.remove(update.task.taskId);
      _refreshStatus();
    }
  }

  Future<void> _refreshStatus() async {
    final generation = ++_refreshGeneration;
    final state = await getQwenModelStatus();
    if (!mounted || generation != _refreshGeneration) return;
    setState(() => _modelState = state);
  }

  @override
  void dispose() {
    _updateSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = t.settings.main;
    final pct = (_modelState.overallProgress * 100).toStringAsFixed(0);

    return Scaffold(
      appBar: AppBar(title: Text(s.title)),
      body: SettingsList(
        sections: [
          SettingsSection(
            title: const Text('Offline AI Model'),
            tiles: [
              SettingsTile(
                leading: Icon(switch (_modelState.status) {
                  ModelBundleStatus.complete => Icons.check_circle_outline,
                  ModelBundleStatus.inProgress => Icons.downloading,
                  ModelBundleStatus.partialOrPaused =>
                    Icons.pause_circle_outline,
                  ModelBundleStatus.notStarted => Icons.download_outlined,
                }),
                title: const Text('Qwen3-VL Handwriting Model'),
                description: Text(switch (_modelState.status) {
                  ModelBundleStatus.complete =>
                    'Downloaded (${_modelState.completedCount}/${_modelState.totalCount} files)',
                  ModelBundleStatus.inProgress =>
                    'Downloading... $pct% (${_modelState.completedCount}/${_modelState.totalCount})',
                  ModelBundleStatus.partialOrPaused =>
                    'Partially downloaded ($pct% — ${_modelState.completedCount}/${_modelState.totalCount} files)',
                  ModelBundleStatus.notStarted =>
                    'Required for offline handwriting recognition',
                }),
                trailing: switch (_modelState.status) {
                  ModelBundleStatus.complete => const Icon(
                    Icons.done,
                    color: Colors.green,
                  ),
                  ModelBundleStatus.inProgress => const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  ModelBundleStatus.partialOrPaused => FilledButton.tonal(
                    onPressed: () async {
                      await startOrResumeModelDownloads();
                      await _refreshStatus();
                    },
                    child: const Text('Resume'),
                  ),
                  ModelBundleStatus.notStarted => FilledButton(
                    onPressed: () async {
                      await startOrResumeModelDownloads();
                      await _refreshStatus();
                    },
                    child: const Text('Download'),
                  ),
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

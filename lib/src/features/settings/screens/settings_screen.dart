import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/settings/controllers/model_download_controller.dart';
import 'package:my_reviewer/src/features/settings/models/downloader.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:settings_ui/settings_ui.dart';

// todo: add "auto-transcribe" for settings for
// saving new docs
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const double _actionSpacing = 12;

  Widget? _downloadAction(
    ModelDownloadController controller,
    ModelDownloadState state,
  ) {
    return switch (state.status) {
      ModelBundleStatus.complete || ModelBundleStatus.inProgress => null,
      ModelBundleStatus.partialOrPaused => FilledButton.tonal(
        onPressed: controller.startOrResume,
        child: const Text('Resume'),
      ),
      ModelBundleStatus.notStarted => FilledButton(
        onPressed: controller.startOrResume,
        child: const Text('Download'),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = t.settings.main;
    final controller = getIt<ModelDownloadController>();

    return Scaffold(
      appBar: AppBar(title: Text(s.title)),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final state = controller.state;
          final pct = ((state?.overallProgress ?? 0) * 100).toStringAsFixed(0);
          final action = state == null
              ? null
              : _downloadAction(controller, state);

          return SettingsList(
            sections: [
              SettingsSection(
                title: const Text('Offline AI Model'),
                tiles: [
                  SettingsTile(
                    leading: Icon(switch (state?.status) {
                      null => Icons.smart_toy_outlined,
                      ModelBundleStatus.complete => Icons.check_circle_outline,
                      ModelBundleStatus.inProgress => Icons.downloading,
                      ModelBundleStatus.partialOrPaused =>
                        Icons.pause_circle_outline,
                      ModelBundleStatus.notStarted => Icons.download_outlined,
                    }),
                    title: const Text('Qwen3-VL Handwriting Model'),
                    description: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(switch (state?.status) {
                          null => 'Checking status...',
                          ModelBundleStatus.complete =>
                            'Downloaded (${state!.completedCount}/${state.totalCount} files)',
                          ModelBundleStatus.inProgress =>
                            'Downloading... $pct% (${state!.completedCount}/${state.totalCount})',
                          ModelBundleStatus.partialOrPaused =>
                            'Partially downloaded ($pct% — ${state!.completedCount}/${state.totalCount} files)',
                          ModelBundleStatus.notStarted =>
                            'Required for offline handwriting recognition',
                        }),
                        if (action != null) ...[
                          const SizedBox(height: _actionSpacing),
                          action,
                        ],
                      ],
                    ),
                    trailing: switch (state?.status) {
                      null || ModelBundleStatus.inProgress => const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      ModelBundleStatus.complete => const Icon(
                        Icons.done,
                        color: Colors.green,
                      ),
                      ModelBundleStatus.partialOrPaused ||
                      ModelBundleStatus.notStarted => null,
                    },
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

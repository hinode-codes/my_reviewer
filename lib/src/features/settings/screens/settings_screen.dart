import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/settings/controllers/model_download_controller.dart';
import 'package:my_reviewer/src/features/settings/controllers/settings_controller.dart';
import 'package:my_reviewer/src/features/settings/models/auto_transcribe_policy.dart';
import 'package:my_reviewer/src/features/settings/models/downloader.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';
import 'package:settings_ui/settings_ui.dart';

/// Only composes. Watches nothing, so it never rebuilds after the first frame.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t.settings.main.title)),
      body: SettingsList(
        sections: const [_ModelSection(), _AutoTranscribeSection()],
      ),
    );
  }
}

class _ModelSection extends AbstractSettingsSection {
  const _ModelSection();

  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: Text(t.settings.main.model.section),
      tiles: const [_ModelStatusTile(), _WifiOnlyTile()],
    );
  }
}

/// Rebuilds on [ModelDownloadController] notifications (download progress).
class _ModelStatusTile extends AbstractSettingsTile {
  const _ModelStatusTile();

  static const double _actionSpacing = 12;

  Widget? _downloadAction(
    ModelDownloadController controller,
    ModelDownloadState state,
  ) {
    final actions = t.settings.main.model.actions;

    return switch (state.status) {
      ModelBundleStatus.complete || ModelBundleStatus.inProgress => null,
      ModelBundleStatus.partialOrPaused => FilledButton.tonal(
        onPressed: controller.startOrResume,
        child: Text(actions.resume),
      ),
      ModelBundleStatus.notStarted => FilledButton(
        onPressed: controller.startOrResume,
        child: Text(actions.download),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final s = t.settings.main;
    final controller = context.watch<ModelDownloadController>();
    final state = controller.state;
    final status = s.model.status;
    final pct = ((state?.overallProgress ?? 0) * 100).toStringAsFixed(0);
    final action = state == null ? null : _downloadAction(controller, state);

    return SettingsTile(
      leading: Icon(switch (state?.status) {
        null => Icons.smart_toy_outlined,
        ModelBundleStatus.complete => Icons.check_circle_outline,
        ModelBundleStatus.inProgress => Icons.downloading,
        ModelBundleStatus.partialOrPaused => Icons.pause_circle_outline,
        ModelBundleStatus.notStarted => Icons.download_outlined,
      }),
      title: Text(s.model.name),
      description: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(switch (state?.status) {
            null => status.checking,
            ModelBundleStatus.complete => status.complete(
              completed: state!.completedCount,
              total: state.totalCount,
            ),
            ModelBundleStatus.inProgress => status.inProgress(
              percent: pct,
              completed: state!.completedCount,
              total: state.totalCount,
            ),
            ModelBundleStatus.partialOrPaused => status.partialOrPaused(
              percent: pct,
              completed: state!.completedCount,
              total: state.totalCount,
            ),
            ModelBundleStatus.notStarted => status.notStarted,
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
    );
  }
}

/// Rebuilds only when [SettingsController.wifiOnly] changes.
class _WifiOnlyTile extends AbstractSettingsTile {
  const _WifiOnlyTile();

  @override
  Widget build(BuildContext context) {
    final wifiOnly = t.settings.main.model.wifiOnly;
    final isOn = context.select<SettingsController, bool>((c) => c.wifiOnly);

    return SettingsTile.switchTile(
      leading: const Icon(Icons.wifi),
      title: Text(wifiOnly.title),
      description: Text(wifiOnly.description),
      initialValue: isOn,
      onToggle: (value) =>
          unawaited(context.read<SettingsController>().setWifiOnly(value)),
    );
  }
}

class _AutoTranscribeSection extends AbstractSettingsSection {
  const _AutoTranscribeSection();

  @override
  Widget build(BuildContext context) {
    final autoTranscribe = t.settings.main.autoTranscribe;
    // Rebuilds only when the switched-on state flips, not on other
    // SettingsController changes.
    final isOn = context.select<SettingsController, bool>(
      (c) => c.autoTranscribe.isSwitchedOn,
    );

    return SettingsSection(
      title: Text(autoTranscribe.section),
      tiles: [
        SettingsTile.switchTile(
          leading: const Icon(Icons.auto_awesome),
          title: Text(autoTranscribe.title),
          description: Text(autoTranscribe.description),
          initialValue: isOn,
          onToggle: (value) => unawaited(
            context.read<SettingsController>().setAutoTranscribe(
              AutoTranscribePolicy.fromSwitch(isOn: value),
            ),
          ),
        ),
      ],
    );
  }
}

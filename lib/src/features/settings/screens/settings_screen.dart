import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/settings/controllers/settings_controller.dart';
import 'package:my_reviewer/src/features/settings/models/auto_transcribe_policy.dart';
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
      body: SettingsList(sections: const [_AutoTranscribeSection()]),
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

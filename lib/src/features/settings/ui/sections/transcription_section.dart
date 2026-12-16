import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/settings/controllers/settings_controller.dart';
import 'package:my_reviewer/src/features/settings/models/auto_transcribe_policy.dart';
import 'package:my_reviewer/src/features/settings/ui/widgets/model_dropdown_tile.dart';
import 'package:my_reviewer/src/features/settings/ui/widgets/readonly_prompt_tile.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';
import 'package:settings_ui/settings_ui.dart';

class TranscriptionSection extends AbstractSettingsSection {
  const TranscriptionSection({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = t.settings.main.autoTranscribe;
    final isAutoTranscribeOn = context.select<SettingsController, bool>(
      (c) => c.autoTranscribe.isSwitchedOn,
    );
    final selectedModel = context.select<SettingsController, String>(
      (c) => c.transcriptionModel,
    );
    final prompt = context.select<SettingsController, String>(
      (c) => c.transcriptionPrompt,
    );

    return SettingsSection(
      title: Text(strings.section),
      tiles: [
        SettingsTile.switchTile(
          leading: const Icon(Icons.auto_awesome),
          title: Text(strings.title),
          description: Text(strings.description),
          initialValue: isAutoTranscribeOn,
          onToggle: (value) => unawaited(
            context.read<SettingsController>().setAutoTranscribe(
              AutoTranscribePolicy.fromSwitch(isAutoTranscribeOn: value),
            ),
          ),
        ),
        CustomSettingsTile(
          child: ModelDropdownTile(
            label: strings.modelLabel,
            selectedModel: selectedModel,
            onChanged: (model) {
              if (model != null) {
                unawaited(
                  context.read<SettingsController>().setTranscriptionModel(
                    model,
                  ),
                );
              }
            },
          ),
        ),
        CustomSettingsTile(
          child: ReadonlyPromptTile(label: strings.promptLabel, prompt: prompt),
        ),
      ],
    );
  }
}

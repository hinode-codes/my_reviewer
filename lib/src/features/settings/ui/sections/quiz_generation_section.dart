import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/settings/controllers/settings_controller.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/features/settings/ui/int_setting_dialog.dart';
import 'package:my_reviewer/src/features/settings/ui/widgets/model_dropdown_tile.dart';
import 'package:my_reviewer/src/features/settings/ui/widgets/readonly_prompt_tile.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';
import 'package:settings_ui/settings_ui.dart';

class QuizGenerationSection extends AbstractSettingsSection {
  const QuizGenerationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = t.settings.main.quizGeneration;
    final questionStrings = t.settings.main.learn.quizQuestionCount;
    final questionCount = context.select<SettingsController, int>(
      (c) => c.quizQuestionCount,
    );
    final selectedModel = context.select<SettingsController, String>(
      (c) => c.quizGenerationModel,
    );
    final prompt = context.select<SettingsController, String>(
      (c) => c.quizGenerationPrompt,
    );

    return SettingsSection(
      title: Text(strings.section),
      tiles: [
        SettingsTile.navigation(
          leading: const Icon(Icons.quiz_outlined),
          title: Text(questionStrings.title),
          description: Text(questionStrings.description),
          value: Text('$questionCount'),
          onPressed: (context) => unawaited(_pickQuestionCount(context)),
        ),
        CustomSettingsTile(
          child: ModelDropdownTile(
            label: strings.modelLabel,
            selectedModel: selectedModel,
            onChanged: (model) {
              if (model != null) {
                unawaited(
                  context.read<SettingsController>().setQuizGenerationModel(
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

  Future<void> _pickQuestionCount(BuildContext context) async {
    final controller = context.read<SettingsController>();

    final picked = await IntSettingDialog.show(
      context,
      title: t.settings.main.learn.quizQuestionCount.title,
      value: controller.quizQuestionCount,
      min: AppSettingsService.minQuizQuestionCount,
      max: AppSettingsService.maxQuizQuestionCount,
      step: AppSettingsService.quizQuestionCountStep,
    );

    if (!context.mounted) return;
    if (picked != null) {
      await controller.setQuizQuestionCount(picked);
    }
  }
}

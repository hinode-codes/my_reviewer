import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/settings/controllers/settings_controller.dart';
import 'package:my_reviewer/src/features/settings/models/auto_transcribe_policy.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/features/settings/ui/int_setting_dialog.dart';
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
        sections: const [_AutoTranscribeSection(), _LearnSection()],
      ),
    );
  }
}
 
class _AutoTranscribeSection extends AbstractSettingsSection {
  const _AutoTranscribeSection();
 
  @override
  Widget build(BuildContext context) {
    final autoTranscribe = t.settings.main.autoTranscribe;
    final isAutoTranscribeOn = context.select<SettingsController, bool>(
      (c) => c.autoTranscribe.isSwitchedOn,
    );
 
    return SettingsSection(
      title: Text(autoTranscribe.section),
      tiles: [
        SettingsTile.switchTile(
          leading: const Icon(Icons.auto_awesome),
          title: Text(autoTranscribe.title),
          description: Text(autoTranscribe.description),
          initialValue: isAutoTranscribeOn,
          onToggle: (value) => unawaited(
            context.read<SettingsController>().setAutoTranscribe(
              AutoTranscribePolicy.fromSwitch(isAutoTranscribeOn: value),
            ),
          ),
        ),
      ],
    );
  }
}


class _LearnSection extends AbstractSettingsSection {
  const _LearnSection();
 
  @override
  Widget build(BuildContext context) {
    final strings = t.settings.main.learn;
    final dailyGoal = context.select<SettingsController, int>(
      (c) => c.dailyGoal,
    );
    final questionCount = context.select<SettingsController, int>(
      (c) => c.quizQuestionCount,
    );
 
    return SettingsSection(
      title: Text(strings.section),
      tiles: [
        SettingsTile.navigation(
          leading: const Icon(Icons.flag_outlined),
          title: Text(strings.dailyGoal.title),
          description: Text(strings.dailyGoal.description),
          value: Text('$dailyGoal'),
          onPressed: (context) => unawaited(_pickDailyGoal(context)),
        ),
        SettingsTile.navigation(
          leading: const Icon(Icons.quiz_outlined),
          title: Text(strings.quizQuestionCount.title),
          description: Text(strings.quizQuestionCount.description),
          value: Text('$questionCount'),
          onPressed: (context) => unawaited(_pickQuestionCount(context)),
        ),
      ],
    );
  }
 
  Future<void> _pickDailyGoal(BuildContext context) async {
    final controller = context.read<SettingsController>();
 
    final picked = await IntSettingDialog.show(
      context,
      title: t.settings.main.learn.dailyGoal.title,
      value: controller.dailyGoal,
      min: AppSettingsService.minDailyGoal,
      max: AppSettingsService.maxDailyGoal,
    );

    if (!context.mounted) {
      return;
    }
 
    if (picked != null) {
      await controller.setDailyGoal(picked);
    }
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

    if (!context.mounted) {
      return;
    }
 
    if (picked != null) {
      await controller.setQuizQuestionCount(picked);
    }
  }
}

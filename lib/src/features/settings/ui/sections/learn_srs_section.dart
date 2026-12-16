import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/settings/controllers/settings_controller.dart';
import 'package:my_reviewer/src/features/settings/models/srs_settings.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/features/settings/ui/int_setting_dialog.dart';
import 'package:my_reviewer/src/shared/constants/ui_constants.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';
import 'package:settings_ui/settings_ui.dart';

class LearnGoalSection extends AbstractSettingsSection {
  const LearnGoalSection({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = t.settings.main.learn;
    final dailyGoal = context.select<SettingsController, int>(
      (c) => c.dailyGoal,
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

    if (!context.mounted) return;
    if (picked != null) {
      await controller.setDailyGoal(picked);
    }
  }
}

class SrsSettingsSection extends AbstractSettingsSection {
  const SrsSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final srsStrings = t.settings.main.learn.srs;
    final srs = context.select<SettingsController, SrsSettings>(
      (c) => c.srsSettings,
    );
    final isUpdatingSrs = context.select<SettingsController, bool>(
      (c) => c.isUpdatingSrs,
    );
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return SettingsSection(
      title: Text(srsStrings.section),
      tiles: [
        CustomSettingsTile(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppPadding.all,
              AppSpacing.sm,
              AppPadding.all,
              AppSpacing.sm,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    srsStrings.overview,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SettingsTile.navigation(
          leading: const Icon(Icons.speed_outlined),
          title: Text(srsStrings.startingEase.title),
          description: Text(srsStrings.startingEase.description),
          enabled: !isUpdatingSrs,
          value: Text('${srs.startingEaseFactor.toStringAsFixed(2)}x'),
          onPressed: (context) => unawaited(_pickStartingEase(context, srs)),
        ),
        SettingsTile.navigation(
          leading: const Icon(Icons.escalator_warning_outlined),
          title: Text(srsStrings.graduatingInterval.title),
          description: Text(srsStrings.graduatingInterval.description),
          enabled: !isUpdatingSrs,
          value: Text('${srs.graduatingIntervalDays}d'),
          onPressed: (context) =>
              unawaited(_pickGraduatingInterval(context, srs)),
        ),
        SettingsTile.navigation(
          leading: const Icon(Icons.tune_outlined),
          title: Text(srsStrings.intervalModifier.title),
          description: Text(srsStrings.intervalModifier.description),
          enabled: !isUpdatingSrs,
          value: Text('${srs.intervalModifierPercent}%'),
          onPressed: (context) =>
              unawaited(_pickIntervalModifier(context, srs)),
        ),
        SettingsTile.navigation(
          leading: const Icon(Icons.event_repeat_outlined),
          title: Text(srsStrings.maxInterval.title),
          description: Text(srsStrings.maxInterval.description),
          enabled: !isUpdatingSrs,
          value: Text('${srs.maxIntervalDays}d'),
          onPressed: (context) => unawaited(_pickMaxInterval(context, srs)),
        ),
      ],
    );
  }

  Future<void> _pickStartingEase(
    BuildContext context,
    SrsSettings current,
  ) async {
    final pickedPercent = await IntSettingDialog.show(
      context,
      title: t.settings.main.learn.srs.startingEase.title,
      value: (current.startingEaseFactor * 100).round(),
      min: (SrsSettings.minStartingEaseFactor * 100).round(),
      max: (SrsSettings.maxStartingEaseFactor * 100).round(),
      step: (SrsSettings.startingEaseStep * 100).round(),
    );
    if (!context.mounted || pickedPercent == null) return;

    final nextEase = double.parse((pickedPercent / 100.0).toStringAsFixed(2));
    if (nextEase == current.startingEaseFactor) return;

    await _confirmAndApply(
      context,
      current.copyWith(startingEaseFactor: nextEase),
    );
  }

  Future<void> _pickGraduatingInterval(
    BuildContext context,
    SrsSettings current,
  ) async {
    final picked = await IntSettingDialog.show(
      context,
      title: t.settings.main.learn.srs.graduatingInterval.title,
      value: current.graduatingIntervalDays,
      min: SrsSettings.minGraduatingIntervalDays,
      max: SrsSettings.maxGraduatingIntervalDays,
    );
    if (!context.mounted ||
        picked == null ||
        picked == current.graduatingIntervalDays) {
      return;
    }

    await _confirmAndApply(
      context,
      current.copyWith(graduatingIntervalDays: picked),
    );
  }

  Future<void> _pickIntervalModifier(
    BuildContext context,
    SrsSettings current,
  ) async {
    final picked = await IntSettingDialog.show(
      context,
      title: t.settings.main.learn.srs.intervalModifier.title,
      value: current.intervalModifierPercent,
      min: SrsSettings.minIntervalModifierPercent,
      max: SrsSettings.maxIntervalModifierPercent,
      step: SrsSettings.intervalModifierStep,
    );
    if (!context.mounted ||
        picked == null ||
        picked == current.intervalModifierPercent) {
      return;
    }

    await _confirmAndApply(
      context,
      current.copyWith(intervalModifierPercent: picked),
    );
  }

  Future<void> _pickMaxInterval(
    BuildContext context,
    SrsSettings current,
  ) async {
    final picked = await IntSettingDialog.show(
      context,
      title: t.settings.main.learn.srs.maxInterval.title,
      value: current.maxIntervalDays,
      min: SrsSettings.minMaxIntervalDays,
      max: SrsSettings.maxMaxIntervalDays,
      step: SrsSettings.maxIntervalStep,
    );
    if (!context.mounted ||
        picked == null ||
        picked == current.maxIntervalDays) {
      return;
    }

    await _confirmAndApply(context, current.copyWith(maxIntervalDays: picked));
  }

  Future<void> _confirmAndApply(
    BuildContext context,
    SrsSettings updated,
  ) async {
    final srsStrings = t.settings.main.learn.srs;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(srsStrings.confirmTitle),
        content: Text(srsStrings.confirmMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(t.common.actions.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(srsStrings.confirmAction),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    final updatedCount = await context
        .read<SettingsController>()
        .updateSrsSettingsLive(updated);

    if (!context.mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text(srsStrings.liveUpdatedSnack(count: updatedCount))),
    );
  }
}

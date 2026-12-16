import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_reviewer/src/features/settings/controllers/settings_controller.dart';
import 'package:my_reviewer/src/features/settings/models/auto_transcribe_policy.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/features/settings/services/content_archive_export_service.dart';
import 'package:my_reviewer/src/features/settings/ui/int_setting_dialog.dart';
import 'package:my_reviewer/src/routes.dart';
import 'package:my_reviewer/src/shared/i18n/gen/strings.g.dart';
import 'package:provider/provider.dart';
import 'package:settings_ui/settings_ui.dart';
import 'package:share_plus/share_plus.dart';

/// Only composes. Watches nothing, so it never rebuilds after the first frame.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(t.settings.main.title)),
      body: SettingsList(
        sections: const [
          _AutoTranscribeSection(),
          _LearnSection(),
          _JobsSection(),
          _DataSection(),
        ],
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

class _JobsSection extends AbstractSettingsSection {
  const _JobsSection();

  @override
  Widget build(BuildContext context) {
    final strings = t.settings.main.jobs;

    return SettingsSection(
      title: Text(strings.section),
      tiles: [
        SettingsTile.navigation(
          leading: const Icon(Icons.work_history_outlined),
          title: Text(strings.title),
          description: Text(strings.description),
          onPressed: (context) => const SettingsJobsRouteData().go(context),
        ),
      ],
    );
  }
}

enum _ArchiveDestination { save, share }

class _DataSection extends AbstractSettingsSection {
  const _DataSection();

  @override
  Widget build(BuildContext context) {
    final strings = t.settings.main.data;
    final isExporting = context.select<SettingsController, bool>(
      (c) => c.isExporting,
    );

    return SettingsSection(
      title: Text(strings.section),
      tiles: [
        SettingsTile.navigation(
          leading: const Icon(Icons.folder_zip_outlined),
          title: Text(strings.exportAll.title),
          description: Text(strings.exportAll.description),
          enabled: !isExporting,
          trailing: isExporting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                )
              : null,
          onPressed: (context) => unawaited(_exportAll(context)),
        ),
      ],
    );
  }

  Future<void> _exportAll(BuildContext context) async {
    final controller = context.read<SettingsController>();
    if (controller.isExporting) return;

    final messenger = ScaffoldMessenger.of(context);
    final ExportedArchive archive;

    try {
      archive = await controller.exportAllContentAsZip();
    } on EmptyContentExportException {
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(t.settings.main.data.exportAll.empty)),
      );
      return;
    } catch (error) {
      logger.error('Failed building export archive: $error');
      if (!context.mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(t.common.export.failedToSave(error: '$error'))),
      );
      return;
    }

    if (!context.mounted) {
      unawaited(_deleteQuietly(archive.file));
      return;
    }

    final destination = await showModalBottomSheet<_ArchiveDestination>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.download_outlined),
              title: Text(t.common.export.actions.download),
              subtitle: Text(archive.fileName),
              onTap: () =>
                  Navigator.of(sheetContext).pop(_ArchiveDestination.save),
            ),
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: Text(t.common.export.actions.share),
              onTap: () =>
                  Navigator.of(sheetContext).pop(_ArchiveDestination.share),
            ),
          ],
        ),
      ),
    );

    if (destination == null) {
      unawaited(_deleteQuietly(archive.file));
      return;
    }

    try {
      switch (destination) {
        case _ArchiveDestination.save:
          final bytes = await archive.file.readAsBytes();
          final savedPath = await FilePicker.saveFile(
            dialogTitle: t.settings.main.data.exportAll.title,
            fileName: archive.fileName,
            mimeType: 'application/zip',
            bytes: bytes,
            darwinOptions: const DarwinOptions(saveExtensions: ['zip']),
            windowsOptions: const WindowsOptions(saveExtensions: ['zip']),
            linuxOptions: const LinuxOptions(saveExtensions: ['zip']),
          );
          if (savedPath != null && context.mounted) {
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  t.common.export.saved(fileName: archive.fileName),
                ),
              ),
            );
          }
        case _ArchiveDestination.share:
          await SharePlus.instance.share(
            ShareParams(
              files: [XFile(archive.file.path, mimeType: 'application/zip')],
              subject: archive.fileName,
            ),
          );
      }
    } catch (error) {
      logger.error('Failed delivering export archive: $error');
      if (context.mounted) {
        final message = destination == _ArchiveDestination.save
            ? t.common.export.failedToSave(error: '$error')
            : t.common.export.failedToShare(error: '$error');
        messenger.showSnackBar(SnackBar(content: Text(message)));
      }
    } finally {
      unawaited(_deleteQuietly(archive.file));
    }
  }

  Future<void> _deleteQuietly(File file) async {
    try {
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {}
  }
}

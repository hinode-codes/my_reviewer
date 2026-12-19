// save_and_transcribe_documents_use_case.dart
import 'dart:async';

import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/ocr_job_payload.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scan/pending_scan_page.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_write_repository.dart';
import 'package:my_reviewer/src/features/settings/models/auto_transcribe_policy.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/models/dialogs/task.dart';
import 'package:my_reviewer/src/shared/models/use_case.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_write_repository.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_commander.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_type.dart';

typedef SaveScannedGroupParams = ({
  String groupId,
  String groupName,
  List<PendingScanPage> pages,
  String? folderId,
});

class SaveScannedGroupUseCase implements UseCase<SaveScannedGroupParams, void> {
  const SaveScannedGroupUseCase({
    required this._readRepo,
    required this._writeRepo,
    required this._jobWriteRepo,
  });

  final IScannedDocumentReadRepository _readRepo;
  final IScannedDocumentWriteRepository _writeRepo;
  final IJobWriteRepository _jobWriteRepo;

  @override
  Future<void> call(
    SaveScannedGroupParams params, {
    MyReviewerTaskProgressCallback? onProgress,
  }) async {
    final (:groupId, :groupName, :pages, :folderId) = params;

    if (pages.isEmpty) {
      return;
    }

    await _writeRepo.saveScannedDocuments(
      groupId: groupId,
      groupName: groupName,
      pages: pages,
      folderId: folderId,
      onProgress: onProgress,
    );

    try {
      final settings = await getIt.getAsync<AppSettingsService>();

      switch (settings.autoTranscribePolicy) {
        case AutoTranscribePolicy.disabled:
          return;
        case AutoTranscribePolicy.enabled:
          break;
      }
      if ((await getIt.getAsync<AppSettingsService>())
          .effectiveAiToken
          .isEmpty) {
        throw StateError("AI Token is empty. Cannot generate.");
      }

      final savedDocs = await _readRepo.getScannedDocumentsByGroupId(groupId);

      for (final doc in savedDocs) {
        await _jobWriteRepo.enqueue(
          payload: OcrJobPayload(
            docId: doc.id,
            groupId: doc.groupId,
          ).toRawJson(),
          maxAttempts: 3,
        );
      }

      unawaited(
        getIt<ForegroundTaskCommander>().startWithPermission(
          ForegroundTaskType.ocr,
        ),
      );
    } catch (err) {
      logger.error(
        'Error to start transcription job after saving: \n\t ${err.toString()}',
      );
    }
  }
}

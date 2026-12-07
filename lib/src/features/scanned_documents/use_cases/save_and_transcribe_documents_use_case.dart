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
import 'package:my_reviewer/src/shared/services/downloader.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_commander.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_type.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';

typedef SaveScannedGroupParams = ({
  String groupId,
  String groupName,
  List<PendingScanPage> pages,
});

/// Persists a newly scanned document group and immediately dispatches
/// background OCR transcription jobs for every saved page.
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
    final (:groupId, :groupName, :pages) = params;

    if (pages.isEmpty) {
      return;
    }

    await _writeRepo.saveScannedDocuments(
      groupId: groupId,
      groupName: groupName,
      pages: pages,
      onProgress: onProgress,
    );

    try {
      final settings = await getIt.getAsync<AppSettingsService>();

      switch (await settings.getAutoTranscribePolicy()) {
        case AutoTranscribePolicy.disabled:
          return;
        case AutoTranscribePolicy.enabled:
          break;
      }

      final savedDocs = await _readRepo.getScannedDocumentsByGroupId(groupId);

      if (savedDocs.isNotEmpty &&
          await areAllModelsDownloaded(getIt<IFileStorageService>())) {
        for (final doc in savedDocs) {
          await _jobWriteRepo.enqueue(
            payload: OcrJobPayload(
              docId: doc.id,
              groupId: doc.groupId,
              relativePath: doc.relativePath,
            ).toRawJson(),
            maxAttempts: 3,
          );
        }

        unawaited(
          getIt<ForegroundTaskCommander>().startWithPermission(
            ForegroundTaskType.ocr,
          ),
        );
      }
    } catch (err) {
      logger.error(
        "Error to start transcription job after saving: \n\t ${err.toString()}",
      );

      // silent error, since transcription is not that necessary. If it's saved, then great.
    }
  }
}

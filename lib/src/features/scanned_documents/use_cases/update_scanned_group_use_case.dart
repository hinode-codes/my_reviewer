// update_scanned_group_use_case.dart
import 'dart:async';

import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/ocr_job_payload.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scan/pending_scan_page.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_read_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_scanned_document_write_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/i_transcription_write_repository.dart';
import 'package:my_reviewer/src/features/settings/models/auto_transcribe_policy.dart';
import 'package:my_reviewer/src/features/settings/services/app_settings_service.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/models/dialogs/task.dart';
import 'package:my_reviewer/src/shared/models/use_case.dart';
import 'package:my_reviewer/src/shared/repositories/jobs/i_job_write_repository.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_commander.dart';
import 'package:my_reviewer/src/shared/services/foreground_tasks/foreground_task_type.dart';

typedef UpdateScannedGroupParams = ({
  String groupId,
  String groupName,
  List<ScannedDocumentModel> existingDocuments,
  List<PendingScanPage> newPages,
});

class UpdateScannedGroupUseCase
    implements UseCase<UpdateScannedGroupParams, void> {
  const UpdateScannedGroupUseCase({
    required this._readRepo,
    required this._writeRepo,
    required this._transcriptionWriteRepo,
    required this._jobWriteRepo,
  });

  final IScannedDocumentReadRepository _readRepo;
  final IScannedDocumentWriteRepository _writeRepo;
  final ITranscriptionWriteRepository _transcriptionWriteRepo;
  final IJobWriteRepository _jobWriteRepo;

  @override
  Future<void> call(
    UpdateScannedGroupParams params, {
    MyReviewerTaskProgressCallback? onProgress,
  }) async {
    final (:groupId, :groupName, :existingDocuments, :newPages) = params;

    final stored = await _readRepo.getScannedDocumentsByGroupId(groupId);
    final keptIds = {for (final d in existingDocuments) d.id};
    final removedIds = {
      for (final d in stored)
        if (!keptIds.contains(d.id)) d.id,
    };

    if (removedIds.isNotEmpty) {
      await _jobWriteRepo.cancelByDocIds(removedIds);
      for (final id in removedIds) {
        await _transcriptionWriteRepo.deleteByDocId(id);
      }
    }

    final deletedIds = await _writeRepo.updateScannedDocumentGroup(
      groupId: groupId,
      groupName: groupName,
      existingDocuments: existingDocuments,
      newPages: newPages,
      onProgress: onProgress,
    );

    if (deletedIds.isNotEmpty) {
      await _jobWriteRepo.deleteByDocIds(deletedIds);
    }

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

      if (newPages.isNotEmpty) {
        final updatedDocs = await _readRepo.getScannedDocumentsByGroupId(
          groupId,
        );
        final newlyCreatedDocs = updatedDocs
            .where((doc) => !keptIds.contains(doc.id))
            .toList();

        if (newlyCreatedDocs.isNotEmpty) {
          for (final doc in newlyCreatedDocs) {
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
        }
      }
    } catch (err) {
      logger.error(
        'Error in UpdateScannedGroupUseCase: \n\t ${err.toString()}',
      );
    }
  }
}

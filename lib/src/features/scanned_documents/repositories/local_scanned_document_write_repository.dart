// local_scanned_document_write_repository.dart
import 'package:drift/drift.dart';
import 'package:flutter_logger_plus/flutter_logger_plus.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_groups_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_transcription_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/move_blocked_exception.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/move_outcome.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scan/pending_scan_page.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/commands/save_scan_session_command.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/commands/update_scan_session_command.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/local_transcription_write_repository.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/group_storage_layout.dart';
import 'package:my_reviewer/src/locators/main_locator.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';
import 'package:my_reviewer/src/shared/db/dao/jobs_dao.dart';
import 'package:my_reviewer/src/shared/db/models/jobs_db_model.dart';
import 'package:my_reviewer/src/shared/models/dialogs/task.dart';
import 'package:my_reviewer/src/shared/services/storage/file_journal.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';
import 'package:path/path.dart' as p;

import 'i_scanned_document_write_repository.dart';

class LocalScannedDocumentWriteRepository
    implements IScannedDocumentWriteRepository {
  LocalScannedDocumentWriteRepository({
    required this.db,
    required this.groupsDao,
    required this.docsDao,
    required this.transcriptionDao,
    required this.storageService,
  }) : _layout = GroupStorageLayout(storageService);

  final AppDatabase db;
  final ScannedDocumentGroupsDao groupsDao;
  final ScannedDocumentDao docsDao;
  final ScannedDocumentTranscriptionDao transcriptionDao;
  final IFileStorageService storageService;
  final GroupStorageLayout _layout;

  @override
  Future<void> createEmptyScannedDocumentGroup({
    required String groupId,
    required String groupName,
    String? folderId,
  }) {
    final now = DateTime.now();

    return groupsDao.insertGroup(
      ScannedDocumentGroupsDbModelCompanion(
        id: Value(groupId),
        name: Value(groupName),
        folderId: Value(folderId),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  @override
  Future<void> deleteScannedDocument(String documentId) async {
    await db.transaction(() async {
      final doc = await docsDao.getDocument(documentId);
      final transcription = await transcriptionDao.getByDocId(documentId);

      await docsDao.deleteDocument(documentId);

      await storageService.delete(
        _layout.pageAbsolutePath(doc.groupId, doc.id, doc.ext),
      );

      if (transcription != null) {
        await storageService.delete(
          _layout.transcriptionAbsolutePath(
            doc.groupId,
            doc.id,
            transcription.ext,
          ),
        );
      }
    });
  }

  // local_scanned_document_write_repository.dart
  // add import: package:path/path.dart as p

  @override
  Future<MoveOutcome> moveScannedDocuments({
    required String fromGroupId,
    required String toGroupId,
    required List<String> documentIds,
  }) async {
    final journal = FileJournal(storageService);

    // NOTE: Also ensure the destination page directory exists via
    // GroupStorageLayout before moving pages into an empty created group.
    // Empty created groups have no directories on disk yet.
    await storageService.ensureDirectory(_layout.pageDirSegments(toGroupId));
    await storageService.ensureDirectory(
      _layout.transcriptionDirSegments(toGroupId),
    );

    // Only some transcriptions have a .jsonl beside them. Listed once, before
    // the transaction, instead of asking the disk per document.
    final sourceTranscriptionNames = await storageService.listEntryNames(
      _layout.transcriptionDirSegments(fromGroupId),
    );

    final MoveOutcome outcome;
    try {
      outcome = await db.transaction(() async {
        // Checked first, before anything is changed. A running job's worker may
        // be about to save into the old group's folder, and a move in the middle
        // of that would lose the transcription. Returning here commits nothing.
        for (final id in documentIds) {
          final active = await getIt<JobDao>().getActiveByDocId(id);

          if (active?.status == JobStatus.running) {
            throw const MoveBlockedException();
          }
        }

        for (final id in documentIds) {
          final doc = await docsDao.getDocument(id);
          final transcription = await transcriptionDao.getByDocId(id);

          await docsDao.updateDocumentGroup(id, toGroupId);
          await getIt<JobDao>().updateGroupIdByDocId(id, toGroupId);

          await journal.move(
            _layout.pageAbsolutePath(fromGroupId, id, doc.ext),
            _layout.pageAbsolutePath(toGroupId, id, doc.ext),
          );

          if (transcription == null) {
            continue;
          }

          await journal.move(
            _layout.transcriptionAbsolutePath(
              fromGroupId,
              id,
              transcription.ext,
            ),
            _layout.transcriptionAbsolutePath(toGroupId, id, transcription.ext),
          );

          final jsonlFrom = _layout.transcriptionAbsolutePath(
            fromGroupId,
            id,
            LocalTranscriptionWriteRepository.jsonlExt,
          );

          // Compared by basename so this does not assume how the layout names
          // the file.
          if (sourceTranscriptionNames.contains(p.basename(jsonlFrom))) {
            await journal.move(
              jsonlFrom,
              _layout.transcriptionAbsolutePath(
                toGroupId,
                id,
                LocalTranscriptionWriteRepository.jsonlExt,
              ),
            );
          }
        }

        if (await docsDao.countByGroupId(fromGroupId) > 0) {
          return MoveOutcome.sourceKept;
        }

        await groupsDao.deleteGroup(fromGroupId);
        return MoveOutcome.sourceEmptied;
      });
    } catch (_) {
      // The transaction already rolled the rows back; the journal puts the
      // files back, or the DB would point at paths that no longer hold them.
      await journal.rollback();
      rethrow;
    }

    if (outcome == MoveOutcome.sourceEmptied) {
      // After the transaction, so a rolled-back move cannot have already
      // deleted the directory. A leftover empty directory is harmless.
      try {
        await storageService.delete(
          _layout.groupAbsolutePath(fromGroupId),
          recursive: true,
        );
      } catch (error) {
        logger.error('Could not delete emptied group $fromGroupId: $error');
      }
    }

    return outcome;
  }

  @override
  Future<void> deleteScannedDocumentGroup(String groupId) async {
    await db.transaction(() async {
      await groupsDao.deleteGroup(groupId);
      await storageService.delete(
        _layout.groupAbsolutePath(groupId),
        recursive: true,
      );
    });
  }

  Future<void> moveGroupToFolder({
    required String groupId,
    required String? folderId,
  }) {
    return groupsDao.updateGroup(
      groupId,
      ScannedDocumentGroupsDbModelCompanion(
        folderId: Value(folderId),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  @override
  Future<void> saveScannedDocuments({
    required String groupId,
    required String groupName,
    required List<PendingScanPage> pages,
    String? folderId,
    MyReviewerTaskProgressCallback? onProgress,
  }) {
    return SaveScanSessionCommand(
      db: db,
      groupsDao: groupsDao,
      docsDao: docsDao,
      storage: storageService,
      layout: _layout,
    ).execute(
      groupId: groupId,
      groupName: groupName,
      pages: pages,
      folderId: folderId,
      onProgress: onProgress,
    );
  }

  @override
  Future<void> updateScannedDocument({
    required String documentId,
    required String newDocumentName,
  }) => docsDao.updateDocumentName(documentId, newDocumentName);

  @override
  Future<List<String>> updateScannedDocumentGroup({
    required String groupId,
    required String groupName,
    required List<ScannedDocumentModel> existingDocuments,
    required List<PendingScanPage> newPages,
    MyReviewerTaskProgressCallback? onProgress,
  }) {
    return UpdateScanSessionCommand(
      db: db,
      groupsDao: groupsDao,
      docsDao: docsDao,
      storage: storageService,
      layout: _layout,
    ).execute(
      groupId: groupId,
      groupName: groupName,
      existingDocuments: existingDocuments,
      newPages: newPages,
      onProgress: onProgress,
    );
  }

  @override
  Future<void> updateScannedDocumentGroupName({
    required String groupId,
    required String newGroupName,
  }) => groupsDao.updateGroupName(groupId, newGroupName);
}

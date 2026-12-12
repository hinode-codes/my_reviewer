// local_scanned_document_write_repository.dart
import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_groups_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_transcription_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scan/pending_scan_page.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/commands/save_scan_session_command.dart';
import 'package:my_reviewer/src/features/scanned_documents/repositories/commands/update_scan_session_command.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/group_storage_layout.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';
import 'package:my_reviewer/src/shared/models/dialogs/task.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';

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

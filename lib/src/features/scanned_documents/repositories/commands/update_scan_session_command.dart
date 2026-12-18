// update_scan_session_command.dart
import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_groups_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scan/pending_scan_page.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/group_storage_layout.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';
import 'package:my_reviewer/src/shared/models/dialogs/task.dart';
import 'package:my_reviewer/src/shared/services/storage/file_journal.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';

class UpdateScanSessionCommand {
  const UpdateScanSessionCommand({
    required this.db,
    required this.groupsDao,
    required this.docsDao,
    required this.storage,
    required this.layout,
  });

  final AppDatabase db;
  final ScannedDocumentGroupsDao groupsDao;
  final ScannedDocumentDao docsDao;
  final IFileStorageService storage;
  final GroupStorageLayout layout;

  Future<List<String>> execute({
    required String groupId,
    required String groupName,
    required List<ScannedDocumentModel> existingDocuments,
    required List<PendingScanPage> newPages,
    MyReviewerTaskProgressCallback? onProgress,
  }) async {
    onProgress?.call(const TaskProgress.preparing());

    final group = await groupsDao.getGroup(groupId);
    final storedRows = {
      for (final row in await docsDao.getDocumentsForGroup(groupId))
        row.id: row,
    };

    final keptIds = {for (final doc in existingDocuments) doc.id};
    final removedRows = [
      for (final row in storedRows.values)
        if (!keptIds.contains(row.id)) row,
    ];
    final removedIds = [for (final row in removedRows) row.id];
    final removedFiles = [
      for (final row in removedRows)
        (
          from: layout.pageAbsolutePath(groupId, row.id, row.ext),
          staging: layout.stagingAbsolutePath(groupId, '${row.id}.${row.ext}'),
        ),
    ];

    final now = DateTime.now();
    final documentUpdates = {
      for (final doc in existingDocuments)
        if (storedRows[doc.id]?.name != doc.name)
          doc.id: ScannedDocumentsDbModelCompanion(
            name: Value(doc.name),
            updatedAt: Value(now),
          ),
    };

    final pageSegments = layout.pageDirSegments(groupId);
    final counter = TaskProgressCounter(
      total: removedFiles.length + newPages.length,
      onProgress: onProgress,
    );
    final journal = FileJournal(storage);

    try {
      await db.transaction(() async {
        if (removedFiles.isNotEmpty) {
          await storage.ensureDirectory(layout.stagingDirSegments(groupId));
        }

        if (newPages.isNotEmpty) {
          await storage.ensureDirectory(pageSegments);
        }

        if (group.name != groupName) {
          await groupsDao.updateGroup(
            groupId,
            ScannedDocumentGroupsDbModelCompanion(
              name: Value(groupName),
              updatedAt: Value(now),
            ),
          );
        }

        for (final id in removedIds) {
          await docsDao.deleteDocument(id);
        }

        for (final entry in documentUpdates.entries) {
          await docsDao.updateDocument(entry.key, entry.value);
        }

        if (newPages.isNotEmpty) {
          await docsDao.insertDocuments([
            for (final page in newPages)
              ScannedDocumentsDbModelCompanion.insert(
                id: Value(page.id),
                groupId: groupId,
                name: page.name,
                ext: page.ext,
              ),
          ]);
        }

        if (removedFiles.isNotEmpty) {
          await storage.ensureDirectory(layout.stagingDirSegments(groupId));
        }

        for (final file in removedFiles) {
          counter.next();
          await journal.move(file.from, file.staging);
        }

        for (final page in newPages) {
          counter.next();

          final createdRelativePath = await storage.saveFile(
            page.sourceAbsolutePath,
            pageSegments,
            fileNameWithoutExtension: page.id,
          );

          journal.recordCreated(
            storage.resolveAbsolutePath(createdRelativePath),
          );
        }
      });

      onProgress?.call(const TaskProgress.finishing());

      storage.deleteQuietlyBatch([
        for (final file in removedFiles) file.staging,
        for (final p in newPages)
          if (p.sourceAbsolutePath case final src) src,
      ]);

      return removedIds;
    } catch (_) {
      await journal.rollback();

      rethrow;
    }
  }
}

// save_scan_session_command.dart
import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_groups_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scan/pending_scan_page.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/group_storage_layout.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';
import 'package:my_reviewer/src/shared/models/dialogs/task.dart';
import 'package:my_reviewer/src/shared/services/storage/file_journal.dart';
import 'package:my_reviewer/src/shared/services/storage/i_file_storage_service.dart';

class SaveScanSessionCommand {
  const SaveScanSessionCommand({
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

  Future<void> execute({
    required String groupId,
    required String groupName,
    required List<PendingScanPage> pages,
    String? folderId,
    MyReviewerTaskProgressCallback? onProgress,
  }) async {
    if (pages.isEmpty) {
      throw ArgumentError('Pages list cannot be empty');
    }

    onProgress?.call(const TaskProgress.preparing());

    final groupAbsPath = layout.groupAbsolutePath(groupId);
    final pageSegments = layout.pageDirSegments(groupId);
    await storage.ensureDirectory(pageSegments);

    final journal = FileJournal(storage);
    final counter = TaskProgressCounter(
      total: pages.length,
      onProgress: onProgress,
    );

    try {
      await db.transaction(() async {
        await groupsDao.insertGroup(
          ScannedDocumentGroupsDbModelCompanion.insert(
            id: Value(groupId),
            name: groupName,
            folderId: Value(folderId),
          ),
        );

        await docsDao.insertDocuments([
          for (final page in pages)
            ScannedDocumentsDbModelCompanion.insert(
              id: Value(page.id),
              groupId: groupId,
              name: page.name,
              ext: page.ext,
            ),
        ]);

        for (final page in pages) {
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
        for (final p in pages)
          if (p.sourceAbsolutePath case final src) src,
      ]);
    } catch (_) {
      await journal.rollback();
      storage.deleteQuietly(groupAbsPath, recursive: true);

      rethrow;
    }
  }
}

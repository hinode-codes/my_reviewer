import 'package:my_reviewer/src/features/scanned_documents/models/move_outcome.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scan/pending_scan_page.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_model.dart';
import 'package:my_reviewer/src/shared/models/dialogs/task.dart';

abstract interface class IScannedDocumentWriteRepository {
  Future<void> createEmptyScannedDocumentGroup({
    required String groupId,
    required String groupName,
    String? folderId,
  });

  Future<void> deleteScannedDocument(String documentId);

  Future<void> deleteScannedDocumentGroup(String groupId);

  Future<void> saveScannedDocuments({
    required String groupId,
    required String groupName,
    required List<PendingScanPage> pages,
    String? folderId,
    MyReviewerTaskProgressCallback? onProgress,
  });
  // i_scanned_document_write_repository.dart: add
  Future<MoveOutcome> moveScannedDocuments({
    required String fromGroupId,
    required String toGroupId,
    required List<String> documentIds,
  });

  Future<void> updateScannedDocument({
    required String documentId,
    required String newDocumentName,
  });

  Future<List<String>> updateScannedDocumentGroup({
    required String groupId,
    required String groupName,
    required List<ScannedDocumentModel> existingDocuments,
    required List<PendingScanPage> newPages,
    MyReviewerTaskProgressCallback? onProgress,
  });

  Future<void> updateScannedDocumentGroupName({
    required String groupId,
    required String newGroupName,
  });
}

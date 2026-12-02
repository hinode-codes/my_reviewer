import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_group_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_model.dart';

abstract interface class IScannedDocumentReadRepository {
  Future<List<ScannedDocumentGroupModel>> getAllScannedDocumentGroups();

  Future<ScannedDocumentGroupModel> getScannedDocumentGroup(String groupId);

  Future<List<ScannedDocumentModel>> getScannedDocumentsByGroupId(
    String groupId,
  );

  Future<bool> hasDocuments(String groupId);

  Stream<List<ScannedDocumentGroupModel>> watchScannedDocumentGroups({
    int? limit,
  });

  Stream<List<ScannedDocumentModel>> watchScannedDocumentsByGroupId(
    String groupId, {
    int? limit,
  });

  Stream<({List<ScannedDocumentModel> docs, int start, int total})>
  watchPageWindow(
    String groupId,
    String anchorId, {
    required int before,
    required int after,
  });

  Stream<String?> watchScannedDocumentGroupName(String groupId);
}

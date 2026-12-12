// scanned_document_row_mapper.dart
import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_group_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_model.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';

class ScannedDocumentRowMapper {
  const ScannedDocumentRowMapper({required this._docsDao});

  final ScannedDocumentDao _docsDao;

  static const previewDocumentLimit = 3;

  Future<List<ScannedDocumentGroupModel>> groups(
    List<ScannedDocumentGroupsDbModelData> rows,
  ) async {
    final previews = await _docsDao.getPreviewsForGroups([
      for (final row in rows) row.id,
    ], limit: previewDocumentLimit);

    final previewsByGroup =
        <String, List<({ScannedDocumentsDbModelData doc, int total})>>{};

    for (final preview in previews) {
      previewsByGroup.putIfAbsent(preview.doc.groupId, () => []).add(preview);
    }

    return [
      for (final row in rows)
        _toGroup(row, previewsByGroup[row.id] ?? const []),
    ];
  }

  Future<ScannedDocumentGroupModel> group(
    ScannedDocumentGroupsDbModelData row,
  ) async => (await groups([row])).single;

  ScannedDocumentGroupModel _toGroup(
    ScannedDocumentGroupsDbModelData row,
    List<({ScannedDocumentsDbModelData doc, int total})> previews,
  ) {
    return ScannedDocumentGroupModel(
      id: row.id,
      name: row.name,
      folderId: row.folderId,
      previewDocuments: documents([for (final p in previews) p.doc]),
      documentCount: previews.isEmpty ? 0 : previews.first.total,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  List<ScannedDocumentModel> documents(List<ScannedDocumentsDbModelData> rows) {
    return [
      for (final row in rows)
        ScannedDocumentModel(
          id: row.id,
          groupId: row.groupId,
          name: row.name,
          ext: row.ext,
          createdAt: row.createdAt,
          updatedAt: row.updatedAt,
        ),
    ];
  }
}

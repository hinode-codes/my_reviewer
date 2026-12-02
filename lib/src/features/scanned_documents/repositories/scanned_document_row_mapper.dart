import 'package:my_reviewer/src/features/scanned_documents/db/dao/scanned_document_dao.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_group_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/models/scanned_document_model.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';
import 'package:path/path.dart' as p;

class ScannedDocumentRowMapper {
  const ScannedDocumentRowMapper({required this._docsDao});

  final ScannedDocumentDao _docsDao;

  /// How many of its newest documents a group card stacks as thumbnails.
  /// The card draws this many; the full list loads on the group screen.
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

  /// Single-group callers keep working; they just go through [groups].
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
      relativePath: row.relativePath,
      previewDocuments: documents([for (final p in previews) p.doc]),
      // Every row of a group carries the same total; no rows means empty.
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
          relativePath: row.relativePath,
          createdAt: row.createdAt,
          updatedAt: row.updatedAt,
          ext: p.extension(row.relativePath).replaceFirst('.', ''),
        ),
    ];
  }
}

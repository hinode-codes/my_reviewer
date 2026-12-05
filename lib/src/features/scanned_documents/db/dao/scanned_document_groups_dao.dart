import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/views/scanned_document_group_count.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';

import '../models/scanned_document_groups_db_model.dart';

part "scanned_document_groups_dao.g.dart";

@DriftAccessor(
  tables: [ScannedDocumentGroupsDbModel],
  views: [ScannedDocumentGroupCount],
)
class ScannedDocumentGroupsDao extends DatabaseAccessor<AppDatabase>
    with _$ScannedDocumentGroupsDaoMixin {
  ScannedDocumentGroupsDao(super.attachedDatabase);

  Future<int> deleteGroup(String groupId) {
    return (delete(
      scannedDocumentGroupsDbModel,
    )..where((t) => t.id.equals(groupId))).go();
  }

  /// Fetch all groups ordered by creation date.
  Future<List<ScannedDocumentGroupsDbModelData>> getAllActiveGroups({
    int? limit,
  }) {
    final query = (select(scannedDocumentGroupsDbModel)
      ..orderBy([
        (t) => OrderingTerm.asc(t.createdAt),
        (t) => OrderingTerm.asc(t.id),
      ]));

    if (limit != null) {
      query.limit(limit);
    }

    return query.get();
  }

  Future<ScannedDocumentGroupsDbModelData> getGroup(String groupId) {
    return (select(
      scannedDocumentGroupsDbModel,
    )..where((t) => t.id.equals(groupId))).getSingle();
  }

  Future<void> insertGroup(ScannedDocumentGroupsDbModelCompanion group) {
    return into(scannedDocumentGroupsDbModel).insert(group);
  }

  Future<int> updateGroup(
    String groupId,
    ScannedDocumentGroupsDbModelCompanion companion,
  ) {
    return (update(
      scannedDocumentGroupsDbModel,
    )..where((t) => t.id.equals(groupId))).write(companion);
  }

  Future<int> updateGroupName(String groupId, String newName) {
    return updateGroup(
      groupId,
      ScannedDocumentGroupsDbModelCompanion(
        name: Value(newName),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Stream<String?> watchGroupName(String groupId) {
    return (select(scannedDocumentGroupsDbModel)
          ..where((t) => t.id.equals(groupId)))
        .map((row) => row.name)
        .watchSingleOrNull();
  }

  Stream<void> watchGroupCardChanges() => customSelect(
    'SELECT 1',
    readsFrom: {scannedDocumentGroupsDbModel, scannedDocumentsDbModel},
  ).watch();

  Stream<List<ScannedDocumentGroupsDbModelData>> watchAllActiveGroups({
    int? limit,
  }) {
    final query = select(scannedDocumentGroupsDbModel)
      ..orderBy([
        (t) => OrderingTerm.asc(t.createdAt),
        // Tie-breaker: keeps the order stable when createdAt values match,
        // so growing the limit never reshuffles rows already on screen.
        (t) => OrderingTerm.asc(t.id),
      ]);

    if (limit != null) {
      query.limit(limit);
    }

    return query.watch();
  }

  Stream<List<ScannedDocumentGroupCountData>> watchGroupsWithDocCount() {
    return select(scannedDocumentGroupCount).watch();
  }
}

import 'package:drift/drift.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/models/scanned_document_groups_db_model.dart';
import 'package:my_reviewer/src/features/scanned_documents/db/models/scanned_documents_db_model.dart';
import 'package:my_reviewer/src/shared/db/app_database.dart';

part "scanned_document_dao.g.dart";

@DriftAccessor(tables: [ScannedDocumentsDbModel, ScannedDocumentGroupsDbModel])
class ScannedDocumentDao extends DatabaseAccessor<AppDatabase>
    with _$ScannedDocumentDaoMixin {
  ScannedDocumentDao(super.attachedDatabase);

  Future<int> deleteDocument(String docId) {
    return (delete(
      scannedDocumentsDbModel,
    )..where((t) => t.id.equals(docId))).go();
  }

  Future<ScannedDocumentsDbModelData> getDocument(String docId) {
    return (select(
      scannedDocumentsDbModel,
    )..where((t) => t.id.equals(docId))).getSingle();
  }

  // scanned_document_dao.dart: add inside the DAO class
  Future<void> updateDocumentGroup(String documentId, String groupId) {
    return (update(
      scannedDocumentsDbModel,
    )..where((t) => t.id.equals(documentId))).write(
      ScannedDocumentsDbModelCompanion(
        groupId: Value(groupId),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<int> countByGroupId(String groupId) async {
    final count = scannedDocumentsDbModel.id.count();
    final query = selectOnly(scannedDocumentsDbModel)
      ..addColumns([count])
      ..where(scannedDocumentsDbModel.groupId.equals(groupId));

    return (await query.map((row) => row.read(count)!).getSingle());
  }

  Future<int> countDocumentsForGroup(String groupId) async {
    final count = countAll();
    final query = selectOnly(scannedDocumentsDbModel)
      ..addColumns([count])
      ..where(scannedDocumentsDbModel.groupId.equals(groupId));

    return (await query.map((row) => row.read(count)).getSingle()) ?? 0;
  }

  /// Live pages of one group around [docId]: up to [before] ending at it
  /// (inclusive) and [after] following it, ascending by id.
  ///
  /// Ordering is by id, so this matches the group's page order only if ids
  /// sort the same way as createdAt (time-sortable ids). The group screen
  /// orders by createdAt, then id.
  Stream<List<ScannedDocumentsDbModelData>> watchNeighbors(
    String groupId,
    String docId, {
    required int before,
    required int after,
  }) {
    final prevIdsQuery = selectOnly(scannedDocumentsDbModel)
      ..addColumns([scannedDocumentsDbModel.id])
      ..where(
        scannedDocumentsDbModel.groupId.equals(groupId) &
            scannedDocumentsDbModel.id.isSmallerOrEqualValue(docId),
      )
      ..orderBy([OrderingTerm.desc(scannedDocumentsDbModel.id)])
      ..limit(before);

    final nextIdsQuery = selectOnly(scannedDocumentsDbModel)
      ..addColumns([scannedDocumentsDbModel.id])
      ..where(
        scannedDocumentsDbModel.groupId.equals(groupId) &
            scannedDocumentsDbModel.id.isBiggerThanValue(docId),
      )
      ..orderBy([OrderingTerm.asc(scannedDocumentsDbModel.id)])
      ..limit(after);

    return (select(scannedDocumentsDbModel)
          ..where(
            (t) =>
                t.groupId.equals(groupId) &
                (t.id.isInQuery(prevIdsQuery) | t.id.isInQuery(nextIdsQuery)),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .watch();
  }

  Future<int> countDocumentsBefore(String groupId, String docId) async {
    final count = scannedDocumentsDbModel.id.count();
    final query = selectOnly(scannedDocumentsDbModel)
      ..addColumns([count])
      ..where(
        scannedDocumentsDbModel.groupId.equals(groupId) &
            scannedDocumentsDbModel.id.isSmallerThanValue(docId),
      );

    return await query.map((row) => row.read(count)).getSingle() ?? 0;
  }

  /// [watchNeighbors] plus where the window sits in the group, so the viewer
  /// can map each page to its index in the whole group.
  Stream<({List<ScannedDocumentsDbModelData> docs, int start, int total})>
  watchPageWindow(
    String groupId,
    String anchorId, {
    required int before,
    required int after,
  }) {
    return watchNeighbors(
      groupId,
      anchorId,
      before: before,
      after: after,
    ).asyncMap((docs) async {
      if (docs.isEmpty) {
        return (docs: docs, start: 0, total: 0);
      }

      final (start, total) = await (
        countDocumentsBefore(groupId, docs.first.id),
        countDocumentsForGroup(groupId),
      ).wait;

      return (docs: docs, start: start, total: total);
    });
  }

  Future<bool> hasDocuments(String groupId) async {
    final exists = existsQuery(
      select(scannedDocumentsDbModel)..where((t) => t.groupId.equals(groupId)),
    );
    final row = await selectExpressions([exists]).getSingle();

    return row.read(exists)!;
  }

  Future<void> insertDocuments(
    List<ScannedDocumentsDbModelCompanion> documents,
  ) async {
    if (documents.isEmpty) {
      return;
    }

    await batch((b) {
      b.insertAll(scannedDocumentsDbModel, documents);
    });
  }

  Future<int> updateDocument(
    String docId,
    ScannedDocumentsDbModelCompanion companion,
  ) {
    return (update(
      scannedDocumentsDbModel,
    )..where((t) => t.id.equals(docId))).write(companion);
  }

  Future<int> updateDocumentName(String docId, String newName) {
    return updateDocument(
      docId,
      ScannedDocumentsDbModelCompanion(
        name: Value(newName),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// The documents of one group in a stable order. Every group query goes
  /// through here, so the order and its tie-breaker live in one place.
  ///
  /// [mode] applies to both columns: the id breaks ties between equal
  /// createdAt values, so a growing limit never reshuffles rows on screen.
  MultiSelectable<ScannedDocumentsDbModelData> _documentsInGroup(
    String groupId, {
    required OrderingMode mode,
    int? limit,
    int offset = 0,
  }) {
    final query = select(scannedDocumentsDbModel)
      ..where((t) => t.groupId.equals(groupId))
      ..orderBy([
        (t) => OrderingTerm(expression: t.createdAt, mode: mode),
        (t) => OrderingTerm(expression: t.id, mode: mode),
      ]);

    if (limit != null) {
      query.limit(limit, offset: offset);
    }

    return query;
  }

  Future<List<ScannedDocumentsDbModelData>> getDocumentsForGroup(
    String groupId,
  ) => _documentsInGroup(groupId, mode: OrderingMode.asc).get();

  Stream<List<ScannedDocumentsDbModelData>> watchDocumentsForGroup(
    String groupId, {
    int? limit,
  }) =>
      _documentsInGroup(groupId, mode: OrderingMode.asc, limit: limit).watch();

  /// The newest [limit] documents of each given group, with the group's
  /// total document count, in one query. Groups without documents are
  /// absent from the result.
  Future<List<({ScannedDocumentsDbModelData doc, int total})>>
  getPreviewsForGroups(List<String> groupIds, {required int limit}) async {
    if (groupIds.isEmpty) {
      return const [];
    }

    final placeholders = List.filled(groupIds.length, '?').join(', ');
    final rows = await customSelect(
      '''
    SELECT * FROM (
      SELECT d.*,
        ROW_NUMBER() OVER (
          PARTITION BY d.group_id
          ORDER BY d.created_at ASC, d.id ASC
        ) AS rank,
        COUNT(*) OVER (PARTITION BY d.group_id) AS total
      FROM scanned_documents_db_model d
      WHERE d.group_id IN ($placeholders)
    )
    WHERE rank <= ?
    ORDER BY group_id, rank
    ''',
      variables: [
        for (final id in groupIds) Variable.withString(id),
        Variable.withInt(limit),
      ],
      readsFrom: {scannedDocumentsDbModel},
    ).get();

    return [
      for (final row in rows)
        (
          doc: scannedDocumentsDbModel.map(row.data),
          total: row.read<int>('total'),
        ),
    ];
  }
}

import 'package:flutter/foundation.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:my_reviewer/src/features/scanned_documents/utils/group_storage_layout.dart';

import 'scanned_document_model.dart';

part 'scanned_document_group_model.g.dart';

@JsonSerializable(explicitToJson: true)
class ScannedDocumentGroupModel {
  final String id;
  final String name;
  final String? folderId;

  /// The newest few documents, for the thumbnail stack on a group card.
  /// Partial on purpose: use [documentCount] for the real total, and the
  /// group screen's own paged list for the full set.
  final List<ScannedDocumentModel> previewDocuments;

  /// Every document in the group, not just the previewed ones.
  final int documentCount;

  final DateTime createdAt;
  final DateTime? updatedAt;

  const ScannedDocumentGroupModel({
    required this.id,
    required this.name,
    this.folderId,
    this.previewDocuments = const [],
    this.documentCount = 0,
    required this.createdAt,
    this.updatedAt,
  });

  String get relativePath => GroupStorageLayout.buildGroupRelativePath(id);

  factory ScannedDocumentGroupModel.fromJson(Map<String, dynamic> json) =>
      _$ScannedDocumentGroupModelFromJson(json);

  Map<String, dynamic> toJson() => _$ScannedDocumentGroupModelToJson(this);

  ScannedDocumentGroupModel copyWith({
    String? id,
    String? name,
    String? folderId,
    List<ScannedDocumentModel>? previewDocuments,
    int? documentCount,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ScannedDocumentGroupModel(
      id: id ?? this.id,
      name: name ?? this.name,
      folderId: folderId ?? this.folderId,
      previewDocuments: previewDocuments ?? this.previewDocuments,
      documentCount: documentCount ?? this.documentCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  ScannedDocumentGroupModel clone() {
    return ScannedDocumentGroupModel(
      id: id,
      name: name,
      folderId: folderId,
      previewDocuments: previewDocuments.map((d) => d.clone()).toList(),
      documentCount: documentCount,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    folderId,
    Object.hashAll(previewDocuments),
    documentCount,
    createdAt,
    updatedAt,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ScannedDocumentGroupModel &&
          other.id == id &&
          other.name == name &&
          other.folderId == folderId &&
          listEquals(other.previewDocuments, previewDocuments) &&
          other.documentCount == documentCount &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;
}

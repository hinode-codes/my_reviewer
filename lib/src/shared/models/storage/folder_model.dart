import 'package:json_annotation/json_annotation.dart';

part 'folder_model.g.dart';

@JsonSerializable()
class FolderModel {
  final String id;
  final String? parentId;
  final String name;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const FolderModel({
    required this.id,
    this.parentId,
    required this.name,
    required this.createdAt,
    this.updatedAt,
  });

  factory FolderModel.fromJson(Map<String, dynamic> json) =>
      _$FolderModelFromJson(json);

  Map<String, dynamic> toJson() => _$FolderModelToJson(this);

  FolderModel copyWith({
    String? id,
    String? parentId,
    String? name,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return FolderModel(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      name: name ?? this.name,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  int get hashCode => Object.hash(id, parentId, name, createdAt, updatedAt);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FolderModel &&
          other.id == id &&
          other.parentId == parentId &&
          other.name == name &&
          other.createdAt == createdAt &&
          other.updatedAt == updatedAt;
}

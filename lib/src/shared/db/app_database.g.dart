// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $FoldersDbModelTable extends FoldersDbModel
    with TableInfo<$FoldersDbModelTable, FoldersDbModelData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoldersDbModelTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => generateId(),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 255,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentIdMeta = const VerificationMeta(
    'parentId',
  );
  @override
  late final GeneratedColumn<String> parentId = GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES folders_db_model (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    name,
    parentId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'folders_db_model';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoldersDbModelData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FoldersDbModelData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoldersDbModelData(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
    );
  }

  @override
  $FoldersDbModelTable createAlias(String alias) {
    return $FoldersDbModelTable(attachedDatabase, alias);
  }
}

class FoldersDbModelData extends DataClass
    implements Insertable<FoldersDbModelData> {
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String id;
  final String name;
  final String? parentId;
  const FoldersDbModelData({
    required this.createdAt,
    this.updatedAt,
    required this.id,
    required this.name,
    this.parentId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || parentId != null) {
      map['parent_id'] = Variable<String>(parentId);
    }
    return map;
  }

  FoldersDbModelCompanion toCompanion(bool nullToAbsent) {
    return FoldersDbModelCompanion(
      createdAt: Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      id: Value(id),
      name: Value(name),
      parentId: parentId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentId),
    );
  }

  factory FoldersDbModelData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoldersDbModelData(
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      parentId: serializer.fromJson<String?>(json['parentId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'parentId': serializer.toJson<String?>(parentId),
    };
  }

  FoldersDbModelData copyWith({
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
    String? id,
    String? name,
    Value<String?> parentId = const Value.absent(),
  }) => FoldersDbModelData(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    id: id ?? this.id,
    name: name ?? this.name,
    parentId: parentId.present ? parentId.value : this.parentId,
  );
  FoldersDbModelData copyWithCompanion(FoldersDbModelCompanion data) {
    return FoldersDbModelData(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      parentId: data.parentId.present ? data.parentId.value : this.parentId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoldersDbModelData(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('parentId: $parentId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(createdAt, updatedAt, id, name, parentId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoldersDbModelData &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.name == this.name &&
          other.parentId == this.parentId);
}

class FoldersDbModelCompanion extends UpdateCompanion<FoldersDbModelData> {
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> id;
  final Value<String> name;
  final Value<String?> parentId;
  final Value<int> rowid;
  const FoldersDbModelCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.parentId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FoldersDbModelCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    required String name,
    this.parentId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<FoldersDbModelData> custom({
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? parentId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (parentId != null) 'parent_id': parentId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FoldersDbModelCompanion copyWith({
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? id,
    Value<String>? name,
    Value<String?>? parentId,
    Value<int>? rowid,
  }) {
    return FoldersDbModelCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      name: name ?? this.name,
      parentId: parentId ?? this.parentId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (parentId.present) {
      map['parent_id'] = Variable<String>(parentId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoldersDbModelCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('parentId: $parentId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScannedDocumentGroupsDbModelTable extends ScannedDocumentGroupsDbModel
    with
        TableInfo<
          $ScannedDocumentGroupsDbModelTable,
          ScannedDocumentGroupsDbModelData
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScannedDocumentGroupsDbModelTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => generateId(),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 255,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _folderIdMeta = const VerificationMeta(
    'folderId',
  );
  @override
  late final GeneratedColumn<String> folderId = GeneratedColumn<String>(
    'folder_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES folders_db_model (id) ON DELETE SET NULL',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    name,
    folderId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scanned_document_groups_db_model';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScannedDocumentGroupsDbModelData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('folder_id')) {
      context.handle(
        _folderIdMeta,
        folderId.isAcceptableOrUnknown(data['folder_id']!, _folderIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScannedDocumentGroupsDbModelData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScannedDocumentGroupsDbModelData(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      folderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folder_id'],
      ),
    );
  }

  @override
  $ScannedDocumentGroupsDbModelTable createAlias(String alias) {
    return $ScannedDocumentGroupsDbModelTable(attachedDatabase, alias);
  }
}

class ScannedDocumentGroupsDbModelData extends DataClass
    implements Insertable<ScannedDocumentGroupsDbModelData> {
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String id;
  final String name;
  final String? folderId;
  const ScannedDocumentGroupsDbModelData({
    required this.createdAt,
    this.updatedAt,
    required this.id,
    required this.name,
    this.folderId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || folderId != null) {
      map['folder_id'] = Variable<String>(folderId);
    }
    return map;
  }

  ScannedDocumentGroupsDbModelCompanion toCompanion(bool nullToAbsent) {
    return ScannedDocumentGroupsDbModelCompanion(
      createdAt: Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      id: Value(id),
      name: Value(name),
      folderId: folderId == null && nullToAbsent
          ? const Value.absent()
          : Value(folderId),
    );
  }

  factory ScannedDocumentGroupsDbModelData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScannedDocumentGroupsDbModelData(
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      folderId: serializer.fromJson<String?>(json['folderId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'folderId': serializer.toJson<String?>(folderId),
    };
  }

  ScannedDocumentGroupsDbModelData copyWith({
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
    String? id,
    String? name,
    Value<String?> folderId = const Value.absent(),
  }) => ScannedDocumentGroupsDbModelData(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    id: id ?? this.id,
    name: name ?? this.name,
    folderId: folderId.present ? folderId.value : this.folderId,
  );
  ScannedDocumentGroupsDbModelData copyWithCompanion(
    ScannedDocumentGroupsDbModelCompanion data,
  ) {
    return ScannedDocumentGroupsDbModelData(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      folderId: data.folderId.present ? data.folderId.value : this.folderId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScannedDocumentGroupsDbModelData(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('folderId: $folderId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(createdAt, updatedAt, id, name, folderId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScannedDocumentGroupsDbModelData &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.name == this.name &&
          other.folderId == this.folderId);
}

class ScannedDocumentGroupsDbModelCompanion
    extends UpdateCompanion<ScannedDocumentGroupsDbModelData> {
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> id;
  final Value<String> name;
  final Value<String?> folderId;
  final Value<int> rowid;
  const ScannedDocumentGroupsDbModelCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.folderId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScannedDocumentGroupsDbModelCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    required String name,
    this.folderId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<ScannedDocumentGroupsDbModelData> custom({
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? folderId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (folderId != null) 'folder_id': folderId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScannedDocumentGroupsDbModelCompanion copyWith({
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? id,
    Value<String>? name,
    Value<String?>? folderId,
    Value<int>? rowid,
  }) {
    return ScannedDocumentGroupsDbModelCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      name: name ?? this.name,
      folderId: folderId ?? this.folderId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (folderId.present) {
      map['folder_id'] = Variable<String>(folderId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScannedDocumentGroupsDbModelCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('folderId: $folderId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScannedDocumentsDbModelTable extends ScannedDocumentsDbModel
    with TableInfo<$ScannedDocumentsDbModelTable, ScannedDocumentsDbModelData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScannedDocumentsDbModelTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => generateId(),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 255,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _extMeta = const VerificationMeta('ext');
  @override
  late final GeneratedColumn<String> ext = GeneratedColumn<String>(
    'ext',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES scanned_document_groups_db_model (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    id,
    name,
    ext,
    groupId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scanned_documents_db_model';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScannedDocumentsDbModelData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('ext')) {
      context.handle(
        _extMeta,
        ext.isAcceptableOrUnknown(data['ext']!, _extMeta),
      );
    } else if (isInserting) {
      context.missing(_extMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScannedDocumentsDbModelData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScannedDocumentsDbModelData(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      ext: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ext'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
    );
  }

  @override
  $ScannedDocumentsDbModelTable createAlias(String alias) {
    return $ScannedDocumentsDbModelTable(attachedDatabase, alias);
  }
}

class ScannedDocumentsDbModelData extends DataClass
    implements Insertable<ScannedDocumentsDbModelData> {
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String id;
  final String name;
  final String ext;
  final String groupId;
  const ScannedDocumentsDbModelData({
    required this.createdAt,
    this.updatedAt,
    required this.id,
    required this.name,
    required this.ext,
    required this.groupId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['ext'] = Variable<String>(ext);
    map['group_id'] = Variable<String>(groupId);
    return map;
  }

  ScannedDocumentsDbModelCompanion toCompanion(bool nullToAbsent) {
    return ScannedDocumentsDbModelCompanion(
      createdAt: Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      id: Value(id),
      name: Value(name),
      ext: Value(ext),
      groupId: Value(groupId),
    );
  }

  factory ScannedDocumentsDbModelData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScannedDocumentsDbModelData(
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      ext: serializer.fromJson<String>(json['ext']),
      groupId: serializer.fromJson<String>(json['groupId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'ext': serializer.toJson<String>(ext),
      'groupId': serializer.toJson<String>(groupId),
    };
  }

  ScannedDocumentsDbModelData copyWith({
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
    String? id,
    String? name,
    String? ext,
    String? groupId,
  }) => ScannedDocumentsDbModelData(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    id: id ?? this.id,
    name: name ?? this.name,
    ext: ext ?? this.ext,
    groupId: groupId ?? this.groupId,
  );
  ScannedDocumentsDbModelData copyWithCompanion(
    ScannedDocumentsDbModelCompanion data,
  ) {
    return ScannedDocumentsDbModelData(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      ext: data.ext.present ? data.ext.value : this.ext,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScannedDocumentsDbModelData(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('ext: $ext, ')
          ..write('groupId: $groupId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(createdAt, updatedAt, id, name, ext, groupId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScannedDocumentsDbModelData &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.id == this.id &&
          other.name == this.name &&
          other.ext == this.ext &&
          other.groupId == this.groupId);
}

class ScannedDocumentsDbModelCompanion
    extends UpdateCompanion<ScannedDocumentsDbModelData> {
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> id;
  final Value<String> name;
  final Value<String> ext;
  final Value<String> groupId;
  final Value<int> rowid;
  const ScannedDocumentsDbModelCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.ext = const Value.absent(),
    this.groupId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScannedDocumentsDbModelCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.id = const Value.absent(),
    required String name,
    required String ext,
    required String groupId,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       ext = Value(ext),
       groupId = Value(groupId);
  static Insertable<ScannedDocumentsDbModelData> custom({
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? ext,
    Expression<String>? groupId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (ext != null) 'ext': ext,
      if (groupId != null) 'group_id': groupId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScannedDocumentsDbModelCompanion copyWith({
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? id,
    Value<String>? name,
    Value<String>? ext,
    Value<String>? groupId,
    Value<int>? rowid,
  }) {
    return ScannedDocumentsDbModelCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      id: id ?? this.id,
      name: name ?? this.name,
      ext: ext ?? this.ext,
      groupId: groupId ?? this.groupId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (ext.present) {
      map['ext'] = Variable<String>(ext.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScannedDocumentsDbModelCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('ext: $ext, ')
          ..write('groupId: $groupId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScannedDocumentTranscriptionsDbModelTable
    extends ScannedDocumentTranscriptionsDbModel
    with
        TableInfo<
          $ScannedDocumentTranscriptionsDbModelTable,
          ScannedDocumentTranscriptionsDbModelData
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScannedDocumentTranscriptionsDbModelTable(
    this.attachedDatabase, [
    this._alias,
  ]);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _extMeta = const VerificationMeta('ext');
  @override
  late final GeneratedColumn<String> ext = GeneratedColumn<String>(
    'ext',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 10,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => generateId(),
  );
  static const VerificationMeta _docIdMeta = const VerificationMeta('docId');
  @override
  late final GeneratedColumn<String> docId = GeneratedColumn<String>(
    'doc_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES scanned_documents_db_model (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _timeMsToTranscribeMeta =
      const VerificationMeta('timeMsToTranscribe');
  @override
  late final GeneratedColumn<int> timeMsToTranscribe = GeneratedColumn<int>(
    'time_ms_to_transcribe',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _timeMsToReadMeta = const VerificationMeta(
    'timeMsToRead',
  );
  @override
  late final GeneratedColumn<int> timeMsToRead = GeneratedColumn<int>(
    'time_ms_to_read',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _wordCountMeta = const VerificationMeta(
    'wordCount',
  );
  @override
  late final GeneratedColumn<int> wordCount = GeneratedColumn<int>(
    'word_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    createdAt,
    updatedAt,
    ext,
    id,
    docId,
    timeMsToTranscribe,
    timeMsToRead,
    wordCount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scanned_document_transcriptions_db_model';
  @override
  VerificationContext validateIntegrity(
    Insertable<ScannedDocumentTranscriptionsDbModelData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('ext')) {
      context.handle(
        _extMeta,
        ext.isAcceptableOrUnknown(data['ext']!, _extMeta),
      );
    } else if (isInserting) {
      context.missing(_extMeta);
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('doc_id')) {
      context.handle(
        _docIdMeta,
        docId.isAcceptableOrUnknown(data['doc_id']!, _docIdMeta),
      );
    } else if (isInserting) {
      context.missing(_docIdMeta);
    }
    if (data.containsKey('time_ms_to_transcribe')) {
      context.handle(
        _timeMsToTranscribeMeta,
        timeMsToTranscribe.isAcceptableOrUnknown(
          data['time_ms_to_transcribe']!,
          _timeMsToTranscribeMeta,
        ),
      );
    }
    if (data.containsKey('time_ms_to_read')) {
      context.handle(
        _timeMsToReadMeta,
        timeMsToRead.isAcceptableOrUnknown(
          data['time_ms_to_read']!,
          _timeMsToReadMeta,
        ),
      );
    }
    if (data.containsKey('word_count')) {
      context.handle(
        _wordCountMeta,
        wordCount.isAcceptableOrUnknown(data['word_count']!, _wordCountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ScannedDocumentTranscriptionsDbModelData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScannedDocumentTranscriptionsDbModelData(
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      ext: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ext'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      docId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}doc_id'],
      )!,
      timeMsToTranscribe: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}time_ms_to_transcribe'],
      )!,
      timeMsToRead: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}time_ms_to_read'],
      )!,
      wordCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}word_count'],
      )!,
    );
  }

  @override
  $ScannedDocumentTranscriptionsDbModelTable createAlias(String alias) {
    return $ScannedDocumentTranscriptionsDbModelTable(attachedDatabase, alias);
  }
}

class ScannedDocumentTranscriptionsDbModelData extends DataClass
    implements Insertable<ScannedDocumentTranscriptionsDbModelData> {
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String ext;
  final String id;
  final String docId;
  final int timeMsToTranscribe;
  final int timeMsToRead;
  final int wordCount;
  const ScannedDocumentTranscriptionsDbModelData({
    required this.createdAt,
    this.updatedAt,
    required this.ext,
    required this.id,
    required this.docId,
    required this.timeMsToTranscribe,
    required this.timeMsToRead,
    required this.wordCount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['ext'] = Variable<String>(ext);
    map['id'] = Variable<String>(id);
    map['doc_id'] = Variable<String>(docId);
    map['time_ms_to_transcribe'] = Variable<int>(timeMsToTranscribe);
    map['time_ms_to_read'] = Variable<int>(timeMsToRead);
    map['word_count'] = Variable<int>(wordCount);
    return map;
  }

  ScannedDocumentTranscriptionsDbModelCompanion toCompanion(bool nullToAbsent) {
    return ScannedDocumentTranscriptionsDbModelCompanion(
      createdAt: Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      ext: Value(ext),
      id: Value(id),
      docId: Value(docId),
      timeMsToTranscribe: Value(timeMsToTranscribe),
      timeMsToRead: Value(timeMsToRead),
      wordCount: Value(wordCount),
    );
  }

  factory ScannedDocumentTranscriptionsDbModelData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScannedDocumentTranscriptionsDbModelData(
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      ext: serializer.fromJson<String>(json['ext']),
      id: serializer.fromJson<String>(json['id']),
      docId: serializer.fromJson<String>(json['docId']),
      timeMsToTranscribe: serializer.fromJson<int>(json['timeMsToTranscribe']),
      timeMsToRead: serializer.fromJson<int>(json['timeMsToRead']),
      wordCount: serializer.fromJson<int>(json['wordCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'ext': serializer.toJson<String>(ext),
      'id': serializer.toJson<String>(id),
      'docId': serializer.toJson<String>(docId),
      'timeMsToTranscribe': serializer.toJson<int>(timeMsToTranscribe),
      'timeMsToRead': serializer.toJson<int>(timeMsToRead),
      'wordCount': serializer.toJson<int>(wordCount),
    };
  }

  ScannedDocumentTranscriptionsDbModelData copyWith({
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
    String? ext,
    String? id,
    String? docId,
    int? timeMsToTranscribe,
    int? timeMsToRead,
    int? wordCount,
  }) => ScannedDocumentTranscriptionsDbModelData(
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    ext: ext ?? this.ext,
    id: id ?? this.id,
    docId: docId ?? this.docId,
    timeMsToTranscribe: timeMsToTranscribe ?? this.timeMsToTranscribe,
    timeMsToRead: timeMsToRead ?? this.timeMsToRead,
    wordCount: wordCount ?? this.wordCount,
  );
  ScannedDocumentTranscriptionsDbModelData copyWithCompanion(
    ScannedDocumentTranscriptionsDbModelCompanion data,
  ) {
    return ScannedDocumentTranscriptionsDbModelData(
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      ext: data.ext.present ? data.ext.value : this.ext,
      id: data.id.present ? data.id.value : this.id,
      docId: data.docId.present ? data.docId.value : this.docId,
      timeMsToTranscribe: data.timeMsToTranscribe.present
          ? data.timeMsToTranscribe.value
          : this.timeMsToTranscribe,
      timeMsToRead: data.timeMsToRead.present
          ? data.timeMsToRead.value
          : this.timeMsToRead,
      wordCount: data.wordCount.present ? data.wordCount.value : this.wordCount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ScannedDocumentTranscriptionsDbModelData(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('ext: $ext, ')
          ..write('id: $id, ')
          ..write('docId: $docId, ')
          ..write('timeMsToTranscribe: $timeMsToTranscribe, ')
          ..write('timeMsToRead: $timeMsToRead, ')
          ..write('wordCount: $wordCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    createdAt,
    updatedAt,
    ext,
    id,
    docId,
    timeMsToTranscribe,
    timeMsToRead,
    wordCount,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScannedDocumentTranscriptionsDbModelData &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.ext == this.ext &&
          other.id == this.id &&
          other.docId == this.docId &&
          other.timeMsToTranscribe == this.timeMsToTranscribe &&
          other.timeMsToRead == this.timeMsToRead &&
          other.wordCount == this.wordCount);
}

class ScannedDocumentTranscriptionsDbModelCompanion
    extends UpdateCompanion<ScannedDocumentTranscriptionsDbModelData> {
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> ext;
  final Value<String> id;
  final Value<String> docId;
  final Value<int> timeMsToTranscribe;
  final Value<int> timeMsToRead;
  final Value<int> wordCount;
  final Value<int> rowid;
  const ScannedDocumentTranscriptionsDbModelCompanion({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.ext = const Value.absent(),
    this.id = const Value.absent(),
    this.docId = const Value.absent(),
    this.timeMsToTranscribe = const Value.absent(),
    this.timeMsToRead = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScannedDocumentTranscriptionsDbModelCompanion.insert({
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String ext,
    this.id = const Value.absent(),
    required String docId,
    this.timeMsToTranscribe = const Value.absent(),
    this.timeMsToRead = const Value.absent(),
    this.wordCount = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : ext = Value(ext),
       docId = Value(docId);
  static Insertable<ScannedDocumentTranscriptionsDbModelData> custom({
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? ext,
    Expression<String>? id,
    Expression<String>? docId,
    Expression<int>? timeMsToTranscribe,
    Expression<int>? timeMsToRead,
    Expression<int>? wordCount,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (ext != null) 'ext': ext,
      if (id != null) 'id': id,
      if (docId != null) 'doc_id': docId,
      if (timeMsToTranscribe != null)
        'time_ms_to_transcribe': timeMsToTranscribe,
      if (timeMsToRead != null) 'time_ms_to_read': timeMsToRead,
      if (wordCount != null) 'word_count': wordCount,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScannedDocumentTranscriptionsDbModelCompanion copyWith({
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? ext,
    Value<String>? id,
    Value<String>? docId,
    Value<int>? timeMsToTranscribe,
    Value<int>? timeMsToRead,
    Value<int>? wordCount,
    Value<int>? rowid,
  }) {
    return ScannedDocumentTranscriptionsDbModelCompanion(
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      ext: ext ?? this.ext,
      id: id ?? this.id,
      docId: docId ?? this.docId,
      timeMsToTranscribe: timeMsToTranscribe ?? this.timeMsToTranscribe,
      timeMsToRead: timeMsToRead ?? this.timeMsToRead,
      wordCount: wordCount ?? this.wordCount,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (ext.present) {
      map['ext'] = Variable<String>(ext.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (docId.present) {
      map['doc_id'] = Variable<String>(docId.value);
    }
    if (timeMsToTranscribe.present) {
      map['time_ms_to_transcribe'] = Variable<int>(timeMsToTranscribe.value);
    }
    if (timeMsToRead.present) {
      map['time_ms_to_read'] = Variable<int>(timeMsToRead.value);
    }
    if (wordCount.present) {
      map['word_count'] = Variable<int>(wordCount.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScannedDocumentTranscriptionsDbModelCompanion(')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('ext: $ext, ')
          ..write('id: $id, ')
          ..write('docId: $docId, ')
          ..write('timeMsToTranscribe: $timeMsToTranscribe, ')
          ..write('timeMsToRead: $timeMsToRead, ')
          ..write('wordCount: $wordCount, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $JobsDbModelTable extends JobsDbModel
    with TableInfo<$JobsDbModelTable, JobsDbModelData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $JobsDbModelTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => generateId(),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<JobType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(JobType.ocr.name),
      ).withConverter<JobType>($JobsDbModelTable.$convertertype);
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<JobStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(JobStatus.queued.name),
      ).withConverter<JobStatus>($JobsDbModelTable.$converterstatus);
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _maxAttemptsMeta = const VerificationMeta(
    'maxAttempts',
  );
  @override
  late final GeneratedColumn<int> maxAttempts = GeneratedColumn<int>(
    'max_attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _runAfterMeta = const VerificationMeta(
    'runAfter',
  );
  @override
  late final GeneratedColumn<DateTime> runAfter = GeneratedColumn<DateTime>(
    'run_after',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heartbeatAtMeta = const VerificationMeta(
    'heartbeatAt',
  );
  @override
  late final GeneratedColumn<DateTime> heartbeatAt = GeneratedColumn<DateTime>(
    'heartbeat_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _partialOutputMeta = const VerificationMeta(
    'partialOutput',
  );
  @override
  late final GeneratedColumn<String> partialOutput = GeneratedColumn<String>(
    'partial_output',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _elapsedMsMeta = const VerificationMeta(
    'elapsedMs',
  );
  @override
  late final GeneratedColumn<int> elapsedMs = GeneratedColumn<int>(
    'elapsed_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _finalOutputMeta = const VerificationMeta(
    'finalOutput',
  );
  @override
  late final GeneratedColumn<String> finalOutput = GeneratedColumn<String>(
    'final_output',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    type,
    payload,
    status,
    attempts,
    maxAttempts,
    runAfter,
    heartbeatAt,
    partialOutput,
    elapsedMs,
    lastError,
    finalOutput,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'jobs_db_model';
  @override
  VerificationContext validateIntegrity(
    Insertable<JobsDbModelData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('max_attempts')) {
      context.handle(
        _maxAttemptsMeta,
        maxAttempts.isAcceptableOrUnknown(
          data['max_attempts']!,
          _maxAttemptsMeta,
        ),
      );
    }
    if (data.containsKey('run_after')) {
      context.handle(
        _runAfterMeta,
        runAfter.isAcceptableOrUnknown(data['run_after']!, _runAfterMeta),
      );
    } else if (isInserting) {
      context.missing(_runAfterMeta);
    }
    if (data.containsKey('heartbeat_at')) {
      context.handle(
        _heartbeatAtMeta,
        heartbeatAt.isAcceptableOrUnknown(
          data['heartbeat_at']!,
          _heartbeatAtMeta,
        ),
      );
    }
    if (data.containsKey('partial_output')) {
      context.handle(
        _partialOutputMeta,
        partialOutput.isAcceptableOrUnknown(
          data['partial_output']!,
          _partialOutputMeta,
        ),
      );
    }
    if (data.containsKey('elapsed_ms')) {
      context.handle(
        _elapsedMsMeta,
        elapsedMs.isAcceptableOrUnknown(data['elapsed_ms']!, _elapsedMsMeta),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    if (data.containsKey('final_output')) {
      context.handle(
        _finalOutputMeta,
        finalOutput.isAcceptableOrUnknown(
          data['final_output']!,
          _finalOutputMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  JobsDbModelData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return JobsDbModelData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      type: $JobsDbModelTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
      status: $JobsDbModelTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      maxAttempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_attempts'],
      )!,
      runAfter: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}run_after'],
      )!,
      heartbeatAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}heartbeat_at'],
      ),
      partialOutput: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}partial_output'],
      ),
      elapsedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_ms'],
      )!,
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
      finalOutput: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}final_output'],
      ),
    );
  }

  @override
  $JobsDbModelTable createAlias(String alias) {
    return $JobsDbModelTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<JobType, String, String> $convertertype =
      const EnumNameConverter<JobType>(JobType.values);
  static JsonTypeConverter2<JobStatus, String, String> $converterstatus =
      const EnumNameConverter<JobStatus>(JobStatus.values);
}

class JobsDbModelData extends DataClass implements Insertable<JobsDbModelData> {
  final String id;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final JobType type;
  final String payload;
  final JobStatus status;
  final int attempts;
  final int maxAttempts;
  final DateTime runAfter;
  final DateTime? heartbeatAt;
  final String? partialOutput;
  final int elapsedMs;
  final String? lastError;

  /// Optional JSON summary written on completion (e.g. generated deck/question IDs).
  final String? finalOutput;
  const JobsDbModelData({
    required this.id,
    required this.createdAt,
    this.updatedAt,
    required this.type,
    required this.payload,
    required this.status,
    required this.attempts,
    required this.maxAttempts,
    required this.runAfter,
    this.heartbeatAt,
    this.partialOutput,
    required this.elapsedMs,
    this.lastError,
    this.finalOutput,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    {
      map['type'] = Variable<String>(
        $JobsDbModelTable.$convertertype.toSql(type),
      );
    }
    map['payload'] = Variable<String>(payload);
    {
      map['status'] = Variable<String>(
        $JobsDbModelTable.$converterstatus.toSql(status),
      );
    }
    map['attempts'] = Variable<int>(attempts);
    map['max_attempts'] = Variable<int>(maxAttempts);
    map['run_after'] = Variable<DateTime>(runAfter);
    if (!nullToAbsent || heartbeatAt != null) {
      map['heartbeat_at'] = Variable<DateTime>(heartbeatAt);
    }
    if (!nullToAbsent || partialOutput != null) {
      map['partial_output'] = Variable<String>(partialOutput);
    }
    map['elapsed_ms'] = Variable<int>(elapsedMs);
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    if (!nullToAbsent || finalOutput != null) {
      map['final_output'] = Variable<String>(finalOutput);
    }
    return map;
  }

  JobsDbModelCompanion toCompanion(bool nullToAbsent) {
    return JobsDbModelCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      type: Value(type),
      payload: Value(payload),
      status: Value(status),
      attempts: Value(attempts),
      maxAttempts: Value(maxAttempts),
      runAfter: Value(runAfter),
      heartbeatAt: heartbeatAt == null && nullToAbsent
          ? const Value.absent()
          : Value(heartbeatAt),
      partialOutput: partialOutput == null && nullToAbsent
          ? const Value.absent()
          : Value(partialOutput),
      elapsedMs: Value(elapsedMs),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
      finalOutput: finalOutput == null && nullToAbsent
          ? const Value.absent()
          : Value(finalOutput),
    );
  }

  factory JobsDbModelData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return JobsDbModelData(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      type: $JobsDbModelTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      payload: serializer.fromJson<String>(json['payload']),
      status: $JobsDbModelTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      attempts: serializer.fromJson<int>(json['attempts']),
      maxAttempts: serializer.fromJson<int>(json['maxAttempts']),
      runAfter: serializer.fromJson<DateTime>(json['runAfter']),
      heartbeatAt: serializer.fromJson<DateTime?>(json['heartbeatAt']),
      partialOutput: serializer.fromJson<String?>(json['partialOutput']),
      elapsedMs: serializer.fromJson<int>(json['elapsedMs']),
      lastError: serializer.fromJson<String?>(json['lastError']),
      finalOutput: serializer.fromJson<String?>(json['finalOutput']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'type': serializer.toJson<String>(
        $JobsDbModelTable.$convertertype.toJson(type),
      ),
      'payload': serializer.toJson<String>(payload),
      'status': serializer.toJson<String>(
        $JobsDbModelTable.$converterstatus.toJson(status),
      ),
      'attempts': serializer.toJson<int>(attempts),
      'maxAttempts': serializer.toJson<int>(maxAttempts),
      'runAfter': serializer.toJson<DateTime>(runAfter),
      'heartbeatAt': serializer.toJson<DateTime?>(heartbeatAt),
      'partialOutput': serializer.toJson<String?>(partialOutput),
      'elapsedMs': serializer.toJson<int>(elapsedMs),
      'lastError': serializer.toJson<String?>(lastError),
      'finalOutput': serializer.toJson<String?>(finalOutput),
    };
  }

  JobsDbModelData copyWith({
    String? id,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
    JobType? type,
    String? payload,
    JobStatus? status,
    int? attempts,
    int? maxAttempts,
    DateTime? runAfter,
    Value<DateTime?> heartbeatAt = const Value.absent(),
    Value<String?> partialOutput = const Value.absent(),
    int? elapsedMs,
    Value<String?> lastError = const Value.absent(),
    Value<String?> finalOutput = const Value.absent(),
  }) => JobsDbModelData(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    type: type ?? this.type,
    payload: payload ?? this.payload,
    status: status ?? this.status,
    attempts: attempts ?? this.attempts,
    maxAttempts: maxAttempts ?? this.maxAttempts,
    runAfter: runAfter ?? this.runAfter,
    heartbeatAt: heartbeatAt.present ? heartbeatAt.value : this.heartbeatAt,
    partialOutput: partialOutput.present
        ? partialOutput.value
        : this.partialOutput,
    elapsedMs: elapsedMs ?? this.elapsedMs,
    lastError: lastError.present ? lastError.value : this.lastError,
    finalOutput: finalOutput.present ? finalOutput.value : this.finalOutput,
  );
  JobsDbModelData copyWithCompanion(JobsDbModelCompanion data) {
    return JobsDbModelData(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      type: data.type.present ? data.type.value : this.type,
      payload: data.payload.present ? data.payload.value : this.payload,
      status: data.status.present ? data.status.value : this.status,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      maxAttempts: data.maxAttempts.present
          ? data.maxAttempts.value
          : this.maxAttempts,
      runAfter: data.runAfter.present ? data.runAfter.value : this.runAfter,
      heartbeatAt: data.heartbeatAt.present
          ? data.heartbeatAt.value
          : this.heartbeatAt,
      partialOutput: data.partialOutput.present
          ? data.partialOutput.value
          : this.partialOutput,
      elapsedMs: data.elapsedMs.present ? data.elapsedMs.value : this.elapsedMs,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
      finalOutput: data.finalOutput.present
          ? data.finalOutput.value
          : this.finalOutput,
    );
  }

  @override
  String toString() {
    return (StringBuffer('JobsDbModelData(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('type: $type, ')
          ..write('payload: $payload, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('maxAttempts: $maxAttempts, ')
          ..write('runAfter: $runAfter, ')
          ..write('heartbeatAt: $heartbeatAt, ')
          ..write('partialOutput: $partialOutput, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('lastError: $lastError, ')
          ..write('finalOutput: $finalOutput')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    type,
    payload,
    status,
    attempts,
    maxAttempts,
    runAfter,
    heartbeatAt,
    partialOutput,
    elapsedMs,
    lastError,
    finalOutput,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is JobsDbModelData &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.type == this.type &&
          other.payload == this.payload &&
          other.status == this.status &&
          other.attempts == this.attempts &&
          other.maxAttempts == this.maxAttempts &&
          other.runAfter == this.runAfter &&
          other.heartbeatAt == this.heartbeatAt &&
          other.partialOutput == this.partialOutput &&
          other.elapsedMs == this.elapsedMs &&
          other.lastError == this.lastError &&
          other.finalOutput == this.finalOutput);
}

class JobsDbModelCompanion extends UpdateCompanion<JobsDbModelData> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<JobType> type;
  final Value<String> payload;
  final Value<JobStatus> status;
  final Value<int> attempts;
  final Value<int> maxAttempts;
  final Value<DateTime> runAfter;
  final Value<DateTime?> heartbeatAt;
  final Value<String?> partialOutput;
  final Value<int> elapsedMs;
  final Value<String?> lastError;
  final Value<String?> finalOutput;
  final Value<int> rowid;
  const JobsDbModelCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.type = const Value.absent(),
    this.payload = const Value.absent(),
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.maxAttempts = const Value.absent(),
    this.runAfter = const Value.absent(),
    this.heartbeatAt = const Value.absent(),
    this.partialOutput = const Value.absent(),
    this.elapsedMs = const Value.absent(),
    this.lastError = const Value.absent(),
    this.finalOutput = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  JobsDbModelCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.type = const Value.absent(),
    required String payload,
    this.status = const Value.absent(),
    this.attempts = const Value.absent(),
    this.maxAttempts = const Value.absent(),
    required DateTime runAfter,
    this.heartbeatAt = const Value.absent(),
    this.partialOutput = const Value.absent(),
    this.elapsedMs = const Value.absent(),
    this.lastError = const Value.absent(),
    this.finalOutput = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : payload = Value(payload),
       runAfter = Value(runAfter);
  static Insertable<JobsDbModelData> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? type,
    Expression<String>? payload,
    Expression<String>? status,
    Expression<int>? attempts,
    Expression<int>? maxAttempts,
    Expression<DateTime>? runAfter,
    Expression<DateTime>? heartbeatAt,
    Expression<String>? partialOutput,
    Expression<int>? elapsedMs,
    Expression<String>? lastError,
    Expression<String>? finalOutput,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (type != null) 'type': type,
      if (payload != null) 'payload': payload,
      if (status != null) 'status': status,
      if (attempts != null) 'attempts': attempts,
      if (maxAttempts != null) 'max_attempts': maxAttempts,
      if (runAfter != null) 'run_after': runAfter,
      if (heartbeatAt != null) 'heartbeat_at': heartbeatAt,
      if (partialOutput != null) 'partial_output': partialOutput,
      if (elapsedMs != null) 'elapsed_ms': elapsedMs,
      if (lastError != null) 'last_error': lastError,
      if (finalOutput != null) 'final_output': finalOutput,
      if (rowid != null) 'rowid': rowid,
    });
  }

  JobsDbModelCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<JobType>? type,
    Value<String>? payload,
    Value<JobStatus>? status,
    Value<int>? attempts,
    Value<int>? maxAttempts,
    Value<DateTime>? runAfter,
    Value<DateTime?>? heartbeatAt,
    Value<String?>? partialOutput,
    Value<int>? elapsedMs,
    Value<String?>? lastError,
    Value<String?>? finalOutput,
    Value<int>? rowid,
  }) {
    return JobsDbModelCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      type: type ?? this.type,
      payload: payload ?? this.payload,
      status: status ?? this.status,
      attempts: attempts ?? this.attempts,
      maxAttempts: maxAttempts ?? this.maxAttempts,
      runAfter: runAfter ?? this.runAfter,
      heartbeatAt: heartbeatAt ?? this.heartbeatAt,
      partialOutput: partialOutput ?? this.partialOutput,
      elapsedMs: elapsedMs ?? this.elapsedMs,
      lastError: lastError ?? this.lastError,
      finalOutput: finalOutput ?? this.finalOutput,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $JobsDbModelTable.$convertertype.toSql(type.value),
      );
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $JobsDbModelTable.$converterstatus.toSql(status.value),
      );
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (maxAttempts.present) {
      map['max_attempts'] = Variable<int>(maxAttempts.value);
    }
    if (runAfter.present) {
      map['run_after'] = Variable<DateTime>(runAfter.value);
    }
    if (heartbeatAt.present) {
      map['heartbeat_at'] = Variable<DateTime>(heartbeatAt.value);
    }
    if (partialOutput.present) {
      map['partial_output'] = Variable<String>(partialOutput.value);
    }
    if (elapsedMs.present) {
      map['elapsed_ms'] = Variable<int>(elapsedMs.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    if (finalOutput.present) {
      map['final_output'] = Variable<String>(finalOutput.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('JobsDbModelCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('type: $type, ')
          ..write('payload: $payload, ')
          ..write('status: $status, ')
          ..write('attempts: $attempts, ')
          ..write('maxAttempts: $maxAttempts, ')
          ..write('runAfter: $runAfter, ')
          ..write('heartbeatAt: $heartbeatAt, ')
          ..write('partialOutput: $partialOutput, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('lastError: $lastError, ')
          ..write('finalOutput: $finalOutput, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuizCategoriesDbModelTable extends QuizCategoriesDbModel
    with TableInfo<$QuizCategoriesDbModelTable, QuizCategoriesDbModelData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuizCategoriesDbModelTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => generateId(),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 255,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt, updatedAt, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'quiz_categories_db_model';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuizCategoriesDbModelData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {name},
  ];
  @override
  QuizCategoriesDbModelData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuizCategoriesDbModelData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $QuizCategoriesDbModelTable createAlias(String alias) {
    return $QuizCategoriesDbModelTable(attachedDatabase, alias);
  }
}

class QuizCategoriesDbModelData extends DataClass
    implements Insertable<QuizCategoriesDbModelData> {
  final String id;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String name;
  const QuizCategoriesDbModelData({
    required this.id,
    required this.createdAt,
    this.updatedAt,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['name'] = Variable<String>(name);
    return map;
  }

  QuizCategoriesDbModelCompanion toCompanion(bool nullToAbsent) {
    return QuizCategoriesDbModelCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      name: Value(name),
    );
  }

  factory QuizCategoriesDbModelData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuizCategoriesDbModelData(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'name': serializer.toJson<String>(name),
    };
  }

  QuizCategoriesDbModelData copyWith({
    String? id,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
    String? name,
  }) => QuizCategoriesDbModelData(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    name: name ?? this.name,
  );
  QuizCategoriesDbModelData copyWithCompanion(
    QuizCategoriesDbModelCompanion data,
  ) {
    return QuizCategoriesDbModelData(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuizCategoriesDbModelData(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, createdAt, updatedAt, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuizCategoriesDbModelData &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.name == this.name);
}

class QuizCategoriesDbModelCompanion
    extends UpdateCompanion<QuizCategoriesDbModelData> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> name;
  final Value<int> rowid;
  const QuizCategoriesDbModelCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuizCategoriesDbModelCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String name,
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<QuizCategoriesDbModelData> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? name,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuizCategoriesDbModelCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? name,
    Value<int>? rowid,
  }) {
    return QuizCategoriesDbModelCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      name: name ?? this.name,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuizCategoriesDbModelCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuestionsDbModelTable extends QuestionsDbModel
    with TableInfo<$QuestionsDbModelTable, QuestionsDbModelData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestionsDbModelTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => generateId(),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _categoryIdMeta = const VerificationMeta(
    'categoryId',
  );
  @override
  late final GeneratedColumn<String> categoryId = GeneratedColumn<String>(
    'category_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES quiz_categories_db_model (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _sourceDocIdMeta = const VerificationMeta(
    'sourceDocId',
  );
  @override
  late final GeneratedColumn<String> sourceDocId = GeneratedColumn<String>(
    'source_doc_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES scanned_documents_db_model (id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<QuestionKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<QuestionKind>($QuestionsDbModelTable.$converterkind);
  @override
  late final GeneratedColumnWithTypeConverter<QuestionDifficulty, String>
  difficulty =
      GeneratedColumn<String>(
        'difficulty',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(QuestionDifficulty.medium.name),
      ).withConverter<QuestionDifficulty>(
        $QuestionsDbModelTable.$converterdifficulty,
      );
  @override
  late final GeneratedColumnWithTypeConverter<QuestionOrigin, String> origin =
      GeneratedColumn<String>(
        'origin',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<QuestionOrigin>($QuestionsDbModelTable.$converterorigin);
  static const VerificationMeta _promptMeta = const VerificationMeta('prompt');
  @override
  late final GeneratedColumn<String> prompt = GeneratedColumn<String>(
    'prompt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _explanationMeta = const VerificationMeta(
    'explanation',
  );
  @override
  late final GeneratedColumn<String> explanation = GeneratedColumn<String>(
    'explanation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dedupeKeyMeta = const VerificationMeta(
    'dedupeKey',
  );
  @override
  late final GeneratedColumn<String> dedupeKey = GeneratedColumn<String>(
    'dedupe_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    categoryId,
    sourceDocId,
    kind,
    difficulty,
    origin,
    prompt,
    explanation,
    dedupeKey,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'questions_db_model';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestionsDbModelData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('category_id')) {
      context.handle(
        _categoryIdMeta,
        categoryId.isAcceptableOrUnknown(data['category_id']!, _categoryIdMeta),
      );
    }
    if (data.containsKey('source_doc_id')) {
      context.handle(
        _sourceDocIdMeta,
        sourceDocId.isAcceptableOrUnknown(
          data['source_doc_id']!,
          _sourceDocIdMeta,
        ),
      );
    }
    if (data.containsKey('prompt')) {
      context.handle(
        _promptMeta,
        prompt.isAcceptableOrUnknown(data['prompt']!, _promptMeta),
      );
    } else if (isInserting) {
      context.missing(_promptMeta);
    }
    if (data.containsKey('explanation')) {
      context.handle(
        _explanationMeta,
        explanation.isAcceptableOrUnknown(
          data['explanation']!,
          _explanationMeta,
        ),
      );
    }
    if (data.containsKey('dedupe_key')) {
      context.handle(
        _dedupeKeyMeta,
        dedupeKey.isAcceptableOrUnknown(data['dedupe_key']!, _dedupeKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dedupeKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QuestionsDbModelData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestionsDbModelData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      categoryId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category_id'],
      ),
      sourceDocId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_doc_id'],
      ),
      kind: $QuestionsDbModelTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      difficulty: $QuestionsDbModelTable.$converterdifficulty.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}difficulty'],
        )!,
      ),
      origin: $QuestionsDbModelTable.$converterorigin.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}origin'],
        )!,
      ),
      prompt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}prompt'],
      )!,
      explanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation'],
      ),
      dedupeKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dedupe_key'],
      )!,
    );
  }

  @override
  $QuestionsDbModelTable createAlias(String alias) {
    return $QuestionsDbModelTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<QuestionKind, String, String> $converterkind =
      const EnumNameConverter<QuestionKind>(QuestionKind.values);
  static JsonTypeConverter2<QuestionDifficulty, String, String>
  $converterdifficulty = const EnumNameConverter<QuestionDifficulty>(
    QuestionDifficulty.values,
  );
  static JsonTypeConverter2<QuestionOrigin, String, String> $converterorigin =
      const EnumNameConverter<QuestionOrigin>(QuestionOrigin.values);
}

class QuestionsDbModelData extends DataClass
    implements Insertable<QuestionsDbModelData> {
  final String id;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? categoryId;

  /// Only provenance for generated questions. Deleting the page keeps the question.
  final String? sourceDocId;
  final QuestionKind kind;
  final QuestionDifficulty difficulty;
  final QuestionOrigin origin;
  final String prompt;
  final String? explanation;

  /// Normalized prompt + options (see QuestionDedupeKey). Unique, so
  /// importing or generating the same question twice cannot duplicate it.
  final String dedupeKey;
  const QuestionsDbModelData({
    required this.id,
    required this.createdAt,
    this.updatedAt,
    this.categoryId,
    this.sourceDocId,
    required this.kind,
    required this.difficulty,
    required this.origin,
    required this.prompt,
    this.explanation,
    required this.dedupeKey,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    if (!nullToAbsent || categoryId != null) {
      map['category_id'] = Variable<String>(categoryId);
    }
    if (!nullToAbsent || sourceDocId != null) {
      map['source_doc_id'] = Variable<String>(sourceDocId);
    }
    {
      map['kind'] = Variable<String>(
        $QuestionsDbModelTable.$converterkind.toSql(kind),
      );
    }
    {
      map['difficulty'] = Variable<String>(
        $QuestionsDbModelTable.$converterdifficulty.toSql(difficulty),
      );
    }
    {
      map['origin'] = Variable<String>(
        $QuestionsDbModelTable.$converterorigin.toSql(origin),
      );
    }
    map['prompt'] = Variable<String>(prompt);
    if (!nullToAbsent || explanation != null) {
      map['explanation'] = Variable<String>(explanation);
    }
    map['dedupe_key'] = Variable<String>(dedupeKey);
    return map;
  }

  QuestionsDbModelCompanion toCompanion(bool nullToAbsent) {
    return QuestionsDbModelCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      categoryId: categoryId == null && nullToAbsent
          ? const Value.absent()
          : Value(categoryId),
      sourceDocId: sourceDocId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceDocId),
      kind: Value(kind),
      difficulty: Value(difficulty),
      origin: Value(origin),
      prompt: Value(prompt),
      explanation: explanation == null && nullToAbsent
          ? const Value.absent()
          : Value(explanation),
      dedupeKey: Value(dedupeKey),
    );
  }

  factory QuestionsDbModelData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestionsDbModelData(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      categoryId: serializer.fromJson<String?>(json['categoryId']),
      sourceDocId: serializer.fromJson<String?>(json['sourceDocId']),
      kind: $QuestionsDbModelTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      difficulty: $QuestionsDbModelTable.$converterdifficulty.fromJson(
        serializer.fromJson<String>(json['difficulty']),
      ),
      origin: $QuestionsDbModelTable.$converterorigin.fromJson(
        serializer.fromJson<String>(json['origin']),
      ),
      prompt: serializer.fromJson<String>(json['prompt']),
      explanation: serializer.fromJson<String?>(json['explanation']),
      dedupeKey: serializer.fromJson<String>(json['dedupeKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'categoryId': serializer.toJson<String?>(categoryId),
      'sourceDocId': serializer.toJson<String?>(sourceDocId),
      'kind': serializer.toJson<String>(
        $QuestionsDbModelTable.$converterkind.toJson(kind),
      ),
      'difficulty': serializer.toJson<String>(
        $QuestionsDbModelTable.$converterdifficulty.toJson(difficulty),
      ),
      'origin': serializer.toJson<String>(
        $QuestionsDbModelTable.$converterorigin.toJson(origin),
      ),
      'prompt': serializer.toJson<String>(prompt),
      'explanation': serializer.toJson<String?>(explanation),
      'dedupeKey': serializer.toJson<String>(dedupeKey),
    };
  }

  QuestionsDbModelData copyWith({
    String? id,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
    Value<String?> categoryId = const Value.absent(),
    Value<String?> sourceDocId = const Value.absent(),
    QuestionKind? kind,
    QuestionDifficulty? difficulty,
    QuestionOrigin? origin,
    String? prompt,
    Value<String?> explanation = const Value.absent(),
    String? dedupeKey,
  }) => QuestionsDbModelData(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    categoryId: categoryId.present ? categoryId.value : this.categoryId,
    sourceDocId: sourceDocId.present ? sourceDocId.value : this.sourceDocId,
    kind: kind ?? this.kind,
    difficulty: difficulty ?? this.difficulty,
    origin: origin ?? this.origin,
    prompt: prompt ?? this.prompt,
    explanation: explanation.present ? explanation.value : this.explanation,
    dedupeKey: dedupeKey ?? this.dedupeKey,
  );
  QuestionsDbModelData copyWithCompanion(QuestionsDbModelCompanion data) {
    return QuestionsDbModelData(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      categoryId: data.categoryId.present
          ? data.categoryId.value
          : this.categoryId,
      sourceDocId: data.sourceDocId.present
          ? data.sourceDocId.value
          : this.sourceDocId,
      kind: data.kind.present ? data.kind.value : this.kind,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      origin: data.origin.present ? data.origin.value : this.origin,
      prompt: data.prompt.present ? data.prompt.value : this.prompt,
      explanation: data.explanation.present
          ? data.explanation.value
          : this.explanation,
      dedupeKey: data.dedupeKey.present ? data.dedupeKey.value : this.dedupeKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestionsDbModelData(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('categoryId: $categoryId, ')
          ..write('sourceDocId: $sourceDocId, ')
          ..write('kind: $kind, ')
          ..write('difficulty: $difficulty, ')
          ..write('origin: $origin, ')
          ..write('prompt: $prompt, ')
          ..write('explanation: $explanation, ')
          ..write('dedupeKey: $dedupeKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    updatedAt,
    categoryId,
    sourceDocId,
    kind,
    difficulty,
    origin,
    prompt,
    explanation,
    dedupeKey,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestionsDbModelData &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.categoryId == this.categoryId &&
          other.sourceDocId == this.sourceDocId &&
          other.kind == this.kind &&
          other.difficulty == this.difficulty &&
          other.origin == this.origin &&
          other.prompt == this.prompt &&
          other.explanation == this.explanation &&
          other.dedupeKey == this.dedupeKey);
}

class QuestionsDbModelCompanion extends UpdateCompanion<QuestionsDbModelData> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String?> categoryId;
  final Value<String?> sourceDocId;
  final Value<QuestionKind> kind;
  final Value<QuestionDifficulty> difficulty;
  final Value<QuestionOrigin> origin;
  final Value<String> prompt;
  final Value<String?> explanation;
  final Value<String> dedupeKey;
  final Value<int> rowid;
  const QuestionsDbModelCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.sourceDocId = const Value.absent(),
    this.kind = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.origin = const Value.absent(),
    this.prompt = const Value.absent(),
    this.explanation = const Value.absent(),
    this.dedupeKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestionsDbModelCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.sourceDocId = const Value.absent(),
    required QuestionKind kind,
    this.difficulty = const Value.absent(),
    required QuestionOrigin origin,
    required String prompt,
    this.explanation = const Value.absent(),
    required String dedupeKey,
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       origin = Value(origin),
       prompt = Value(prompt),
       dedupeKey = Value(dedupeKey);
  static Insertable<QuestionsDbModelData> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? categoryId,
    Expression<String>? sourceDocId,
    Expression<String>? kind,
    Expression<String>? difficulty,
    Expression<String>? origin,
    Expression<String>? prompt,
    Expression<String>? explanation,
    Expression<String>? dedupeKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (categoryId != null) 'category_id': categoryId,
      if (sourceDocId != null) 'source_doc_id': sourceDocId,
      if (kind != null) 'kind': kind,
      if (difficulty != null) 'difficulty': difficulty,
      if (origin != null) 'origin': origin,
      if (prompt != null) 'prompt': prompt,
      if (explanation != null) 'explanation': explanation,
      if (dedupeKey != null) 'dedupe_key': dedupeKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestionsDbModelCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String?>? categoryId,
    Value<String?>? sourceDocId,
    Value<QuestionKind>? kind,
    Value<QuestionDifficulty>? difficulty,
    Value<QuestionOrigin>? origin,
    Value<String>? prompt,
    Value<String?>? explanation,
    Value<String>? dedupeKey,
    Value<int>? rowid,
  }) {
    return QuestionsDbModelCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      categoryId: categoryId ?? this.categoryId,
      sourceDocId: sourceDocId ?? this.sourceDocId,
      kind: kind ?? this.kind,
      difficulty: difficulty ?? this.difficulty,
      origin: origin ?? this.origin,
      prompt: prompt ?? this.prompt,
      explanation: explanation ?? this.explanation,
      dedupeKey: dedupeKey ?? this.dedupeKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<String>(categoryId.value);
    }
    if (sourceDocId.present) {
      map['source_doc_id'] = Variable<String>(sourceDocId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $QuestionsDbModelTable.$converterkind.toSql(kind.value),
      );
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(
        $QuestionsDbModelTable.$converterdifficulty.toSql(difficulty.value),
      );
    }
    if (origin.present) {
      map['origin'] = Variable<String>(
        $QuestionsDbModelTable.$converterorigin.toSql(origin.value),
      );
    }
    if (prompt.present) {
      map['prompt'] = Variable<String>(prompt.value);
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(explanation.value);
    }
    if (dedupeKey.present) {
      map['dedupe_key'] = Variable<String>(dedupeKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionsDbModelCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('categoryId: $categoryId, ')
          ..write('sourceDocId: $sourceDocId, ')
          ..write('kind: $kind, ')
          ..write('difficulty: $difficulty, ')
          ..write('origin: $origin, ')
          ..write('prompt: $prompt, ')
          ..write('explanation: $explanation, ')
          ..write('dedupeKey: $dedupeKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuestionOptionsDbModelTable extends QuestionOptionsDbModel
    with TableInfo<$QuestionOptionsDbModelTable, QuestionOptionsDbModelData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestionOptionsDbModelTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => generateId(),
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES questions_db_model (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OptionRole, String> role =
      GeneratedColumn<String>(
        'role',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OptionRole>($QuestionOptionsDbModelTable.$converterrole);
  static const VerificationMeta _blankLabelMeta = const VerificationMeta(
    'blankLabel',
  );
  @override
  late final GeneratedColumn<String> blankLabel = GeneratedColumn<String>(
    'blank_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    questionId,
    position,
    label,
    role,
    blankLabel,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'question_options_db_model';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestionOptionsDbModelData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('blank_label')) {
      context.handle(
        _blankLabelMeta,
        blankLabel.isAcceptableOrUnknown(data['blank_label']!, _blankLabelMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {questionId, position},
  ];
  @override
  QuestionOptionsDbModelData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestionOptionsDbModelData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      role: $QuestionOptionsDbModelTable.$converterrole.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}role'],
        )!,
      ),
      blankLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blank_label'],
      ),
    );
  }

  @override
  $QuestionOptionsDbModelTable createAlias(String alias) {
    return $QuestionOptionsDbModelTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OptionRole, String, String> $converterrole =
      const EnumNameConverter<OptionRole>(OptionRole.values);
}

class QuestionOptionsDbModelData extends DataClass
    implements Insertable<QuestionOptionsDbModelData> {
  final String id;
  final String questionId;
  final int position;
  final String label;
  final OptionRole role;
  final String? blankLabel;
  const QuestionOptionsDbModelData({
    required this.id,
    required this.questionId,
    required this.position,
    required this.label,
    required this.role,
    this.blankLabel,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['question_id'] = Variable<String>(questionId);
    map['position'] = Variable<int>(position);
    map['label'] = Variable<String>(label);
    {
      map['role'] = Variable<String>(
        $QuestionOptionsDbModelTable.$converterrole.toSql(role),
      );
    }
    if (!nullToAbsent || blankLabel != null) {
      map['blank_label'] = Variable<String>(blankLabel);
    }
    return map;
  }

  QuestionOptionsDbModelCompanion toCompanion(bool nullToAbsent) {
    return QuestionOptionsDbModelCompanion(
      id: Value(id),
      questionId: Value(questionId),
      position: Value(position),
      label: Value(label),
      role: Value(role),
      blankLabel: blankLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(blankLabel),
    );
  }

  factory QuestionOptionsDbModelData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestionOptionsDbModelData(
      id: serializer.fromJson<String>(json['id']),
      questionId: serializer.fromJson<String>(json['questionId']),
      position: serializer.fromJson<int>(json['position']),
      label: serializer.fromJson<String>(json['label']),
      role: $QuestionOptionsDbModelTable.$converterrole.fromJson(
        serializer.fromJson<String>(json['role']),
      ),
      blankLabel: serializer.fromJson<String?>(json['blankLabel']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'questionId': serializer.toJson<String>(questionId),
      'position': serializer.toJson<int>(position),
      'label': serializer.toJson<String>(label),
      'role': serializer.toJson<String>(
        $QuestionOptionsDbModelTable.$converterrole.toJson(role),
      ),
      'blankLabel': serializer.toJson<String?>(blankLabel),
    };
  }

  QuestionOptionsDbModelData copyWith({
    String? id,
    String? questionId,
    int? position,
    String? label,
    OptionRole? role,
    Value<String?> blankLabel = const Value.absent(),
  }) => QuestionOptionsDbModelData(
    id: id ?? this.id,
    questionId: questionId ?? this.questionId,
    position: position ?? this.position,
    label: label ?? this.label,
    role: role ?? this.role,
    blankLabel: blankLabel.present ? blankLabel.value : this.blankLabel,
  );
  QuestionOptionsDbModelData copyWithCompanion(
    QuestionOptionsDbModelCompanion data,
  ) {
    return QuestionOptionsDbModelData(
      id: data.id.present ? data.id.value : this.id,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      position: data.position.present ? data.position.value : this.position,
      label: data.label.present ? data.label.value : this.label,
      role: data.role.present ? data.role.value : this.role,
      blankLabel: data.blankLabel.present
          ? data.blankLabel.value
          : this.blankLabel,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestionOptionsDbModelData(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('position: $position, ')
          ..write('label: $label, ')
          ..write('role: $role, ')
          ..write('blankLabel: $blankLabel')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, questionId, position, label, role, blankLabel);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestionOptionsDbModelData &&
          other.id == this.id &&
          other.questionId == this.questionId &&
          other.position == this.position &&
          other.label == this.label &&
          other.role == this.role &&
          other.blankLabel == this.blankLabel);
}

class QuestionOptionsDbModelCompanion
    extends UpdateCompanion<QuestionOptionsDbModelData> {
  final Value<String> id;
  final Value<String> questionId;
  final Value<int> position;
  final Value<String> label;
  final Value<OptionRole> role;
  final Value<String?> blankLabel;
  final Value<int> rowid;
  const QuestionOptionsDbModelCompanion({
    this.id = const Value.absent(),
    this.questionId = const Value.absent(),
    this.position = const Value.absent(),
    this.label = const Value.absent(),
    this.role = const Value.absent(),
    this.blankLabel = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestionOptionsDbModelCompanion.insert({
    this.id = const Value.absent(),
    required String questionId,
    required int position,
    required String label,
    required OptionRole role,
    this.blankLabel = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : questionId = Value(questionId),
       position = Value(position),
       label = Value(label),
       role = Value(role);
  static Insertable<QuestionOptionsDbModelData> custom({
    Expression<String>? id,
    Expression<String>? questionId,
    Expression<int>? position,
    Expression<String>? label,
    Expression<String>? role,
    Expression<String>? blankLabel,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (questionId != null) 'question_id': questionId,
      if (position != null) 'position': position,
      if (label != null) 'label': label,
      if (role != null) 'role': role,
      if (blankLabel != null) 'blank_label': blankLabel,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestionOptionsDbModelCompanion copyWith({
    Value<String>? id,
    Value<String>? questionId,
    Value<int>? position,
    Value<String>? label,
    Value<OptionRole>? role,
    Value<String?>? blankLabel,
    Value<int>? rowid,
  }) {
    return QuestionOptionsDbModelCompanion(
      id: id ?? this.id,
      questionId: questionId ?? this.questionId,
      position: position ?? this.position,
      label: label ?? this.label,
      role: role ?? this.role,
      blankLabel: blankLabel ?? this.blankLabel,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (role.present) {
      map['role'] = Variable<String>(
        $QuestionOptionsDbModelTable.$converterrole.toSql(role.value),
      );
    }
    if (blankLabel.present) {
      map['blank_label'] = Variable<String>(blankLabel.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionOptionsDbModelCompanion(')
          ..write('id: $id, ')
          ..write('questionId: $questionId, ')
          ..write('position: $position, ')
          ..write('label: $label, ')
          ..write('role: $role, ')
          ..write('blankLabel: $blankLabel, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DecksDbModelTable extends DecksDbModel
    with TableInfo<$DecksDbModelTable, DecksDbModelData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DecksDbModelTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => generateId(),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 255,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DeckOrigin, String> origin =
      GeneratedColumn<String>(
        'origin',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DeckOrigin>($DecksDbModelTable.$converterorigin);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    updatedAt,
    name,
    description,
    origin,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'decks_db_model';
  @override
  VerificationContext validateIntegrity(
    Insertable<DecksDbModelData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DecksDbModelData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DecksDbModelData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      origin: $DecksDbModelTable.$converterorigin.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}origin'],
        )!,
      ),
    );
  }

  @override
  $DecksDbModelTable createAlias(String alias) {
    return $DecksDbModelTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DeckOrigin, String, String> $converterorigin =
      const EnumNameConverter<DeckOrigin>(DeckOrigin.values);
}

class DecksDbModelData extends DataClass
    implements Insertable<DecksDbModelData> {
  final String id;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String name;
  final String? description;
  final DeckOrigin origin;
  const DecksDbModelData({
    required this.id,
    required this.createdAt,
    this.updatedAt,
    required this.name,
    this.description,
    required this.origin,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    {
      map['origin'] = Variable<String>(
        $DecksDbModelTable.$converterorigin.toSql(origin),
      );
    }
    return map;
  }

  DecksDbModelCompanion toCompanion(bool nullToAbsent) {
    return DecksDbModelCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      origin: Value(origin),
    );
  }

  factory DecksDbModelData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DecksDbModelData(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      origin: $DecksDbModelTable.$converterorigin.fromJson(
        serializer.fromJson<String>(json['origin']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'origin': serializer.toJson<String>(
        $DecksDbModelTable.$converterorigin.toJson(origin),
      ),
    };
  }

  DecksDbModelData copyWith({
    String? id,
    DateTime? createdAt,
    Value<DateTime?> updatedAt = const Value.absent(),
    String? name,
    Value<String?> description = const Value.absent(),
    DeckOrigin? origin,
  }) => DecksDbModelData(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    origin: origin ?? this.origin,
  );
  DecksDbModelData copyWithCompanion(DecksDbModelCompanion data) {
    return DecksDbModelData(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      origin: data.origin.present ? data.origin.value : this.origin,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DecksDbModelData(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('origin: $origin')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, createdAt, updatedAt, name, description, origin);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DecksDbModelData &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.name == this.name &&
          other.description == this.description &&
          other.origin == this.origin);
}

class DecksDbModelCompanion extends UpdateCompanion<DecksDbModelData> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<DateTime?> updatedAt;
  final Value<String> name;
  final Value<String?> description;
  final Value<DeckOrigin> origin;
  final Value<int> rowid;
  const DecksDbModelCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.origin = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DecksDbModelCompanion.insert({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    required DeckOrigin origin,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       origin = Value(origin);
  static Insertable<DecksDbModelData> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? origin,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (origin != null) 'origin': origin,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DecksDbModelCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<DateTime?>? updatedAt,
    Value<String>? name,
    Value<String?>? description,
    Value<DeckOrigin>? origin,
    Value<int>? rowid,
  }) {
    return DecksDbModelCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      name: name ?? this.name,
      description: description ?? this.description,
      origin: origin ?? this.origin,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (origin.present) {
      map['origin'] = Variable<String>(
        $DecksDbModelTable.$converterorigin.toSql(origin.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DecksDbModelCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('origin: $origin, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeckCoversDbModelTable extends DeckCoversDbModel
    with TableInfo<$DeckCoversDbModelTable, DeckCoversDbModelData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeckCoversDbModelTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  @override
  late final GeneratedColumn<String> deckId = GeneratedColumn<String>(
    'deck_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES decks_db_model (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<DeckCoverKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DeckCoverKind>($DeckCoversDbModelTable.$converterkind);
  static const VerificationMeta _referenceMeta = const VerificationMeta(
    'reference',
  );
  @override
  late final GeneratedColumn<String> reference = GeneratedColumn<String>(
    'reference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [deckId, kind, reference];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deck_covers_db_model';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeckCoversDbModelData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('deck_id')) {
      context.handle(
        _deckIdMeta,
        deckId.isAcceptableOrUnknown(data['deck_id']!, _deckIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deckIdMeta);
    }
    if (data.containsKey('reference')) {
      context.handle(
        _referenceMeta,
        reference.isAcceptableOrUnknown(data['reference']!, _referenceMeta),
      );
    } else if (isInserting) {
      context.missing(_referenceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deckId};
  @override
  DeckCoversDbModelData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeckCoversDbModelData(
      deckId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deck_id'],
      )!,
      kind: $DeckCoversDbModelTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      reference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reference'],
      )!,
    );
  }

  @override
  $DeckCoversDbModelTable createAlias(String alias) {
    return $DeckCoversDbModelTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DeckCoverKind, String, String> $converterkind =
      const EnumNameConverter<DeckCoverKind>(DeckCoverKind.values);
}

class DeckCoversDbModelData extends DataClass
    implements Insertable<DeckCoversDbModelData> {
  final String deckId;
  final DeckCoverKind kind;

  /// Icon key for icon, app-relative file path for image.
  final String reference;
  const DeckCoversDbModelData({
    required this.deckId,
    required this.kind,
    required this.reference,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['deck_id'] = Variable<String>(deckId);
    {
      map['kind'] = Variable<String>(
        $DeckCoversDbModelTable.$converterkind.toSql(kind),
      );
    }
    map['reference'] = Variable<String>(reference);
    return map;
  }

  DeckCoversDbModelCompanion toCompanion(bool nullToAbsent) {
    return DeckCoversDbModelCompanion(
      deckId: Value(deckId),
      kind: Value(kind),
      reference: Value(reference),
    );
  }

  factory DeckCoversDbModelData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeckCoversDbModelData(
      deckId: serializer.fromJson<String>(json['deckId']),
      kind: $DeckCoversDbModelTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      reference: serializer.fromJson<String>(json['reference']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deckId': serializer.toJson<String>(deckId),
      'kind': serializer.toJson<String>(
        $DeckCoversDbModelTable.$converterkind.toJson(kind),
      ),
      'reference': serializer.toJson<String>(reference),
    };
  }

  DeckCoversDbModelData copyWith({
    String? deckId,
    DeckCoverKind? kind,
    String? reference,
  }) => DeckCoversDbModelData(
    deckId: deckId ?? this.deckId,
    kind: kind ?? this.kind,
    reference: reference ?? this.reference,
  );
  DeckCoversDbModelData copyWithCompanion(DeckCoversDbModelCompanion data) {
    return DeckCoversDbModelData(
      deckId: data.deckId.present ? data.deckId.value : this.deckId,
      kind: data.kind.present ? data.kind.value : this.kind,
      reference: data.reference.present ? data.reference.value : this.reference,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeckCoversDbModelData(')
          ..write('deckId: $deckId, ')
          ..write('kind: $kind, ')
          ..write('reference: $reference')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(deckId, kind, reference);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeckCoversDbModelData &&
          other.deckId == this.deckId &&
          other.kind == this.kind &&
          other.reference == this.reference);
}

class DeckCoversDbModelCompanion
    extends UpdateCompanion<DeckCoversDbModelData> {
  final Value<String> deckId;
  final Value<DeckCoverKind> kind;
  final Value<String> reference;
  final Value<int> rowid;
  const DeckCoversDbModelCompanion({
    this.deckId = const Value.absent(),
    this.kind = const Value.absent(),
    this.reference = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeckCoversDbModelCompanion.insert({
    required String deckId,
    required DeckCoverKind kind,
    required String reference,
    this.rowid = const Value.absent(),
  }) : deckId = Value(deckId),
       kind = Value(kind),
       reference = Value(reference);
  static Insertable<DeckCoversDbModelData> custom({
    Expression<String>? deckId,
    Expression<String>? kind,
    Expression<String>? reference,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (deckId != null) 'deck_id': deckId,
      if (kind != null) 'kind': kind,
      if (reference != null) 'reference': reference,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeckCoversDbModelCompanion copyWith({
    Value<String>? deckId,
    Value<DeckCoverKind>? kind,
    Value<String>? reference,
    Value<int>? rowid,
  }) {
    return DeckCoversDbModelCompanion(
      deckId: deckId ?? this.deckId,
      kind: kind ?? this.kind,
      reference: reference ?? this.reference,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deckId.present) {
      map['deck_id'] = Variable<String>(deckId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $DeckCoversDbModelTable.$converterkind.toSql(kind.value),
      );
    }
    if (reference.present) {
      map['reference'] = Variable<String>(reference.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeckCoversDbModelCompanion(')
          ..write('deckId: $deckId, ')
          ..write('kind: $kind, ')
          ..write('reference: $reference, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeckQuestionsDbModelTable extends DeckQuestionsDbModel
    with TableInfo<$DeckQuestionsDbModelTable, DeckQuestionsDbModelData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeckQuestionsDbModelTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  @override
  late final GeneratedColumn<String> deckId = GeneratedColumn<String>(
    'deck_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES decks_db_model (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES questions_db_model (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [deckId, questionId, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deck_questions_db_model';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeckQuestionsDbModelData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('deck_id')) {
      context.handle(
        _deckIdMeta,
        deckId.isAcceptableOrUnknown(data['deck_id']!, _deckIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deckIdMeta);
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deckId, questionId};
  @override
  DeckQuestionsDbModelData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeckQuestionsDbModelData(
      deckId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deck_id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $DeckQuestionsDbModelTable createAlias(String alias) {
    return $DeckQuestionsDbModelTable(attachedDatabase, alias);
  }
}

class DeckQuestionsDbModelData extends DataClass
    implements Insertable<DeckQuestionsDbModelData> {
  final String deckId;
  final String questionId;
  final int position;
  const DeckQuestionsDbModelData({
    required this.deckId,
    required this.questionId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['deck_id'] = Variable<String>(deckId);
    map['question_id'] = Variable<String>(questionId);
    map['position'] = Variable<int>(position);
    return map;
  }

  DeckQuestionsDbModelCompanion toCompanion(bool nullToAbsent) {
    return DeckQuestionsDbModelCompanion(
      deckId: Value(deckId),
      questionId: Value(questionId),
      position: Value(position),
    );
  }

  factory DeckQuestionsDbModelData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeckQuestionsDbModelData(
      deckId: serializer.fromJson<String>(json['deckId']),
      questionId: serializer.fromJson<String>(json['questionId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deckId': serializer.toJson<String>(deckId),
      'questionId': serializer.toJson<String>(questionId),
      'position': serializer.toJson<int>(position),
    };
  }

  DeckQuestionsDbModelData copyWith({
    String? deckId,
    String? questionId,
    int? position,
  }) => DeckQuestionsDbModelData(
    deckId: deckId ?? this.deckId,
    questionId: questionId ?? this.questionId,
    position: position ?? this.position,
  );
  DeckQuestionsDbModelData copyWithCompanion(
    DeckQuestionsDbModelCompanion data,
  ) {
    return DeckQuestionsDbModelData(
      deckId: data.deckId.present ? data.deckId.value : this.deckId,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeckQuestionsDbModelData(')
          ..write('deckId: $deckId, ')
          ..write('questionId: $questionId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(deckId, questionId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeckQuestionsDbModelData &&
          other.deckId == this.deckId &&
          other.questionId == this.questionId &&
          other.position == this.position);
}

class DeckQuestionsDbModelCompanion
    extends UpdateCompanion<DeckQuestionsDbModelData> {
  final Value<String> deckId;
  final Value<String> questionId;
  final Value<int> position;
  final Value<int> rowid;
  const DeckQuestionsDbModelCompanion({
    this.deckId = const Value.absent(),
    this.questionId = const Value.absent(),
    this.position = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeckQuestionsDbModelCompanion.insert({
    required String deckId,
    required String questionId,
    required int position,
    this.rowid = const Value.absent(),
  }) : deckId = Value(deckId),
       questionId = Value(questionId),
       position = Value(position);
  static Insertable<DeckQuestionsDbModelData> custom({
    Expression<String>? deckId,
    Expression<String>? questionId,
    Expression<int>? position,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (deckId != null) 'deck_id': deckId,
      if (questionId != null) 'question_id': questionId,
      if (position != null) 'position': position,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeckQuestionsDbModelCompanion copyWith({
    Value<String>? deckId,
    Value<String>? questionId,
    Value<int>? position,
    Value<int>? rowid,
  }) {
    return DeckQuestionsDbModelCompanion(
      deckId: deckId ?? this.deckId,
      questionId: questionId ?? this.questionId,
      position: position ?? this.position,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deckId.present) {
      map['deck_id'] = Variable<String>(deckId.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeckQuestionsDbModelCompanion(')
          ..write('deckId: $deckId, ')
          ..write('questionId: $questionId, ')
          ..write('position: $position, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttemptsDbModelTable extends AttemptsDbModel
    with TableInfo<$AttemptsDbModelTable, AttemptsDbModelData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttemptsDbModelTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => generateId(),
  );
  static const VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  @override
  late final GeneratedColumn<String> deckId = GeneratedColumn<String>(
    'deck_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES decks_db_model (id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<AttemptMode, String> mode =
      GeneratedColumn<String>(
        'mode',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AttemptMode>($AttemptsDbModelTable.$convertermode);
  @override
  late final GeneratedColumnWithTypeConverter<AttemptStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(AttemptStatus.inProgress.name),
      ).withConverter<AttemptStatus>($AttemptsDbModelTable.$converterstatus);
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _utcOffsetMinutesMeta = const VerificationMeta(
    'utcOffsetMinutes',
  );
  @override
  late final GeneratedColumn<int> utcOffsetMinutes = GeneratedColumn<int>(
    'utc_offset_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _questionIdsJsonMeta = const VerificationMeta(
    'questionIdsJson',
  );
  @override
  late final GeneratedColumn<String> questionIdsJson = GeneratedColumn<String>(
    'question_ids_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deckId,
    mode,
    status,
    startedAt,
    finishedAt,
    utcOffsetMinutes,
    questionIdsJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attempts_db_model';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttemptsDbModelData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('deck_id')) {
      context.handle(
        _deckIdMeta,
        deckId.isAcceptableOrUnknown(data['deck_id']!, _deckIdMeta),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_startedAtMeta);
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    if (data.containsKey('utc_offset_minutes')) {
      context.handle(
        _utcOffsetMinutesMeta,
        utcOffsetMinutes.isAcceptableOrUnknown(
          data['utc_offset_minutes']!,
          _utcOffsetMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_utcOffsetMinutesMeta);
    }
    if (data.containsKey('question_ids_json')) {
      context.handle(
        _questionIdsJsonMeta,
        questionIdsJson.isAcceptableOrUnknown(
          data['question_ids_json']!,
          _questionIdsJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AttemptsDbModelData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttemptsDbModelData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deckId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deck_id'],
      ),
      mode: $AttemptsDbModelTable.$convertermode.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}mode'],
        )!,
      ),
      status: $AttemptsDbModelTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      ),
      utcOffsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}utc_offset_minutes'],
      )!,
      questionIdsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_ids_json'],
      )!,
    );
  }

  @override
  $AttemptsDbModelTable createAlias(String alias) {
    return $AttemptsDbModelTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AttemptMode, String, String> $convertermode =
      const EnumNameConverter<AttemptMode>(AttemptMode.values);
  static JsonTypeConverter2<AttemptStatus, String, String> $converterstatus =
      const EnumNameConverter<AttemptStatus>(AttemptStatus.values);
}

class AttemptsDbModelData extends DataClass
    implements Insertable<AttemptsDbModelData> {
  final String id;

  /// Null once the deck is deleted; the history stays.
  final String? deckId;
  final AttemptMode mode;
  final AttemptStatus status;
  final DateTime startedAt;
  final DateTime? finishedAt;

  /// Offset from UTC when the attempt started. Calendar days are computed
  /// from it, so past days never move when the timezone does.
  final int utcOffsetMinutes;

  /// JSON-encoded ordered list of question IDs queued when the attempt started.
  /// Defaults to '[]' for legacy rows and modes without a fixed queue.
  final String questionIdsJson;
  const AttemptsDbModelData({
    required this.id,
    this.deckId,
    required this.mode,
    required this.status,
    required this.startedAt,
    this.finishedAt,
    required this.utcOffsetMinutes,
    required this.questionIdsJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || deckId != null) {
      map['deck_id'] = Variable<String>(deckId);
    }
    {
      map['mode'] = Variable<String>(
        $AttemptsDbModelTable.$convertermode.toSql(mode),
      );
    }
    {
      map['status'] = Variable<String>(
        $AttemptsDbModelTable.$converterstatus.toSql(status),
      );
    }
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<DateTime>(finishedAt);
    }
    map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes);
    map['question_ids_json'] = Variable<String>(questionIdsJson);
    return map;
  }

  AttemptsDbModelCompanion toCompanion(bool nullToAbsent) {
    return AttemptsDbModelCompanion(
      id: Value(id),
      deckId: deckId == null && nullToAbsent
          ? const Value.absent()
          : Value(deckId),
      mode: Value(mode),
      status: Value(status),
      startedAt: Value(startedAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
      utcOffsetMinutes: Value(utcOffsetMinutes),
      questionIdsJson: Value(questionIdsJson),
    );
  }

  factory AttemptsDbModelData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttemptsDbModelData(
      id: serializer.fromJson<String>(json['id']),
      deckId: serializer.fromJson<String?>(json['deckId']),
      mode: $AttemptsDbModelTable.$convertermode.fromJson(
        serializer.fromJson<String>(json['mode']),
      ),
      status: $AttemptsDbModelTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
      utcOffsetMinutes: serializer.fromJson<int>(json['utcOffsetMinutes']),
      questionIdsJson: serializer.fromJson<String>(json['questionIdsJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deckId': serializer.toJson<String?>(deckId),
      'mode': serializer.toJson<String>(
        $AttemptsDbModelTable.$convertermode.toJson(mode),
      ),
      'status': serializer.toJson<String>(
        $AttemptsDbModelTable.$converterstatus.toJson(status),
      ),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
      'utcOffsetMinutes': serializer.toJson<int>(utcOffsetMinutes),
      'questionIdsJson': serializer.toJson<String>(questionIdsJson),
    };
  }

  AttemptsDbModelData copyWith({
    String? id,
    Value<String?> deckId = const Value.absent(),
    AttemptMode? mode,
    AttemptStatus? status,
    DateTime? startedAt,
    Value<DateTime?> finishedAt = const Value.absent(),
    int? utcOffsetMinutes,
    String? questionIdsJson,
  }) => AttemptsDbModelData(
    id: id ?? this.id,
    deckId: deckId.present ? deckId.value : this.deckId,
    mode: mode ?? this.mode,
    status: status ?? this.status,
    startedAt: startedAt ?? this.startedAt,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
    utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
    questionIdsJson: questionIdsJson ?? this.questionIdsJson,
  );
  AttemptsDbModelData copyWithCompanion(AttemptsDbModelCompanion data) {
    return AttemptsDbModelData(
      id: data.id.present ? data.id.value : this.id,
      deckId: data.deckId.present ? data.deckId.value : this.deckId,
      mode: data.mode.present ? data.mode.value : this.mode,
      status: data.status.present ? data.status.value : this.status,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
      utcOffsetMinutes: data.utcOffsetMinutes.present
          ? data.utcOffsetMinutes.value
          : this.utcOffsetMinutes,
      questionIdsJson: data.questionIdsJson.present
          ? data.questionIdsJson.value
          : this.questionIdsJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttemptsDbModelData(')
          ..write('id: $id, ')
          ..write('deckId: $deckId, ')
          ..write('mode: $mode, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('questionIdsJson: $questionIdsJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deckId,
    mode,
    status,
    startedAt,
    finishedAt,
    utcOffsetMinutes,
    questionIdsJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttemptsDbModelData &&
          other.id == this.id &&
          other.deckId == this.deckId &&
          other.mode == this.mode &&
          other.status == this.status &&
          other.startedAt == this.startedAt &&
          other.finishedAt == this.finishedAt &&
          other.utcOffsetMinutes == this.utcOffsetMinutes &&
          other.questionIdsJson == this.questionIdsJson);
}

class AttemptsDbModelCompanion extends UpdateCompanion<AttemptsDbModelData> {
  final Value<String> id;
  final Value<String?> deckId;
  final Value<AttemptMode> mode;
  final Value<AttemptStatus> status;
  final Value<DateTime> startedAt;
  final Value<DateTime?> finishedAt;
  final Value<int> utcOffsetMinutes;
  final Value<String> questionIdsJson;
  final Value<int> rowid;
  const AttemptsDbModelCompanion({
    this.id = const Value.absent(),
    this.deckId = const Value.absent(),
    this.mode = const Value.absent(),
    this.status = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.utcOffsetMinutes = const Value.absent(),
    this.questionIdsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttemptsDbModelCompanion.insert({
    this.id = const Value.absent(),
    this.deckId = const Value.absent(),
    required AttemptMode mode,
    this.status = const Value.absent(),
    required DateTime startedAt,
    this.finishedAt = const Value.absent(),
    required int utcOffsetMinutes,
    this.questionIdsJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : mode = Value(mode),
       startedAt = Value(startedAt),
       utcOffsetMinutes = Value(utcOffsetMinutes);
  static Insertable<AttemptsDbModelData> custom({
    Expression<String>? id,
    Expression<String>? deckId,
    Expression<String>? mode,
    Expression<String>? status,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? finishedAt,
    Expression<int>? utcOffsetMinutes,
    Expression<String>? questionIdsJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deckId != null) 'deck_id': deckId,
      if (mode != null) 'mode': mode,
      if (status != null) 'status': status,
      if (startedAt != null) 'started_at': startedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (utcOffsetMinutes != null) 'utc_offset_minutes': utcOffsetMinutes,
      if (questionIdsJson != null) 'question_ids_json': questionIdsJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttemptsDbModelCompanion copyWith({
    Value<String>? id,
    Value<String?>? deckId,
    Value<AttemptMode>? mode,
    Value<AttemptStatus>? status,
    Value<DateTime>? startedAt,
    Value<DateTime?>? finishedAt,
    Value<int>? utcOffsetMinutes,
    Value<String>? questionIdsJson,
    Value<int>? rowid,
  }) {
    return AttemptsDbModelCompanion(
      id: id ?? this.id,
      deckId: deckId ?? this.deckId,
      mode: mode ?? this.mode,
      status: status ?? this.status,
      startedAt: startedAt ?? this.startedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      utcOffsetMinutes: utcOffsetMinutes ?? this.utcOffsetMinutes,
      questionIdsJson: questionIdsJson ?? this.questionIdsJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deckId.present) {
      map['deck_id'] = Variable<String>(deckId.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(
        $AttemptsDbModelTable.$convertermode.toSql(mode.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $AttemptsDbModelTable.$converterstatus.toSql(status.value),
      );
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (utcOffsetMinutes.present) {
      map['utc_offset_minutes'] = Variable<int>(utcOffsetMinutes.value);
    }
    if (questionIdsJson.present) {
      map['question_ids_json'] = Variable<String>(questionIdsJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttemptsDbModelCompanion(')
          ..write('id: $id, ')
          ..write('deckId: $deckId, ')
          ..write('mode: $mode, ')
          ..write('status: $status, ')
          ..write('startedAt: $startedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('utcOffsetMinutes: $utcOffsetMinutes, ')
          ..write('questionIdsJson: $questionIdsJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AttemptAnswersDbModelTable extends AttemptAnswersDbModel
    with TableInfo<$AttemptAnswersDbModelTable, AttemptAnswersDbModelData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AttemptAnswersDbModelTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: () => generateId(),
  );
  static const VerificationMeta _attemptIdMeta = const VerificationMeta(
    'attemptId',
  );
  @override
  late final GeneratedColumn<String> attemptId = GeneratedColumn<String>(
    'attempt_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES attempts_db_model (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES questions_db_model (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _selectedOptionIdMeta = const VerificationMeta(
    'selectedOptionId',
  );
  @override
  late final GeneratedColumn<String> selectedOptionId = GeneratedColumn<String>(
    'selected_option_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES question_options_db_model (id) ON DELETE SET NULL',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<AnswerOutcome, String> outcome =
      GeneratedColumn<String>(
        'outcome',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AnswerOutcome>(
        $AttemptAnswersDbModelTable.$converteroutcome,
      );
  static const VerificationMeta _timeMsMeta = const VerificationMeta('timeMs');
  @override
  late final GeneratedColumn<int> timeMs = GeneratedColumn<int>(
    'time_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _answeredAtMeta = const VerificationMeta(
    'answeredAt',
  );
  @override
  late final GeneratedColumn<DateTime> answeredAt = GeneratedColumn<DateTime>(
    'answered_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _textAnswerMeta = const VerificationMeta(
    'textAnswer',
  );
  @override
  late final GeneratedColumn<String> textAnswer = GeneratedColumn<String>(
    'text_answer',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _blankAnswersJsonMeta = const VerificationMeta(
    'blankAnswersJson',
  );
  @override
  late final GeneratedColumn<String> blankAnswersJson = GeneratedColumn<String>(
    'blank_answers_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    attemptId,
    questionId,
    selectedOptionId,
    outcome,
    timeMs,
    answeredAt,
    textAnswer,
    blankAnswersJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'attempt_answers_db_model';
  @override
  VerificationContext validateIntegrity(
    Insertable<AttemptAnswersDbModelData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('attempt_id')) {
      context.handle(
        _attemptIdMeta,
        attemptId.isAcceptableOrUnknown(data['attempt_id']!, _attemptIdMeta),
      );
    } else if (isInserting) {
      context.missing(_attemptIdMeta);
    }
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    }
    if (data.containsKey('selected_option_id')) {
      context.handle(
        _selectedOptionIdMeta,
        selectedOptionId.isAcceptableOrUnknown(
          data['selected_option_id']!,
          _selectedOptionIdMeta,
        ),
      );
    }
    if (data.containsKey('time_ms')) {
      context.handle(
        _timeMsMeta,
        timeMs.isAcceptableOrUnknown(data['time_ms']!, _timeMsMeta),
      );
    }
    if (data.containsKey('answered_at')) {
      context.handle(
        _answeredAtMeta,
        answeredAt.isAcceptableOrUnknown(data['answered_at']!, _answeredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_answeredAtMeta);
    }
    if (data.containsKey('text_answer')) {
      context.handle(
        _textAnswerMeta,
        textAnswer.isAcceptableOrUnknown(data['text_answer']!, _textAnswerMeta),
      );
    }
    if (data.containsKey('blank_answers_json')) {
      context.handle(
        _blankAnswersJsonMeta,
        blankAnswersJson.isAcceptableOrUnknown(
          data['blank_answers_json']!,
          _blankAnswersJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {attemptId, questionId},
  ];
  @override
  AttemptAnswersDbModelData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AttemptAnswersDbModelData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      attemptId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}attempt_id'],
      )!,
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      ),
      selectedOptionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_option_id'],
      ),
      outcome: $AttemptAnswersDbModelTable.$converteroutcome.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}outcome'],
        )!,
      ),
      timeMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}time_ms'],
      )!,
      answeredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}answered_at'],
      )!,
      textAnswer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}text_answer'],
      ),
      blankAnswersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}blank_answers_json'],
      ),
    );
  }

  @override
  $AttemptAnswersDbModelTable createAlias(String alias) {
    return $AttemptAnswersDbModelTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AnswerOutcome, String, String> $converteroutcome =
      const EnumNameConverter<AnswerOutcome>(AnswerOutcome.values);
}

class AttemptAnswersDbModelData extends DataClass
    implements Insertable<AttemptAnswersDbModelData> {
  final String id;
  final String attemptId;
  final String? questionId;
  final String? selectedOptionId;
  final AnswerOutcome outcome;
  final int timeMs;
  final DateTime answeredAt;
  final String? textAnswer;
  final String? blankAnswersJson;
  const AttemptAnswersDbModelData({
    required this.id,
    required this.attemptId,
    this.questionId,
    this.selectedOptionId,
    required this.outcome,
    required this.timeMs,
    required this.answeredAt,
    this.textAnswer,
    this.blankAnswersJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['attempt_id'] = Variable<String>(attemptId);
    if (!nullToAbsent || questionId != null) {
      map['question_id'] = Variable<String>(questionId);
    }
    if (!nullToAbsent || selectedOptionId != null) {
      map['selected_option_id'] = Variable<String>(selectedOptionId);
    }
    {
      map['outcome'] = Variable<String>(
        $AttemptAnswersDbModelTable.$converteroutcome.toSql(outcome),
      );
    }
    map['time_ms'] = Variable<int>(timeMs);
    map['answered_at'] = Variable<DateTime>(answeredAt);
    if (!nullToAbsent || textAnswer != null) {
      map['text_answer'] = Variable<String>(textAnswer);
    }
    if (!nullToAbsent || blankAnswersJson != null) {
      map['blank_answers_json'] = Variable<String>(blankAnswersJson);
    }
    return map;
  }

  AttemptAnswersDbModelCompanion toCompanion(bool nullToAbsent) {
    return AttemptAnswersDbModelCompanion(
      id: Value(id),
      attemptId: Value(attemptId),
      questionId: questionId == null && nullToAbsent
          ? const Value.absent()
          : Value(questionId),
      selectedOptionId: selectedOptionId == null && nullToAbsent
          ? const Value.absent()
          : Value(selectedOptionId),
      outcome: Value(outcome),
      timeMs: Value(timeMs),
      answeredAt: Value(answeredAt),
      textAnswer: textAnswer == null && nullToAbsent
          ? const Value.absent()
          : Value(textAnswer),
      blankAnswersJson: blankAnswersJson == null && nullToAbsent
          ? const Value.absent()
          : Value(blankAnswersJson),
    );
  }

  factory AttemptAnswersDbModelData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AttemptAnswersDbModelData(
      id: serializer.fromJson<String>(json['id']),
      attemptId: serializer.fromJson<String>(json['attemptId']),
      questionId: serializer.fromJson<String?>(json['questionId']),
      selectedOptionId: serializer.fromJson<String?>(json['selectedOptionId']),
      outcome: $AttemptAnswersDbModelTable.$converteroutcome.fromJson(
        serializer.fromJson<String>(json['outcome']),
      ),
      timeMs: serializer.fromJson<int>(json['timeMs']),
      answeredAt: serializer.fromJson<DateTime>(json['answeredAt']),
      textAnswer: serializer.fromJson<String?>(json['textAnswer']),
      blankAnswersJson: serializer.fromJson<String?>(json['blankAnswersJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'attemptId': serializer.toJson<String>(attemptId),
      'questionId': serializer.toJson<String?>(questionId),
      'selectedOptionId': serializer.toJson<String?>(selectedOptionId),
      'outcome': serializer.toJson<String>(
        $AttemptAnswersDbModelTable.$converteroutcome.toJson(outcome),
      ),
      'timeMs': serializer.toJson<int>(timeMs),
      'answeredAt': serializer.toJson<DateTime>(answeredAt),
      'textAnswer': serializer.toJson<String?>(textAnswer),
      'blankAnswersJson': serializer.toJson<String?>(blankAnswersJson),
    };
  }

  AttemptAnswersDbModelData copyWith({
    String? id,
    String? attemptId,
    Value<String?> questionId = const Value.absent(),
    Value<String?> selectedOptionId = const Value.absent(),
    AnswerOutcome? outcome,
    int? timeMs,
    DateTime? answeredAt,
    Value<String?> textAnswer = const Value.absent(),
    Value<String?> blankAnswersJson = const Value.absent(),
  }) => AttemptAnswersDbModelData(
    id: id ?? this.id,
    attemptId: attemptId ?? this.attemptId,
    questionId: questionId.present ? questionId.value : this.questionId,
    selectedOptionId: selectedOptionId.present
        ? selectedOptionId.value
        : this.selectedOptionId,
    outcome: outcome ?? this.outcome,
    timeMs: timeMs ?? this.timeMs,
    answeredAt: answeredAt ?? this.answeredAt,
    textAnswer: textAnswer.present ? textAnswer.value : this.textAnswer,
    blankAnswersJson: blankAnswersJson.present
        ? blankAnswersJson.value
        : this.blankAnswersJson,
  );
  AttemptAnswersDbModelData copyWithCompanion(
    AttemptAnswersDbModelCompanion data,
  ) {
    return AttemptAnswersDbModelData(
      id: data.id.present ? data.id.value : this.id,
      attemptId: data.attemptId.present ? data.attemptId.value : this.attemptId,
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      selectedOptionId: data.selectedOptionId.present
          ? data.selectedOptionId.value
          : this.selectedOptionId,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      timeMs: data.timeMs.present ? data.timeMs.value : this.timeMs,
      answeredAt: data.answeredAt.present
          ? data.answeredAt.value
          : this.answeredAt,
      textAnswer: data.textAnswer.present
          ? data.textAnswer.value
          : this.textAnswer,
      blankAnswersJson: data.blankAnswersJson.present
          ? data.blankAnswersJson.value
          : this.blankAnswersJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AttemptAnswersDbModelData(')
          ..write('id: $id, ')
          ..write('attemptId: $attemptId, ')
          ..write('questionId: $questionId, ')
          ..write('selectedOptionId: $selectedOptionId, ')
          ..write('outcome: $outcome, ')
          ..write('timeMs: $timeMs, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('textAnswer: $textAnswer, ')
          ..write('blankAnswersJson: $blankAnswersJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    attemptId,
    questionId,
    selectedOptionId,
    outcome,
    timeMs,
    answeredAt,
    textAnswer,
    blankAnswersJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AttemptAnswersDbModelData &&
          other.id == this.id &&
          other.attemptId == this.attemptId &&
          other.questionId == this.questionId &&
          other.selectedOptionId == this.selectedOptionId &&
          other.outcome == this.outcome &&
          other.timeMs == this.timeMs &&
          other.answeredAt == this.answeredAt &&
          other.textAnswer == this.textAnswer &&
          other.blankAnswersJson == this.blankAnswersJson);
}

class AttemptAnswersDbModelCompanion
    extends UpdateCompanion<AttemptAnswersDbModelData> {
  final Value<String> id;
  final Value<String> attemptId;
  final Value<String?> questionId;
  final Value<String?> selectedOptionId;
  final Value<AnswerOutcome> outcome;
  final Value<int> timeMs;
  final Value<DateTime> answeredAt;
  final Value<String?> textAnswer;
  final Value<String?> blankAnswersJson;
  final Value<int> rowid;
  const AttemptAnswersDbModelCompanion({
    this.id = const Value.absent(),
    this.attemptId = const Value.absent(),
    this.questionId = const Value.absent(),
    this.selectedOptionId = const Value.absent(),
    this.outcome = const Value.absent(),
    this.timeMs = const Value.absent(),
    this.answeredAt = const Value.absent(),
    this.textAnswer = const Value.absent(),
    this.blankAnswersJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AttemptAnswersDbModelCompanion.insert({
    this.id = const Value.absent(),
    required String attemptId,
    this.questionId = const Value.absent(),
    this.selectedOptionId = const Value.absent(),
    required AnswerOutcome outcome,
    this.timeMs = const Value.absent(),
    required DateTime answeredAt,
    this.textAnswer = const Value.absent(),
    this.blankAnswersJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : attemptId = Value(attemptId),
       outcome = Value(outcome),
       answeredAt = Value(answeredAt);
  static Insertable<AttemptAnswersDbModelData> custom({
    Expression<String>? id,
    Expression<String>? attemptId,
    Expression<String>? questionId,
    Expression<String>? selectedOptionId,
    Expression<String>? outcome,
    Expression<int>? timeMs,
    Expression<DateTime>? answeredAt,
    Expression<String>? textAnswer,
    Expression<String>? blankAnswersJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (attemptId != null) 'attempt_id': attemptId,
      if (questionId != null) 'question_id': questionId,
      if (selectedOptionId != null) 'selected_option_id': selectedOptionId,
      if (outcome != null) 'outcome': outcome,
      if (timeMs != null) 'time_ms': timeMs,
      if (answeredAt != null) 'answered_at': answeredAt,
      if (textAnswer != null) 'text_answer': textAnswer,
      if (blankAnswersJson != null) 'blank_answers_json': blankAnswersJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AttemptAnswersDbModelCompanion copyWith({
    Value<String>? id,
    Value<String>? attemptId,
    Value<String?>? questionId,
    Value<String?>? selectedOptionId,
    Value<AnswerOutcome>? outcome,
    Value<int>? timeMs,
    Value<DateTime>? answeredAt,
    Value<String?>? textAnswer,
    Value<String?>? blankAnswersJson,
    Value<int>? rowid,
  }) {
    return AttemptAnswersDbModelCompanion(
      id: id ?? this.id,
      attemptId: attemptId ?? this.attemptId,
      questionId: questionId ?? this.questionId,
      selectedOptionId: selectedOptionId ?? this.selectedOptionId,
      outcome: outcome ?? this.outcome,
      timeMs: timeMs ?? this.timeMs,
      answeredAt: answeredAt ?? this.answeredAt,
      textAnswer: textAnswer ?? this.textAnswer,
      blankAnswersJson: blankAnswersJson ?? this.blankAnswersJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (attemptId.present) {
      map['attempt_id'] = Variable<String>(attemptId.value);
    }
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (selectedOptionId.present) {
      map['selected_option_id'] = Variable<String>(selectedOptionId.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(
        $AttemptAnswersDbModelTable.$converteroutcome.toSql(outcome.value),
      );
    }
    if (timeMs.present) {
      map['time_ms'] = Variable<int>(timeMs.value);
    }
    if (answeredAt.present) {
      map['answered_at'] = Variable<DateTime>(answeredAt.value);
    }
    if (textAnswer.present) {
      map['text_answer'] = Variable<String>(textAnswer.value);
    }
    if (blankAnswersJson.present) {
      map['blank_answers_json'] = Variable<String>(blankAnswersJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AttemptAnswersDbModelCompanion(')
          ..write('id: $id, ')
          ..write('attemptId: $attemptId, ')
          ..write('questionId: $questionId, ')
          ..write('selectedOptionId: $selectedOptionId, ')
          ..write('outcome: $outcome, ')
          ..write('timeMs: $timeMs, ')
          ..write('answeredAt: $answeredAt, ')
          ..write('textAnswer: $textAnswer, ')
          ..write('blankAnswersJson: $blankAnswersJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $QuestionSrsDbModelTable extends QuestionSrsDbModel
    with TableInfo<$QuestionSrsDbModelTable, QuestionSrsDbModelData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QuestionSrsDbModelTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _questionIdMeta = const VerificationMeta(
    'questionId',
  );
  @override
  late final GeneratedColumn<String> questionId = GeneratedColumn<String>(
    'question_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES questions_db_model (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<SrsCardState, int> state =
      GeneratedColumn<int>(
        'state',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<SrsCardState>($QuestionSrsDbModelTable.$converterstate);
  static const VerificationMeta _repetitionsMeta = const VerificationMeta(
    'repetitions',
  );
  @override
  late final GeneratedColumn<int> repetitions = GeneratedColumn<int>(
    'repetitions',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _intervalMinutesMeta = const VerificationMeta(
    'intervalMinutes',
  );
  @override
  late final GeneratedColumn<int> intervalMinutes = GeneratedColumn<int>(
    'interval_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _easeFactorMeta = const VerificationMeta(
    'easeFactor',
  );
  @override
  late final GeneratedColumn<double> easeFactor = GeneratedColumn<double>(
    'ease_factor',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(2.5),
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _dueAtMeta = const VerificationMeta('dueAt');
  @override
  late final GeneratedColumn<DateTime> dueAt = GeneratedColumn<DateTime>(
    'due_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastReviewedAtMeta = const VerificationMeta(
    'lastReviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastReviewedAt =
      GeneratedColumn<DateTime>(
        'last_reviewed_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    questionId,
    state,
    repetitions,
    intervalMinutes,
    easeFactor,
    lapses,
    dueAt,
    lastReviewedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'question_srs';
  @override
  VerificationContext validateIntegrity(
    Insertable<QuestionSrsDbModelData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('question_id')) {
      context.handle(
        _questionIdMeta,
        questionId.isAcceptableOrUnknown(data['question_id']!, _questionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_questionIdMeta);
    }
    if (data.containsKey('repetitions')) {
      context.handle(
        _repetitionsMeta,
        repetitions.isAcceptableOrUnknown(
          data['repetitions']!,
          _repetitionsMeta,
        ),
      );
    }
    if (data.containsKey('interval_minutes')) {
      context.handle(
        _intervalMinutesMeta,
        intervalMinutes.isAcceptableOrUnknown(
          data['interval_minutes']!,
          _intervalMinutesMeta,
        ),
      );
    }
    if (data.containsKey('ease_factor')) {
      context.handle(
        _easeFactorMeta,
        easeFactor.isAcceptableOrUnknown(data['ease_factor']!, _easeFactorMeta),
      );
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    }
    if (data.containsKey('due_at')) {
      context.handle(
        _dueAtMeta,
        dueAt.isAcceptableOrUnknown(data['due_at']!, _dueAtMeta),
      );
    } else if (isInserting) {
      context.missing(_dueAtMeta);
    }
    if (data.containsKey('last_reviewed_at')) {
      context.handle(
        _lastReviewedAtMeta,
        lastReviewedAt.isAcceptableOrUnknown(
          data['last_reviewed_at']!,
          _lastReviewedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {questionId};
  @override
  QuestionSrsDbModelData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QuestionSrsDbModelData(
      questionId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}question_id'],
      )!,
      state: $QuestionSrsDbModelTable.$converterstate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}state'],
        )!,
      ),
      repetitions: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}repetitions'],
      )!,
      intervalMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_minutes'],
      )!,
      easeFactor: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ease_factor'],
      )!,
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
      dueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_at'],
      )!,
      lastReviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_reviewed_at'],
      ),
    );
  }

  @override
  $QuestionSrsDbModelTable createAlias(String alias) {
    return $QuestionSrsDbModelTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SrsCardState, int, int> $converterstate =
      const EnumIndexConverter<SrsCardState>(SrsCardState.values);
}

class QuestionSrsDbModelData extends DataClass
    implements Insertable<QuestionSrsDbModelData> {
  final String questionId;
  final SrsCardState state;
  final int repetitions;

  /// Current scheduled interval in minutes (supports <1d learning steps and
  /// multi-day intervals in a single column).
  final int intervalMinutes;
  final double easeFactor;
  final int lapses;
  final DateTime dueAt;
  final DateTime? lastReviewedAt;
  const QuestionSrsDbModelData({
    required this.questionId,
    required this.state,
    required this.repetitions,
    required this.intervalMinutes,
    required this.easeFactor,
    required this.lapses,
    required this.dueAt,
    this.lastReviewedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['question_id'] = Variable<String>(questionId);
    {
      map['state'] = Variable<int>(
        $QuestionSrsDbModelTable.$converterstate.toSql(state),
      );
    }
    map['repetitions'] = Variable<int>(repetitions);
    map['interval_minutes'] = Variable<int>(intervalMinutes);
    map['ease_factor'] = Variable<double>(easeFactor);
    map['lapses'] = Variable<int>(lapses);
    map['due_at'] = Variable<DateTime>(dueAt);
    if (!nullToAbsent || lastReviewedAt != null) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt);
    }
    return map;
  }

  QuestionSrsDbModelCompanion toCompanion(bool nullToAbsent) {
    return QuestionSrsDbModelCompanion(
      questionId: Value(questionId),
      state: Value(state),
      repetitions: Value(repetitions),
      intervalMinutes: Value(intervalMinutes),
      easeFactor: Value(easeFactor),
      lapses: Value(lapses),
      dueAt: Value(dueAt),
      lastReviewedAt: lastReviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewedAt),
    );
  }

  factory QuestionSrsDbModelData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QuestionSrsDbModelData(
      questionId: serializer.fromJson<String>(json['questionId']),
      state: $QuestionSrsDbModelTable.$converterstate.fromJson(
        serializer.fromJson<int>(json['state']),
      ),
      repetitions: serializer.fromJson<int>(json['repetitions']),
      intervalMinutes: serializer.fromJson<int>(json['intervalMinutes']),
      easeFactor: serializer.fromJson<double>(json['easeFactor']),
      lapses: serializer.fromJson<int>(json['lapses']),
      dueAt: serializer.fromJson<DateTime>(json['dueAt']),
      lastReviewedAt: serializer.fromJson<DateTime?>(json['lastReviewedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'questionId': serializer.toJson<String>(questionId),
      'state': serializer.toJson<int>(
        $QuestionSrsDbModelTable.$converterstate.toJson(state),
      ),
      'repetitions': serializer.toJson<int>(repetitions),
      'intervalMinutes': serializer.toJson<int>(intervalMinutes),
      'easeFactor': serializer.toJson<double>(easeFactor),
      'lapses': serializer.toJson<int>(lapses),
      'dueAt': serializer.toJson<DateTime>(dueAt),
      'lastReviewedAt': serializer.toJson<DateTime?>(lastReviewedAt),
    };
  }

  QuestionSrsDbModelData copyWith({
    String? questionId,
    SrsCardState? state,
    int? repetitions,
    int? intervalMinutes,
    double? easeFactor,
    int? lapses,
    DateTime? dueAt,
    Value<DateTime?> lastReviewedAt = const Value.absent(),
  }) => QuestionSrsDbModelData(
    questionId: questionId ?? this.questionId,
    state: state ?? this.state,
    repetitions: repetitions ?? this.repetitions,
    intervalMinutes: intervalMinutes ?? this.intervalMinutes,
    easeFactor: easeFactor ?? this.easeFactor,
    lapses: lapses ?? this.lapses,
    dueAt: dueAt ?? this.dueAt,
    lastReviewedAt: lastReviewedAt.present
        ? lastReviewedAt.value
        : this.lastReviewedAt,
  );
  QuestionSrsDbModelData copyWithCompanion(QuestionSrsDbModelCompanion data) {
    return QuestionSrsDbModelData(
      questionId: data.questionId.present
          ? data.questionId.value
          : this.questionId,
      state: data.state.present ? data.state.value : this.state,
      repetitions: data.repetitions.present
          ? data.repetitions.value
          : this.repetitions,
      intervalMinutes: data.intervalMinutes.present
          ? data.intervalMinutes.value
          : this.intervalMinutes,
      easeFactor: data.easeFactor.present
          ? data.easeFactor.value
          : this.easeFactor,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QuestionSrsDbModelData(')
          ..write('questionId: $questionId, ')
          ..write('state: $state, ')
          ..write('repetitions: $repetitions, ')
          ..write('intervalMinutes: $intervalMinutes, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('lapses: $lapses, ')
          ..write('dueAt: $dueAt, ')
          ..write('lastReviewedAt: $lastReviewedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    questionId,
    state,
    repetitions,
    intervalMinutes,
    easeFactor,
    lapses,
    dueAt,
    lastReviewedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QuestionSrsDbModelData &&
          other.questionId == this.questionId &&
          other.state == this.state &&
          other.repetitions == this.repetitions &&
          other.intervalMinutes == this.intervalMinutes &&
          other.easeFactor == this.easeFactor &&
          other.lapses == this.lapses &&
          other.dueAt == this.dueAt &&
          other.lastReviewedAt == this.lastReviewedAt);
}

class QuestionSrsDbModelCompanion
    extends UpdateCompanion<QuestionSrsDbModelData> {
  final Value<String> questionId;
  final Value<SrsCardState> state;
  final Value<int> repetitions;
  final Value<int> intervalMinutes;
  final Value<double> easeFactor;
  final Value<int> lapses;
  final Value<DateTime> dueAt;
  final Value<DateTime?> lastReviewedAt;
  final Value<int> rowid;
  const QuestionSrsDbModelCompanion({
    this.questionId = const Value.absent(),
    this.state = const Value.absent(),
    this.repetitions = const Value.absent(),
    this.intervalMinutes = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.lapses = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  QuestionSrsDbModelCompanion.insert({
    required String questionId,
    required SrsCardState state,
    this.repetitions = const Value.absent(),
    this.intervalMinutes = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.lapses = const Value.absent(),
    required DateTime dueAt,
    this.lastReviewedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : questionId = Value(questionId),
       state = Value(state),
       dueAt = Value(dueAt);
  static Insertable<QuestionSrsDbModelData> custom({
    Expression<String>? questionId,
    Expression<int>? state,
    Expression<int>? repetitions,
    Expression<int>? intervalMinutes,
    Expression<double>? easeFactor,
    Expression<int>? lapses,
    Expression<DateTime>? dueAt,
    Expression<DateTime>? lastReviewedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (questionId != null) 'question_id': questionId,
      if (state != null) 'state': state,
      if (repetitions != null) 'repetitions': repetitions,
      if (intervalMinutes != null) 'interval_minutes': intervalMinutes,
      if (easeFactor != null) 'ease_factor': easeFactor,
      if (lapses != null) 'lapses': lapses,
      if (dueAt != null) 'due_at': dueAt,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  QuestionSrsDbModelCompanion copyWith({
    Value<String>? questionId,
    Value<SrsCardState>? state,
    Value<int>? repetitions,
    Value<int>? intervalMinutes,
    Value<double>? easeFactor,
    Value<int>? lapses,
    Value<DateTime>? dueAt,
    Value<DateTime?>? lastReviewedAt,
    Value<int>? rowid,
  }) {
    return QuestionSrsDbModelCompanion(
      questionId: questionId ?? this.questionId,
      state: state ?? this.state,
      repetitions: repetitions ?? this.repetitions,
      intervalMinutes: intervalMinutes ?? this.intervalMinutes,
      easeFactor: easeFactor ?? this.easeFactor,
      lapses: lapses ?? this.lapses,
      dueAt: dueAt ?? this.dueAt,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (questionId.present) {
      map['question_id'] = Variable<String>(questionId.value);
    }
    if (state.present) {
      map['state'] = Variable<int>(
        $QuestionSrsDbModelTable.$converterstate.toSql(state.value),
      );
    }
    if (repetitions.present) {
      map['repetitions'] = Variable<int>(repetitions.value);
    }
    if (intervalMinutes.present) {
      map['interval_minutes'] = Variable<int>(intervalMinutes.value);
    }
    if (easeFactor.present) {
      map['ease_factor'] = Variable<double>(easeFactor.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (dueAt.present) {
      map['due_at'] = Variable<DateTime>(dueAt.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<DateTime>(lastReviewedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QuestionSrsDbModelCompanion(')
          ..write('questionId: $questionId, ')
          ..write('state: $state, ')
          ..write('repetitions: $repetitions, ')
          ..write('intervalMinutes: $intervalMinutes, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('lapses: $lapses, ')
          ..write('dueAt: $dueAt, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DeckSourceDocumentsDbModelTable extends DeckSourceDocumentsDbModel
    with
        TableInfo<
          $DeckSourceDocumentsDbModelTable,
          DeckSourceDocumentsDbModelData
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DeckSourceDocumentsDbModelTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  @override
  late final GeneratedColumn<String> deckId = GeneratedColumn<String>(
    'deck_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES decks_db_model (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _docIdMeta = const VerificationMeta('docId');
  @override
  late final GeneratedColumn<String> docId = GeneratedColumn<String>(
    'doc_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES scanned_documents_db_model (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [deckId, docId, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'deck_source_documents_db_model';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeckSourceDocumentsDbModelData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('deck_id')) {
      context.handle(
        _deckIdMeta,
        deckId.isAcceptableOrUnknown(data['deck_id']!, _deckIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deckIdMeta);
    }
    if (data.containsKey('doc_id')) {
      context.handle(
        _docIdMeta,
        docId.isAcceptableOrUnknown(data['doc_id']!, _docIdMeta),
      );
    } else if (isInserting) {
      context.missing(_docIdMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {deckId, docId};
  @override
  DeckSourceDocumentsDbModelData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeckSourceDocumentsDbModelData(
      deckId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deck_id'],
      )!,
      docId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}doc_id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $DeckSourceDocumentsDbModelTable createAlias(String alias) {
    return $DeckSourceDocumentsDbModelTable(attachedDatabase, alias);
  }
}

class DeckSourceDocumentsDbModelData extends DataClass
    implements Insertable<DeckSourceDocumentsDbModelData> {
  final String deckId;
  final String docId;
  final DateTime createdAt;
  const DeckSourceDocumentsDbModelData({
    required this.deckId,
    required this.docId,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['deck_id'] = Variable<String>(deckId);
    map['doc_id'] = Variable<String>(docId);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  DeckSourceDocumentsDbModelCompanion toCompanion(bool nullToAbsent) {
    return DeckSourceDocumentsDbModelCompanion(
      deckId: Value(deckId),
      docId: Value(docId),
      createdAt: Value(createdAt),
    );
  }

  factory DeckSourceDocumentsDbModelData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeckSourceDocumentsDbModelData(
      deckId: serializer.fromJson<String>(json['deckId']),
      docId: serializer.fromJson<String>(json['docId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'deckId': serializer.toJson<String>(deckId),
      'docId': serializer.toJson<String>(docId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  DeckSourceDocumentsDbModelData copyWith({
    String? deckId,
    String? docId,
    DateTime? createdAt,
  }) => DeckSourceDocumentsDbModelData(
    deckId: deckId ?? this.deckId,
    docId: docId ?? this.docId,
    createdAt: createdAt ?? this.createdAt,
  );
  DeckSourceDocumentsDbModelData copyWithCompanion(
    DeckSourceDocumentsDbModelCompanion data,
  ) {
    return DeckSourceDocumentsDbModelData(
      deckId: data.deckId.present ? data.deckId.value : this.deckId,
      docId: data.docId.present ? data.docId.value : this.docId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeckSourceDocumentsDbModelData(')
          ..write('deckId: $deckId, ')
          ..write('docId: $docId, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(deckId, docId, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeckSourceDocumentsDbModelData &&
          other.deckId == this.deckId &&
          other.docId == this.docId &&
          other.createdAt == this.createdAt);
}

class DeckSourceDocumentsDbModelCompanion
    extends UpdateCompanion<DeckSourceDocumentsDbModelData> {
  final Value<String> deckId;
  final Value<String> docId;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const DeckSourceDocumentsDbModelCompanion({
    this.deckId = const Value.absent(),
    this.docId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DeckSourceDocumentsDbModelCompanion.insert({
    required String deckId,
    required String docId,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : deckId = Value(deckId),
       docId = Value(docId);
  static Insertable<DeckSourceDocumentsDbModelData> custom({
    Expression<String>? deckId,
    Expression<String>? docId,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (deckId != null) 'deck_id': deckId,
      if (docId != null) 'doc_id': docId,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DeckSourceDocumentsDbModelCompanion copyWith({
    Value<String>? deckId,
    Value<String>? docId,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return DeckSourceDocumentsDbModelCompanion(
      deckId: deckId ?? this.deckId,
      docId: docId ?? this.docId,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (deckId.present) {
      map['deck_id'] = Variable<String>(deckId.value);
    }
    if (docId.present) {
      map['doc_id'] = Variable<String>(docId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DeckSourceDocumentsDbModelCompanion(')
          ..write('deckId: $deckId, ')
          ..write('docId: $docId, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class ScannedDocumentGroupCountData extends DataClass {
  final String id;
  final int? docCount;
  const ScannedDocumentGroupCountData({required this.id, this.docCount});
  factory ScannedDocumentGroupCountData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ScannedDocumentGroupCountData(
      id: serializer.fromJson<String>(json['id']),
      docCount: serializer.fromJson<int?>(json['docCount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'docCount': serializer.toJson<int?>(docCount),
    };
  }

  ScannedDocumentGroupCountData copyWith({
    String? id,
    Value<int?> docCount = const Value.absent(),
  }) => ScannedDocumentGroupCountData(
    id: id ?? this.id,
    docCount: docCount.present ? docCount.value : this.docCount,
  );
  @override
  String toString() {
    return (StringBuffer('ScannedDocumentGroupCountData(')
          ..write('id: $id, ')
          ..write('docCount: $docCount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, docCount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ScannedDocumentGroupCountData &&
          other.id == this.id &&
          other.docCount == this.docCount);
}

class $ScannedDocumentGroupCountView
    extends
        ViewInfo<$ScannedDocumentGroupCountView, ScannedDocumentGroupCountData>
    implements HasResultSet {
  final String? _alias;
  @override
  final _$AppDatabase attachedDatabase;
  $ScannedDocumentGroupCountView(this.attachedDatabase, [this._alias]);
  $ScannedDocumentGroupsDbModelTable get groups =>
      attachedDatabase.scannedDocumentGroupsDbModel.createAlias('t0');
  $ScannedDocumentsDbModelTable get scannedDocuments =>
      attachedDatabase.scannedDocumentsDbModel.createAlias('t1');
  @override
  List<GeneratedColumn> get $columns => [id, docCount];
  @override
  String get aliasedName => _alias ?? entityName;
  @override
  String get entityName => 'scanned_document_group_count';
  @override
  Map<SqlDialect, String>? get createViewStatements => null;
  @override
  $ScannedDocumentGroupCountView get asDslTable => this;
  @override
  ScannedDocumentGroupCountData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ScannedDocumentGroupCountData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      docCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}doc_count'],
      ),
    );
  }

  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    generatedAs: GeneratedAs(groups.id, false),
    type: DriftSqlType.string,
  );
  late final GeneratedColumn<int> docCount = GeneratedColumn<int>(
    'doc_count',
    aliasedName,
    true,
    generatedAs: GeneratedAs(BaseAggregate(scannedDocuments.id).count(), false),
    type: DriftSqlType.int,
  );
  @override
  $ScannedDocumentGroupCountView createAlias(String alias) {
    return $ScannedDocumentGroupCountView(attachedDatabase, alias);
  }

  @override
  Query? get query =>
      (attachedDatabase.selectOnly(groups)..addColumns($columns)).join([
        leftOuterJoin(
          scannedDocuments,
          scannedDocuments.groupId.equalsExp(groups.id),
        ),
      ])..groupBy([groups.id]);
  @override
  Set<String> get readTables => const {
    'scanned_document_groups_db_model',
    'scanned_documents_db_model',
    'folders_db_model',
  };
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $FoldersDbModelTable foldersDbModel = $FoldersDbModelTable(this);
  late final $ScannedDocumentGroupsDbModelTable scannedDocumentGroupsDbModel =
      $ScannedDocumentGroupsDbModelTable(this);
  late final $ScannedDocumentsDbModelTable scannedDocumentsDbModel =
      $ScannedDocumentsDbModelTable(this);
  late final $ScannedDocumentTranscriptionsDbModelTable
  scannedDocumentTranscriptionsDbModel =
      $ScannedDocumentTranscriptionsDbModelTable(this);
  late final $JobsDbModelTable jobsDbModel = $JobsDbModelTable(this);
  late final $QuizCategoriesDbModelTable quizCategoriesDbModel =
      $QuizCategoriesDbModelTable(this);
  late final $QuestionsDbModelTable questionsDbModel = $QuestionsDbModelTable(
    this,
  );
  late final $QuestionOptionsDbModelTable questionOptionsDbModel =
      $QuestionOptionsDbModelTable(this);
  late final $DecksDbModelTable decksDbModel = $DecksDbModelTable(this);
  late final $DeckCoversDbModelTable deckCoversDbModel =
      $DeckCoversDbModelTable(this);
  late final $DeckQuestionsDbModelTable deckQuestionsDbModel =
      $DeckQuestionsDbModelTable(this);
  late final $AttemptsDbModelTable attemptsDbModel = $AttemptsDbModelTable(
    this,
  );
  late final $AttemptAnswersDbModelTable attemptAnswersDbModel =
      $AttemptAnswersDbModelTable(this);
  late final $QuestionSrsDbModelTable questionSrsDbModel =
      $QuestionSrsDbModelTable(this);
  late final $DeckSourceDocumentsDbModelTable deckSourceDocumentsDbModel =
      $DeckSourceDocumentsDbModelTable(this);
  late final $ScannedDocumentGroupCountView scannedDocumentGroupCount =
      $ScannedDocumentGroupCountView(this);
  late final Index jobsRunnableIdx = Index(
    'jobs_runnable_idx',
    'CREATE INDEX jobs_runnable_idx ON jobs_db_model (status, run_after, created_at)',
  );
  late final Index jobsTypeStatusIdx = Index(
    'jobs_type_status_idx',
    'CREATE INDEX jobs_type_status_idx ON jobs_db_model (type, status, created_at)',
  );
  late final Index questionsCategoryIdx = Index(
    'questions_category_idx',
    'CREATE INDEX questions_category_idx ON questions_db_model (category_id)',
  );
  late final Index questionsSourceDocIdx = Index(
    'questions_source_doc_idx',
    'CREATE INDEX questions_source_doc_idx ON questions_db_model (source_doc_id)',
  );
  late final Index deckQuestionsQuestionIdx = Index(
    'deck_questions_question_idx',
    'CREATE INDEX deck_questions_question_idx ON deck_questions_db_model (question_id)',
  );
  late final Index attemptsStartedAtIdx = Index(
    'attempts_started_at_idx',
    'CREATE INDEX attempts_started_at_idx ON attempts_db_model (started_at)',
  );
  late final Index attemptsDeckIdx = Index(
    'attempts_deck_idx',
    'CREATE INDEX attempts_deck_idx ON attempts_db_model (deck_id)',
  );
  late final Index attemptAnswersQuestionIdx = Index(
    'attempt_answers_question_idx',
    'CREATE INDEX attempt_answers_question_idx ON attempt_answers_db_model (question_id)',
  );
  late final ScannedDocumentGroupsDao scannedDocumentGroupsDao =
      ScannedDocumentGroupsDao(this as AppDatabase);
  late final ScannedDocumentDao scannedDocumentDao = ScannedDocumentDao(
    this as AppDatabase,
  );
  late final ScannedDocumentTranscriptionDao scannedDocumentTranscriptionDao =
      ScannedDocumentTranscriptionDao(this as AppDatabase);
  late final JobDao jobDao = JobDao(this as AppDatabase);
  late final QuizCategoryDao quizCategoryDao = QuizCategoryDao(
    this as AppDatabase,
  );
  late final QuestionDao questionDao = QuestionDao(this as AppDatabase);
  late final DeckDao deckDao = DeckDao(this as AppDatabase);
  late final QuizAttemptDao quizAttemptDao = QuizAttemptDao(
    this as AppDatabase,
  );
  late final QuizActivityDao quizActivityDao = QuizActivityDao(
    this as AppDatabase,
  );
  late final QuestionSrsDao questionSrsDao = QuestionSrsDao(
    this as AppDatabase,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    foldersDbModel,
    scannedDocumentGroupsDbModel,
    scannedDocumentsDbModel,
    scannedDocumentTranscriptionsDbModel,
    jobsDbModel,
    quizCategoriesDbModel,
    questionsDbModel,
    questionOptionsDbModel,
    decksDbModel,
    deckCoversDbModel,
    deckQuestionsDbModel,
    attemptsDbModel,
    attemptAnswersDbModel,
    questionSrsDbModel,
    deckSourceDocumentsDbModel,
    scannedDocumentGroupCount,
    jobsRunnableIdx,
    jobsTypeStatusIdx,
    questionsCategoryIdx,
    questionsSourceDocIdx,
    deckQuestionsQuestionIdx,
    attemptsStartedAtIdx,
    attemptsDeckIdx,
    attemptAnswersQuestionIdx,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'folders_db_model',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('folders_db_model', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'folders_db_model',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate(
          'scanned_document_groups_db_model',
          kind: UpdateKind.update,
        ),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'scanned_document_groups_db_model',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('scanned_documents_db_model', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'scanned_documents_db_model',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate(
          'scanned_document_transcriptions_db_model',
          kind: UpdateKind.delete,
        ),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'quiz_categories_db_model',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('questions_db_model', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'scanned_documents_db_model',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('questions_db_model', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'questions_db_model',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('question_options_db_model', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'decks_db_model',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('deck_covers_db_model', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'decks_db_model',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('deck_questions_db_model', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'questions_db_model',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('deck_questions_db_model', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'decks_db_model',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('attempts_db_model', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'attempts_db_model',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('attempt_answers_db_model', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'questions_db_model',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('attempt_answers_db_model', kind: UpdateKind.update),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'question_options_db_model',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('attempt_answers_db_model', kind: UpdateKind.update),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'questions_db_model',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('question_srs', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'decks_db_model',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('deck_source_documents_db_model', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'scanned_documents_db_model',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('deck_source_documents_db_model', kind: UpdateKind.delete),
      ],
    ),
  ]);
}

typedef $$FoldersDbModelTableCreateCompanionBuilder =
    FoldersDbModelCompanion Function({
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> id,
      required String name,
      Value<String?> parentId,
      Value<int> rowid,
    });
typedef $$FoldersDbModelTableUpdateCompanionBuilder =
    FoldersDbModelCompanion Function({
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> id,
      Value<String> name,
      Value<String?> parentId,
      Value<int> rowid,
    });

final class $$FoldersDbModelTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $FoldersDbModelTable,
          FoldersDbModelData
        > {
  $$FoldersDbModelTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FoldersDbModelTable _parentIdTable(_$AppDatabase db) => db
      .foldersDbModel
      .createAlias('folders_db_model__parent_id__folders_db_model__id');

  $$FoldersDbModelTableProcessedTableManager? get parentId {
    final $_column = $_itemColumn<String>('parent_id');
    if ($_column == null) return null;
    final manager = $$FoldersDbModelTableTableManager(
      $_db,
      $_db.foldersDbModel,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $ScannedDocumentGroupsDbModelTable,
    List<ScannedDocumentGroupsDbModelData>
  >
  _scannedDocumentGroupsDbModelRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.scannedDocumentGroupsDbModel,
        aliasName:
            'folders_db_model__id__scanned_document_groups_db_model__folder_id',
      );

  $$ScannedDocumentGroupsDbModelTableProcessedTableManager
  get scannedDocumentGroupsDbModelRefs {
    final manager = $$ScannedDocumentGroupsDbModelTableTableManager(
      $_db,
      $_db.scannedDocumentGroupsDbModel,
    ).filter((f) => f.folderId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _scannedDocumentGroupsDbModelRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FoldersDbModelTableFilterComposer
    extends Composer<_$AppDatabase, $FoldersDbModelTable> {
  $$FoldersDbModelTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  $$FoldersDbModelTableFilterComposer get parentId {
    final $$FoldersDbModelTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.foldersDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoldersDbModelTableFilterComposer(
            $db: $db,
            $table: $db.foldersDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> scannedDocumentGroupsDbModelRefs(
    Expression<bool> Function(
      $$ScannedDocumentGroupsDbModelTableFilterComposer f,
    )
    f,
  ) {
    final $$ScannedDocumentGroupsDbModelTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.scannedDocumentGroupsDbModel,
          getReferencedColumn: (t) => t.folderId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScannedDocumentGroupsDbModelTableFilterComposer(
                $db: $db,
                $table: $db.scannedDocumentGroupsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$FoldersDbModelTableOrderingComposer
    extends Composer<_$AppDatabase, $FoldersDbModelTable> {
  $$FoldersDbModelTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  $$FoldersDbModelTableOrderingComposer get parentId {
    final $$FoldersDbModelTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.foldersDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoldersDbModelTableOrderingComposer(
            $db: $db,
            $table: $db.foldersDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoldersDbModelTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoldersDbModelTable> {
  $$FoldersDbModelTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  $$FoldersDbModelTableAnnotationComposer get parentId {
    final $$FoldersDbModelTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentId,
      referencedTable: $db.foldersDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoldersDbModelTableAnnotationComposer(
            $db: $db,
            $table: $db.foldersDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> scannedDocumentGroupsDbModelRefs<T extends Object>(
    Expression<T> Function(
      $$ScannedDocumentGroupsDbModelTableAnnotationComposer a,
    )
    f,
  ) {
    final $$ScannedDocumentGroupsDbModelTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.scannedDocumentGroupsDbModel,
          getReferencedColumn: (t) => t.folderId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScannedDocumentGroupsDbModelTableAnnotationComposer(
                $db: $db,
                $table: $db.scannedDocumentGroupsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$FoldersDbModelTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoldersDbModelTable,
          FoldersDbModelData,
          $$FoldersDbModelTableFilterComposer,
          $$FoldersDbModelTableOrderingComposer,
          $$FoldersDbModelTableAnnotationComposer,
          $$FoldersDbModelTableCreateCompanionBuilder,
          $$FoldersDbModelTableUpdateCompanionBuilder,
          (FoldersDbModelData, $$FoldersDbModelTableReferences),
          FoldersDbModelData,
          PrefetchHooks Function({
            bool parentId,
            bool scannedDocumentGroupsDbModelRefs,
          })
        > {
  $$FoldersDbModelTableTableManager(
    _$AppDatabase db,
    $FoldersDbModelTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoldersDbModelTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoldersDbModelTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoldersDbModelTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> parentId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoldersDbModelCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                name: name,
                parentId: parentId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String name,
                Value<String?> parentId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FoldersDbModelCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                name: name,
                parentId: parentId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoldersDbModelTable, FoldersDbModelData>(table),
                  $$FoldersDbModelTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({parentId = false, scannedDocumentGroupsDbModelRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (scannedDocumentGroupsDbModelRefs)
                      db.scannedDocumentGroupsDbModel,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (parentId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.parentId,
                            referencedTable: $$FoldersDbModelTableReferences
                                ._parentIdTable(db),
                            referencedColumn: $$FoldersDbModelTableReferences
                                ._parentIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (scannedDocumentGroupsDbModelRefs)
                        await $_getPrefetchedDataByColumns<
                          FoldersDbModelData,
                          $FoldersDbModelTable,
                          ScannedDocumentGroupsDbModelData,
                          $ScannedDocumentGroupsDbModelTable
                        >(
                          currentTable: table,
                          referencedTable: $$FoldersDbModelTableReferences
                              ._scannedDocumentGroupsDbModelRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FoldersDbModelTableReferences(
                                db,
                                table,
                                p0,
                              ).scannedDocumentGroupsDbModelRefs,
                          currentColumn: 'id',
                          referencedColumn: 'folder_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FoldersDbModelTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoldersDbModelTable,
      FoldersDbModelData,
      $$FoldersDbModelTableFilterComposer,
      $$FoldersDbModelTableOrderingComposer,
      $$FoldersDbModelTableAnnotationComposer,
      $$FoldersDbModelTableCreateCompanionBuilder,
      $$FoldersDbModelTableUpdateCompanionBuilder,
      (FoldersDbModelData, $$FoldersDbModelTableReferences),
      FoldersDbModelData,
      PrefetchHooks Function({
        bool parentId,
        bool scannedDocumentGroupsDbModelRefs,
      })
    >;
typedef $$ScannedDocumentGroupsDbModelTableCreateCompanionBuilder =
    ScannedDocumentGroupsDbModelCompanion Function({
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> id,
      required String name,
      Value<String?> folderId,
      Value<int> rowid,
    });
typedef $$ScannedDocumentGroupsDbModelTableUpdateCompanionBuilder =
    ScannedDocumentGroupsDbModelCompanion Function({
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> id,
      Value<String> name,
      Value<String?> folderId,
      Value<int> rowid,
    });

final class $$ScannedDocumentGroupsDbModelTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ScannedDocumentGroupsDbModelTable,
          ScannedDocumentGroupsDbModelData
        > {
  $$ScannedDocumentGroupsDbModelTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FoldersDbModelTable _folderIdTable(_$AppDatabase db) =>
      db.foldersDbModel.createAlias(
        'scanned_document_groups_db_model__folder_id__folders_db_model__id',
      );

  $$FoldersDbModelTableProcessedTableManager? get folderId {
    final $_column = $_itemColumn<String>('folder_id');
    if ($_column == null) return null;
    final manager = $$FoldersDbModelTableTableManager(
      $_db,
      $_db.foldersDbModel,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_folderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $ScannedDocumentsDbModelTable,
    List<ScannedDocumentsDbModelData>
  >
  _scannedDocumentsDbModelRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.scannedDocumentsDbModel,
        aliasName: 'scanned_document_groups_db_model__id__scanned_documents_db_model__group_id',
      );

  $$ScannedDocumentsDbModelTableProcessedTableManager
  get scannedDocumentsDbModelRefs {
    final manager = $$ScannedDocumentsDbModelTableTableManager(
      $_db,
      $_db.scannedDocumentsDbModel,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _scannedDocumentsDbModelRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ScannedDocumentGroupsDbModelTableFilterComposer
    extends Composer<_$AppDatabase, $ScannedDocumentGroupsDbModelTable> {
  $$ScannedDocumentGroupsDbModelTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  $$FoldersDbModelTableFilterComposer get folderId {
    final $$FoldersDbModelTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.foldersDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoldersDbModelTableFilterComposer(
            $db: $db,
            $table: $db.foldersDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> scannedDocumentsDbModelRefs(
    Expression<bool> Function($$ScannedDocumentsDbModelTableFilterComposer f) f,
  ) {
    final $$ScannedDocumentsDbModelTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.scannedDocumentsDbModel,
          getReferencedColumn: (t) => t.groupId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScannedDocumentsDbModelTableFilterComposer(
                $db: $db,
                $table: $db.scannedDocumentsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ScannedDocumentGroupsDbModelTableOrderingComposer
    extends Composer<_$AppDatabase, $ScannedDocumentGroupsDbModelTable> {
  $$ScannedDocumentGroupsDbModelTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  $$FoldersDbModelTableOrderingComposer get folderId {
    final $$FoldersDbModelTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.foldersDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoldersDbModelTableOrderingComposer(
            $db: $db,
            $table: $db.foldersDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ScannedDocumentGroupsDbModelTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScannedDocumentGroupsDbModelTable> {
  $$ScannedDocumentGroupsDbModelTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  $$FoldersDbModelTableAnnotationComposer get folderId {
    final $$FoldersDbModelTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.folderId,
      referencedTable: $db.foldersDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoldersDbModelTableAnnotationComposer(
            $db: $db,
            $table: $db.foldersDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> scannedDocumentsDbModelRefs<T extends Object>(
    Expression<T> Function($$ScannedDocumentsDbModelTableAnnotationComposer a)
    f,
  ) {
    final $$ScannedDocumentsDbModelTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.scannedDocumentsDbModel,
          getReferencedColumn: (t) => t.groupId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScannedDocumentsDbModelTableAnnotationComposer(
                $db: $db,
                $table: $db.scannedDocumentsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ScannedDocumentGroupsDbModelTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScannedDocumentGroupsDbModelTable,
          ScannedDocumentGroupsDbModelData,
          $$ScannedDocumentGroupsDbModelTableFilterComposer,
          $$ScannedDocumentGroupsDbModelTableOrderingComposer,
          $$ScannedDocumentGroupsDbModelTableAnnotationComposer,
          $$ScannedDocumentGroupsDbModelTableCreateCompanionBuilder,
          $$ScannedDocumentGroupsDbModelTableUpdateCompanionBuilder,
          (
            ScannedDocumentGroupsDbModelData,
            $$ScannedDocumentGroupsDbModelTableReferences,
          ),
          ScannedDocumentGroupsDbModelData,
          PrefetchHooks Function({
            bool folderId,
            bool scannedDocumentsDbModelRefs,
          })
        > {
  $$ScannedDocumentGroupsDbModelTableTableManager(
    _$AppDatabase db,
    $ScannedDocumentGroupsDbModelTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScannedDocumentGroupsDbModelTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ScannedDocumentGroupsDbModelTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ScannedDocumentGroupsDbModelTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> folderId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScannedDocumentGroupsDbModelCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                name: name,
                folderId: folderId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String name,
                Value<String?> folderId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScannedDocumentGroupsDbModelCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                name: name,
                folderId: folderId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ScannedDocumentGroupsDbModelTable,
                    ScannedDocumentGroupsDbModelData
                  >(table),
                  $$ScannedDocumentGroupsDbModelTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({folderId = false, scannedDocumentsDbModelRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (scannedDocumentsDbModelRefs) db.scannedDocumentsDbModel,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (folderId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.folderId,
                            referencedTable:
                                $$ScannedDocumentGroupsDbModelTableReferences
                                    ._folderIdTable(db),
                            referencedColumn:
                                $$ScannedDocumentGroupsDbModelTableReferences
                                    ._folderIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (scannedDocumentsDbModelRefs)
                        await $_getPrefetchedDataByColumns<
                          ScannedDocumentGroupsDbModelData,
                          $ScannedDocumentGroupsDbModelTable,
                          ScannedDocumentsDbModelData,
                          $ScannedDocumentsDbModelTable
                        >(
                          currentTable: table,
                          referencedTable:
                              $$ScannedDocumentGroupsDbModelTableReferences
                                  ._scannedDocumentsDbModelRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ScannedDocumentGroupsDbModelTableReferences(
                                db,
                                table,
                                p0,
                              ).scannedDocumentsDbModelRefs,
                          currentColumn: 'id',
                          referencedColumn: 'group_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ScannedDocumentGroupsDbModelTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScannedDocumentGroupsDbModelTable,
      ScannedDocumentGroupsDbModelData,
      $$ScannedDocumentGroupsDbModelTableFilterComposer,
      $$ScannedDocumentGroupsDbModelTableOrderingComposer,
      $$ScannedDocumentGroupsDbModelTableAnnotationComposer,
      $$ScannedDocumentGroupsDbModelTableCreateCompanionBuilder,
      $$ScannedDocumentGroupsDbModelTableUpdateCompanionBuilder,
      (
        ScannedDocumentGroupsDbModelData,
        $$ScannedDocumentGroupsDbModelTableReferences,
      ),
      ScannedDocumentGroupsDbModelData,
      PrefetchHooks Function({bool folderId, bool scannedDocumentsDbModelRefs})
    >;
typedef $$ScannedDocumentsDbModelTableCreateCompanionBuilder =
    ScannedDocumentsDbModelCompanion Function({
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> id,
      required String name,
      required String ext,
      required String groupId,
      Value<int> rowid,
    });
typedef $$ScannedDocumentsDbModelTableUpdateCompanionBuilder =
    ScannedDocumentsDbModelCompanion Function({
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> id,
      Value<String> name,
      Value<String> ext,
      Value<String> groupId,
      Value<int> rowid,
    });

final class $$ScannedDocumentsDbModelTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ScannedDocumentsDbModelTable,
          ScannedDocumentsDbModelData
        > {
  $$ScannedDocumentsDbModelTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ScannedDocumentGroupsDbModelTable _groupIdTable(_$AppDatabase db) =>
      db.scannedDocumentGroupsDbModel.createAlias(
        'scanned_documents_db_model__group_id__scanned_document_groups_db_model__id',
      );

  $$ScannedDocumentGroupsDbModelTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<String>('group_id')!;

    final manager = $$ScannedDocumentGroupsDbModelTableTableManager(
      $_db,
      $_db.scannedDocumentGroupsDbModel,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $ScannedDocumentTranscriptionsDbModelTable,
    List<ScannedDocumentTranscriptionsDbModelData>
  >
  _scannedDocumentTranscriptionsDbModelRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.scannedDocumentTranscriptionsDbModel,
        aliasName: 'scanned_documents_db_model__id__scanned_document_transcriptions_db_model__doc_id',
      );

  $$ScannedDocumentTranscriptionsDbModelTableProcessedTableManager
  get scannedDocumentTranscriptionsDbModelRefs {
    final manager = $$ScannedDocumentTranscriptionsDbModelTableTableManager(
      $_db,
      $_db.scannedDocumentTranscriptionsDbModel,
    ).filter((f) => f.docId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _scannedDocumentTranscriptionsDbModelRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$QuestionsDbModelTable, List<QuestionsDbModelData>>
  _questionsDbModelRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.questionsDbModel,
    aliasName:
        'scanned_documents_db_model__id__questions_db_model__source_doc_id',
  );

  $$QuestionsDbModelTableProcessedTableManager get questionsDbModelRefs {
    final manager = $$QuestionsDbModelTableTableManager(
      $_db,
      $_db.questionsDbModel,
    ).filter((f) => f.sourceDocId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _questionsDbModelRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $DeckSourceDocumentsDbModelTable,
    List<DeckSourceDocumentsDbModelData>
  >
  _deckSourceDocumentsDbModelRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.deckSourceDocumentsDbModel,
        aliasName: 'scanned_documents_db_model__id__deck_source_documents_db_model__doc_id',
      );

  $$DeckSourceDocumentsDbModelTableProcessedTableManager
  get deckSourceDocumentsDbModelRefs {
    final manager = $$DeckSourceDocumentsDbModelTableTableManager(
      $_db,
      $_db.deckSourceDocumentsDbModel,
    ).filter((f) => f.docId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _deckSourceDocumentsDbModelRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ScannedDocumentsDbModelTableFilterComposer
    extends Composer<_$AppDatabase, $ScannedDocumentsDbModelTable> {
  $$ScannedDocumentsDbModelTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ext => $composableBuilder(
    column: $table.ext,
    builder: (column) => ColumnFilters(column),
  );

  $$ScannedDocumentGroupsDbModelTableFilterComposer get groupId {
    final $$ScannedDocumentGroupsDbModelTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.groupId,
          referencedTable: $db.scannedDocumentGroupsDbModel,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScannedDocumentGroupsDbModelTableFilterComposer(
                $db: $db,
                $table: $db.scannedDocumentGroupsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<bool> scannedDocumentTranscriptionsDbModelRefs(
    Expression<bool> Function(
      $$ScannedDocumentTranscriptionsDbModelTableFilterComposer f,
    )
    f,
  ) {
    final $$ScannedDocumentTranscriptionsDbModelTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.scannedDocumentTranscriptionsDbModel,
          getReferencedColumn: (t) => t.docId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScannedDocumentTranscriptionsDbModelTableFilterComposer(
                $db: $db,
                $table: $db.scannedDocumentTranscriptionsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> questionsDbModelRefs(
    Expression<bool> Function($$QuestionsDbModelTableFilterComposer f) f,
  ) {
    final $$QuestionsDbModelTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questionsDbModel,
      getReferencedColumn: (t) => t.sourceDocId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsDbModelTableFilterComposer(
            $db: $db,
            $table: $db.questionsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> deckSourceDocumentsDbModelRefs(
    Expression<bool> Function($$DeckSourceDocumentsDbModelTableFilterComposer f)
    f,
  ) {
    final $$DeckSourceDocumentsDbModelTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.deckSourceDocumentsDbModel,
          getReferencedColumn: (t) => t.docId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DeckSourceDocumentsDbModelTableFilterComposer(
                $db: $db,
                $table: $db.deckSourceDocumentsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ScannedDocumentsDbModelTableOrderingComposer
    extends Composer<_$AppDatabase, $ScannedDocumentsDbModelTable> {
  $$ScannedDocumentsDbModelTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ext => $composableBuilder(
    column: $table.ext,
    builder: (column) => ColumnOrderings(column),
  );

  $$ScannedDocumentGroupsDbModelTableOrderingComposer get groupId {
    final $$ScannedDocumentGroupsDbModelTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.groupId,
          referencedTable: $db.scannedDocumentGroupsDbModel,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScannedDocumentGroupsDbModelTableOrderingComposer(
                $db: $db,
                $table: $db.scannedDocumentGroupsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ScannedDocumentsDbModelTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScannedDocumentsDbModelTable> {
  $$ScannedDocumentsDbModelTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get ext =>
      $composableBuilder(column: $table.ext, builder: (column) => column);

  $$ScannedDocumentGroupsDbModelTableAnnotationComposer get groupId {
    final $$ScannedDocumentGroupsDbModelTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.groupId,
          referencedTable: $db.scannedDocumentGroupsDbModel,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScannedDocumentGroupsDbModelTableAnnotationComposer(
                $db: $db,
                $table: $db.scannedDocumentGroupsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> scannedDocumentTranscriptionsDbModelRefs<T extends Object>(
    Expression<T> Function(
      $$ScannedDocumentTranscriptionsDbModelTableAnnotationComposer a,
    )
    f,
  ) {
    final $$ScannedDocumentTranscriptionsDbModelTableAnnotationComposer
    composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.scannedDocumentTranscriptionsDbModel,
      getReferencedColumn: (t) => t.docId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ScannedDocumentTranscriptionsDbModelTableAnnotationComposer(
            $db: $db,
            $table: $db.scannedDocumentTranscriptionsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> questionsDbModelRefs<T extends Object>(
    Expression<T> Function($$QuestionsDbModelTableAnnotationComposer a) f,
  ) {
    final $$QuestionsDbModelTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questionsDbModel,
      getReferencedColumn: (t) => t.sourceDocId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsDbModelTableAnnotationComposer(
            $db: $db,
            $table: $db.questionsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> deckSourceDocumentsDbModelRefs<T extends Object>(
    Expression<T> Function(
      $$DeckSourceDocumentsDbModelTableAnnotationComposer a,
    )
    f,
  ) {
    final $$DeckSourceDocumentsDbModelTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.deckSourceDocumentsDbModel,
          getReferencedColumn: (t) => t.docId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DeckSourceDocumentsDbModelTableAnnotationComposer(
                $db: $db,
                $table: $db.deckSourceDocumentsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ScannedDocumentsDbModelTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScannedDocumentsDbModelTable,
          ScannedDocumentsDbModelData,
          $$ScannedDocumentsDbModelTableFilterComposer,
          $$ScannedDocumentsDbModelTableOrderingComposer,
          $$ScannedDocumentsDbModelTableAnnotationComposer,
          $$ScannedDocumentsDbModelTableCreateCompanionBuilder,
          $$ScannedDocumentsDbModelTableUpdateCompanionBuilder,
          (
            ScannedDocumentsDbModelData,
            $$ScannedDocumentsDbModelTableReferences,
          ),
          ScannedDocumentsDbModelData,
          PrefetchHooks Function({
            bool groupId,
            bool scannedDocumentTranscriptionsDbModelRefs,
            bool questionsDbModelRefs,
            bool deckSourceDocumentsDbModelRefs,
          })
        > {
  $$ScannedDocumentsDbModelTableTableManager(
    _$AppDatabase db,
    $ScannedDocumentsDbModelTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScannedDocumentsDbModelTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ScannedDocumentsDbModelTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ScannedDocumentsDbModelTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> ext = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScannedDocumentsDbModelCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                name: name,
                ext: ext,
                groupId: groupId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> id = const Value.absent(),
                required String name,
                required String ext,
                required String groupId,
                Value<int> rowid = const Value.absent(),
              }) => ScannedDocumentsDbModelCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                id: id,
                name: name,
                ext: ext,
                groupId: groupId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ScannedDocumentsDbModelTable,
                    ScannedDocumentsDbModelData
                  >(table),
                  $$ScannedDocumentsDbModelTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                groupId = false,
                scannedDocumentTranscriptionsDbModelRefs = false,
                questionsDbModelRefs = false,
                deckSourceDocumentsDbModelRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (scannedDocumentTranscriptionsDbModelRefs)
                      db.scannedDocumentTranscriptionsDbModel,
                    if (questionsDbModelRefs) db.questionsDbModel,
                    if (deckSourceDocumentsDbModelRefs)
                      db.deckSourceDocumentsDbModel,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (groupId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.groupId,
                            referencedTable:
                                $$ScannedDocumentsDbModelTableReferences
                                    ._groupIdTable(db),
                            referencedColumn:
                                $$ScannedDocumentsDbModelTableReferences
                                    ._groupIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (scannedDocumentTranscriptionsDbModelRefs)
                        await $_getPrefetchedDataByColumns<
                          ScannedDocumentsDbModelData,
                          $ScannedDocumentsDbModelTable,
                          ScannedDocumentTranscriptionsDbModelData,
                          $ScannedDocumentTranscriptionsDbModelTable
                        >(
                          currentTable: table,
                          referencedTable:
                              $$ScannedDocumentsDbModelTableReferences
                                  ._scannedDocumentTranscriptionsDbModelRefsTable(
                                    db,
                                  ),
                          managerFromTypedResult: (p0) =>
                              $$ScannedDocumentsDbModelTableReferences(
                                db,
                                table,
                                p0,
                              ).scannedDocumentTranscriptionsDbModelRefs,
                          currentColumn: 'id',
                          referencedColumn: 'doc_id',
                          typedResults: items,
                        ),
                      if (questionsDbModelRefs)
                        await $_getPrefetchedDataByColumns<
                          ScannedDocumentsDbModelData,
                          $ScannedDocumentsDbModelTable,
                          QuestionsDbModelData,
                          $QuestionsDbModelTable
                        >(
                          currentTable: table,
                          referencedTable:
                              $$ScannedDocumentsDbModelTableReferences
                                  ._questionsDbModelRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ScannedDocumentsDbModelTableReferences(
                                db,
                                table,
                                p0,
                              ).questionsDbModelRefs,
                          currentColumn: 'id',
                          referencedColumn: 'source_doc_id',
                          typedResults: items,
                        ),
                      if (deckSourceDocumentsDbModelRefs)
                        await $_getPrefetchedDataByColumns<
                          ScannedDocumentsDbModelData,
                          $ScannedDocumentsDbModelTable,
                          DeckSourceDocumentsDbModelData,
                          $DeckSourceDocumentsDbModelTable
                        >(
                          currentTable: table,
                          referencedTable:
                              $$ScannedDocumentsDbModelTableReferences
                                  ._deckSourceDocumentsDbModelRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ScannedDocumentsDbModelTableReferences(
                                db,
                                table,
                                p0,
                              ).deckSourceDocumentsDbModelRefs,
                          currentColumn: 'id',
                          referencedColumn: 'doc_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ScannedDocumentsDbModelTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScannedDocumentsDbModelTable,
      ScannedDocumentsDbModelData,
      $$ScannedDocumentsDbModelTableFilterComposer,
      $$ScannedDocumentsDbModelTableOrderingComposer,
      $$ScannedDocumentsDbModelTableAnnotationComposer,
      $$ScannedDocumentsDbModelTableCreateCompanionBuilder,
      $$ScannedDocumentsDbModelTableUpdateCompanionBuilder,
      (ScannedDocumentsDbModelData, $$ScannedDocumentsDbModelTableReferences),
      ScannedDocumentsDbModelData,
      PrefetchHooks Function({
        bool groupId,
        bool scannedDocumentTranscriptionsDbModelRefs,
        bool questionsDbModelRefs,
        bool deckSourceDocumentsDbModelRefs,
      })
    >;
typedef $$ScannedDocumentTranscriptionsDbModelTableCreateCompanionBuilder =
    ScannedDocumentTranscriptionsDbModelCompanion Function({
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      required String ext,
      Value<String> id,
      required String docId,
      Value<int> timeMsToTranscribe,
      Value<int> timeMsToRead,
      Value<int> wordCount,
      Value<int> rowid,
    });
typedef $$ScannedDocumentTranscriptionsDbModelTableUpdateCompanionBuilder =
    ScannedDocumentTranscriptionsDbModelCompanion Function({
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> ext,
      Value<String> id,
      Value<String> docId,
      Value<int> timeMsToTranscribe,
      Value<int> timeMsToRead,
      Value<int> wordCount,
      Value<int> rowid,
    });

final class $$ScannedDocumentTranscriptionsDbModelTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ScannedDocumentTranscriptionsDbModelTable,
          ScannedDocumentTranscriptionsDbModelData
        > {
  $$ScannedDocumentTranscriptionsDbModelTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ScannedDocumentsDbModelTable _docIdTable(_$AppDatabase db) =>
      db.scannedDocumentsDbModel.createAlias(
        'scanned_document_transcriptions_db_model__doc_id__scanned_documents_db_model__id',
      );

  $$ScannedDocumentsDbModelTableProcessedTableManager get docId {
    final $_column = $_itemColumn<String>('doc_id')!;

    final manager = $$ScannedDocumentsDbModelTableTableManager(
      $_db,
      $_db.scannedDocumentsDbModel,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_docIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ScannedDocumentTranscriptionsDbModelTableFilterComposer
    extends
        Composer<_$AppDatabase, $ScannedDocumentTranscriptionsDbModelTable> {
  $$ScannedDocumentTranscriptionsDbModelTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ext => $composableBuilder(
    column: $table.ext,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timeMsToTranscribe => $composableBuilder(
    column: $table.timeMsToTranscribe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get timeMsToRead => $composableBuilder(
    column: $table.timeMsToRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnFilters(column),
  );

  $$ScannedDocumentsDbModelTableFilterComposer get docId {
    final $$ScannedDocumentsDbModelTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.docId,
          referencedTable: $db.scannedDocumentsDbModel,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScannedDocumentsDbModelTableFilterComposer(
                $db: $db,
                $table: $db.scannedDocumentsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ScannedDocumentTranscriptionsDbModelTableOrderingComposer
    extends
        Composer<_$AppDatabase, $ScannedDocumentTranscriptionsDbModelTable> {
  $$ScannedDocumentTranscriptionsDbModelTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ext => $composableBuilder(
    column: $table.ext,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeMsToTranscribe => $composableBuilder(
    column: $table.timeMsToTranscribe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeMsToRead => $composableBuilder(
    column: $table.timeMsToRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wordCount => $composableBuilder(
    column: $table.wordCount,
    builder: (column) => ColumnOrderings(column),
  );

  $$ScannedDocumentsDbModelTableOrderingComposer get docId {
    final $$ScannedDocumentsDbModelTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.docId,
          referencedTable: $db.scannedDocumentsDbModel,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScannedDocumentsDbModelTableOrderingComposer(
                $db: $db,
                $table: $db.scannedDocumentsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ScannedDocumentTranscriptionsDbModelTableAnnotationComposer
    extends
        Composer<_$AppDatabase, $ScannedDocumentTranscriptionsDbModelTable> {
  $$ScannedDocumentTranscriptionsDbModelTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get ext =>
      $composableBuilder(column: $table.ext, builder: (column) => column);

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get timeMsToTranscribe => $composableBuilder(
    column: $table.timeMsToTranscribe,
    builder: (column) => column,
  );

  GeneratedColumn<int> get timeMsToRead => $composableBuilder(
    column: $table.timeMsToRead,
    builder: (column) => column,
  );

  GeneratedColumn<int> get wordCount =>
      $composableBuilder(column: $table.wordCount, builder: (column) => column);

  $$ScannedDocumentsDbModelTableAnnotationComposer get docId {
    final $$ScannedDocumentsDbModelTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.docId,
          referencedTable: $db.scannedDocumentsDbModel,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScannedDocumentsDbModelTableAnnotationComposer(
                $db: $db,
                $table: $db.scannedDocumentsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ScannedDocumentTranscriptionsDbModelTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScannedDocumentTranscriptionsDbModelTable,
          ScannedDocumentTranscriptionsDbModelData,
          $$ScannedDocumentTranscriptionsDbModelTableFilterComposer,
          $$ScannedDocumentTranscriptionsDbModelTableOrderingComposer,
          $$ScannedDocumentTranscriptionsDbModelTableAnnotationComposer,
          $$ScannedDocumentTranscriptionsDbModelTableCreateCompanionBuilder,
          $$ScannedDocumentTranscriptionsDbModelTableUpdateCompanionBuilder,
          (
            ScannedDocumentTranscriptionsDbModelData,
            $$ScannedDocumentTranscriptionsDbModelTableReferences,
          ),
          ScannedDocumentTranscriptionsDbModelData,
          PrefetchHooks Function({bool docId})
        > {
  $$ScannedDocumentTranscriptionsDbModelTableTableManager(
    _$AppDatabase db,
    $ScannedDocumentTranscriptionsDbModelTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScannedDocumentTranscriptionsDbModelTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ScannedDocumentTranscriptionsDbModelTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ScannedDocumentTranscriptionsDbModelTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> ext = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<String> docId = const Value.absent(),
                Value<int> timeMsToTranscribe = const Value.absent(),
                Value<int> timeMsToRead = const Value.absent(),
                Value<int> wordCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScannedDocumentTranscriptionsDbModelCompanion(
                createdAt: createdAt,
                updatedAt: updatedAt,
                ext: ext,
                id: id,
                docId: docId,
                timeMsToTranscribe: timeMsToTranscribe,
                timeMsToRead: timeMsToRead,
                wordCount: wordCount,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                required String ext,
                Value<String> id = const Value.absent(),
                required String docId,
                Value<int> timeMsToTranscribe = const Value.absent(),
                Value<int> timeMsToRead = const Value.absent(),
                Value<int> wordCount = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScannedDocumentTranscriptionsDbModelCompanion.insert(
                createdAt: createdAt,
                updatedAt: updatedAt,
                ext: ext,
                id: id,
                docId: docId,
                timeMsToTranscribe: timeMsToTranscribe,
                timeMsToRead: timeMsToRead,
                wordCount: wordCount,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ScannedDocumentTranscriptionsDbModelTable,
                    ScannedDocumentTranscriptionsDbModelData
                  >(table),
                  $$ScannedDocumentTranscriptionsDbModelTableReferences(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({docId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (docId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.docId,
                        referencedTable:
                            $$ScannedDocumentTranscriptionsDbModelTableReferences
                                ._docIdTable(db),
                        referencedColumn:
                            $$ScannedDocumentTranscriptionsDbModelTableReferences
                                ._docIdTable(db)
                                .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ScannedDocumentTranscriptionsDbModelTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScannedDocumentTranscriptionsDbModelTable,
      ScannedDocumentTranscriptionsDbModelData,
      $$ScannedDocumentTranscriptionsDbModelTableFilterComposer,
      $$ScannedDocumentTranscriptionsDbModelTableOrderingComposer,
      $$ScannedDocumentTranscriptionsDbModelTableAnnotationComposer,
      $$ScannedDocumentTranscriptionsDbModelTableCreateCompanionBuilder,
      $$ScannedDocumentTranscriptionsDbModelTableUpdateCompanionBuilder,
      (
        ScannedDocumentTranscriptionsDbModelData,
        $$ScannedDocumentTranscriptionsDbModelTableReferences,
      ),
      ScannedDocumentTranscriptionsDbModelData,
      PrefetchHooks Function({bool docId})
    >;
typedef $$JobsDbModelTableCreateCompanionBuilder =
    JobsDbModelCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      Value<JobType> type,
      required String payload,
      Value<JobStatus> status,
      Value<int> attempts,
      Value<int> maxAttempts,
      required DateTime runAfter,
      Value<DateTime?> heartbeatAt,
      Value<String?> partialOutput,
      Value<int> elapsedMs,
      Value<String?> lastError,
      Value<String?> finalOutput,
      Value<int> rowid,
    });
typedef $$JobsDbModelTableUpdateCompanionBuilder =
    JobsDbModelCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      Value<JobType> type,
      Value<String> payload,
      Value<JobStatus> status,
      Value<int> attempts,
      Value<int> maxAttempts,
      Value<DateTime> runAfter,
      Value<DateTime?> heartbeatAt,
      Value<String?> partialOutput,
      Value<int> elapsedMs,
      Value<String?> lastError,
      Value<String?> finalOutput,
      Value<int> rowid,
    });

class $$JobsDbModelTableFilterComposer
    extends Composer<_$AppDatabase, $JobsDbModelTable> {
  $$JobsDbModelTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<JobType, JobType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<JobStatus, JobStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxAttempts => $composableBuilder(
    column: $table.maxAttempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get runAfter => $composableBuilder(
    column: $table.runAfter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get heartbeatAt => $composableBuilder(
    column: $table.heartbeatAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partialOutput => $composableBuilder(
    column: $table.partialOutput,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get finalOutput => $composableBuilder(
    column: $table.finalOutput,
    builder: (column) => ColumnFilters(column),
  );
}

class $$JobsDbModelTableOrderingComposer
    extends Composer<_$AppDatabase, $JobsDbModelTable> {
  $$JobsDbModelTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxAttempts => $composableBuilder(
    column: $table.maxAttempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get runAfter => $composableBuilder(
    column: $table.runAfter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get heartbeatAt => $composableBuilder(
    column: $table.heartbeatAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partialOutput => $composableBuilder(
    column: $table.partialOutput,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get finalOutput => $composableBuilder(
    column: $table.finalOutput,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$JobsDbModelTableAnnotationComposer
    extends Composer<_$AppDatabase, $JobsDbModelTable> {
  $$JobsDbModelTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<JobType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumnWithTypeConverter<JobStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<int> get maxAttempts => $composableBuilder(
    column: $table.maxAttempts,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get runAfter =>
      $composableBuilder(column: $table.runAfter, builder: (column) => column);

  GeneratedColumn<DateTime> get heartbeatAt => $composableBuilder(
    column: $table.heartbeatAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get partialOutput => $composableBuilder(
    column: $table.partialOutput,
    builder: (column) => column,
  );

  GeneratedColumn<int> get elapsedMs =>
      $composableBuilder(column: $table.elapsedMs, builder: (column) => column);

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);

  GeneratedColumn<String> get finalOutput => $composableBuilder(
    column: $table.finalOutput,
    builder: (column) => column,
  );
}

class $$JobsDbModelTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $JobsDbModelTable,
          JobsDbModelData,
          $$JobsDbModelTableFilterComposer,
          $$JobsDbModelTableOrderingComposer,
          $$JobsDbModelTableAnnotationComposer,
          $$JobsDbModelTableCreateCompanionBuilder,
          $$JobsDbModelTableUpdateCompanionBuilder,
          (
            JobsDbModelData,
            BaseReferences<_$AppDatabase, $JobsDbModelTable, JobsDbModelData>,
          ),
          JobsDbModelData,
          PrefetchHooks Function()
        > {
  $$JobsDbModelTableTableManager(_$AppDatabase db, $JobsDbModelTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$JobsDbModelTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$JobsDbModelTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$JobsDbModelTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<JobType> type = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<JobStatus> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int> maxAttempts = const Value.absent(),
                Value<DateTime> runAfter = const Value.absent(),
                Value<DateTime?> heartbeatAt = const Value.absent(),
                Value<String?> partialOutput = const Value.absent(),
                Value<int> elapsedMs = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> finalOutput = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JobsDbModelCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                type: type,
                payload: payload,
                status: status,
                attempts: attempts,
                maxAttempts: maxAttempts,
                runAfter: runAfter,
                heartbeatAt: heartbeatAt,
                partialOutput: partialOutput,
                elapsedMs: elapsedMs,
                lastError: lastError,
                finalOutput: finalOutput,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<JobType> type = const Value.absent(),
                required String payload,
                Value<JobStatus> status = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<int> maxAttempts = const Value.absent(),
                required DateTime runAfter,
                Value<DateTime?> heartbeatAt = const Value.absent(),
                Value<String?> partialOutput = const Value.absent(),
                Value<int> elapsedMs = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
                Value<String?> finalOutput = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => JobsDbModelCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                type: type,
                payload: payload,
                status: status,
                attempts: attempts,
                maxAttempts: maxAttempts,
                runAfter: runAfter,
                heartbeatAt: heartbeatAt,
                partialOutput: partialOutput,
                elapsedMs: elapsedMs,
                lastError: lastError,
                finalOutput: finalOutput,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$JobsDbModelTable, JobsDbModelData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $JobsDbModelTable,
                    JobsDbModelData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$JobsDbModelTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $JobsDbModelTable,
      JobsDbModelData,
      $$JobsDbModelTableFilterComposer,
      $$JobsDbModelTableOrderingComposer,
      $$JobsDbModelTableAnnotationComposer,
      $$JobsDbModelTableCreateCompanionBuilder,
      $$JobsDbModelTableUpdateCompanionBuilder,
      (
        JobsDbModelData,
        BaseReferences<_$AppDatabase, $JobsDbModelTable, JobsDbModelData>,
      ),
      JobsDbModelData,
      PrefetchHooks Function()
    >;
typedef $$QuizCategoriesDbModelTableCreateCompanionBuilder =
    QuizCategoriesDbModelCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      required String name,
      Value<int> rowid,
    });
typedef $$QuizCategoriesDbModelTableUpdateCompanionBuilder =
    QuizCategoriesDbModelCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> name,
      Value<int> rowid,
    });

final class $$QuizCategoriesDbModelTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $QuizCategoriesDbModelTable,
          QuizCategoriesDbModelData
        > {
  $$QuizCategoriesDbModelTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$QuestionsDbModelTable, List<QuestionsDbModelData>>
  _questionsDbModelRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.questionsDbModel,
    aliasName: 'quiz_categories_db_model__id__questions_db_model__category_id',
  );

  $$QuestionsDbModelTableProcessedTableManager get questionsDbModelRefs {
    final manager = $$QuestionsDbModelTableTableManager(
      $_db,
      $_db.questionsDbModel,
    ).filter((f) => f.categoryId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _questionsDbModelRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$QuizCategoriesDbModelTableFilterComposer
    extends Composer<_$AppDatabase, $QuizCategoriesDbModelTable> {
  $$QuizCategoriesDbModelTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> questionsDbModelRefs(
    Expression<bool> Function($$QuestionsDbModelTableFilterComposer f) f,
  ) {
    final $$QuestionsDbModelTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questionsDbModel,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsDbModelTableFilterComposer(
            $db: $db,
            $table: $db.questionsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$QuizCategoriesDbModelTableOrderingComposer
    extends Composer<_$AppDatabase, $QuizCategoriesDbModelTable> {
  $$QuizCategoriesDbModelTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$QuizCategoriesDbModelTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuizCategoriesDbModelTable> {
  $$QuizCategoriesDbModelTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> questionsDbModelRefs<T extends Object>(
    Expression<T> Function($$QuestionsDbModelTableAnnotationComposer a) f,
  ) {
    final $$QuestionsDbModelTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questionsDbModel,
      getReferencedColumn: (t) => t.categoryId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsDbModelTableAnnotationComposer(
            $db: $db,
            $table: $db.questionsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$QuizCategoriesDbModelTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuizCategoriesDbModelTable,
          QuizCategoriesDbModelData,
          $$QuizCategoriesDbModelTableFilterComposer,
          $$QuizCategoriesDbModelTableOrderingComposer,
          $$QuizCategoriesDbModelTableAnnotationComposer,
          $$QuizCategoriesDbModelTableCreateCompanionBuilder,
          $$QuizCategoriesDbModelTableUpdateCompanionBuilder,
          (QuizCategoriesDbModelData, $$QuizCategoriesDbModelTableReferences),
          QuizCategoriesDbModelData,
          PrefetchHooks Function({bool questionsDbModelRefs})
        > {
  $$QuizCategoriesDbModelTableTableManager(
    _$AppDatabase db,
    $QuizCategoriesDbModelTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuizCategoriesDbModelTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$QuizCategoriesDbModelTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$QuizCategoriesDbModelTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuizCategoriesDbModelCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                required String name,
                Value<int> rowid = const Value.absent(),
              }) => QuizCategoriesDbModelCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $QuizCategoriesDbModelTable,
                    QuizCategoriesDbModelData
                  >(table),
                  $$QuizCategoriesDbModelTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({questionsDbModelRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (questionsDbModelRefs) db.questionsDbModel,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (questionsDbModelRefs)
                    await $_getPrefetchedDataByColumns<
                      QuizCategoriesDbModelData,
                      $QuizCategoriesDbModelTable,
                      QuestionsDbModelData,
                      $QuestionsDbModelTable
                    >(
                      currentTable: table,
                      referencedTable: $$QuizCategoriesDbModelTableReferences
                          ._questionsDbModelRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$QuizCategoriesDbModelTableReferences(
                            db,
                            table,
                            p0,
                          ).questionsDbModelRefs,
                      currentColumn: 'id',
                      referencedColumn: 'category_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$QuizCategoriesDbModelTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuizCategoriesDbModelTable,
      QuizCategoriesDbModelData,
      $$QuizCategoriesDbModelTableFilterComposer,
      $$QuizCategoriesDbModelTableOrderingComposer,
      $$QuizCategoriesDbModelTableAnnotationComposer,
      $$QuizCategoriesDbModelTableCreateCompanionBuilder,
      $$QuizCategoriesDbModelTableUpdateCompanionBuilder,
      (QuizCategoriesDbModelData, $$QuizCategoriesDbModelTableReferences),
      QuizCategoriesDbModelData,
      PrefetchHooks Function({bool questionsDbModelRefs})
    >;
typedef $$QuestionsDbModelTableCreateCompanionBuilder =
    QuestionsDbModelCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      Value<String?> categoryId,
      Value<String?> sourceDocId,
      required QuestionKind kind,
      Value<QuestionDifficulty> difficulty,
      required QuestionOrigin origin,
      required String prompt,
      Value<String?> explanation,
      required String dedupeKey,
      Value<int> rowid,
    });
typedef $$QuestionsDbModelTableUpdateCompanionBuilder =
    QuestionsDbModelCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      Value<String?> categoryId,
      Value<String?> sourceDocId,
      Value<QuestionKind> kind,
      Value<QuestionDifficulty> difficulty,
      Value<QuestionOrigin> origin,
      Value<String> prompt,
      Value<String?> explanation,
      Value<String> dedupeKey,
      Value<int> rowid,
    });

final class $$QuestionsDbModelTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $QuestionsDbModelTable,
          QuestionsDbModelData
        > {
  $$QuestionsDbModelTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $QuizCategoriesDbModelTable _categoryIdTable(_$AppDatabase db) =>
      db.quizCategoriesDbModel.createAlias(
        'questions_db_model__category_id__quiz_categories_db_model__id',
      );

  $$QuizCategoriesDbModelTableProcessedTableManager? get categoryId {
    final $_column = $_itemColumn<String>('category_id');
    if ($_column == null) return null;
    final manager = $$QuizCategoriesDbModelTableTableManager(
      $_db,
      $_db.quizCategoriesDbModel,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_categoryIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ScannedDocumentsDbModelTable _sourceDocIdTable(_$AppDatabase db) =>
      db.scannedDocumentsDbModel.createAlias(
        'questions_db_model__source_doc_id__scanned_documents_db_model__id',
      );

  $$ScannedDocumentsDbModelTableProcessedTableManager? get sourceDocId {
    final $_column = $_itemColumn<String>('source_doc_id');
    if ($_column == null) return null;
    final manager = $$ScannedDocumentsDbModelTableTableManager(
      $_db,
      $_db.scannedDocumentsDbModel,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sourceDocIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $QuestionOptionsDbModelTable,
    List<QuestionOptionsDbModelData>
  >
  _questionOptionsDbModelRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.questionOptionsDbModel,
        aliasName:
            'questions_db_model__id__question_options_db_model__question_id',
      );

  $$QuestionOptionsDbModelTableProcessedTableManager
  get questionOptionsDbModelRefs {
    final manager = $$QuestionOptionsDbModelTableTableManager(
      $_db,
      $_db.questionOptionsDbModel,
    ).filter((f) => f.questionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _questionOptionsDbModelRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $DeckQuestionsDbModelTable,
    List<DeckQuestionsDbModelData>
  >
  _deckQuestionsDbModelRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.deckQuestionsDbModel,
        aliasName:
            'questions_db_model__id__deck_questions_db_model__question_id',
      );

  $$DeckQuestionsDbModelTableProcessedTableManager
  get deckQuestionsDbModelRefs {
    final manager = $$DeckQuestionsDbModelTableTableManager(
      $_db,
      $_db.deckQuestionsDbModel,
    ).filter((f) => f.questionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _deckQuestionsDbModelRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $AttemptAnswersDbModelTable,
    List<AttemptAnswersDbModelData>
  >
  _attemptAnswersDbModelRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.attemptAnswersDbModel,
        aliasName:
            'questions_db_model__id__attempt_answers_db_model__question_id',
      );

  $$AttemptAnswersDbModelTableProcessedTableManager
  get attemptAnswersDbModelRefs {
    final manager = $$AttemptAnswersDbModelTableTableManager(
      $_db,
      $_db.attemptAnswersDbModel,
    ).filter((f) => f.questionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _attemptAnswersDbModelRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $QuestionSrsDbModelTable,
    List<QuestionSrsDbModelData>
  >
  _questionSrsDbModelRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.questionSrsDbModel,
        aliasName: 'questions_db_model__id__question_srs__question_id',
      );

  $$QuestionSrsDbModelTableProcessedTableManager get questionSrsDbModelRefs {
    final manager = $$QuestionSrsDbModelTableTableManager(
      $_db,
      $_db.questionSrsDbModel,
    ).filter((f) => f.questionId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _questionSrsDbModelRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$QuestionsDbModelTableFilterComposer
    extends Composer<_$AppDatabase, $QuestionsDbModelTable> {
  $$QuestionsDbModelTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<QuestionKind, QuestionKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<QuestionDifficulty, QuestionDifficulty, String>
  get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<QuestionOrigin, QuestionOrigin, String>
  get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get prompt => $composableBuilder(
    column: $table.prompt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dedupeKey => $composableBuilder(
    column: $table.dedupeKey,
    builder: (column) => ColumnFilters(column),
  );

  $$QuizCategoriesDbModelTableFilterComposer get categoryId {
    final $$QuizCategoriesDbModelTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryId,
          referencedTable: $db.quizCategoriesDbModel,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$QuizCategoriesDbModelTableFilterComposer(
                $db: $db,
                $table: $db.quizCategoriesDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ScannedDocumentsDbModelTableFilterComposer get sourceDocId {
    final $$ScannedDocumentsDbModelTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sourceDocId,
          referencedTable: $db.scannedDocumentsDbModel,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScannedDocumentsDbModelTableFilterComposer(
                $db: $db,
                $table: $db.scannedDocumentsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<bool> questionOptionsDbModelRefs(
    Expression<bool> Function($$QuestionOptionsDbModelTableFilterComposer f) f,
  ) {
    final $$QuestionOptionsDbModelTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.questionOptionsDbModel,
          getReferencedColumn: (t) => t.questionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$QuestionOptionsDbModelTableFilterComposer(
                $db: $db,
                $table: $db.questionOptionsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> deckQuestionsDbModelRefs(
    Expression<bool> Function($$DeckQuestionsDbModelTableFilterComposer f) f,
  ) {
    final $$DeckQuestionsDbModelTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deckQuestionsDbModel,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeckQuestionsDbModelTableFilterComposer(
            $db: $db,
            $table: $db.deckQuestionsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attemptAnswersDbModelRefs(
    Expression<bool> Function($$AttemptAnswersDbModelTableFilterComposer f) f,
  ) {
    final $$AttemptAnswersDbModelTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.attemptAnswersDbModel,
          getReferencedColumn: (t) => t.questionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AttemptAnswersDbModelTableFilterComposer(
                $db: $db,
                $table: $db.attemptAnswersDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> questionSrsDbModelRefs(
    Expression<bool> Function($$QuestionSrsDbModelTableFilterComposer f) f,
  ) {
    final $$QuestionSrsDbModelTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.questionSrsDbModel,
      getReferencedColumn: (t) => t.questionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionSrsDbModelTableFilterComposer(
            $db: $db,
            $table: $db.questionSrsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$QuestionsDbModelTableOrderingComposer
    extends Composer<_$AppDatabase, $QuestionsDbModelTable> {
  $$QuestionsDbModelTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prompt => $composableBuilder(
    column: $table.prompt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dedupeKey => $composableBuilder(
    column: $table.dedupeKey,
    builder: (column) => ColumnOrderings(column),
  );

  $$QuizCategoriesDbModelTableOrderingComposer get categoryId {
    final $$QuizCategoriesDbModelTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryId,
          referencedTable: $db.quizCategoriesDbModel,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$QuizCategoriesDbModelTableOrderingComposer(
                $db: $db,
                $table: $db.quizCategoriesDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ScannedDocumentsDbModelTableOrderingComposer get sourceDocId {
    final $$ScannedDocumentsDbModelTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sourceDocId,
          referencedTable: $db.scannedDocumentsDbModel,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScannedDocumentsDbModelTableOrderingComposer(
                $db: $db,
                $table: $db.scannedDocumentsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$QuestionsDbModelTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuestionsDbModelTable> {
  $$QuestionsDbModelTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<QuestionKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<QuestionDifficulty, String> get difficulty =>
      $composableBuilder(
        column: $table.difficulty,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<QuestionOrigin, String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  GeneratedColumn<String> get prompt =>
      $composableBuilder(column: $table.prompt, builder: (column) => column);

  GeneratedColumn<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dedupeKey =>
      $composableBuilder(column: $table.dedupeKey, builder: (column) => column);

  $$QuizCategoriesDbModelTableAnnotationComposer get categoryId {
    final $$QuizCategoriesDbModelTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.categoryId,
          referencedTable: $db.quizCategoriesDbModel,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$QuizCategoriesDbModelTableAnnotationComposer(
                $db: $db,
                $table: $db.quizCategoriesDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$ScannedDocumentsDbModelTableAnnotationComposer get sourceDocId {
    final $$ScannedDocumentsDbModelTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.sourceDocId,
          referencedTable: $db.scannedDocumentsDbModel,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScannedDocumentsDbModelTableAnnotationComposer(
                $db: $db,
                $table: $db.scannedDocumentsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  Expression<T> questionOptionsDbModelRefs<T extends Object>(
    Expression<T> Function($$QuestionOptionsDbModelTableAnnotationComposer a) f,
  ) {
    final $$QuestionOptionsDbModelTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.questionOptionsDbModel,
          getReferencedColumn: (t) => t.questionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$QuestionOptionsDbModelTableAnnotationComposer(
                $db: $db,
                $table: $db.questionOptionsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> deckQuestionsDbModelRefs<T extends Object>(
    Expression<T> Function($$DeckQuestionsDbModelTableAnnotationComposer a) f,
  ) {
    final $$DeckQuestionsDbModelTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.deckQuestionsDbModel,
          getReferencedColumn: (t) => t.questionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DeckQuestionsDbModelTableAnnotationComposer(
                $db: $db,
                $table: $db.deckQuestionsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> attemptAnswersDbModelRefs<T extends Object>(
    Expression<T> Function($$AttemptAnswersDbModelTableAnnotationComposer a) f,
  ) {
    final $$AttemptAnswersDbModelTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.attemptAnswersDbModel,
          getReferencedColumn: (t) => t.questionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AttemptAnswersDbModelTableAnnotationComposer(
                $db: $db,
                $table: $db.attemptAnswersDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> questionSrsDbModelRefs<T extends Object>(
    Expression<T> Function($$QuestionSrsDbModelTableAnnotationComposer a) f,
  ) {
    final $$QuestionSrsDbModelTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.questionSrsDbModel,
          getReferencedColumn: (t) => t.questionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$QuestionSrsDbModelTableAnnotationComposer(
                $db: $db,
                $table: $db.questionSrsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$QuestionsDbModelTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuestionsDbModelTable,
          QuestionsDbModelData,
          $$QuestionsDbModelTableFilterComposer,
          $$QuestionsDbModelTableOrderingComposer,
          $$QuestionsDbModelTableAnnotationComposer,
          $$QuestionsDbModelTableCreateCompanionBuilder,
          $$QuestionsDbModelTableUpdateCompanionBuilder,
          (QuestionsDbModelData, $$QuestionsDbModelTableReferences),
          QuestionsDbModelData,
          PrefetchHooks Function({
            bool categoryId,
            bool sourceDocId,
            bool questionOptionsDbModelRefs,
            bool deckQuestionsDbModelRefs,
            bool attemptAnswersDbModelRefs,
            bool questionSrsDbModelRefs,
          })
        > {
  $$QuestionsDbModelTableTableManager(
    _$AppDatabase db,
    $QuestionsDbModelTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestionsDbModelTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuestionsDbModelTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuestionsDbModelTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> sourceDocId = const Value.absent(),
                Value<QuestionKind> kind = const Value.absent(),
                Value<QuestionDifficulty> difficulty = const Value.absent(),
                Value<QuestionOrigin> origin = const Value.absent(),
                Value<String> prompt = const Value.absent(),
                Value<String?> explanation = const Value.absent(),
                Value<String> dedupeKey = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionsDbModelCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                categoryId: categoryId,
                sourceDocId: sourceDocId,
                kind: kind,
                difficulty: difficulty,
                origin: origin,
                prompt: prompt,
                explanation: explanation,
                dedupeKey: dedupeKey,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String?> categoryId = const Value.absent(),
                Value<String?> sourceDocId = const Value.absent(),
                required QuestionKind kind,
                Value<QuestionDifficulty> difficulty = const Value.absent(),
                required QuestionOrigin origin,
                required String prompt,
                Value<String?> explanation = const Value.absent(),
                required String dedupeKey,
                Value<int> rowid = const Value.absent(),
              }) => QuestionsDbModelCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                categoryId: categoryId,
                sourceDocId: sourceDocId,
                kind: kind,
                difficulty: difficulty,
                origin: origin,
                prompt: prompt,
                explanation: explanation,
                dedupeKey: dedupeKey,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuestionsDbModelTable, QuestionsDbModelData>(
                    table,
                  ),
                  $$QuestionsDbModelTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                categoryId = false,
                sourceDocId = false,
                questionOptionsDbModelRefs = false,
                deckQuestionsDbModelRefs = false,
                attemptAnswersDbModelRefs = false,
                questionSrsDbModelRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (questionOptionsDbModelRefs) db.questionOptionsDbModel,
                    if (deckQuestionsDbModelRefs) db.deckQuestionsDbModel,
                    if (attemptAnswersDbModelRefs) db.attemptAnswersDbModel,
                    if (questionSrsDbModelRefs) db.questionSrsDbModel,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (categoryId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.categoryId,
                            referencedTable: $$QuestionsDbModelTableReferences
                                ._categoryIdTable(db),
                            referencedColumn: $$QuestionsDbModelTableReferences
                                ._categoryIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (sourceDocId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.sourceDocId,
                            referencedTable: $$QuestionsDbModelTableReferences
                                ._sourceDocIdTable(db),
                            referencedColumn: $$QuestionsDbModelTableReferences
                                ._sourceDocIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (questionOptionsDbModelRefs)
                        await $_getPrefetchedDataByColumns<
                          QuestionsDbModelData,
                          $QuestionsDbModelTable,
                          QuestionOptionsDbModelData,
                          $QuestionOptionsDbModelTable
                        >(
                          currentTable: table,
                          referencedTable: $$QuestionsDbModelTableReferences
                              ._questionOptionsDbModelRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$QuestionsDbModelTableReferences(
                                db,
                                table,
                                p0,
                              ).questionOptionsDbModelRefs,
                          currentColumn: 'id',
                          referencedColumn: 'question_id',
                          typedResults: items,
                        ),
                      if (deckQuestionsDbModelRefs)
                        await $_getPrefetchedDataByColumns<
                          QuestionsDbModelData,
                          $QuestionsDbModelTable,
                          DeckQuestionsDbModelData,
                          $DeckQuestionsDbModelTable
                        >(
                          currentTable: table,
                          referencedTable: $$QuestionsDbModelTableReferences
                              ._deckQuestionsDbModelRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$QuestionsDbModelTableReferences(
                                db,
                                table,
                                p0,
                              ).deckQuestionsDbModelRefs,
                          currentColumn: 'id',
                          referencedColumn: 'question_id',
                          typedResults: items,
                        ),
                      if (attemptAnswersDbModelRefs)
                        await $_getPrefetchedDataByColumns<
                          QuestionsDbModelData,
                          $QuestionsDbModelTable,
                          AttemptAnswersDbModelData,
                          $AttemptAnswersDbModelTable
                        >(
                          currentTable: table,
                          referencedTable: $$QuestionsDbModelTableReferences
                              ._attemptAnswersDbModelRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$QuestionsDbModelTableReferences(
                                db,
                                table,
                                p0,
                              ).attemptAnswersDbModelRefs,
                          currentColumn: 'id',
                          referencedColumn: 'question_id',
                          typedResults: items,
                        ),
                      if (questionSrsDbModelRefs)
                        await $_getPrefetchedDataByColumns<
                          QuestionsDbModelData,
                          $QuestionsDbModelTable,
                          QuestionSrsDbModelData,
                          $QuestionSrsDbModelTable
                        >(
                          currentTable: table,
                          referencedTable: $$QuestionsDbModelTableReferences
                              ._questionSrsDbModelRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$QuestionsDbModelTableReferences(
                                db,
                                table,
                                p0,
                              ).questionSrsDbModelRefs,
                          currentColumn: 'id',
                          referencedColumn: 'question_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$QuestionsDbModelTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuestionsDbModelTable,
      QuestionsDbModelData,
      $$QuestionsDbModelTableFilterComposer,
      $$QuestionsDbModelTableOrderingComposer,
      $$QuestionsDbModelTableAnnotationComposer,
      $$QuestionsDbModelTableCreateCompanionBuilder,
      $$QuestionsDbModelTableUpdateCompanionBuilder,
      (QuestionsDbModelData, $$QuestionsDbModelTableReferences),
      QuestionsDbModelData,
      PrefetchHooks Function({
        bool categoryId,
        bool sourceDocId,
        bool questionOptionsDbModelRefs,
        bool deckQuestionsDbModelRefs,
        bool attemptAnswersDbModelRefs,
        bool questionSrsDbModelRefs,
      })
    >;
typedef $$QuestionOptionsDbModelTableCreateCompanionBuilder =
    QuestionOptionsDbModelCompanion Function({
      Value<String> id,
      required String questionId,
      required int position,
      required String label,
      required OptionRole role,
      Value<String?> blankLabel,
      Value<int> rowid,
    });
typedef $$QuestionOptionsDbModelTableUpdateCompanionBuilder =
    QuestionOptionsDbModelCompanion Function({
      Value<String> id,
      Value<String> questionId,
      Value<int> position,
      Value<String> label,
      Value<OptionRole> role,
      Value<String?> blankLabel,
      Value<int> rowid,
    });

final class $$QuestionOptionsDbModelTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $QuestionOptionsDbModelTable,
          QuestionOptionsDbModelData
        > {
  $$QuestionOptionsDbModelTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $QuestionsDbModelTable _questionIdTable(_$AppDatabase db) =>
      db.questionsDbModel.createAlias(
        'question_options_db_model__question_id__questions_db_model__id',
      );

  $$QuestionsDbModelTableProcessedTableManager get questionId {
    final $_column = $_itemColumn<String>('question_id')!;

    final manager = $$QuestionsDbModelTableTableManager(
      $_db,
      $_db.questionsDbModel,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_questionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $AttemptAnswersDbModelTable,
    List<AttemptAnswersDbModelData>
  >
  _attemptAnswersDbModelRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.attemptAnswersDbModel,
        aliasName: 'question_options_db_model__id__attempt_answers_db_model__selected_option_id',
      );

  $$AttemptAnswersDbModelTableProcessedTableManager
  get attemptAnswersDbModelRefs {
    final manager =
        $$AttemptAnswersDbModelTableTableManager(
          $_db,
          $_db.attemptAnswersDbModel,
        ).filter(
          (f) => f.selectedOptionId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(
      _attemptAnswersDbModelRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$QuestionOptionsDbModelTableFilterComposer
    extends Composer<_$AppDatabase, $QuestionOptionsDbModelTable> {
  $$QuestionOptionsDbModelTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OptionRole, OptionRole, String> get role =>
      $composableBuilder(
        column: $table.role,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get blankLabel => $composableBuilder(
    column: $table.blankLabel,
    builder: (column) => ColumnFilters(column),
  );

  $$QuestionsDbModelTableFilterComposer get questionId {
    final $$QuestionsDbModelTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questionsDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsDbModelTableFilterComposer(
            $db: $db,
            $table: $db.questionsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> attemptAnswersDbModelRefs(
    Expression<bool> Function($$AttemptAnswersDbModelTableFilterComposer f) f,
  ) {
    final $$AttemptAnswersDbModelTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.attemptAnswersDbModel,
          getReferencedColumn: (t) => t.selectedOptionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AttemptAnswersDbModelTableFilterComposer(
                $db: $db,
                $table: $db.attemptAnswersDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$QuestionOptionsDbModelTableOrderingComposer
    extends Composer<_$AppDatabase, $QuestionOptionsDbModelTable> {
  $$QuestionOptionsDbModelTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get role => $composableBuilder(
    column: $table.role,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blankLabel => $composableBuilder(
    column: $table.blankLabel,
    builder: (column) => ColumnOrderings(column),
  );

  $$QuestionsDbModelTableOrderingComposer get questionId {
    final $$QuestionsDbModelTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questionsDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsDbModelTableOrderingComposer(
            $db: $db,
            $table: $db.questionsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuestionOptionsDbModelTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuestionOptionsDbModelTable> {
  $$QuestionOptionsDbModelTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OptionRole, String> get role =>
      $composableBuilder(column: $table.role, builder: (column) => column);

  GeneratedColumn<String> get blankLabel => $composableBuilder(
    column: $table.blankLabel,
    builder: (column) => column,
  );

  $$QuestionsDbModelTableAnnotationComposer get questionId {
    final $$QuestionsDbModelTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questionsDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsDbModelTableAnnotationComposer(
            $db: $db,
            $table: $db.questionsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> attemptAnswersDbModelRefs<T extends Object>(
    Expression<T> Function($$AttemptAnswersDbModelTableAnnotationComposer a) f,
  ) {
    final $$AttemptAnswersDbModelTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.attemptAnswersDbModel,
          getReferencedColumn: (t) => t.selectedOptionId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AttemptAnswersDbModelTableAnnotationComposer(
                $db: $db,
                $table: $db.attemptAnswersDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$QuestionOptionsDbModelTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuestionOptionsDbModelTable,
          QuestionOptionsDbModelData,
          $$QuestionOptionsDbModelTableFilterComposer,
          $$QuestionOptionsDbModelTableOrderingComposer,
          $$QuestionOptionsDbModelTableAnnotationComposer,
          $$QuestionOptionsDbModelTableCreateCompanionBuilder,
          $$QuestionOptionsDbModelTableUpdateCompanionBuilder,
          (QuestionOptionsDbModelData, $$QuestionOptionsDbModelTableReferences),
          QuestionOptionsDbModelData,
          PrefetchHooks Function({
            bool questionId,
            bool attemptAnswersDbModelRefs,
          })
        > {
  $$QuestionOptionsDbModelTableTableManager(
    _$AppDatabase db,
    $QuestionOptionsDbModelTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestionOptionsDbModelTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$QuestionOptionsDbModelTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$QuestionOptionsDbModelTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> questionId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<OptionRole> role = const Value.absent(),
                Value<String?> blankLabel = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionOptionsDbModelCompanion(
                id: id,
                questionId: questionId,
                position: position,
                label: label,
                role: role,
                blankLabel: blankLabel,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String questionId,
                required int position,
                required String label,
                required OptionRole role,
                Value<String?> blankLabel = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionOptionsDbModelCompanion.insert(
                id: id,
                questionId: questionId,
                position: position,
                label: label,
                role: role,
                blankLabel: blankLabel,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $QuestionOptionsDbModelTable,
                    QuestionOptionsDbModelData
                  >(table),
                  $$QuestionOptionsDbModelTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({questionId = false, attemptAnswersDbModelRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (attemptAnswersDbModelRefs) db.attemptAnswersDbModel,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (questionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.questionId,
                            referencedTable:
                                $$QuestionOptionsDbModelTableReferences
                                    ._questionIdTable(db),
                            referencedColumn:
                                $$QuestionOptionsDbModelTableReferences
                                    ._questionIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (attemptAnswersDbModelRefs)
                        await $_getPrefetchedDataByColumns<
                          QuestionOptionsDbModelData,
                          $QuestionOptionsDbModelTable,
                          AttemptAnswersDbModelData,
                          $AttemptAnswersDbModelTable
                        >(
                          currentTable: table,
                          referencedTable:
                              $$QuestionOptionsDbModelTableReferences
                                  ._attemptAnswersDbModelRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$QuestionOptionsDbModelTableReferences(
                                db,
                                table,
                                p0,
                              ).attemptAnswersDbModelRefs,
                          currentColumn: 'id',
                          referencedColumn: 'selected_option_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$QuestionOptionsDbModelTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuestionOptionsDbModelTable,
      QuestionOptionsDbModelData,
      $$QuestionOptionsDbModelTableFilterComposer,
      $$QuestionOptionsDbModelTableOrderingComposer,
      $$QuestionOptionsDbModelTableAnnotationComposer,
      $$QuestionOptionsDbModelTableCreateCompanionBuilder,
      $$QuestionOptionsDbModelTableUpdateCompanionBuilder,
      (QuestionOptionsDbModelData, $$QuestionOptionsDbModelTableReferences),
      QuestionOptionsDbModelData,
      PrefetchHooks Function({bool questionId, bool attemptAnswersDbModelRefs})
    >;
typedef $$DecksDbModelTableCreateCompanionBuilder =
    DecksDbModelCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      required String name,
      Value<String?> description,
      required DeckOrigin origin,
      Value<int> rowid,
    });
typedef $$DecksDbModelTableUpdateCompanionBuilder =
    DecksDbModelCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<DateTime?> updatedAt,
      Value<String> name,
      Value<String?> description,
      Value<DeckOrigin> origin,
      Value<int> rowid,
    });

final class $$DecksDbModelTableReferences
    extends
        BaseReferences<_$AppDatabase, $DecksDbModelTable, DecksDbModelData> {
  $$DecksDbModelTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $DeckCoversDbModelTable,
    List<DeckCoversDbModelData>
  >
  _deckCoversDbModelRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.deckCoversDbModel,
        aliasName: 'decks_db_model__id__deck_covers_db_model__deck_id',
      );

  $$DeckCoversDbModelTableProcessedTableManager get deckCoversDbModelRefs {
    final manager = $$DeckCoversDbModelTableTableManager(
      $_db,
      $_db.deckCoversDbModel,
    ).filter((f) => f.deckId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _deckCoversDbModelRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $DeckQuestionsDbModelTable,
    List<DeckQuestionsDbModelData>
  >
  _deckQuestionsDbModelRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.deckQuestionsDbModel,
        aliasName: 'decks_db_model__id__deck_questions_db_model__deck_id',
      );

  $$DeckQuestionsDbModelTableProcessedTableManager
  get deckQuestionsDbModelRefs {
    final manager = $$DeckQuestionsDbModelTableTableManager(
      $_db,
      $_db.deckQuestionsDbModel,
    ).filter((f) => f.deckId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _deckQuestionsDbModelRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AttemptsDbModelTable, List<AttemptsDbModelData>>
  _attemptsDbModelRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.attemptsDbModel,
    aliasName: 'decks_db_model__id__attempts_db_model__deck_id',
  );

  $$AttemptsDbModelTableProcessedTableManager get attemptsDbModelRefs {
    final manager = $$AttemptsDbModelTableTableManager(
      $_db,
      $_db.attemptsDbModel,
    ).filter((f) => f.deckId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _attemptsDbModelRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $DeckSourceDocumentsDbModelTable,
    List<DeckSourceDocumentsDbModelData>
  >
  _deckSourceDocumentsDbModelRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.deckSourceDocumentsDbModel,
        aliasName:
            'decks_db_model__id__deck_source_documents_db_model__deck_id',
      );

  $$DeckSourceDocumentsDbModelTableProcessedTableManager
  get deckSourceDocumentsDbModelRefs {
    final manager = $$DeckSourceDocumentsDbModelTableTableManager(
      $_db,
      $_db.deckSourceDocumentsDbModel,
    ).filter((f) => f.deckId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _deckSourceDocumentsDbModelRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DecksDbModelTableFilterComposer
    extends Composer<_$AppDatabase, $DecksDbModelTable> {
  $$DecksDbModelTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DeckOrigin, DeckOrigin, String> get origin =>
      $composableBuilder(
        column: $table.origin,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  Expression<bool> deckCoversDbModelRefs(
    Expression<bool> Function($$DeckCoversDbModelTableFilterComposer f) f,
  ) {
    final $$DeckCoversDbModelTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deckCoversDbModel,
      getReferencedColumn: (t) => t.deckId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeckCoversDbModelTableFilterComposer(
            $db: $db,
            $table: $db.deckCoversDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> deckQuestionsDbModelRefs(
    Expression<bool> Function($$DeckQuestionsDbModelTableFilterComposer f) f,
  ) {
    final $$DeckQuestionsDbModelTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.deckQuestionsDbModel,
      getReferencedColumn: (t) => t.deckId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DeckQuestionsDbModelTableFilterComposer(
            $db: $db,
            $table: $db.deckQuestionsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> attemptsDbModelRefs(
    Expression<bool> Function($$AttemptsDbModelTableFilterComposer f) f,
  ) {
    final $$AttemptsDbModelTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attemptsDbModel,
      getReferencedColumn: (t) => t.deckId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttemptsDbModelTableFilterComposer(
            $db: $db,
            $table: $db.attemptsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> deckSourceDocumentsDbModelRefs(
    Expression<bool> Function($$DeckSourceDocumentsDbModelTableFilterComposer f)
    f,
  ) {
    final $$DeckSourceDocumentsDbModelTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.deckSourceDocumentsDbModel,
          getReferencedColumn: (t) => t.deckId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DeckSourceDocumentsDbModelTableFilterComposer(
                $db: $db,
                $table: $db.deckSourceDocumentsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$DecksDbModelTableOrderingComposer
    extends Composer<_$AppDatabase, $DecksDbModelTable> {
  $$DecksDbModelTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origin => $composableBuilder(
    column: $table.origin,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DecksDbModelTableAnnotationComposer
    extends Composer<_$AppDatabase, $DecksDbModelTable> {
  $$DecksDbModelTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DeckOrigin, String> get origin =>
      $composableBuilder(column: $table.origin, builder: (column) => column);

  Expression<T> deckCoversDbModelRefs<T extends Object>(
    Expression<T> Function($$DeckCoversDbModelTableAnnotationComposer a) f,
  ) {
    final $$DeckCoversDbModelTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.deckCoversDbModel,
          getReferencedColumn: (t) => t.deckId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DeckCoversDbModelTableAnnotationComposer(
                $db: $db,
                $table: $db.deckCoversDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> deckQuestionsDbModelRefs<T extends Object>(
    Expression<T> Function($$DeckQuestionsDbModelTableAnnotationComposer a) f,
  ) {
    final $$DeckQuestionsDbModelTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.deckQuestionsDbModel,
          getReferencedColumn: (t) => t.deckId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DeckQuestionsDbModelTableAnnotationComposer(
                $db: $db,
                $table: $db.deckQuestionsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> attemptsDbModelRefs<T extends Object>(
    Expression<T> Function($$AttemptsDbModelTableAnnotationComposer a) f,
  ) {
    final $$AttemptsDbModelTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.attemptsDbModel,
      getReferencedColumn: (t) => t.deckId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttemptsDbModelTableAnnotationComposer(
            $db: $db,
            $table: $db.attemptsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> deckSourceDocumentsDbModelRefs<T extends Object>(
    Expression<T> Function(
      $$DeckSourceDocumentsDbModelTableAnnotationComposer a,
    )
    f,
  ) {
    final $$DeckSourceDocumentsDbModelTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.deckSourceDocumentsDbModel,
          getReferencedColumn: (t) => t.deckId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$DeckSourceDocumentsDbModelTableAnnotationComposer(
                $db: $db,
                $table: $db.deckSourceDocumentsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$DecksDbModelTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DecksDbModelTable,
          DecksDbModelData,
          $$DecksDbModelTableFilterComposer,
          $$DecksDbModelTableOrderingComposer,
          $$DecksDbModelTableAnnotationComposer,
          $$DecksDbModelTableCreateCompanionBuilder,
          $$DecksDbModelTableUpdateCompanionBuilder,
          (DecksDbModelData, $$DecksDbModelTableReferences),
          DecksDbModelData,
          PrefetchHooks Function({
            bool deckCoversDbModelRefs,
            bool deckQuestionsDbModelRefs,
            bool attemptsDbModelRefs,
            bool deckSourceDocumentsDbModelRefs,
          })
        > {
  $$DecksDbModelTableTableManager(_$AppDatabase db, $DecksDbModelTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DecksDbModelTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DecksDbModelTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DecksDbModelTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<DeckOrigin> origin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DecksDbModelCompanion(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                description: description,
                origin: origin,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                required String name,
                Value<String?> description = const Value.absent(),
                required DeckOrigin origin,
                Value<int> rowid = const Value.absent(),
              }) => DecksDbModelCompanion.insert(
                id: id,
                createdAt: createdAt,
                updatedAt: updatedAt,
                name: name,
                description: description,
                origin: origin,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DecksDbModelTable, DecksDbModelData>(table),
                  $$DecksDbModelTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                deckCoversDbModelRefs = false,
                deckQuestionsDbModelRefs = false,
                attemptsDbModelRefs = false,
                deckSourceDocumentsDbModelRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (deckCoversDbModelRefs) db.deckCoversDbModel,
                    if (deckQuestionsDbModelRefs) db.deckQuestionsDbModel,
                    if (attemptsDbModelRefs) db.attemptsDbModel,
                    if (deckSourceDocumentsDbModelRefs)
                      db.deckSourceDocumentsDbModel,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (deckCoversDbModelRefs)
                        await $_getPrefetchedDataByColumns<
                          DecksDbModelData,
                          $DecksDbModelTable,
                          DeckCoversDbModelData,
                          $DeckCoversDbModelTable
                        >(
                          currentTable: table,
                          referencedTable: $$DecksDbModelTableReferences
                              ._deckCoversDbModelRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DecksDbModelTableReferences(
                                db,
                                table,
                                p0,
                              ).deckCoversDbModelRefs,
                          currentColumn: 'id',
                          referencedColumn: 'deck_id',
                          typedResults: items,
                        ),
                      if (deckQuestionsDbModelRefs)
                        await $_getPrefetchedDataByColumns<
                          DecksDbModelData,
                          $DecksDbModelTable,
                          DeckQuestionsDbModelData,
                          $DeckQuestionsDbModelTable
                        >(
                          currentTable: table,
                          referencedTable: $$DecksDbModelTableReferences
                              ._deckQuestionsDbModelRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DecksDbModelTableReferences(
                                db,
                                table,
                                p0,
                              ).deckQuestionsDbModelRefs,
                          currentColumn: 'id',
                          referencedColumn: 'deck_id',
                          typedResults: items,
                        ),
                      if (attemptsDbModelRefs)
                        await $_getPrefetchedDataByColumns<
                          DecksDbModelData,
                          $DecksDbModelTable,
                          AttemptsDbModelData,
                          $AttemptsDbModelTable
                        >(
                          currentTable: table,
                          referencedTable: $$DecksDbModelTableReferences
                              ._attemptsDbModelRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DecksDbModelTableReferences(
                                db,
                                table,
                                p0,
                              ).attemptsDbModelRefs,
                          currentColumn: 'id',
                          referencedColumn: 'deck_id',
                          typedResults: items,
                        ),
                      if (deckSourceDocumentsDbModelRefs)
                        await $_getPrefetchedDataByColumns<
                          DecksDbModelData,
                          $DecksDbModelTable,
                          DeckSourceDocumentsDbModelData,
                          $DeckSourceDocumentsDbModelTable
                        >(
                          currentTable: table,
                          referencedTable: $$DecksDbModelTableReferences
                              ._deckSourceDocumentsDbModelRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DecksDbModelTableReferences(
                                db,
                                table,
                                p0,
                              ).deckSourceDocumentsDbModelRefs,
                          currentColumn: 'id',
                          referencedColumn: 'deck_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DecksDbModelTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DecksDbModelTable,
      DecksDbModelData,
      $$DecksDbModelTableFilterComposer,
      $$DecksDbModelTableOrderingComposer,
      $$DecksDbModelTableAnnotationComposer,
      $$DecksDbModelTableCreateCompanionBuilder,
      $$DecksDbModelTableUpdateCompanionBuilder,
      (DecksDbModelData, $$DecksDbModelTableReferences),
      DecksDbModelData,
      PrefetchHooks Function({
        bool deckCoversDbModelRefs,
        bool deckQuestionsDbModelRefs,
        bool attemptsDbModelRefs,
        bool deckSourceDocumentsDbModelRefs,
      })
    >;
typedef $$DeckCoversDbModelTableCreateCompanionBuilder =
    DeckCoversDbModelCompanion Function({
      required String deckId,
      required DeckCoverKind kind,
      required String reference,
      Value<int> rowid,
    });
typedef $$DeckCoversDbModelTableUpdateCompanionBuilder =
    DeckCoversDbModelCompanion Function({
      Value<String> deckId,
      Value<DeckCoverKind> kind,
      Value<String> reference,
      Value<int> rowid,
    });

final class $$DeckCoversDbModelTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $DeckCoversDbModelTable,
          DeckCoversDbModelData
        > {
  $$DeckCoversDbModelTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DecksDbModelTable _deckIdTable(_$AppDatabase db) => db.decksDbModel
      .createAlias('deck_covers_db_model__deck_id__decks_db_model__id');

  $$DecksDbModelTableProcessedTableManager get deckId {
    final $_column = $_itemColumn<String>('deck_id')!;

    final manager = $$DecksDbModelTableTableManager(
      $_db,
      $_db.decksDbModel,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deckIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DeckCoversDbModelTableFilterComposer
    extends Composer<_$AppDatabase, $DeckCoversDbModelTable> {
  $$DeckCoversDbModelTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<DeckCoverKind, DeckCoverKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnFilters(column),
  );

  $$DecksDbModelTableFilterComposer get deckId {
    final $$DecksDbModelTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decksDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksDbModelTableFilterComposer(
            $db: $db,
            $table: $db.decksDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeckCoversDbModelTableOrderingComposer
    extends Composer<_$AppDatabase, $DeckCoversDbModelTable> {
  $$DeckCoversDbModelTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reference => $composableBuilder(
    column: $table.reference,
    builder: (column) => ColumnOrderings(column),
  );

  $$DecksDbModelTableOrderingComposer get deckId {
    final $$DecksDbModelTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decksDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksDbModelTableOrderingComposer(
            $db: $db,
            $table: $db.decksDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeckCoversDbModelTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeckCoversDbModelTable> {
  $$DeckCoversDbModelTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<DeckCoverKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get reference =>
      $composableBuilder(column: $table.reference, builder: (column) => column);

  $$DecksDbModelTableAnnotationComposer get deckId {
    final $$DecksDbModelTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decksDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksDbModelTableAnnotationComposer(
            $db: $db,
            $table: $db.decksDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeckCoversDbModelTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeckCoversDbModelTable,
          DeckCoversDbModelData,
          $$DeckCoversDbModelTableFilterComposer,
          $$DeckCoversDbModelTableOrderingComposer,
          $$DeckCoversDbModelTableAnnotationComposer,
          $$DeckCoversDbModelTableCreateCompanionBuilder,
          $$DeckCoversDbModelTableUpdateCompanionBuilder,
          (DeckCoversDbModelData, $$DeckCoversDbModelTableReferences),
          DeckCoversDbModelData,
          PrefetchHooks Function({bool deckId})
        > {
  $$DeckCoversDbModelTableTableManager(
    _$AppDatabase db,
    $DeckCoversDbModelTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeckCoversDbModelTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeckCoversDbModelTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DeckCoversDbModelTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> deckId = const Value.absent(),
                Value<DeckCoverKind> kind = const Value.absent(),
                Value<String> reference = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeckCoversDbModelCompanion(
                deckId: deckId,
                kind: kind,
                reference: reference,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String deckId,
                required DeckCoverKind kind,
                required String reference,
                Value<int> rowid = const Value.absent(),
              }) => DeckCoversDbModelCompanion.insert(
                deckId: deckId,
                kind: kind,
                reference: reference,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DeckCoversDbModelTable, DeckCoversDbModelData>(
                    table,
                  ),
                  $$DeckCoversDbModelTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({deckId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (deckId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.deckId,
                        referencedTable: $$DeckCoversDbModelTableReferences
                            ._deckIdTable(db),
                        referencedColumn: $$DeckCoversDbModelTableReferences
                            ._deckIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DeckCoversDbModelTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeckCoversDbModelTable,
      DeckCoversDbModelData,
      $$DeckCoversDbModelTableFilterComposer,
      $$DeckCoversDbModelTableOrderingComposer,
      $$DeckCoversDbModelTableAnnotationComposer,
      $$DeckCoversDbModelTableCreateCompanionBuilder,
      $$DeckCoversDbModelTableUpdateCompanionBuilder,
      (DeckCoversDbModelData, $$DeckCoversDbModelTableReferences),
      DeckCoversDbModelData,
      PrefetchHooks Function({bool deckId})
    >;
typedef $$DeckQuestionsDbModelTableCreateCompanionBuilder =
    DeckQuestionsDbModelCompanion Function({
      required String deckId,
      required String questionId,
      required int position,
      Value<int> rowid,
    });
typedef $$DeckQuestionsDbModelTableUpdateCompanionBuilder =
    DeckQuestionsDbModelCompanion Function({
      Value<String> deckId,
      Value<String> questionId,
      Value<int> position,
      Value<int> rowid,
    });

final class $$DeckQuestionsDbModelTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $DeckQuestionsDbModelTable,
          DeckQuestionsDbModelData
        > {
  $$DeckQuestionsDbModelTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DecksDbModelTable _deckIdTable(_$AppDatabase db) => db.decksDbModel
      .createAlias('deck_questions_db_model__deck_id__decks_db_model__id');

  $$DecksDbModelTableProcessedTableManager get deckId {
    final $_column = $_itemColumn<String>('deck_id')!;

    final manager = $$DecksDbModelTableTableManager(
      $_db,
      $_db.decksDbModel,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deckIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $QuestionsDbModelTable _questionIdTable(_$AppDatabase db) =>
      db.questionsDbModel.createAlias(
        'deck_questions_db_model__question_id__questions_db_model__id',
      );

  $$QuestionsDbModelTableProcessedTableManager get questionId {
    final $_column = $_itemColumn<String>('question_id')!;

    final manager = $$QuestionsDbModelTableTableManager(
      $_db,
      $_db.questionsDbModel,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_questionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DeckQuestionsDbModelTableFilterComposer
    extends Composer<_$AppDatabase, $DeckQuestionsDbModelTable> {
  $$DeckQuestionsDbModelTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  $$DecksDbModelTableFilterComposer get deckId {
    final $$DecksDbModelTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decksDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksDbModelTableFilterComposer(
            $db: $db,
            $table: $db.decksDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QuestionsDbModelTableFilterComposer get questionId {
    final $$QuestionsDbModelTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questionsDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsDbModelTableFilterComposer(
            $db: $db,
            $table: $db.questionsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeckQuestionsDbModelTableOrderingComposer
    extends Composer<_$AppDatabase, $DeckQuestionsDbModelTable> {
  $$DeckQuestionsDbModelTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  $$DecksDbModelTableOrderingComposer get deckId {
    final $$DecksDbModelTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decksDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksDbModelTableOrderingComposer(
            $db: $db,
            $table: $db.decksDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QuestionsDbModelTableOrderingComposer get questionId {
    final $$QuestionsDbModelTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questionsDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsDbModelTableOrderingComposer(
            $db: $db,
            $table: $db.questionsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeckQuestionsDbModelTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeckQuestionsDbModelTable> {
  $$DeckQuestionsDbModelTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  $$DecksDbModelTableAnnotationComposer get deckId {
    final $$DecksDbModelTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decksDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksDbModelTableAnnotationComposer(
            $db: $db,
            $table: $db.decksDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QuestionsDbModelTableAnnotationComposer get questionId {
    final $$QuestionsDbModelTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questionsDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsDbModelTableAnnotationComposer(
            $db: $db,
            $table: $db.questionsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DeckQuestionsDbModelTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeckQuestionsDbModelTable,
          DeckQuestionsDbModelData,
          $$DeckQuestionsDbModelTableFilterComposer,
          $$DeckQuestionsDbModelTableOrderingComposer,
          $$DeckQuestionsDbModelTableAnnotationComposer,
          $$DeckQuestionsDbModelTableCreateCompanionBuilder,
          $$DeckQuestionsDbModelTableUpdateCompanionBuilder,
          (DeckQuestionsDbModelData, $$DeckQuestionsDbModelTableReferences),
          DeckQuestionsDbModelData,
          PrefetchHooks Function({bool deckId, bool questionId})
        > {
  $$DeckQuestionsDbModelTableTableManager(
    _$AppDatabase db,
    $DeckQuestionsDbModelTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeckQuestionsDbModelTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DeckQuestionsDbModelTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DeckQuestionsDbModelTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> deckId = const Value.absent(),
                Value<String> questionId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeckQuestionsDbModelCompanion(
                deckId: deckId,
                questionId: questionId,
                position: position,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String deckId,
                required String questionId,
                required int position,
                Value<int> rowid = const Value.absent(),
              }) => DeckQuestionsDbModelCompanion.insert(
                deckId: deckId,
                questionId: questionId,
                position: position,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $DeckQuestionsDbModelTable,
                    DeckQuestionsDbModelData
                  >(table),
                  $$DeckQuestionsDbModelTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({deckId = false, questionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (deckId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.deckId,
                        referencedTable: $$DeckQuestionsDbModelTableReferences
                            ._deckIdTable(db),
                        referencedColumn: $$DeckQuestionsDbModelTableReferences
                            ._deckIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (questionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.questionId,
                        referencedTable: $$DeckQuestionsDbModelTableReferences
                            ._questionIdTable(db),
                        referencedColumn: $$DeckQuestionsDbModelTableReferences
                            ._questionIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DeckQuestionsDbModelTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeckQuestionsDbModelTable,
      DeckQuestionsDbModelData,
      $$DeckQuestionsDbModelTableFilterComposer,
      $$DeckQuestionsDbModelTableOrderingComposer,
      $$DeckQuestionsDbModelTableAnnotationComposer,
      $$DeckQuestionsDbModelTableCreateCompanionBuilder,
      $$DeckQuestionsDbModelTableUpdateCompanionBuilder,
      (DeckQuestionsDbModelData, $$DeckQuestionsDbModelTableReferences),
      DeckQuestionsDbModelData,
      PrefetchHooks Function({bool deckId, bool questionId})
    >;
typedef $$AttemptsDbModelTableCreateCompanionBuilder =
    AttemptsDbModelCompanion Function({
      Value<String> id,
      Value<String?> deckId,
      required AttemptMode mode,
      Value<AttemptStatus> status,
      required DateTime startedAt,
      Value<DateTime?> finishedAt,
      required int utcOffsetMinutes,
      Value<String> questionIdsJson,
      Value<int> rowid,
    });
typedef $$AttemptsDbModelTableUpdateCompanionBuilder =
    AttemptsDbModelCompanion Function({
      Value<String> id,
      Value<String?> deckId,
      Value<AttemptMode> mode,
      Value<AttemptStatus> status,
      Value<DateTime> startedAt,
      Value<DateTime?> finishedAt,
      Value<int> utcOffsetMinutes,
      Value<String> questionIdsJson,
      Value<int> rowid,
    });

final class $$AttemptsDbModelTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AttemptsDbModelTable,
          AttemptsDbModelData
        > {
  $$AttemptsDbModelTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DecksDbModelTable _deckIdTable(_$AppDatabase db) => db.decksDbModel
      .createAlias('attempts_db_model__deck_id__decks_db_model__id');

  $$DecksDbModelTableProcessedTableManager? get deckId {
    final $_column = $_itemColumn<String>('deck_id');
    if ($_column == null) return null;
    final manager = $$DecksDbModelTableTableManager(
      $_db,
      $_db.decksDbModel,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deckIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<
    $AttemptAnswersDbModelTable,
    List<AttemptAnswersDbModelData>
  >
  _attemptAnswersDbModelRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.attemptAnswersDbModel,
        aliasName:
            'attempts_db_model__id__attempt_answers_db_model__attempt_id',
      );

  $$AttemptAnswersDbModelTableProcessedTableManager
  get attemptAnswersDbModelRefs {
    final manager = $$AttemptAnswersDbModelTableTableManager(
      $_db,
      $_db.attemptAnswersDbModel,
    ).filter((f) => f.attemptId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _attemptAnswersDbModelRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AttemptsDbModelTableFilterComposer
    extends Composer<_$AppDatabase, $AttemptsDbModelTable> {
  $$AttemptsDbModelTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AttemptMode, AttemptMode, String> get mode =>
      $composableBuilder(
        column: $table.mode,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<AttemptStatus, AttemptStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get questionIdsJson => $composableBuilder(
    column: $table.questionIdsJson,
    builder: (column) => ColumnFilters(column),
  );

  $$DecksDbModelTableFilterComposer get deckId {
    final $$DecksDbModelTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decksDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksDbModelTableFilterComposer(
            $db: $db,
            $table: $db.decksDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> attemptAnswersDbModelRefs(
    Expression<bool> Function($$AttemptAnswersDbModelTableFilterComposer f) f,
  ) {
    final $$AttemptAnswersDbModelTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.attemptAnswersDbModel,
          getReferencedColumn: (t) => t.attemptId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AttemptAnswersDbModelTableFilterComposer(
                $db: $db,
                $table: $db.attemptAnswersDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$AttemptsDbModelTableOrderingComposer
    extends Composer<_$AppDatabase, $AttemptsDbModelTable> {
  $$AttemptsDbModelTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get questionIdsJson => $composableBuilder(
    column: $table.questionIdsJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$DecksDbModelTableOrderingComposer get deckId {
    final $$DecksDbModelTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decksDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksDbModelTableOrderingComposer(
            $db: $db,
            $table: $db.decksDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AttemptsDbModelTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttemptsDbModelTable> {
  $$AttemptsDbModelTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AttemptMode, String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AttemptStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get utcOffsetMinutes => $composableBuilder(
    column: $table.utcOffsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get questionIdsJson => $composableBuilder(
    column: $table.questionIdsJson,
    builder: (column) => column,
  );

  $$DecksDbModelTableAnnotationComposer get deckId {
    final $$DecksDbModelTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decksDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksDbModelTableAnnotationComposer(
            $db: $db,
            $table: $db.decksDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> attemptAnswersDbModelRefs<T extends Object>(
    Expression<T> Function($$AttemptAnswersDbModelTableAnnotationComposer a) f,
  ) {
    final $$AttemptAnswersDbModelTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.attemptAnswersDbModel,
          getReferencedColumn: (t) => t.attemptId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$AttemptAnswersDbModelTableAnnotationComposer(
                $db: $db,
                $table: $db.attemptAnswersDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$AttemptsDbModelTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttemptsDbModelTable,
          AttemptsDbModelData,
          $$AttemptsDbModelTableFilterComposer,
          $$AttemptsDbModelTableOrderingComposer,
          $$AttemptsDbModelTableAnnotationComposer,
          $$AttemptsDbModelTableCreateCompanionBuilder,
          $$AttemptsDbModelTableUpdateCompanionBuilder,
          (AttemptsDbModelData, $$AttemptsDbModelTableReferences),
          AttemptsDbModelData,
          PrefetchHooks Function({bool deckId, bool attemptAnswersDbModelRefs})
        > {
  $$AttemptsDbModelTableTableManager(
    _$AppDatabase db,
    $AttemptsDbModelTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttemptsDbModelTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AttemptsDbModelTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AttemptsDbModelTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> deckId = const Value.absent(),
                Value<AttemptMode> mode = const Value.absent(),
                Value<AttemptStatus> status = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<int> utcOffsetMinutes = const Value.absent(),
                Value<String> questionIdsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttemptsDbModelCompanion(
                id: id,
                deckId: deckId,
                mode: mode,
                status: status,
                startedAt: startedAt,
                finishedAt: finishedAt,
                utcOffsetMinutes: utcOffsetMinutes,
                questionIdsJson: questionIdsJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> deckId = const Value.absent(),
                required AttemptMode mode,
                Value<AttemptStatus> status = const Value.absent(),
                required DateTime startedAt,
                Value<DateTime?> finishedAt = const Value.absent(),
                required int utcOffsetMinutes,
                Value<String> questionIdsJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttemptsDbModelCompanion.insert(
                id: id,
                deckId: deckId,
                mode: mode,
                status: status,
                startedAt: startedAt,
                finishedAt: finishedAt,
                utcOffsetMinutes: utcOffsetMinutes,
                questionIdsJson: questionIdsJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AttemptsDbModelTable, AttemptsDbModelData>(
                    table,
                  ),
                  $$AttemptsDbModelTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({deckId = false, attemptAnswersDbModelRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (attemptAnswersDbModelRefs) db.attemptAnswersDbModel,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (deckId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.deckId,
                            referencedTable: $$AttemptsDbModelTableReferences
                                ._deckIdTable(db),
                            referencedColumn: $$AttemptsDbModelTableReferences
                                ._deckIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (attemptAnswersDbModelRefs)
                        await $_getPrefetchedDataByColumns<
                          AttemptsDbModelData,
                          $AttemptsDbModelTable,
                          AttemptAnswersDbModelData,
                          $AttemptAnswersDbModelTable
                        >(
                          currentTable: table,
                          referencedTable: $$AttemptsDbModelTableReferences
                              ._attemptAnswersDbModelRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AttemptsDbModelTableReferences(
                                db,
                                table,
                                p0,
                              ).attemptAnswersDbModelRefs,
                          currentColumn: 'id',
                          referencedColumn: 'attempt_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AttemptsDbModelTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttemptsDbModelTable,
      AttemptsDbModelData,
      $$AttemptsDbModelTableFilterComposer,
      $$AttemptsDbModelTableOrderingComposer,
      $$AttemptsDbModelTableAnnotationComposer,
      $$AttemptsDbModelTableCreateCompanionBuilder,
      $$AttemptsDbModelTableUpdateCompanionBuilder,
      (AttemptsDbModelData, $$AttemptsDbModelTableReferences),
      AttemptsDbModelData,
      PrefetchHooks Function({bool deckId, bool attemptAnswersDbModelRefs})
    >;
typedef $$AttemptAnswersDbModelTableCreateCompanionBuilder =
    AttemptAnswersDbModelCompanion Function({
      Value<String> id,
      required String attemptId,
      Value<String?> questionId,
      Value<String?> selectedOptionId,
      required AnswerOutcome outcome,
      Value<int> timeMs,
      required DateTime answeredAt,
      Value<String?> textAnswer,
      Value<String?> blankAnswersJson,
      Value<int> rowid,
    });
typedef $$AttemptAnswersDbModelTableUpdateCompanionBuilder =
    AttemptAnswersDbModelCompanion Function({
      Value<String> id,
      Value<String> attemptId,
      Value<String?> questionId,
      Value<String?> selectedOptionId,
      Value<AnswerOutcome> outcome,
      Value<int> timeMs,
      Value<DateTime> answeredAt,
      Value<String?> textAnswer,
      Value<String?> blankAnswersJson,
      Value<int> rowid,
    });

final class $$AttemptAnswersDbModelTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AttemptAnswersDbModelTable,
          AttemptAnswersDbModelData
        > {
  $$AttemptAnswersDbModelTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AttemptsDbModelTable _attemptIdTable(_$AppDatabase db) =>
      db.attemptsDbModel.createAlias(
        'attempt_answers_db_model__attempt_id__attempts_db_model__id',
      );

  $$AttemptsDbModelTableProcessedTableManager get attemptId {
    final $_column = $_itemColumn<String>('attempt_id')!;

    final manager = $$AttemptsDbModelTableTableManager(
      $_db,
      $_db.attemptsDbModel,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_attemptIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $QuestionsDbModelTable _questionIdTable(_$AppDatabase db) =>
      db.questionsDbModel.createAlias(
        'attempt_answers_db_model__question_id__questions_db_model__id',
      );

  $$QuestionsDbModelTableProcessedTableManager? get questionId {
    final $_column = $_itemColumn<String>('question_id');
    if ($_column == null) return null;
    final manager = $$QuestionsDbModelTableTableManager(
      $_db,
      $_db.questionsDbModel,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_questionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $QuestionOptionsDbModelTable _selectedOptionIdTable(
    _$AppDatabase db,
  ) => db.questionOptionsDbModel.createAlias(
    'attempt_answers_db_model__selected_option_id__question_options_db_model__id',
  );

  $$QuestionOptionsDbModelTableProcessedTableManager? get selectedOptionId {
    final $_column = $_itemColumn<String>('selected_option_id');
    if ($_column == null) return null;
    final manager = $$QuestionOptionsDbModelTableTableManager(
      $_db,
      $_db.questionOptionsDbModel,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_selectedOptionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AttemptAnswersDbModelTableFilterComposer
    extends Composer<_$AppDatabase, $AttemptAnswersDbModelTable> {
  $$AttemptAnswersDbModelTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AnswerOutcome, AnswerOutcome, String>
  get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get timeMs => $composableBuilder(
    column: $table.timeMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textAnswer => $composableBuilder(
    column: $table.textAnswer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get blankAnswersJson => $composableBuilder(
    column: $table.blankAnswersJson,
    builder: (column) => ColumnFilters(column),
  );

  $$AttemptsDbModelTableFilterComposer get attemptId {
    final $$AttemptsDbModelTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attemptId,
      referencedTable: $db.attemptsDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttemptsDbModelTableFilterComposer(
            $db: $db,
            $table: $db.attemptsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QuestionsDbModelTableFilterComposer get questionId {
    final $$QuestionsDbModelTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questionsDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsDbModelTableFilterComposer(
            $db: $db,
            $table: $db.questionsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QuestionOptionsDbModelTableFilterComposer get selectedOptionId {
    final $$QuestionOptionsDbModelTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.selectedOptionId,
          referencedTable: $db.questionOptionsDbModel,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$QuestionOptionsDbModelTableFilterComposer(
                $db: $db,
                $table: $db.questionOptionsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$AttemptAnswersDbModelTableOrderingComposer
    extends Composer<_$AppDatabase, $AttemptAnswersDbModelTable> {
  $$AttemptAnswersDbModelTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get timeMs => $composableBuilder(
    column: $table.timeMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textAnswer => $composableBuilder(
    column: $table.textAnswer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get blankAnswersJson => $composableBuilder(
    column: $table.blankAnswersJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$AttemptsDbModelTableOrderingComposer get attemptId {
    final $$AttemptsDbModelTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attemptId,
      referencedTable: $db.attemptsDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttemptsDbModelTableOrderingComposer(
            $db: $db,
            $table: $db.attemptsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QuestionsDbModelTableOrderingComposer get questionId {
    final $$QuestionsDbModelTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questionsDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsDbModelTableOrderingComposer(
            $db: $db,
            $table: $db.questionsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QuestionOptionsDbModelTableOrderingComposer get selectedOptionId {
    final $$QuestionOptionsDbModelTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.selectedOptionId,
          referencedTable: $db.questionOptionsDbModel,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$QuestionOptionsDbModelTableOrderingComposer(
                $db: $db,
                $table: $db.questionOptionsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$AttemptAnswersDbModelTableAnnotationComposer
    extends Composer<_$AppDatabase, $AttemptAnswersDbModelTable> {
  $$AttemptAnswersDbModelTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AnswerOutcome, String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<int> get timeMs =>
      $composableBuilder(column: $table.timeMs, builder: (column) => column);

  GeneratedColumn<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get textAnswer => $composableBuilder(
    column: $table.textAnswer,
    builder: (column) => column,
  );

  GeneratedColumn<String> get blankAnswersJson => $composableBuilder(
    column: $table.blankAnswersJson,
    builder: (column) => column,
  );

  $$AttemptsDbModelTableAnnotationComposer get attemptId {
    final $$AttemptsDbModelTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.attemptId,
      referencedTable: $db.attemptsDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AttemptsDbModelTableAnnotationComposer(
            $db: $db,
            $table: $db.attemptsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QuestionsDbModelTableAnnotationComposer get questionId {
    final $$QuestionsDbModelTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questionsDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsDbModelTableAnnotationComposer(
            $db: $db,
            $table: $db.questionsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QuestionOptionsDbModelTableAnnotationComposer get selectedOptionId {
    final $$QuestionOptionsDbModelTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.selectedOptionId,
          referencedTable: $db.questionOptionsDbModel,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$QuestionOptionsDbModelTableAnnotationComposer(
                $db: $db,
                $table: $db.questionOptionsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$AttemptAnswersDbModelTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AttemptAnswersDbModelTable,
          AttemptAnswersDbModelData,
          $$AttemptAnswersDbModelTableFilterComposer,
          $$AttemptAnswersDbModelTableOrderingComposer,
          $$AttemptAnswersDbModelTableAnnotationComposer,
          $$AttemptAnswersDbModelTableCreateCompanionBuilder,
          $$AttemptAnswersDbModelTableUpdateCompanionBuilder,
          (AttemptAnswersDbModelData, $$AttemptAnswersDbModelTableReferences),
          AttemptAnswersDbModelData,
          PrefetchHooks Function({
            bool attemptId,
            bool questionId,
            bool selectedOptionId,
          })
        > {
  $$AttemptAnswersDbModelTableTableManager(
    _$AppDatabase db,
    $AttemptAnswersDbModelTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AttemptAnswersDbModelTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$AttemptAnswersDbModelTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$AttemptAnswersDbModelTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> attemptId = const Value.absent(),
                Value<String?> questionId = const Value.absent(),
                Value<String?> selectedOptionId = const Value.absent(),
                Value<AnswerOutcome> outcome = const Value.absent(),
                Value<int> timeMs = const Value.absent(),
                Value<DateTime> answeredAt = const Value.absent(),
                Value<String?> textAnswer = const Value.absent(),
                Value<String?> blankAnswersJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttemptAnswersDbModelCompanion(
                id: id,
                attemptId: attemptId,
                questionId: questionId,
                selectedOptionId: selectedOptionId,
                outcome: outcome,
                timeMs: timeMs,
                answeredAt: answeredAt,
                textAnswer: textAnswer,
                blankAnswersJson: blankAnswersJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                required String attemptId,
                Value<String?> questionId = const Value.absent(),
                Value<String?> selectedOptionId = const Value.absent(),
                required AnswerOutcome outcome,
                Value<int> timeMs = const Value.absent(),
                required DateTime answeredAt,
                Value<String?> textAnswer = const Value.absent(),
                Value<String?> blankAnswersJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AttemptAnswersDbModelCompanion.insert(
                id: id,
                attemptId: attemptId,
                questionId: questionId,
                selectedOptionId: selectedOptionId,
                outcome: outcome,
                timeMs: timeMs,
                answeredAt: answeredAt,
                textAnswer: textAnswer,
                blankAnswersJson: blankAnswersJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $AttemptAnswersDbModelTable,
                    AttemptAnswersDbModelData
                  >(table),
                  $$AttemptAnswersDbModelTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                attemptId = false,
                questionId = false,
                selectedOptionId = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (attemptId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.attemptId,
                            referencedTable:
                                $$AttemptAnswersDbModelTableReferences
                                    ._attemptIdTable(db),
                            referencedColumn:
                                $$AttemptAnswersDbModelTableReferences
                                    ._attemptIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (questionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.questionId,
                            referencedTable:
                                $$AttemptAnswersDbModelTableReferences
                                    ._questionIdTable(db),
                            referencedColumn:
                                $$AttemptAnswersDbModelTableReferences
                                    ._questionIdTable(db)
                                    .id,
                          ) as T;
                        }
                        if (selectedOptionId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.selectedOptionId,
                            referencedTable:
                                $$AttemptAnswersDbModelTableReferences
                                    ._selectedOptionIdTable(db),
                            referencedColumn:
                                $$AttemptAnswersDbModelTableReferences
                                    ._selectedOptionIdTable(db)
                                    .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$AttemptAnswersDbModelTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AttemptAnswersDbModelTable,
      AttemptAnswersDbModelData,
      $$AttemptAnswersDbModelTableFilterComposer,
      $$AttemptAnswersDbModelTableOrderingComposer,
      $$AttemptAnswersDbModelTableAnnotationComposer,
      $$AttemptAnswersDbModelTableCreateCompanionBuilder,
      $$AttemptAnswersDbModelTableUpdateCompanionBuilder,
      (AttemptAnswersDbModelData, $$AttemptAnswersDbModelTableReferences),
      AttemptAnswersDbModelData,
      PrefetchHooks Function({
        bool attemptId,
        bool questionId,
        bool selectedOptionId,
      })
    >;
typedef $$QuestionSrsDbModelTableCreateCompanionBuilder =
    QuestionSrsDbModelCompanion Function({
      required String questionId,
      required SrsCardState state,
      Value<int> repetitions,
      Value<int> intervalMinutes,
      Value<double> easeFactor,
      Value<int> lapses,
      required DateTime dueAt,
      Value<DateTime?> lastReviewedAt,
      Value<int> rowid,
    });
typedef $$QuestionSrsDbModelTableUpdateCompanionBuilder =
    QuestionSrsDbModelCompanion Function({
      Value<String> questionId,
      Value<SrsCardState> state,
      Value<int> repetitions,
      Value<int> intervalMinutes,
      Value<double> easeFactor,
      Value<int> lapses,
      Value<DateTime> dueAt,
      Value<DateTime?> lastReviewedAt,
      Value<int> rowid,
    });

final class $$QuestionSrsDbModelTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $QuestionSrsDbModelTable,
          QuestionSrsDbModelData
        > {
  $$QuestionSrsDbModelTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $QuestionsDbModelTable _questionIdTable(_$AppDatabase db) => db
      .questionsDbModel
      .createAlias('question_srs__question_id__questions_db_model__id');

  $$QuestionsDbModelTableProcessedTableManager get questionId {
    final $_column = $_itemColumn<String>('question_id')!;

    final manager = $$QuestionsDbModelTableTableManager(
      $_db,
      $_db.questionsDbModel,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_questionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$QuestionSrsDbModelTableFilterComposer
    extends Composer<_$AppDatabase, $QuestionSrsDbModelTable> {
  $$QuestionSrsDbModelTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<SrsCardState, SrsCardState, int> get state =>
      $composableBuilder(
        column: $table.state,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalMinutes => $composableBuilder(
    column: $table.intervalMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get easeFactor => $composableBuilder(
    column: $table.easeFactor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$QuestionsDbModelTableFilterComposer get questionId {
    final $$QuestionsDbModelTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questionsDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsDbModelTableFilterComposer(
            $db: $db,
            $table: $db.questionsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuestionSrsDbModelTableOrderingComposer
    extends Composer<_$AppDatabase, $QuestionSrsDbModelTable> {
  $$QuestionSrsDbModelTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalMinutes => $composableBuilder(
    column: $table.intervalMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get easeFactor => $composableBuilder(
    column: $table.easeFactor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$QuestionsDbModelTableOrderingComposer get questionId {
    final $$QuestionsDbModelTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questionsDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsDbModelTableOrderingComposer(
            $db: $db,
            $table: $db.questionsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuestionSrsDbModelTableAnnotationComposer
    extends Composer<_$AppDatabase, $QuestionSrsDbModelTable> {
  $$QuestionSrsDbModelTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<SrsCardState, int> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get repetitions => $composableBuilder(
    column: $table.repetitions,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intervalMinutes => $composableBuilder(
    column: $table.intervalMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<double> get easeFactor => $composableBuilder(
    column: $table.easeFactor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

  GeneratedColumn<DateTime> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<DateTime> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => column,
  );

  $$QuestionsDbModelTableAnnotationComposer get questionId {
    final $$QuestionsDbModelTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.questionId,
      referencedTable: $db.questionsDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QuestionsDbModelTableAnnotationComposer(
            $db: $db,
            $table: $db.questionsDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$QuestionSrsDbModelTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QuestionSrsDbModelTable,
          QuestionSrsDbModelData,
          $$QuestionSrsDbModelTableFilterComposer,
          $$QuestionSrsDbModelTableOrderingComposer,
          $$QuestionSrsDbModelTableAnnotationComposer,
          $$QuestionSrsDbModelTableCreateCompanionBuilder,
          $$QuestionSrsDbModelTableUpdateCompanionBuilder,
          (QuestionSrsDbModelData, $$QuestionSrsDbModelTableReferences),
          QuestionSrsDbModelData,
          PrefetchHooks Function({bool questionId})
        > {
  $$QuestionSrsDbModelTableTableManager(
    _$AppDatabase db,
    $QuestionSrsDbModelTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QuestionSrsDbModelTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QuestionSrsDbModelTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QuestionSrsDbModelTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> questionId = const Value.absent(),
                Value<SrsCardState> state = const Value.absent(),
                Value<int> repetitions = const Value.absent(),
                Value<int> intervalMinutes = const Value.absent(),
                Value<double> easeFactor = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<DateTime> dueAt = const Value.absent(),
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionSrsDbModelCompanion(
                questionId: questionId,
                state: state,
                repetitions: repetitions,
                intervalMinutes: intervalMinutes,
                easeFactor: easeFactor,
                lapses: lapses,
                dueAt: dueAt,
                lastReviewedAt: lastReviewedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String questionId,
                required SrsCardState state,
                Value<int> repetitions = const Value.absent(),
                Value<int> intervalMinutes = const Value.absent(),
                Value<double> easeFactor = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                required DateTime dueAt,
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => QuestionSrsDbModelCompanion.insert(
                questionId: questionId,
                state: state,
                repetitions: repetitions,
                intervalMinutes: intervalMinutes,
                easeFactor: easeFactor,
                lapses: lapses,
                dueAt: dueAt,
                lastReviewedAt: lastReviewedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$QuestionSrsDbModelTable, QuestionSrsDbModelData>(
                    table,
                  ),
                  $$QuestionSrsDbModelTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({questionId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (questionId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.questionId,
                        referencedTable: $$QuestionSrsDbModelTableReferences
                            ._questionIdTable(db),
                        referencedColumn: $$QuestionSrsDbModelTableReferences
                            ._questionIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$QuestionSrsDbModelTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QuestionSrsDbModelTable,
      QuestionSrsDbModelData,
      $$QuestionSrsDbModelTableFilterComposer,
      $$QuestionSrsDbModelTableOrderingComposer,
      $$QuestionSrsDbModelTableAnnotationComposer,
      $$QuestionSrsDbModelTableCreateCompanionBuilder,
      $$QuestionSrsDbModelTableUpdateCompanionBuilder,
      (QuestionSrsDbModelData, $$QuestionSrsDbModelTableReferences),
      QuestionSrsDbModelData,
      PrefetchHooks Function({bool questionId})
    >;
typedef $$DeckSourceDocumentsDbModelTableCreateCompanionBuilder =
    DeckSourceDocumentsDbModelCompanion Function({
      required String deckId,
      required String docId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$DeckSourceDocumentsDbModelTableUpdateCompanionBuilder =
    DeckSourceDocumentsDbModelCompanion Function({
      Value<String> deckId,
      Value<String> docId,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$DeckSourceDocumentsDbModelTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $DeckSourceDocumentsDbModelTable,
          DeckSourceDocumentsDbModelData
        > {
  $$DeckSourceDocumentsDbModelTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DecksDbModelTable _deckIdTable(_$AppDatabase db) =>
      db.decksDbModel.createAlias(
        'deck_source_documents_db_model__deck_id__decks_db_model__id',
      );

  $$DecksDbModelTableProcessedTableManager get deckId {
    final $_column = $_itemColumn<String>('deck_id')!;

    final manager = $$DecksDbModelTableTableManager(
      $_db,
      $_db.decksDbModel,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deckIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ScannedDocumentsDbModelTable _docIdTable(
    _$AppDatabase db,
  ) => db.scannedDocumentsDbModel.createAlias(
    'deck_source_documents_db_model__doc_id__scanned_documents_db_model__id',
  );

  $$ScannedDocumentsDbModelTableProcessedTableManager get docId {
    final $_column = $_itemColumn<String>('doc_id')!;

    final manager = $$ScannedDocumentsDbModelTableTableManager(
      $_db,
      $_db.scannedDocumentsDbModel,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_docIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DeckSourceDocumentsDbModelTableFilterComposer
    extends Composer<_$AppDatabase, $DeckSourceDocumentsDbModelTable> {
  $$DeckSourceDocumentsDbModelTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DecksDbModelTableFilterComposer get deckId {
    final $$DecksDbModelTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decksDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksDbModelTableFilterComposer(
            $db: $db,
            $table: $db.decksDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ScannedDocumentsDbModelTableFilterComposer get docId {
    final $$ScannedDocumentsDbModelTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.docId,
          referencedTable: $db.scannedDocumentsDbModel,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScannedDocumentsDbModelTableFilterComposer(
                $db: $db,
                $table: $db.scannedDocumentsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$DeckSourceDocumentsDbModelTableOrderingComposer
    extends Composer<_$AppDatabase, $DeckSourceDocumentsDbModelTable> {
  $$DeckSourceDocumentsDbModelTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DecksDbModelTableOrderingComposer get deckId {
    final $$DecksDbModelTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decksDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksDbModelTableOrderingComposer(
            $db: $db,
            $table: $db.decksDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ScannedDocumentsDbModelTableOrderingComposer get docId {
    final $$ScannedDocumentsDbModelTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.docId,
          referencedTable: $db.scannedDocumentsDbModel,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScannedDocumentsDbModelTableOrderingComposer(
                $db: $db,
                $table: $db.scannedDocumentsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$DeckSourceDocumentsDbModelTableAnnotationComposer
    extends Composer<_$AppDatabase, $DeckSourceDocumentsDbModelTable> {
  $$DeckSourceDocumentsDbModelTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$DecksDbModelTableAnnotationComposer get deckId {
    final $$DecksDbModelTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decksDbModel,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksDbModelTableAnnotationComposer(
            $db: $db,
            $table: $db.decksDbModel,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ScannedDocumentsDbModelTableAnnotationComposer get docId {
    final $$ScannedDocumentsDbModelTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.docId,
          referencedTable: $db.scannedDocumentsDbModel,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ScannedDocumentsDbModelTableAnnotationComposer(
                $db: $db,
                $table: $db.scannedDocumentsDbModel,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$DeckSourceDocumentsDbModelTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DeckSourceDocumentsDbModelTable,
          DeckSourceDocumentsDbModelData,
          $$DeckSourceDocumentsDbModelTableFilterComposer,
          $$DeckSourceDocumentsDbModelTableOrderingComposer,
          $$DeckSourceDocumentsDbModelTableAnnotationComposer,
          $$DeckSourceDocumentsDbModelTableCreateCompanionBuilder,
          $$DeckSourceDocumentsDbModelTableUpdateCompanionBuilder,
          (
            DeckSourceDocumentsDbModelData,
            $$DeckSourceDocumentsDbModelTableReferences,
          ),
          DeckSourceDocumentsDbModelData,
          PrefetchHooks Function({bool deckId, bool docId})
        > {
  $$DeckSourceDocumentsDbModelTableTableManager(
    _$AppDatabase db,
    $DeckSourceDocumentsDbModelTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DeckSourceDocumentsDbModelTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$DeckSourceDocumentsDbModelTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$DeckSourceDocumentsDbModelTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> deckId = const Value.absent(),
                Value<String> docId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeckSourceDocumentsDbModelCompanion(
                deckId: deckId,
                docId: docId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String deckId,
                required String docId,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DeckSourceDocumentsDbModelCompanion.insert(
                deckId: deckId,
                docId: docId,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $DeckSourceDocumentsDbModelTable,
                    DeckSourceDocumentsDbModelData
                  >(table),
                  $$DeckSourceDocumentsDbModelTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({deckId = false, docId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (deckId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.deckId,
                        referencedTable:
                            $$DeckSourceDocumentsDbModelTableReferences
                                ._deckIdTable(db),
                        referencedColumn:
                            $$DeckSourceDocumentsDbModelTableReferences
                                ._deckIdTable(db)
                                .id,
                      ) as T;
                    }
                    if (docId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.docId,
                        referencedTable:
                            $$DeckSourceDocumentsDbModelTableReferences
                                ._docIdTable(db),
                        referencedColumn:
                            $$DeckSourceDocumentsDbModelTableReferences
                                ._docIdTable(db)
                                .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DeckSourceDocumentsDbModelTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DeckSourceDocumentsDbModelTable,
      DeckSourceDocumentsDbModelData,
      $$DeckSourceDocumentsDbModelTableFilterComposer,
      $$DeckSourceDocumentsDbModelTableOrderingComposer,
      $$DeckSourceDocumentsDbModelTableAnnotationComposer,
      $$DeckSourceDocumentsDbModelTableCreateCompanionBuilder,
      $$DeckSourceDocumentsDbModelTableUpdateCompanionBuilder,
      (
        DeckSourceDocumentsDbModelData,
        $$DeckSourceDocumentsDbModelTableReferences,
      ),
      DeckSourceDocumentsDbModelData,
      PrefetchHooks Function({bool deckId, bool docId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$FoldersDbModelTableTableManager get foldersDbModel =>
      $$FoldersDbModelTableTableManager(_db, _db.foldersDbModel);
  $$ScannedDocumentGroupsDbModelTableTableManager
  get scannedDocumentGroupsDbModel =>
      $$ScannedDocumentGroupsDbModelTableTableManager(
        _db,
        _db.scannedDocumentGroupsDbModel,
      );
  $$ScannedDocumentsDbModelTableTableManager get scannedDocumentsDbModel =>
      $$ScannedDocumentsDbModelTableTableManager(
        _db,
        _db.scannedDocumentsDbModel,
      );
  $$ScannedDocumentTranscriptionsDbModelTableTableManager
  get scannedDocumentTranscriptionsDbModel =>
      $$ScannedDocumentTranscriptionsDbModelTableTableManager(
        _db,
        _db.scannedDocumentTranscriptionsDbModel,
      );
  $$JobsDbModelTableTableManager get jobsDbModel =>
      $$JobsDbModelTableTableManager(_db, _db.jobsDbModel);
  $$QuizCategoriesDbModelTableTableManager get quizCategoriesDbModel =>
      $$QuizCategoriesDbModelTableTableManager(_db, _db.quizCategoriesDbModel);
  $$QuestionsDbModelTableTableManager get questionsDbModel =>
      $$QuestionsDbModelTableTableManager(_db, _db.questionsDbModel);
  $$QuestionOptionsDbModelTableTableManager get questionOptionsDbModel =>
      $$QuestionOptionsDbModelTableTableManager(
        _db,
        _db.questionOptionsDbModel,
      );
  $$DecksDbModelTableTableManager get decksDbModel =>
      $$DecksDbModelTableTableManager(_db, _db.decksDbModel);
  $$DeckCoversDbModelTableTableManager get deckCoversDbModel =>
      $$DeckCoversDbModelTableTableManager(_db, _db.deckCoversDbModel);
  $$DeckQuestionsDbModelTableTableManager get deckQuestionsDbModel =>
      $$DeckQuestionsDbModelTableTableManager(_db, _db.deckQuestionsDbModel);
  $$AttemptsDbModelTableTableManager get attemptsDbModel =>
      $$AttemptsDbModelTableTableManager(_db, _db.attemptsDbModel);
  $$AttemptAnswersDbModelTableTableManager get attemptAnswersDbModel =>
      $$AttemptAnswersDbModelTableTableManager(_db, _db.attemptAnswersDbModel);
  $$QuestionSrsDbModelTableTableManager get questionSrsDbModel =>
      $$QuestionSrsDbModelTableTableManager(_db, _db.questionSrsDbModel);
  $$DeckSourceDocumentsDbModelTableTableManager
  get deckSourceDocumentsDbModel =>
      $$DeckSourceDocumentsDbModelTableTableManager(
        _db,
        _db.deckSourceDocumentsDbModel,
      );
}

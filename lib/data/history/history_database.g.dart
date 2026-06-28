// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_database.dart';

// ignore_for_file: type=lint
class $HistoryRecordsTable extends HistoryRecords
    with TableInfo<$HistoryRecordsTable, HistoryRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HistoryRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _useCaseIdMeta = const VerificationMeta(
    'useCaseId',
  );
  @override
  late final GeneratedColumn<String> useCaseId = GeneratedColumn<String>(
    'use_case_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _useCaseNameMeta = const VerificationMeta(
    'useCaseName',
  );
  @override
  late final GeneratedColumn<String> useCaseName = GeneratedColumn<String>(
    'use_case_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _primaryImagePathMeta = const VerificationMeta(
    'primaryImagePath',
  );
  @override
  late final GeneratedColumn<String> primaryImagePath = GeneratedColumn<String>(
    'primary_image_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageWidthMeta = const VerificationMeta(
    'imageWidth',
  );
  @override
  late final GeneratedColumn<double> imageWidth = GeneratedColumn<double>(
    'image_width',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageHeightMeta = const VerificationMeta(
    'imageHeight',
  );
  @override
  late final GeneratedColumn<double> imageHeight = GeneratedColumn<double>(
    'image_height',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _detectionsJsonMeta = const VerificationMeta(
    'detectionsJson',
  );
  @override
  late final GeneratedColumn<String> detectionsJson = GeneratedColumn<String>(
    'detections_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _liveFramesJsonMeta = const VerificationMeta(
    'liveFramesJson',
  );
  @override
  late final GeneratedColumn<String> liveFramesJson = GeneratedColumn<String>(
    'live_frames_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    createdAt,
    mode,
    useCaseId,
    useCaseName,
    primaryImagePath,
    imageWidth,
    imageHeight,
    detectionsJson,
    liveFramesJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'history_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<HistoryRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('use_case_id')) {
      context.handle(
        _useCaseIdMeta,
        useCaseId.isAcceptableOrUnknown(data['use_case_id']!, _useCaseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_useCaseIdMeta);
    }
    if (data.containsKey('use_case_name')) {
      context.handle(
        _useCaseNameMeta,
        useCaseName.isAcceptableOrUnknown(
          data['use_case_name']!,
          _useCaseNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_useCaseNameMeta);
    }
    if (data.containsKey('primary_image_path')) {
      context.handle(
        _primaryImagePathMeta,
        primaryImagePath.isAcceptableOrUnknown(
          data['primary_image_path']!,
          _primaryImagePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_primaryImagePathMeta);
    }
    if (data.containsKey('image_width')) {
      context.handle(
        _imageWidthMeta,
        imageWidth.isAcceptableOrUnknown(data['image_width']!, _imageWidthMeta),
      );
    } else if (isInserting) {
      context.missing(_imageWidthMeta);
    }
    if (data.containsKey('image_height')) {
      context.handle(
        _imageHeightMeta,
        imageHeight.isAcceptableOrUnknown(
          data['image_height']!,
          _imageHeightMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_imageHeightMeta);
    }
    if (data.containsKey('detections_json')) {
      context.handle(
        _detectionsJsonMeta,
        detectionsJson.isAcceptableOrUnknown(
          data['detections_json']!,
          _detectionsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_detectionsJsonMeta);
    }
    if (data.containsKey('live_frames_json')) {
      context.handle(
        _liveFramesJsonMeta,
        liveFramesJson.isAcceptableOrUnknown(
          data['live_frames_json']!,
          _liveFramesJsonMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HistoryRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HistoryRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      useCaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}use_case_id'],
      )!,
      useCaseName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}use_case_name'],
      )!,
      primaryImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_image_path'],
      )!,
      imageWidth: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}image_width'],
      )!,
      imageHeight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}image_height'],
      )!,
      detectionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detections_json'],
      )!,
      liveFramesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}live_frames_json'],
      ),
    );
  }

  @override
  $HistoryRecordsTable createAlias(String alias) {
    return $HistoryRecordsTable(attachedDatabase, alias);
  }
}

class HistoryRecord extends DataClass implements Insertable<HistoryRecord> {
  final String id;
  final DateTime createdAt;
  final String mode;
  final String useCaseId;
  final String useCaseName;
  final String primaryImagePath;
  final double imageWidth;
  final double imageHeight;
  final String detectionsJson;
  final String? liveFramesJson;
  const HistoryRecord({
    required this.id,
    required this.createdAt,
    required this.mode,
    required this.useCaseId,
    required this.useCaseName,
    required this.primaryImagePath,
    required this.imageWidth,
    required this.imageHeight,
    required this.detectionsJson,
    this.liveFramesJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['mode'] = Variable<String>(mode);
    map['use_case_id'] = Variable<String>(useCaseId);
    map['use_case_name'] = Variable<String>(useCaseName);
    map['primary_image_path'] = Variable<String>(primaryImagePath);
    map['image_width'] = Variable<double>(imageWidth);
    map['image_height'] = Variable<double>(imageHeight);
    map['detections_json'] = Variable<String>(detectionsJson);
    if (!nullToAbsent || liveFramesJson != null) {
      map['live_frames_json'] = Variable<String>(liveFramesJson);
    }
    return map;
  }

  HistoryRecordsCompanion toCompanion(bool nullToAbsent) {
    return HistoryRecordsCompanion(
      id: Value(id),
      createdAt: Value(createdAt),
      mode: Value(mode),
      useCaseId: Value(useCaseId),
      useCaseName: Value(useCaseName),
      primaryImagePath: Value(primaryImagePath),
      imageWidth: Value(imageWidth),
      imageHeight: Value(imageHeight),
      detectionsJson: Value(detectionsJson),
      liveFramesJson: liveFramesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(liveFramesJson),
    );
  }

  factory HistoryRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HistoryRecord(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      mode: serializer.fromJson<String>(json['mode']),
      useCaseId: serializer.fromJson<String>(json['useCaseId']),
      useCaseName: serializer.fromJson<String>(json['useCaseName']),
      primaryImagePath: serializer.fromJson<String>(json['primaryImagePath']),
      imageWidth: serializer.fromJson<double>(json['imageWidth']),
      imageHeight: serializer.fromJson<double>(json['imageHeight']),
      detectionsJson: serializer.fromJson<String>(json['detectionsJson']),
      liveFramesJson: serializer.fromJson<String?>(json['liveFramesJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'mode': serializer.toJson<String>(mode),
      'useCaseId': serializer.toJson<String>(useCaseId),
      'useCaseName': serializer.toJson<String>(useCaseName),
      'primaryImagePath': serializer.toJson<String>(primaryImagePath),
      'imageWidth': serializer.toJson<double>(imageWidth),
      'imageHeight': serializer.toJson<double>(imageHeight),
      'detectionsJson': serializer.toJson<String>(detectionsJson),
      'liveFramesJson': serializer.toJson<String?>(liveFramesJson),
    };
  }

  HistoryRecord copyWith({
    String? id,
    DateTime? createdAt,
    String? mode,
    String? useCaseId,
    String? useCaseName,
    String? primaryImagePath,
    double? imageWidth,
    double? imageHeight,
    String? detectionsJson,
    Value<String?> liveFramesJson = const Value.absent(),
  }) => HistoryRecord(
    id: id ?? this.id,
    createdAt: createdAt ?? this.createdAt,
    mode: mode ?? this.mode,
    useCaseId: useCaseId ?? this.useCaseId,
    useCaseName: useCaseName ?? this.useCaseName,
    primaryImagePath: primaryImagePath ?? this.primaryImagePath,
    imageWidth: imageWidth ?? this.imageWidth,
    imageHeight: imageHeight ?? this.imageHeight,
    detectionsJson: detectionsJson ?? this.detectionsJson,
    liveFramesJson: liveFramesJson.present
        ? liveFramesJson.value
        : this.liveFramesJson,
  );
  HistoryRecord copyWithCompanion(HistoryRecordsCompanion data) {
    return HistoryRecord(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      mode: data.mode.present ? data.mode.value : this.mode,
      useCaseId: data.useCaseId.present ? data.useCaseId.value : this.useCaseId,
      useCaseName: data.useCaseName.present
          ? data.useCaseName.value
          : this.useCaseName,
      primaryImagePath: data.primaryImagePath.present
          ? data.primaryImagePath.value
          : this.primaryImagePath,
      imageWidth: data.imageWidth.present
          ? data.imageWidth.value
          : this.imageWidth,
      imageHeight: data.imageHeight.present
          ? data.imageHeight.value
          : this.imageHeight,
      detectionsJson: data.detectionsJson.present
          ? data.detectionsJson.value
          : this.detectionsJson,
      liveFramesJson: data.liveFramesJson.present
          ? data.liveFramesJson.value
          : this.liveFramesJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HistoryRecord(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('mode: $mode, ')
          ..write('useCaseId: $useCaseId, ')
          ..write('useCaseName: $useCaseName, ')
          ..write('primaryImagePath: $primaryImagePath, ')
          ..write('imageWidth: $imageWidth, ')
          ..write('imageHeight: $imageHeight, ')
          ..write('detectionsJson: $detectionsJson, ')
          ..write('liveFramesJson: $liveFramesJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    createdAt,
    mode,
    useCaseId,
    useCaseName,
    primaryImagePath,
    imageWidth,
    imageHeight,
    detectionsJson,
    liveFramesJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HistoryRecord &&
          other.id == this.id &&
          other.createdAt == this.createdAt &&
          other.mode == this.mode &&
          other.useCaseId == this.useCaseId &&
          other.useCaseName == this.useCaseName &&
          other.primaryImagePath == this.primaryImagePath &&
          other.imageWidth == this.imageWidth &&
          other.imageHeight == this.imageHeight &&
          other.detectionsJson == this.detectionsJson &&
          other.liveFramesJson == this.liveFramesJson);
}

class HistoryRecordsCompanion extends UpdateCompanion<HistoryRecord> {
  final Value<String> id;
  final Value<DateTime> createdAt;
  final Value<String> mode;
  final Value<String> useCaseId;
  final Value<String> useCaseName;
  final Value<String> primaryImagePath;
  final Value<double> imageWidth;
  final Value<double> imageHeight;
  final Value<String> detectionsJson;
  final Value<String?> liveFramesJson;
  final Value<int> rowid;
  const HistoryRecordsCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.mode = const Value.absent(),
    this.useCaseId = const Value.absent(),
    this.useCaseName = const Value.absent(),
    this.primaryImagePath = const Value.absent(),
    this.imageWidth = const Value.absent(),
    this.imageHeight = const Value.absent(),
    this.detectionsJson = const Value.absent(),
    this.liveFramesJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  HistoryRecordsCompanion.insert({
    required String id,
    required DateTime createdAt,
    required String mode,
    required String useCaseId,
    required String useCaseName,
    required String primaryImagePath,
    required double imageWidth,
    required double imageHeight,
    required String detectionsJson,
    this.liveFramesJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt),
       mode = Value(mode),
       useCaseId = Value(useCaseId),
       useCaseName = Value(useCaseName),
       primaryImagePath = Value(primaryImagePath),
       imageWidth = Value(imageWidth),
       imageHeight = Value(imageHeight),
       detectionsJson = Value(detectionsJson);
  static Insertable<HistoryRecord> custom({
    Expression<String>? id,
    Expression<DateTime>? createdAt,
    Expression<String>? mode,
    Expression<String>? useCaseId,
    Expression<String>? useCaseName,
    Expression<String>? primaryImagePath,
    Expression<double>? imageWidth,
    Expression<double>? imageHeight,
    Expression<String>? detectionsJson,
    Expression<String>? liveFramesJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (mode != null) 'mode': mode,
      if (useCaseId != null) 'use_case_id': useCaseId,
      if (useCaseName != null) 'use_case_name': useCaseName,
      if (primaryImagePath != null) 'primary_image_path': primaryImagePath,
      if (imageWidth != null) 'image_width': imageWidth,
      if (imageHeight != null) 'image_height': imageHeight,
      if (detectionsJson != null) 'detections_json': detectionsJson,
      if (liveFramesJson != null) 'live_frames_json': liveFramesJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  HistoryRecordsCompanion copyWith({
    Value<String>? id,
    Value<DateTime>? createdAt,
    Value<String>? mode,
    Value<String>? useCaseId,
    Value<String>? useCaseName,
    Value<String>? primaryImagePath,
    Value<double>? imageWidth,
    Value<double>? imageHeight,
    Value<String>? detectionsJson,
    Value<String?>? liveFramesJson,
    Value<int>? rowid,
  }) {
    return HistoryRecordsCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      mode: mode ?? this.mode,
      useCaseId: useCaseId ?? this.useCaseId,
      useCaseName: useCaseName ?? this.useCaseName,
      primaryImagePath: primaryImagePath ?? this.primaryImagePath,
      imageWidth: imageWidth ?? this.imageWidth,
      imageHeight: imageHeight ?? this.imageHeight,
      detectionsJson: detectionsJson ?? this.detectionsJson,
      liveFramesJson: liveFramesJson ?? this.liveFramesJson,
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
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (useCaseId.present) {
      map['use_case_id'] = Variable<String>(useCaseId.value);
    }
    if (useCaseName.present) {
      map['use_case_name'] = Variable<String>(useCaseName.value);
    }
    if (primaryImagePath.present) {
      map['primary_image_path'] = Variable<String>(primaryImagePath.value);
    }
    if (imageWidth.present) {
      map['image_width'] = Variable<double>(imageWidth.value);
    }
    if (imageHeight.present) {
      map['image_height'] = Variable<double>(imageHeight.value);
    }
    if (detectionsJson.present) {
      map['detections_json'] = Variable<String>(detectionsJson.value);
    }
    if (liveFramesJson.present) {
      map['live_frames_json'] = Variable<String>(liveFramesJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HistoryRecordsCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('mode: $mode, ')
          ..write('useCaseId: $useCaseId, ')
          ..write('useCaseName: $useCaseName, ')
          ..write('primaryImagePath: $primaryImagePath, ')
          ..write('imageWidth: $imageWidth, ')
          ..write('imageHeight: $imageHeight, ')
          ..write('detectionsJson: $detectionsJson, ')
          ..write('liveFramesJson: $liveFramesJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$HistoryDatabase extends GeneratedDatabase {
  _$HistoryDatabase(QueryExecutor e) : super(e);
  $HistoryDatabaseManager get managers => $HistoryDatabaseManager(this);
  late final $HistoryRecordsTable historyRecords = $HistoryRecordsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [historyRecords];
}

typedef $$HistoryRecordsTableCreateCompanionBuilder =
    HistoryRecordsCompanion Function({
      required String id,
      required DateTime createdAt,
      required String mode,
      required String useCaseId,
      required String useCaseName,
      required String primaryImagePath,
      required double imageWidth,
      required double imageHeight,
      required String detectionsJson,
      Value<String?> liveFramesJson,
      Value<int> rowid,
    });
typedef $$HistoryRecordsTableUpdateCompanionBuilder =
    HistoryRecordsCompanion Function({
      Value<String> id,
      Value<DateTime> createdAt,
      Value<String> mode,
      Value<String> useCaseId,
      Value<String> useCaseName,
      Value<String> primaryImagePath,
      Value<double> imageWidth,
      Value<double> imageHeight,
      Value<String> detectionsJson,
      Value<String?> liveFramesJson,
      Value<int> rowid,
    });

class $$HistoryRecordsTableFilterComposer
    extends Composer<_$HistoryDatabase, $HistoryRecordsTable> {
  $$HistoryRecordsTableFilterComposer({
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

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get useCaseId => $composableBuilder(
    column: $table.useCaseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get useCaseName => $composableBuilder(
    column: $table.useCaseName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get primaryImagePath => $composableBuilder(
    column: $table.primaryImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get imageWidth => $composableBuilder(
    column: $table.imageWidth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get imageHeight => $composableBuilder(
    column: $table.imageHeight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detectionsJson => $composableBuilder(
    column: $table.detectionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get liveFramesJson => $composableBuilder(
    column: $table.liveFramesJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$HistoryRecordsTableOrderingComposer
    extends Composer<_$HistoryDatabase, $HistoryRecordsTable> {
  $$HistoryRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get useCaseId => $composableBuilder(
    column: $table.useCaseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get useCaseName => $composableBuilder(
    column: $table.useCaseName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryImagePath => $composableBuilder(
    column: $table.primaryImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get imageWidth => $composableBuilder(
    column: $table.imageWidth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get imageHeight => $composableBuilder(
    column: $table.imageHeight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detectionsJson => $composableBuilder(
    column: $table.detectionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get liveFramesJson => $composableBuilder(
    column: $table.liveFramesJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$HistoryRecordsTableAnnotationComposer
    extends Composer<_$HistoryDatabase, $HistoryRecordsTable> {
  $$HistoryRecordsTableAnnotationComposer({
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

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<String> get useCaseId =>
      $composableBuilder(column: $table.useCaseId, builder: (column) => column);

  GeneratedColumn<String> get useCaseName => $composableBuilder(
    column: $table.useCaseName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get primaryImagePath => $composableBuilder(
    column: $table.primaryImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<double> get imageWidth => $composableBuilder(
    column: $table.imageWidth,
    builder: (column) => column,
  );

  GeneratedColumn<double> get imageHeight => $composableBuilder(
    column: $table.imageHeight,
    builder: (column) => column,
  );

  GeneratedColumn<String> get detectionsJson => $composableBuilder(
    column: $table.detectionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get liveFramesJson => $composableBuilder(
    column: $table.liveFramesJson,
    builder: (column) => column,
  );
}

class $$HistoryRecordsTableTableManager
    extends
        RootTableManager<
          _$HistoryDatabase,
          $HistoryRecordsTable,
          HistoryRecord,
          $$HistoryRecordsTableFilterComposer,
          $$HistoryRecordsTableOrderingComposer,
          $$HistoryRecordsTableAnnotationComposer,
          $$HistoryRecordsTableCreateCompanionBuilder,
          $$HistoryRecordsTableUpdateCompanionBuilder,
          (
            HistoryRecord,
            BaseReferences<
              _$HistoryDatabase,
              $HistoryRecordsTable,
              HistoryRecord
            >,
          ),
          HistoryRecord,
          PrefetchHooks Function()
        > {
  $$HistoryRecordsTableTableManager(
    _$HistoryDatabase db,
    $HistoryRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HistoryRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HistoryRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HistoryRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<String> useCaseId = const Value.absent(),
                Value<String> useCaseName = const Value.absent(),
                Value<String> primaryImagePath = const Value.absent(),
                Value<double> imageWidth = const Value.absent(),
                Value<double> imageHeight = const Value.absent(),
                Value<String> detectionsJson = const Value.absent(),
                Value<String?> liveFramesJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HistoryRecordsCompanion(
                id: id,
                createdAt: createdAt,
                mode: mode,
                useCaseId: useCaseId,
                useCaseName: useCaseName,
                primaryImagePath: primaryImagePath,
                imageWidth: imageWidth,
                imageHeight: imageHeight,
                detectionsJson: detectionsJson,
                liveFramesJson: liveFramesJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required DateTime createdAt,
                required String mode,
                required String useCaseId,
                required String useCaseName,
                required String primaryImagePath,
                required double imageWidth,
                required double imageHeight,
                required String detectionsJson,
                Value<String?> liveFramesJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => HistoryRecordsCompanion.insert(
                id: id,
                createdAt: createdAt,
                mode: mode,
                useCaseId: useCaseId,
                useCaseName: useCaseName,
                primaryImagePath: primaryImagePath,
                imageWidth: imageWidth,
                imageHeight: imageHeight,
                detectionsJson: detectionsJson,
                liveFramesJson: liveFramesJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$HistoryRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$HistoryDatabase,
      $HistoryRecordsTable,
      HistoryRecord,
      $$HistoryRecordsTableFilterComposer,
      $$HistoryRecordsTableOrderingComposer,
      $$HistoryRecordsTableAnnotationComposer,
      $$HistoryRecordsTableCreateCompanionBuilder,
      $$HistoryRecordsTableUpdateCompanionBuilder,
      (
        HistoryRecord,
        BaseReferences<_$HistoryDatabase, $HistoryRecordsTable, HistoryRecord>,
      ),
      HistoryRecord,
      PrefetchHooks Function()
    >;

class $HistoryDatabaseManager {
  final _$HistoryDatabase _db;
  $HistoryDatabaseManager(this._db);
  $$HistoryRecordsTableTableManager get historyRecords =>
      $$HistoryRecordsTableTableManager(_db, _db.historyRecords);
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'brain_database.dart';

// ignore_for_file: type=lint
class $CellsTable extends Cells with TableInfo<$CellsTable, CellRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CellsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyMeta = const VerificationMeta('family');
  @override
  late final GeneratedColumn<String> family = GeneratedColumn<String>(
    'family',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _domainMeta = const VerificationMeta('domain');
  @override
  late final GeneratedColumn<String> domain = GeneratedColumn<String>(
    'domain',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<int> occurredAt = GeneratedColumn<int>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordedAtMeta = const VerificationMeta(
    'recordedAt',
  );
  @override
  late final GeneratedColumn<int> recordedAt = GeneratedColumn<int>(
    'recorded_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _provenanceMeta = const VerificationMeta(
    'provenance',
  );
  @override
  late final GeneratedColumn<String> provenance = GeneratedColumn<String>(
    'provenance',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dataJsonMeta = const VerificationMeta(
    'dataJson',
  );
  @override
  late final GeneratedColumn<String> dataJson = GeneratedColumn<String>(
    'data_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vectorJsonMeta = const VerificationMeta(
    'vectorJson',
  );
  @override
  late final GeneratedColumn<String> vectorJson = GeneratedColumn<String>(
    'vector_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    family,
    domain,
    kind,
    label,
    occurredAt,
    recordedAt,
    provenance,
    confidence,
    dataJson,
    vectorJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cells';
  @override
  VerificationContext validateIntegrity(
    Insertable<CellRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('family')) {
      context.handle(
        _familyMeta,
        family.isAcceptableOrUnknown(data['family']!, _familyMeta),
      );
    } else if (isInserting) {
      context.missing(_familyMeta);
    }
    if (data.containsKey('domain')) {
      context.handle(
        _domainMeta,
        domain.isAcceptableOrUnknown(data['domain']!, _domainMeta),
      );
    } else if (isInserting) {
      context.missing(_domainMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
        _recordedAtMeta,
        recordedAt.isAcceptableOrUnknown(data['recorded_at']!, _recordedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('provenance')) {
      context.handle(
        _provenanceMeta,
        provenance.isAcceptableOrUnknown(data['provenance']!, _provenanceMeta),
      );
    } else if (isInserting) {
      context.missing(_provenanceMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('data_json')) {
      context.handle(
        _dataJsonMeta,
        dataJson.isAcceptableOrUnknown(data['data_json']!, _dataJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_dataJsonMeta);
    }
    if (data.containsKey('vector_json')) {
      context.handle(
        _vectorJsonMeta,
        vectorJson.isAcceptableOrUnknown(data['vector_json']!, _vectorJsonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CellRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CellRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      family: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family'],
      )!,
      domain: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}domain'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at'],
      )!,
      recordedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recorded_at'],
      )!,
      provenance: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provenance'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      dataJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}data_json'],
      )!,
      vectorJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vector_json'],
      ),
    );
  }

  @override
  $CellsTable createAlias(String alias) {
    return $CellsTable(attachedDatabase, alias);
  }
}

class CellRow extends DataClass implements Insertable<CellRow> {
  final String id;

  /// [CellFamily].name
  final String family;

  /// [LifeDomain].name
  final String domain;
  final String kind;
  final String label;

  /// occurredAt — ms since epoch (UTC).
  final int occurredAt;

  /// recordedAt — ms since epoch (UTC).
  final int recordedAt;

  /// [Provenance].name
  final String provenance;
  final double confidence;

  /// `Map<String, Object?>` → JSON string.
  final String dataJson;

  /// İsteğe bağlı embedding — `List<double>` → JSON string.
  final String? vectorJson;
  const CellRow({
    required this.id,
    required this.family,
    required this.domain,
    required this.kind,
    required this.label,
    required this.occurredAt,
    required this.recordedAt,
    required this.provenance,
    required this.confidence,
    required this.dataJson,
    this.vectorJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['family'] = Variable<String>(family);
    map['domain'] = Variable<String>(domain);
    map['kind'] = Variable<String>(kind);
    map['label'] = Variable<String>(label);
    map['occurred_at'] = Variable<int>(occurredAt);
    map['recorded_at'] = Variable<int>(recordedAt);
    map['provenance'] = Variable<String>(provenance);
    map['confidence'] = Variable<double>(confidence);
    map['data_json'] = Variable<String>(dataJson);
    if (!nullToAbsent || vectorJson != null) {
      map['vector_json'] = Variable<String>(vectorJson);
    }
    return map;
  }

  CellsCompanion toCompanion(bool nullToAbsent) {
    return CellsCompanion(
      id: Value(id),
      family: Value(family),
      domain: Value(domain),
      kind: Value(kind),
      label: Value(label),
      occurredAt: Value(occurredAt),
      recordedAt: Value(recordedAt),
      provenance: Value(provenance),
      confidence: Value(confidence),
      dataJson: Value(dataJson),
      vectorJson: vectorJson == null && nullToAbsent
          ? const Value.absent()
          : Value(vectorJson),
    );
  }

  factory CellRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CellRow(
      id: serializer.fromJson<String>(json['id']),
      family: serializer.fromJson<String>(json['family']),
      domain: serializer.fromJson<String>(json['domain']),
      kind: serializer.fromJson<String>(json['kind']),
      label: serializer.fromJson<String>(json['label']),
      occurredAt: serializer.fromJson<int>(json['occurredAt']),
      recordedAt: serializer.fromJson<int>(json['recordedAt']),
      provenance: serializer.fromJson<String>(json['provenance']),
      confidence: serializer.fromJson<double>(json['confidence']),
      dataJson: serializer.fromJson<String>(json['dataJson']),
      vectorJson: serializer.fromJson<String?>(json['vectorJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'family': serializer.toJson<String>(family),
      'domain': serializer.toJson<String>(domain),
      'kind': serializer.toJson<String>(kind),
      'label': serializer.toJson<String>(label),
      'occurredAt': serializer.toJson<int>(occurredAt),
      'recordedAt': serializer.toJson<int>(recordedAt),
      'provenance': serializer.toJson<String>(provenance),
      'confidence': serializer.toJson<double>(confidence),
      'dataJson': serializer.toJson<String>(dataJson),
      'vectorJson': serializer.toJson<String?>(vectorJson),
    };
  }

  CellRow copyWith({
    String? id,
    String? family,
    String? domain,
    String? kind,
    String? label,
    int? occurredAt,
    int? recordedAt,
    String? provenance,
    double? confidence,
    String? dataJson,
    Value<String?> vectorJson = const Value.absent(),
  }) => CellRow(
    id: id ?? this.id,
    family: family ?? this.family,
    domain: domain ?? this.domain,
    kind: kind ?? this.kind,
    label: label ?? this.label,
    occurredAt: occurredAt ?? this.occurredAt,
    recordedAt: recordedAt ?? this.recordedAt,
    provenance: provenance ?? this.provenance,
    confidence: confidence ?? this.confidence,
    dataJson: dataJson ?? this.dataJson,
    vectorJson: vectorJson.present ? vectorJson.value : this.vectorJson,
  );
  CellRow copyWithCompanion(CellsCompanion data) {
    return CellRow(
      id: data.id.present ? data.id.value : this.id,
      family: data.family.present ? data.family.value : this.family,
      domain: data.domain.present ? data.domain.value : this.domain,
      kind: data.kind.present ? data.kind.value : this.kind,
      label: data.label.present ? data.label.value : this.label,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      recordedAt: data.recordedAt.present
          ? data.recordedAt.value
          : this.recordedAt,
      provenance: data.provenance.present
          ? data.provenance.value
          : this.provenance,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      dataJson: data.dataJson.present ? data.dataJson.value : this.dataJson,
      vectorJson: data.vectorJson.present
          ? data.vectorJson.value
          : this.vectorJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CellRow(')
          ..write('id: $id, ')
          ..write('family: $family, ')
          ..write('domain: $domain, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('provenance: $provenance, ')
          ..write('confidence: $confidence, ')
          ..write('dataJson: $dataJson, ')
          ..write('vectorJson: $vectorJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    family,
    domain,
    kind,
    label,
    occurredAt,
    recordedAt,
    provenance,
    confidence,
    dataJson,
    vectorJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CellRow &&
          other.id == this.id &&
          other.family == this.family &&
          other.domain == this.domain &&
          other.kind == this.kind &&
          other.label == this.label &&
          other.occurredAt == this.occurredAt &&
          other.recordedAt == this.recordedAt &&
          other.provenance == this.provenance &&
          other.confidence == this.confidence &&
          other.dataJson == this.dataJson &&
          other.vectorJson == this.vectorJson);
}

class CellsCompanion extends UpdateCompanion<CellRow> {
  final Value<String> id;
  final Value<String> family;
  final Value<String> domain;
  final Value<String> kind;
  final Value<String> label;
  final Value<int> occurredAt;
  final Value<int> recordedAt;
  final Value<String> provenance;
  final Value<double> confidence;
  final Value<String> dataJson;
  final Value<String?> vectorJson;
  final Value<int> rowid;
  const CellsCompanion({
    this.id = const Value.absent(),
    this.family = const Value.absent(),
    this.domain = const Value.absent(),
    this.kind = const Value.absent(),
    this.label = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.provenance = const Value.absent(),
    this.confidence = const Value.absent(),
    this.dataJson = const Value.absent(),
    this.vectorJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CellsCompanion.insert({
    required String id,
    required String family,
    required String domain,
    required String kind,
    required String label,
    required int occurredAt,
    required int recordedAt,
    required String provenance,
    required double confidence,
    required String dataJson,
    this.vectorJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       family = Value(family),
       domain = Value(domain),
       kind = Value(kind),
       label = Value(label),
       occurredAt = Value(occurredAt),
       recordedAt = Value(recordedAt),
       provenance = Value(provenance),
       confidence = Value(confidence),
       dataJson = Value(dataJson);
  static Insertable<CellRow> custom({
    Expression<String>? id,
    Expression<String>? family,
    Expression<String>? domain,
    Expression<String>? kind,
    Expression<String>? label,
    Expression<int>? occurredAt,
    Expression<int>? recordedAt,
    Expression<String>? provenance,
    Expression<double>? confidence,
    Expression<String>? dataJson,
    Expression<String>? vectorJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (family != null) 'family': family,
      if (domain != null) 'domain': domain,
      if (kind != null) 'kind': kind,
      if (label != null) 'label': label,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (provenance != null) 'provenance': provenance,
      if (confidence != null) 'confidence': confidence,
      if (dataJson != null) 'data_json': dataJson,
      if (vectorJson != null) 'vector_json': vectorJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CellsCompanion copyWith({
    Value<String>? id,
    Value<String>? family,
    Value<String>? domain,
    Value<String>? kind,
    Value<String>? label,
    Value<int>? occurredAt,
    Value<int>? recordedAt,
    Value<String>? provenance,
    Value<double>? confidence,
    Value<String>? dataJson,
    Value<String?>? vectorJson,
    Value<int>? rowid,
  }) {
    return CellsCompanion(
      id: id ?? this.id,
      family: family ?? this.family,
      domain: domain ?? this.domain,
      kind: kind ?? this.kind,
      label: label ?? this.label,
      occurredAt: occurredAt ?? this.occurredAt,
      recordedAt: recordedAt ?? this.recordedAt,
      provenance: provenance ?? this.provenance,
      confidence: confidence ?? this.confidence,
      dataJson: dataJson ?? this.dataJson,
      vectorJson: vectorJson ?? this.vectorJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (family.present) {
      map['family'] = Variable<String>(family.value);
    }
    if (domain.present) {
      map['domain'] = Variable<String>(domain.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<int>(occurredAt.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<int>(recordedAt.value);
    }
    if (provenance.present) {
      map['provenance'] = Variable<String>(provenance.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (dataJson.present) {
      map['data_json'] = Variable<String>(dataJson.value);
    }
    if (vectorJson.present) {
      map['vector_json'] = Variable<String>(vectorJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CellsCompanion(')
          ..write('id: $id, ')
          ..write('family: $family, ')
          ..write('domain: $domain, ')
          ..write('kind: $kind, ')
          ..write('label: $label, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('provenance: $provenance, ')
          ..write('confidence: $confidence, ')
          ..write('dataJson: $dataJson, ')
          ..write('vectorJson: $vectorJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EdgesTable extends Edges with TableInfo<$EdgesTable, EdgeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EdgesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fromCellIdMeta = const VerificationMeta(
    'fromCellId',
  );
  @override
  late final GeneratedColumn<String> fromCellId = GeneratedColumn<String>(
    'from_cell_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _toCellIdMeta = const VerificationMeta(
    'toCellId',
  );
  @override
  late final GeneratedColumn<String> toCellId = GeneratedColumn<String>(
    'to_cell_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightMeta = const VerificationMeta('weight');
  @override
  late final GeneratedColumn<double> weight = GeneratedColumn<double>(
    'weight',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _provenanceMeta = const VerificationMeta(
    'provenance',
  );
  @override
  late final GeneratedColumn<String> provenance = GeneratedColumn<String>(
    'provenance',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rationaleMeta = const VerificationMeta(
    'rationale',
  );
  @override
  late final GeneratedColumn<String> rationale = GeneratedColumn<String>(
    'rationale',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _validFromMeta = const VerificationMeta(
    'validFrom',
  );
  @override
  late final GeneratedColumn<int> validFrom = GeneratedColumn<int>(
    'valid_from',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _validToMeta = const VerificationMeta(
    'validTo',
  );
  @override
  late final GeneratedColumn<int> validTo = GeneratedColumn<int>(
    'valid_to',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fromCellId,
    toCellId,
    type,
    weight,
    confidence,
    provenance,
    rationale,
    validFrom,
    validTo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'edges';
  @override
  VerificationContext validateIntegrity(
    Insertable<EdgeRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('from_cell_id')) {
      context.handle(
        _fromCellIdMeta,
        fromCellId.isAcceptableOrUnknown(
          data['from_cell_id']!,
          _fromCellIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_fromCellIdMeta);
    }
    if (data.containsKey('to_cell_id')) {
      context.handle(
        _toCellIdMeta,
        toCellId.isAcceptableOrUnknown(data['to_cell_id']!, _toCellIdMeta),
      );
    } else if (isInserting) {
      context.missing(_toCellIdMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('weight')) {
      context.handle(
        _weightMeta,
        weight.isAcceptableOrUnknown(data['weight']!, _weightMeta),
      );
    } else if (isInserting) {
      context.missing(_weightMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('provenance')) {
      context.handle(
        _provenanceMeta,
        provenance.isAcceptableOrUnknown(data['provenance']!, _provenanceMeta),
      );
    } else if (isInserting) {
      context.missing(_provenanceMeta);
    }
    if (data.containsKey('rationale')) {
      context.handle(
        _rationaleMeta,
        rationale.isAcceptableOrUnknown(data['rationale']!, _rationaleMeta),
      );
    }
    if (data.containsKey('valid_from')) {
      context.handle(
        _validFromMeta,
        validFrom.isAcceptableOrUnknown(data['valid_from']!, _validFromMeta),
      );
    }
    if (data.containsKey('valid_to')) {
      context.handle(
        _validToMeta,
        validTo.isAcceptableOrUnknown(data['valid_to']!, _validToMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EdgeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EdgeRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fromCellId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}from_cell_id'],
      )!,
      toCellId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}to_cell_id'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      weight: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      provenance: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}provenance'],
      )!,
      rationale: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rationale'],
      ),
      validFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valid_from'],
      ),
      validTo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}valid_to'],
      ),
    );
  }

  @override
  $EdgesTable createAlias(String alias) {
    return $EdgesTable(attachedDatabase, alias);
  }
}

class EdgeRow extends DataClass implements Insertable<EdgeRow> {
  final String id;
  final String fromCellId;
  final String toCellId;

  /// [EdgeType].name
  final String type;
  final double weight;
  final double confidence;

  /// [Provenance].name
  final String provenance;
  final String? rationale;

  /// validFrom — ms since epoch (UTC), nullable.
  final int? validFrom;

  /// validTo — ms since epoch (UTC), nullable.
  final int? validTo;
  const EdgeRow({
    required this.id,
    required this.fromCellId,
    required this.toCellId,
    required this.type,
    required this.weight,
    required this.confidence,
    required this.provenance,
    this.rationale,
    this.validFrom,
    this.validTo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['from_cell_id'] = Variable<String>(fromCellId);
    map['to_cell_id'] = Variable<String>(toCellId);
    map['type'] = Variable<String>(type);
    map['weight'] = Variable<double>(weight);
    map['confidence'] = Variable<double>(confidence);
    map['provenance'] = Variable<String>(provenance);
    if (!nullToAbsent || rationale != null) {
      map['rationale'] = Variable<String>(rationale);
    }
    if (!nullToAbsent || validFrom != null) {
      map['valid_from'] = Variable<int>(validFrom);
    }
    if (!nullToAbsent || validTo != null) {
      map['valid_to'] = Variable<int>(validTo);
    }
    return map;
  }

  EdgesCompanion toCompanion(bool nullToAbsent) {
    return EdgesCompanion(
      id: Value(id),
      fromCellId: Value(fromCellId),
      toCellId: Value(toCellId),
      type: Value(type),
      weight: Value(weight),
      confidence: Value(confidence),
      provenance: Value(provenance),
      rationale: rationale == null && nullToAbsent
          ? const Value.absent()
          : Value(rationale),
      validFrom: validFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(validFrom),
      validTo: validTo == null && nullToAbsent
          ? const Value.absent()
          : Value(validTo),
    );
  }

  factory EdgeRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EdgeRow(
      id: serializer.fromJson<String>(json['id']),
      fromCellId: serializer.fromJson<String>(json['fromCellId']),
      toCellId: serializer.fromJson<String>(json['toCellId']),
      type: serializer.fromJson<String>(json['type']),
      weight: serializer.fromJson<double>(json['weight']),
      confidence: serializer.fromJson<double>(json['confidence']),
      provenance: serializer.fromJson<String>(json['provenance']),
      rationale: serializer.fromJson<String?>(json['rationale']),
      validFrom: serializer.fromJson<int?>(json['validFrom']),
      validTo: serializer.fromJson<int?>(json['validTo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fromCellId': serializer.toJson<String>(fromCellId),
      'toCellId': serializer.toJson<String>(toCellId),
      'type': serializer.toJson<String>(type),
      'weight': serializer.toJson<double>(weight),
      'confidence': serializer.toJson<double>(confidence),
      'provenance': serializer.toJson<String>(provenance),
      'rationale': serializer.toJson<String?>(rationale),
      'validFrom': serializer.toJson<int?>(validFrom),
      'validTo': serializer.toJson<int?>(validTo),
    };
  }

  EdgeRow copyWith({
    String? id,
    String? fromCellId,
    String? toCellId,
    String? type,
    double? weight,
    double? confidence,
    String? provenance,
    Value<String?> rationale = const Value.absent(),
    Value<int?> validFrom = const Value.absent(),
    Value<int?> validTo = const Value.absent(),
  }) => EdgeRow(
    id: id ?? this.id,
    fromCellId: fromCellId ?? this.fromCellId,
    toCellId: toCellId ?? this.toCellId,
    type: type ?? this.type,
    weight: weight ?? this.weight,
    confidence: confidence ?? this.confidence,
    provenance: provenance ?? this.provenance,
    rationale: rationale.present ? rationale.value : this.rationale,
    validFrom: validFrom.present ? validFrom.value : this.validFrom,
    validTo: validTo.present ? validTo.value : this.validTo,
  );
  EdgeRow copyWithCompanion(EdgesCompanion data) {
    return EdgeRow(
      id: data.id.present ? data.id.value : this.id,
      fromCellId: data.fromCellId.present
          ? data.fromCellId.value
          : this.fromCellId,
      toCellId: data.toCellId.present ? data.toCellId.value : this.toCellId,
      type: data.type.present ? data.type.value : this.type,
      weight: data.weight.present ? data.weight.value : this.weight,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      provenance: data.provenance.present
          ? data.provenance.value
          : this.provenance,
      rationale: data.rationale.present ? data.rationale.value : this.rationale,
      validFrom: data.validFrom.present ? data.validFrom.value : this.validFrom,
      validTo: data.validTo.present ? data.validTo.value : this.validTo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EdgeRow(')
          ..write('id: $id, ')
          ..write('fromCellId: $fromCellId, ')
          ..write('toCellId: $toCellId, ')
          ..write('type: $type, ')
          ..write('weight: $weight, ')
          ..write('confidence: $confidence, ')
          ..write('provenance: $provenance, ')
          ..write('rationale: $rationale, ')
          ..write('validFrom: $validFrom, ')
          ..write('validTo: $validTo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    fromCellId,
    toCellId,
    type,
    weight,
    confidence,
    provenance,
    rationale,
    validFrom,
    validTo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EdgeRow &&
          other.id == this.id &&
          other.fromCellId == this.fromCellId &&
          other.toCellId == this.toCellId &&
          other.type == this.type &&
          other.weight == this.weight &&
          other.confidence == this.confidence &&
          other.provenance == this.provenance &&
          other.rationale == this.rationale &&
          other.validFrom == this.validFrom &&
          other.validTo == this.validTo);
}

class EdgesCompanion extends UpdateCompanion<EdgeRow> {
  final Value<String> id;
  final Value<String> fromCellId;
  final Value<String> toCellId;
  final Value<String> type;
  final Value<double> weight;
  final Value<double> confidence;
  final Value<String> provenance;
  final Value<String?> rationale;
  final Value<int?> validFrom;
  final Value<int?> validTo;
  final Value<int> rowid;
  const EdgesCompanion({
    this.id = const Value.absent(),
    this.fromCellId = const Value.absent(),
    this.toCellId = const Value.absent(),
    this.type = const Value.absent(),
    this.weight = const Value.absent(),
    this.confidence = const Value.absent(),
    this.provenance = const Value.absent(),
    this.rationale = const Value.absent(),
    this.validFrom = const Value.absent(),
    this.validTo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EdgesCompanion.insert({
    required String id,
    required String fromCellId,
    required String toCellId,
    required String type,
    required double weight,
    required double confidence,
    required String provenance,
    this.rationale = const Value.absent(),
    this.validFrom = const Value.absent(),
    this.validTo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fromCellId = Value(fromCellId),
       toCellId = Value(toCellId),
       type = Value(type),
       weight = Value(weight),
       confidence = Value(confidence),
       provenance = Value(provenance);
  static Insertable<EdgeRow> custom({
    Expression<String>? id,
    Expression<String>? fromCellId,
    Expression<String>? toCellId,
    Expression<String>? type,
    Expression<double>? weight,
    Expression<double>? confidence,
    Expression<String>? provenance,
    Expression<String>? rationale,
    Expression<int>? validFrom,
    Expression<int>? validTo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fromCellId != null) 'from_cell_id': fromCellId,
      if (toCellId != null) 'to_cell_id': toCellId,
      if (type != null) 'type': type,
      if (weight != null) 'weight': weight,
      if (confidence != null) 'confidence': confidence,
      if (provenance != null) 'provenance': provenance,
      if (rationale != null) 'rationale': rationale,
      if (validFrom != null) 'valid_from': validFrom,
      if (validTo != null) 'valid_to': validTo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EdgesCompanion copyWith({
    Value<String>? id,
    Value<String>? fromCellId,
    Value<String>? toCellId,
    Value<String>? type,
    Value<double>? weight,
    Value<double>? confidence,
    Value<String>? provenance,
    Value<String?>? rationale,
    Value<int?>? validFrom,
    Value<int?>? validTo,
    Value<int>? rowid,
  }) {
    return EdgesCompanion(
      id: id ?? this.id,
      fromCellId: fromCellId ?? this.fromCellId,
      toCellId: toCellId ?? this.toCellId,
      type: type ?? this.type,
      weight: weight ?? this.weight,
      confidence: confidence ?? this.confidence,
      provenance: provenance ?? this.provenance,
      rationale: rationale ?? this.rationale,
      validFrom: validFrom ?? this.validFrom,
      validTo: validTo ?? this.validTo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fromCellId.present) {
      map['from_cell_id'] = Variable<String>(fromCellId.value);
    }
    if (toCellId.present) {
      map['to_cell_id'] = Variable<String>(toCellId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (weight.present) {
      map['weight'] = Variable<double>(weight.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (provenance.present) {
      map['provenance'] = Variable<String>(provenance.value);
    }
    if (rationale.present) {
      map['rationale'] = Variable<String>(rationale.value);
    }
    if (validFrom.present) {
      map['valid_from'] = Variable<int>(validFrom.value);
    }
    if (validTo.present) {
      map['valid_to'] = Variable<int>(validTo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EdgesCompanion(')
          ..write('id: $id, ')
          ..write('fromCellId: $fromCellId, ')
          ..write('toCellId: $toCellId, ')
          ..write('type: $type, ')
          ..write('weight: $weight, ')
          ..write('confidence: $confidence, ')
          ..write('provenance: $provenance, ')
          ..write('rationale: $rationale, ')
          ..write('validFrom: $validFrom, ')
          ..write('validTo: $validTo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VectorsTable extends Vectors with TableInfo<$VectorsTable, VectorRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VectorsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cellIdMeta = const VerificationMeta('cellId');
  @override
  late final GeneratedColumn<String> cellId = GeneratedColumn<String>(
    'cell_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _vectorJsonMeta = const VerificationMeta(
    'vectorJson',
  );
  @override
  late final GeneratedColumn<String> vectorJson = GeneratedColumn<String>(
    'vector_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [cellId, vectorJson];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vectors';
  @override
  VerificationContext validateIntegrity(
    Insertable<VectorRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cell_id')) {
      context.handle(
        _cellIdMeta,
        cellId.isAcceptableOrUnknown(data['cell_id']!, _cellIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cellIdMeta);
    }
    if (data.containsKey('vector_json')) {
      context.handle(
        _vectorJsonMeta,
        vectorJson.isAcceptableOrUnknown(data['vector_json']!, _vectorJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_vectorJsonMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cellId};
  @override
  VectorRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VectorRow(
      cellId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cell_id'],
      )!,
      vectorJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vector_json'],
      )!,
    );
  }

  @override
  $VectorsTable createAlias(String alias) {
    return $VectorsTable(attachedDatabase, alias);
  }
}

class VectorRow extends DataClass implements Insertable<VectorRow> {
  final String cellId;

  /// `List<double>` → JSON string.
  final String vectorJson;
  const VectorRow({required this.cellId, required this.vectorJson});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cell_id'] = Variable<String>(cellId);
    map['vector_json'] = Variable<String>(vectorJson);
    return map;
  }

  VectorsCompanion toCompanion(bool nullToAbsent) {
    return VectorsCompanion(
      cellId: Value(cellId),
      vectorJson: Value(vectorJson),
    );
  }

  factory VectorRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VectorRow(
      cellId: serializer.fromJson<String>(json['cellId']),
      vectorJson: serializer.fromJson<String>(json['vectorJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cellId': serializer.toJson<String>(cellId),
      'vectorJson': serializer.toJson<String>(vectorJson),
    };
  }

  VectorRow copyWith({String? cellId, String? vectorJson}) => VectorRow(
    cellId: cellId ?? this.cellId,
    vectorJson: vectorJson ?? this.vectorJson,
  );
  VectorRow copyWithCompanion(VectorsCompanion data) {
    return VectorRow(
      cellId: data.cellId.present ? data.cellId.value : this.cellId,
      vectorJson: data.vectorJson.present
          ? data.vectorJson.value
          : this.vectorJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VectorRow(')
          ..write('cellId: $cellId, ')
          ..write('vectorJson: $vectorJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cellId, vectorJson);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VectorRow &&
          other.cellId == this.cellId &&
          other.vectorJson == this.vectorJson);
}

class VectorsCompanion extends UpdateCompanion<VectorRow> {
  final Value<String> cellId;
  final Value<String> vectorJson;
  final Value<int> rowid;
  const VectorsCompanion({
    this.cellId = const Value.absent(),
    this.vectorJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VectorsCompanion.insert({
    required String cellId,
    required String vectorJson,
    this.rowid = const Value.absent(),
  }) : cellId = Value(cellId),
       vectorJson = Value(vectorJson);
  static Insertable<VectorRow> custom({
    Expression<String>? cellId,
    Expression<String>? vectorJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cellId != null) 'cell_id': cellId,
      if (vectorJson != null) 'vector_json': vectorJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VectorsCompanion copyWith({
    Value<String>? cellId,
    Value<String>? vectorJson,
    Value<int>? rowid,
  }) {
    return VectorsCompanion(
      cellId: cellId ?? this.cellId,
      vectorJson: vectorJson ?? this.vectorJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cellId.present) {
      map['cell_id'] = Variable<String>(cellId.value);
    }
    if (vectorJson.present) {
      map['vector_json'] = Variable<String>(vectorJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VectorsCompanion(')
          ..write('cellId: $cellId, ')
          ..write('vectorJson: $vectorJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$BrainDatabase extends GeneratedDatabase {
  _$BrainDatabase(QueryExecutor e) : super(e);
  $BrainDatabaseManager get managers => $BrainDatabaseManager(this);
  late final $CellsTable cells = $CellsTable(this);
  late final $EdgesTable edges = $EdgesTable(this);
  late final $VectorsTable vectors = $VectorsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [cells, edges, vectors];
}

typedef $$CellsTableCreateCompanionBuilder =
    CellsCompanion Function({
      required String id,
      required String family,
      required String domain,
      required String kind,
      required String label,
      required int occurredAt,
      required int recordedAt,
      required String provenance,
      required double confidence,
      required String dataJson,
      Value<String?> vectorJson,
      Value<int> rowid,
    });
typedef $$CellsTableUpdateCompanionBuilder =
    CellsCompanion Function({
      Value<String> id,
      Value<String> family,
      Value<String> domain,
      Value<String> kind,
      Value<String> label,
      Value<int> occurredAt,
      Value<int> recordedAt,
      Value<String> provenance,
      Value<double> confidence,
      Value<String> dataJson,
      Value<String?> vectorJson,
      Value<int> rowid,
    });

class $$CellsTableFilterComposer
    extends Composer<_$BrainDatabase, $CellsTable> {
  $$CellsTableFilterComposer({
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

  ColumnFilters<String> get family => $composableBuilder(
    column: $table.family,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get domain => $composableBuilder(
    column: $table.domain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provenance => $composableBuilder(
    column: $table.provenance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vectorJson => $composableBuilder(
    column: $table.vectorJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CellsTableOrderingComposer
    extends Composer<_$BrainDatabase, $CellsTable> {
  $$CellsTableOrderingComposer({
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

  ColumnOrderings<String> get family => $composableBuilder(
    column: $table.family,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get domain => $composableBuilder(
    column: $table.domain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provenance => $composableBuilder(
    column: $table.provenance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dataJson => $composableBuilder(
    column: $table.dataJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vectorJson => $composableBuilder(
    column: $table.vectorJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CellsTableAnnotationComposer
    extends Composer<_$BrainDatabase, $CellsTable> {
  $$CellsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get family =>
      $composableBuilder(column: $table.family, builder: (column) => column);

  GeneratedColumn<String> get domain =>
      $composableBuilder(column: $table.domain, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recordedAt => $composableBuilder(
    column: $table.recordedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get provenance => $composableBuilder(
    column: $table.provenance,
    builder: (column) => column,
  );

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get dataJson =>
      $composableBuilder(column: $table.dataJson, builder: (column) => column);

  GeneratedColumn<String> get vectorJson => $composableBuilder(
    column: $table.vectorJson,
    builder: (column) => column,
  );
}

class $$CellsTableTableManager
    extends
        RootTableManager<
          _$BrainDatabase,
          $CellsTable,
          CellRow,
          $$CellsTableFilterComposer,
          $$CellsTableOrderingComposer,
          $$CellsTableAnnotationComposer,
          $$CellsTableCreateCompanionBuilder,
          $$CellsTableUpdateCompanionBuilder,
          (CellRow, BaseReferences<_$BrainDatabase, $CellsTable, CellRow>),
          CellRow,
          PrefetchHooks Function()
        > {
  $$CellsTableTableManager(_$BrainDatabase db, $CellsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CellsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CellsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CellsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> family = const Value.absent(),
                Value<String> domain = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> occurredAt = const Value.absent(),
                Value<int> recordedAt = const Value.absent(),
                Value<String> provenance = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<String> dataJson = const Value.absent(),
                Value<String?> vectorJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CellsCompanion(
                id: id,
                family: family,
                domain: domain,
                kind: kind,
                label: label,
                occurredAt: occurredAt,
                recordedAt: recordedAt,
                provenance: provenance,
                confidence: confidence,
                dataJson: dataJson,
                vectorJson: vectorJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String family,
                required String domain,
                required String kind,
                required String label,
                required int occurredAt,
                required int recordedAt,
                required String provenance,
                required double confidence,
                required String dataJson,
                Value<String?> vectorJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CellsCompanion.insert(
                id: id,
                family: family,
                domain: domain,
                kind: kind,
                label: label,
                occurredAt: occurredAt,
                recordedAt: recordedAt,
                provenance: provenance,
                confidence: confidence,
                dataJson: dataJson,
                vectorJson: vectorJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CellsTable, CellRow>(table),
                  BaseReferences<_$BrainDatabase, $CellsTable, CellRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CellsTableProcessedTableManager =
    ProcessedTableManager<
      _$BrainDatabase,
      $CellsTable,
      CellRow,
      $$CellsTableFilterComposer,
      $$CellsTableOrderingComposer,
      $$CellsTableAnnotationComposer,
      $$CellsTableCreateCompanionBuilder,
      $$CellsTableUpdateCompanionBuilder,
      (CellRow, BaseReferences<_$BrainDatabase, $CellsTable, CellRow>),
      CellRow,
      PrefetchHooks Function()
    >;
typedef $$EdgesTableCreateCompanionBuilder =
    EdgesCompanion Function({
      required String id,
      required String fromCellId,
      required String toCellId,
      required String type,
      required double weight,
      required double confidence,
      required String provenance,
      Value<String?> rationale,
      Value<int?> validFrom,
      Value<int?> validTo,
      Value<int> rowid,
    });
typedef $$EdgesTableUpdateCompanionBuilder =
    EdgesCompanion Function({
      Value<String> id,
      Value<String> fromCellId,
      Value<String> toCellId,
      Value<String> type,
      Value<double> weight,
      Value<double> confidence,
      Value<String> provenance,
      Value<String?> rationale,
      Value<int?> validFrom,
      Value<int?> validTo,
      Value<int> rowid,
    });

class $$EdgesTableFilterComposer
    extends Composer<_$BrainDatabase, $EdgesTable> {
  $$EdgesTableFilterComposer({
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

  ColumnFilters<String> get fromCellId => $composableBuilder(
    column: $table.fromCellId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get toCellId => $composableBuilder(
    column: $table.toCellId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get provenance => $composableBuilder(
    column: $table.provenance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rationale => $composableBuilder(
    column: $table.rationale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get validFrom => $composableBuilder(
    column: $table.validFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get validTo => $composableBuilder(
    column: $table.validTo,
    builder: (column) => ColumnFilters(column),
  );
}

class $$EdgesTableOrderingComposer
    extends Composer<_$BrainDatabase, $EdgesTable> {
  $$EdgesTableOrderingComposer({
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

  ColumnOrderings<String> get fromCellId => $composableBuilder(
    column: $table.fromCellId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get toCellId => $composableBuilder(
    column: $table.toCellId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weight => $composableBuilder(
    column: $table.weight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get provenance => $composableBuilder(
    column: $table.provenance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rationale => $composableBuilder(
    column: $table.rationale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get validFrom => $composableBuilder(
    column: $table.validFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get validTo => $composableBuilder(
    column: $table.validTo,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$EdgesTableAnnotationComposer
    extends Composer<_$BrainDatabase, $EdgesTable> {
  $$EdgesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fromCellId => $composableBuilder(
    column: $table.fromCellId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get toCellId =>
      $composableBuilder(column: $table.toCellId, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get weight =>
      $composableBuilder(column: $table.weight, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get provenance => $composableBuilder(
    column: $table.provenance,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rationale =>
      $composableBuilder(column: $table.rationale, builder: (column) => column);

  GeneratedColumn<int> get validFrom =>
      $composableBuilder(column: $table.validFrom, builder: (column) => column);

  GeneratedColumn<int> get validTo =>
      $composableBuilder(column: $table.validTo, builder: (column) => column);
}

class $$EdgesTableTableManager
    extends
        RootTableManager<
          _$BrainDatabase,
          $EdgesTable,
          EdgeRow,
          $$EdgesTableFilterComposer,
          $$EdgesTableOrderingComposer,
          $$EdgesTableAnnotationComposer,
          $$EdgesTableCreateCompanionBuilder,
          $$EdgesTableUpdateCompanionBuilder,
          (EdgeRow, BaseReferences<_$BrainDatabase, $EdgesTable, EdgeRow>),
          EdgeRow,
          PrefetchHooks Function()
        > {
  $$EdgesTableTableManager(_$BrainDatabase db, $EdgesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EdgesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EdgesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EdgesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> fromCellId = const Value.absent(),
                Value<String> toCellId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<double> weight = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<String> provenance = const Value.absent(),
                Value<String?> rationale = const Value.absent(),
                Value<int?> validFrom = const Value.absent(),
                Value<int?> validTo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EdgesCompanion(
                id: id,
                fromCellId: fromCellId,
                toCellId: toCellId,
                type: type,
                weight: weight,
                confidence: confidence,
                provenance: provenance,
                rationale: rationale,
                validFrom: validFrom,
                validTo: validTo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String fromCellId,
                required String toCellId,
                required String type,
                required double weight,
                required double confidence,
                required String provenance,
                Value<String?> rationale = const Value.absent(),
                Value<int?> validFrom = const Value.absent(),
                Value<int?> validTo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EdgesCompanion.insert(
                id: id,
                fromCellId: fromCellId,
                toCellId: toCellId,
                type: type,
                weight: weight,
                confidence: confidence,
                provenance: provenance,
                rationale: rationale,
                validFrom: validFrom,
                validTo: validTo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EdgesTable, EdgeRow>(table),
                  BaseReferences<_$BrainDatabase, $EdgesTable, EdgeRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$EdgesTableProcessedTableManager =
    ProcessedTableManager<
      _$BrainDatabase,
      $EdgesTable,
      EdgeRow,
      $$EdgesTableFilterComposer,
      $$EdgesTableOrderingComposer,
      $$EdgesTableAnnotationComposer,
      $$EdgesTableCreateCompanionBuilder,
      $$EdgesTableUpdateCompanionBuilder,
      (EdgeRow, BaseReferences<_$BrainDatabase, $EdgesTable, EdgeRow>),
      EdgeRow,
      PrefetchHooks Function()
    >;
typedef $$VectorsTableCreateCompanionBuilder =
    VectorsCompanion Function({
      required String cellId,
      required String vectorJson,
      Value<int> rowid,
    });
typedef $$VectorsTableUpdateCompanionBuilder =
    VectorsCompanion Function({
      Value<String> cellId,
      Value<String> vectorJson,
      Value<int> rowid,
    });

class $$VectorsTableFilterComposer
    extends Composer<_$BrainDatabase, $VectorsTable> {
  $$VectorsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get cellId => $composableBuilder(
    column: $table.cellId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get vectorJson => $composableBuilder(
    column: $table.vectorJson,
    builder: (column) => ColumnFilters(column),
  );
}

class $$VectorsTableOrderingComposer
    extends Composer<_$BrainDatabase, $VectorsTable> {
  $$VectorsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get cellId => $composableBuilder(
    column: $table.cellId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get vectorJson => $composableBuilder(
    column: $table.vectorJson,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VectorsTableAnnotationComposer
    extends Composer<_$BrainDatabase, $VectorsTable> {
  $$VectorsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get cellId =>
      $composableBuilder(column: $table.cellId, builder: (column) => column);

  GeneratedColumn<String> get vectorJson => $composableBuilder(
    column: $table.vectorJson,
    builder: (column) => column,
  );
}

class $$VectorsTableTableManager
    extends
        RootTableManager<
          _$BrainDatabase,
          $VectorsTable,
          VectorRow,
          $$VectorsTableFilterComposer,
          $$VectorsTableOrderingComposer,
          $$VectorsTableAnnotationComposer,
          $$VectorsTableCreateCompanionBuilder,
          $$VectorsTableUpdateCompanionBuilder,
          (
            VectorRow,
            BaseReferences<_$BrainDatabase, $VectorsTable, VectorRow>,
          ),
          VectorRow,
          PrefetchHooks Function()
        > {
  $$VectorsTableTableManager(_$BrainDatabase db, $VectorsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VectorsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VectorsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VectorsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cellId = const Value.absent(),
                Value<String> vectorJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VectorsCompanion(
                cellId: cellId,
                vectorJson: vectorJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cellId,
                required String vectorJson,
                Value<int> rowid = const Value.absent(),
              }) => VectorsCompanion.insert(
                cellId: cellId,
                vectorJson: vectorJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VectorsTable, VectorRow>(table),
                  BaseReferences<_$BrainDatabase, $VectorsTable, VectorRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$VectorsTableProcessedTableManager =
    ProcessedTableManager<
      _$BrainDatabase,
      $VectorsTable,
      VectorRow,
      $$VectorsTableFilterComposer,
      $$VectorsTableOrderingComposer,
      $$VectorsTableAnnotationComposer,
      $$VectorsTableCreateCompanionBuilder,
      $$VectorsTableUpdateCompanionBuilder,
      (VectorRow, BaseReferences<_$BrainDatabase, $VectorsTable, VectorRow>),
      VectorRow,
      PrefetchHooks Function()
    >;

class $BrainDatabaseManager {
  final _$BrainDatabase _db;
  $BrainDatabaseManager(this._db);
  $$CellsTableTableManager get cells =>
      $$CellsTableTableManager(_db, _db.cells);
  $$EdgesTableTableManager get edges =>
      $$EdgesTableTableManager(_db, _db.edges);
  $$VectorsTableTableManager get vectors =>
      $$VectorsTableTableManager(_db, _db.vectors);
}

class Tracker {
  final String id;
  final String title;
  final String icon;
  final String colorHex;
  final int sortOrder;
  final bool isArchived;
  final int? pinnedRank;
  final double? targetValue;
  final String targetDirection;
  final String aggregation;
  final TrackerValueType valueType;
  final String unit;
  final double? scaleMin;
  final double? scaleMax;
  final String? deviceId;
  final int createdAtEpochMs;
  final int updatedAtEpochMs;

  const Tracker({
    required this.id,
    required this.title,
    required this.icon,
    required this.colorHex,
    required this.sortOrder,
    required this.isArchived,
    this.pinnedRank,
    this.targetValue,
    this.targetDirection = 'atLeast',
    this.aggregation = 'sum',
    required this.valueType,
    required this.unit,
    this.scaleMin,
    this.scaleMax,
    this.deviceId,
    required this.createdAtEpochMs,
    required this.updatedAtEpochMs,
  });

  factory Tracker.fromMap(Map<String, dynamic> map) {
    final valueTypeRaw = map['valueType']?.toString() ?? 'numeric';
    final valueType = TrackerValueType.values.firstWhere(
      (v) => v.name == valueTypeRaw,
      orElse: () => TrackerValueType.numeric,
    );
    final iconCodePoint = map['iconCodePoint'] as int?;
    final pinnedRaw = map['pinnedRank'];
    final pinnedRank = pinnedRaw is num
        ? pinnedRaw.toInt()
        : pinnedRaw is String
        ? int.tryParse(pinnedRaw)
        : null;
    final targetRaw = map['targetValue'];
    final targetValue = targetRaw is num
        ? targetRaw.toDouble()
        : targetRaw is String
        ? double.tryParse(targetRaw.replaceAll(',', '.'))
        : null;
    final targetDirection = map['targetDirection']?.toString() ?? 'atLeast';
    final aggregation = map['aggregation']?.toString() ?? 'sum';
    return Tracker(
      id: map['id'] as String,
      title: map['title'] as String,
      icon: map['icon'] as String? ?? (iconCodePoint?.toString() ?? 'category'),
      colorHex: map['colorHex'] as String? ?? '#5B8DEF',
      sortOrder: map['sortOrder'] as int? ?? map['orderIndex'] as int? ?? 0,
      isArchived:
          map['isArchived'] as bool? ?? map['isDeleted'] as bool? ?? false,
      pinnedRank: pinnedRank,
      targetValue: targetValue,
      targetDirection: targetDirection,
      aggregation: aggregation,
      valueType: valueType,
      unit: map['unit'] as String? ?? '',
      scaleMin: (map['scaleMin'] as num?)?.toDouble(),
      scaleMax: (map['scaleMax'] as num?)?.toDouble(),
      deviceId: map['deviceId'] as String?,
      createdAtEpochMs: map['createdAtEpochMs'] as int? ?? 0,
      updatedAtEpochMs: map['updatedAtEpochMs'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'icon': icon,
      'colorHex': colorHex,
      'sortOrder': sortOrder,
      'isArchived': isArchived,
      'pinnedRank': pinnedRank,
      'targetValue': targetValue,
      'targetDirection': targetDirection,
      'aggregation': aggregation,
      'valueType': valueType.name,
      'unit': unit,
      'scaleMin': scaleMin,
      'scaleMax': scaleMax,
      'deviceId': deviceId,
      'createdAtEpochMs': createdAtEpochMs,
      'updatedAtEpochMs': updatedAtEpochMs,
    };
  }

  int get iconCodePoint => int.tryParse(icon) ?? 0xe3af;
  String get iconFontFamily => 'MaterialIcons';
  bool get isActive => !isArchived;
  bool get isDeleted => isArchived;
  int get orderIndex => sortOrder;

  TargetDirection get targetDirectionEnum =>
      TargetDirectionParser.fromString(targetDirection);
  TargetAggregation get aggregationEnum =>
      TargetAggregationParser.fromString(aggregation);
}

class TrackerEntry {
  final String id;
  final String trackerId;
  final DateTime occurredAt;
  final DateTime entryDate;
  final double? valueNum;
  final bool? valueBool;
  final String? valueText;
  final String? note;
  final Map<String, dynamic>? meta;
  final int createdAtEpochMs;
  final int updatedAtEpochMs;
  final String? deviceId;
  final bool isDeleted;

  const TrackerEntry({
    required this.id,
    required this.trackerId,
    required this.occurredAt,
    required this.entryDate,
    this.valueNum,
    this.valueBool,
    this.valueText,
    this.note,
    this.meta,
    required this.createdAtEpochMs,
    required this.updatedAtEpochMs,
    this.deviceId,
    required this.isDeleted,
  });

  String get dateKey =>
      '${entryDate.year.toString().padLeft(4, '0')}-'
      '${entryDate.month.toString().padLeft(2, '0')}-'
      '${entryDate.day.toString().padLeft(2, '0')}';
  int get dateEpochMs => DateTime(
    entryDate.year,
    entryDate.month,
    entryDate.day,
  ).millisecondsSinceEpoch;
  double get value {
    if (valueNum != null) return valueNum!;
    if (valueBool != null) return valueBool! ? 1.0 : 0.0;
    if (valueText != null && valueText!.trim().isNotEmpty) return 1.0;
    return 0.0;
  }

  String get categoryId => trackerId;
  String? get source => meta?['source']?.toString();

  factory TrackerEntry.fromMap(Map<String, dynamic> map) {
    final occurredAtMs =
        map['occurredAtEpochMs'] as int? ?? map['dateEpochMs'] as int? ?? 0;
    final entryDateMs =
        map['entryDateEpochMs'] as int? ?? map['dateEpochMs'] as int? ?? 0;
    return TrackerEntry(
      id: map['id'] as String,
      trackerId: (map['trackerId'] ?? map['categoryId']) as String,
      occurredAt: DateTime.fromMillisecondsSinceEpoch(occurredAtMs),
      entryDate: DateTime.fromMillisecondsSinceEpoch(entryDateMs),
      valueNum:
          (map['valueNum'] as num?)?.toDouble() ??
          (map['value'] as num?)?.toDouble(),
      valueBool: map['valueBool'] as bool?,
      valueText: map['valueText'] as String?,
      note: map['note'] as String?,
      meta: map['meta'] is Map
          ? Map<String, dynamic>.from(map['meta'] as Map)
          : null,
      createdAtEpochMs: map['createdAtEpochMs'] as int? ?? 0,
      updatedAtEpochMs:
          map['updatedAtEpochMs'] as int? ??
          map['createdAtEpochMs'] as int? ??
          0,
      deviceId: map['deviceId'] as String?,
      isDeleted: map['isDeleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'trackerId': trackerId,
      'occurredAtEpochMs': occurredAt.millisecondsSinceEpoch,
      'entryDateEpochMs': entryDate.millisecondsSinceEpoch,
      'valueNum': valueNum,
      'valueBool': valueBool,
      'valueText': valueText,
      'note': note,
      'meta': meta,
      'createdAtEpochMs': createdAtEpochMs,
      'updatedAtEpochMs': updatedAtEpochMs,
      'deviceId': deviceId,
      'isDeleted': isDeleted,
    };
  }
}

enum TrackerValueType { numeric, boolean, text, scale }

enum TargetDirection { atLeast, atMost, exact }

enum TargetAggregation { sum, avg, last }

class TargetDirectionParser {
  static TargetDirection fromString(String? value) {
    switch (value) {
      case 'atMost':
        return TargetDirection.atMost;
      case 'exact':
        return TargetDirection.exact;
      case 'atLeast':
      default:
        return TargetDirection.atLeast;
    }
  }
}

class TargetAggregationParser {
  static TargetAggregation fromString(String? value) {
    switch (value) {
      case 'avg':
        return TargetAggregation.avg;
      case 'last':
        return TargetAggregation.last;
      case 'sum':
      default:
        return TargetAggregation.sum;
    }
  }
}

typedef Category = Tracker;
typedef CategoryEntry = TrackerEntry;
typedef CategoryPlan = TrackerPlan;
typedef CategoryValueType = TrackerValueType;

enum PlanCadence { daily, weekly, monthly, yearly }

class TrackerPlan {
  final String id;
  final String trackerId;
  final PlanCadence cadence;
  final String title;
  final String? body;
  final String? deviceId;
  final int createdAtEpochMs;
  final int updatedAtEpochMs;

  const TrackerPlan({
    required this.id,
    required this.trackerId,
    required this.cadence,
    required this.title,
    this.body,
    this.deviceId,
    required this.createdAtEpochMs,
    required this.updatedAtEpochMs,
  });

  String get categoryId => trackerId;

  factory TrackerPlan.fromMap(Map<String, dynamic> map) {
    final cadenceRaw = map['cadence']?.toString() ?? 'daily';
    final cadence = PlanCadence.values.firstWhere(
      (c) => c.name == cadenceRaw,
      orElse: () => PlanCadence.daily,
    );
    return TrackerPlan(
      id: map['id'] as String,
      trackerId: (map['trackerId'] ?? map['categoryId']) as String,
      cadence: cadence,
      title: map['title'] as String,
      body: map['body'] as String?,
      deviceId: map['deviceId'] as String?,
      createdAtEpochMs: map['createdAtEpochMs'] as int? ?? 0,
      updatedAtEpochMs: map['updatedAtEpochMs'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'trackerId': trackerId,
      'cadence': cadence.name,
      'title': title,
      'body': body,
      'deviceId': deviceId,
      'createdAtEpochMs': createdAtEpochMs,
      'updatedAtEpochMs': updatedAtEpochMs,
    };
  }
}

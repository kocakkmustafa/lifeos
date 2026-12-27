import 'package:lifeos/core/domain/category_models.dart';

class TrackerDto {
  TrackerDto({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
    required this.sortOrder,
    required this.isArchived,
    required this.valueType,
    required this.unit,
    required this.scaleMin,
    required this.scaleMax,
    required this.deviceId,
    required this.createdAtIso,
    required this.updatedAtIso,
  });

  final String id;
  final String title;
  final String icon;
  final String color;
  final int sortOrder;
  final bool isArchived;
  final String valueType;
  final String unit;
  final double? scaleMin;
  final double? scaleMax;
  final String? deviceId;
  final String? createdAtIso;
  final String? updatedAtIso;

  factory TrackerDto.fromRow(Map<String, dynamic> row) {
    return TrackerDto(
      id: row['id']?.toString() ?? '',
      title: row['title']?.toString() ?? '',
      icon: row['icon']?.toString() ?? 'category',
      color: row['color']?.toString() ?? '#5B8DEF',
      sortOrder: (row['sort_order'] as num?)?.toInt() ?? 0,
      isArchived: row['is_archived'] as bool? ?? false,
      valueType: row['value_type']?.toString() ?? 'number',
      unit: row['unit']?.toString() ?? '',
      scaleMin: (row['scale_min'] as num?)?.toDouble(),
      scaleMax: (row['scale_max'] as num?)?.toDouble(),
      deviceId: row['device_id']?.toString(),
      createdAtIso: row['created_at']?.toString(),
      updatedAtIso: row['updated_at']?.toString(),
    );
  }

  static Map<String, dynamic> toRow({
    required String userId,
    required String deviceId,
    required Tracker local,
  }) {
    return {
      'id': local.id,
      'user_id': userId,
      'title': local.title,
      'icon': local.icon,
      'color': local.colorHex,
      'sort_order': local.sortOrder,
      'is_archived': local.isArchived,
      'value_type': _valueTypeToDb(local.valueType),
      'unit': local.unit,
      'scale_min': local.scaleMin,
      'scale_max': local.scaleMax,
      'device_id': local.deviceId ?? deviceId,
      'created_at': _iso(local.createdAtEpochMs),
      'updated_at': _iso(local.updatedAtEpochMs),
    };
  }

  Tracker toLocal() {
    final updatedAt = plainVersionTime(updatedAtIso);
    final createdAt = _parseIso(createdAtIso, fallback: updatedAt);
    final valueTypeEnum = _valueTypeFromDb(valueType);
    return Tracker(
      id: id,
      title: title,
      icon: icon,
      colorHex: color,
      sortOrder: sortOrder,
      isArchived: isArchived,
      pinnedRank: null,
      valueType: valueTypeEnum,
      unit: unit,
      scaleMin: scaleMin,
      scaleMax: scaleMax,
      deviceId: deviceId,
      createdAtEpochMs: createdAt,
      updatedAtEpochMs: updatedAt,
    );
  }
}

class TrackerEntryDto {
  TrackerEntryDto({
    required this.id,
    required this.trackerId,
    required this.occurredAtIso,
    required this.entryDateIso,
    required this.valueNum,
    required this.valueBool,
    required this.valueText,
    required this.note,
    required this.meta,
    required this.deviceId,
    required this.createdAtIso,
    required this.updatedAtIso,
  });

  final String id;
  final String trackerId;
  final String? occurredAtIso;
  final String? entryDateIso;
  final double? valueNum;
  final bool? valueBool;
  final String? valueText;
  final String? note;
  final Map<String, dynamic>? meta;
  final String? deviceId;
  final String? createdAtIso;
  final String? updatedAtIso;

  factory TrackerEntryDto.fromRow(Map<String, dynamic> row) {
    return TrackerEntryDto(
      id: row['id']?.toString() ?? '',
      trackerId: row['tracker_id']?.toString() ?? '',
      occurredAtIso: row['occurred_at']?.toString(),
      entryDateIso: row['entry_date']?.toString(),
      valueNum: (row['value_num'] as num?)?.toDouble(),
      valueBool: row['value_bool'] as bool?,
      valueText: row['value_text']?.toString(),
      note: row['note']?.toString(),
      meta: row['meta'] is Map
          ? Map<String, dynamic>.from(row['meta'] as Map)
          : null,
      deviceId: row['device_id']?.toString(),
      createdAtIso: row['created_at']?.toString(),
      updatedAtIso: row['updated_at']?.toString(),
    );
  }

  static Map<String, dynamic> toRow({
    required String userId,
    required String deviceId,
    required TrackerEntry local,
  }) {
    return {
      'id': local.id,
      'user_id': userId,
      'tracker_id': local.trackerId,
      'occurred_at': local.occurredAt.toIso8601String(),
      'value_num': local.valueNum,
      'value_bool': local.valueBool,
      'value_text': local.valueText,
      'note': local.note,
      'meta': local.meta,
      'device_id': local.deviceId ?? deviceId,
      'created_at': _iso(local.createdAtEpochMs),
      'updated_at': _iso(local.updatedAtEpochMs),
    };
  }

  TrackerEntry toLocal() {
    final updatedAt = plainVersionTime(updatedAtIso);
    final createdAt = _parseIso(createdAtIso, fallback: updatedAt);
    final occurredAt = _parseDate(occurredAtIso) ?? DateTime.now();
    final entryDate =
        _parseDate(entryDateIso) ??
        DateTime(occurredAt.year, occurredAt.month, occurredAt.day);
    return TrackerEntry(
      id: id,
      trackerId: trackerId,
      occurredAt: occurredAt,
      entryDate: DateTime(entryDate.year, entryDate.month, entryDate.day),
      valueNum: valueNum,
      valueBool: valueBool,
      valueText: valueText,
      note: note,
      meta: meta,
      createdAtEpochMs: createdAt,
      updatedAtEpochMs: updatedAt,
      deviceId: deviceId,
      isDeleted: false,
    );
  }
}

int _parseIso(String? value, {int fallback = 0}) {
  if (value == null) return fallback;
  return _parseDate(value)?.millisecondsSinceEpoch ?? fallback;
}

/// The time of a plain version (L2-133). The apps stored the clock on the wall
/// of the phone without its zone ([_iso]), and the server keeps that as UTC. No
/// phone knows the zone it was written in, so it counts from the first moment
/// this clock was seen anywhere (UTC+14): on every phone the same time, never
/// later than an edit or a deletion that was made after it.
int plainVersionTime(String? value) {
  final t = value == null ? null : DateTime.tryParse(value);
  if (t == null) return 0;
  final wall = t.isUtc
      ? t
      : DateTime.utc(
          t.year,
          t.month,
          t.day,
          t.hour,
          t.minute,
          t.second,
          t.millisecond,
        );
  return wall.subtract(const Duration(hours: 14)).millisecondsSinceEpoch;
}

/// When something happened, for the eye: the clock on the wall as that of this
/// phone.
DateTime? _parseDate(String? value) {
  final t = value == null ? null : DateTime.tryParse(value);
  if (t == null || !t.isUtc) return t;
  return DateTime(
    t.year,
    t.month,
    t.day,
    t.hour,
    t.minute,
    t.second,
    t.millisecond,
    t.microsecond,
  );
}

String _iso(int epochMs) =>
    DateTime.fromMillisecondsSinceEpoch(epochMs).toIso8601String();

String _valueTypeToDb(TrackerValueType valueType) {
  if (valueType == TrackerValueType.numeric) return 'number';
  return valueType.name;
}

TrackerValueType _valueTypeFromDb(String? raw) {
  switch (raw) {
    case 'number':
      return TrackerValueType.numeric;
    case 'boolean':
      return TrackerValueType.boolean;
    case 'text':
      return TrackerValueType.text;
    case 'scale':
      return TrackerValueType.scale;
    default:
      return TrackerValueType.numeric;
  }
}

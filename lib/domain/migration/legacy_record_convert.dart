// L2-047: an old Drift row of a mapped entry and its record of kinds
// version 2, both ways (contract `requests/L2-045.md` section 6.1). Pure:
// rows come in as the column map the database gives (snake_case names,
// booleans as 0/1, times as unix seconds). A row that does not fit without
// loss or guess is never converted: it stays a hold and its reason is named.
library;

import 'package:lifeos/domain/migration/legacy_copy_codec.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/local_day.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';
import 'package:lifeos/domain/registry/registry_validator.dart';

/// A record of the row, or the reason it stays a hold.
final class LegacyConversion {
  const LegacyConversion._(this.record, this.held);
  final RegistryEnvelope? record;

  /// One line, names no value of the person.
  final String? held;
}

/// Column name of a Drift getter (Drift's default: snake_case).
String legacyColumnOf(String getter) => getter
    .replaceAllMapped(RegExp(r'(?<=[a-z0-9])([A-Z])'), (m) => '_${m.group(1)}')
    .toLowerCase();

const int _maxSafeInt = 9007199254740991;
final RegExp _uuid = RegExp(
  r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
);

/// Old times in unix seconds that land in epoch ms (6.1.5).
const Set<String> _secondsTargets = {'recordedAt', 'deletedAt', 'updatedAt'};

/// Source ref of the old row [id] of [table], as the copy names it.
String legacyDriftSourceRef(String table, String id) =>
    'drift/$table/${legacyEncode([id])}';

/// Boxes that held rows of a table under the same id, as source ref prefix
/// (L2-229). An entry only the box had is a record with that source.
const Map<String, String> kLegacyBoxOfTable = {
  'finance_transactions': 'hive/finance_daily_entries/',
};

/// Id of the row of [table] a record with [sourceRef] stands for: the id of
/// the old row, or what stands behind `new/`. Null: not a source of [table].
String? rowIdOfSource(String table, String sourceRef) {
  if (sourceRef.startsWith('new/')) return sourceRef.substring(4);
  final box = kLegacyBoxOfTable[table];
  if (box != null && sourceRef.startsWith('${box}s:')) {
    return sourceRef.substring(box.length + 2);
  }
  final prefix = 'drift/$table/';
  if (!sourceRef.startsWith(prefix)) return null;
  try {
    final key = legacyDecode(sourceRef.substring(prefix.length));
    return key is List && key.length == 1 && key.single is String
        ? key.single! as String
        : null;
  } on FormatException {
    return null;
  }
}

/// The record of the old [row] of [e], owned by [ownerRef] (read from the
/// row's own owner source by the caller). [nowMs] bounds `recordedAt`.
///
/// [idOf] (L2-229) gives the record id of a row whose own id is no uuid; the
/// old id stays in the record's source ref. Without it such a row is held.
LegacyConversion legacyRecordOf(
  LegacyKindEntry e,
  String ownerRef,
  Map<String, Object?> row, {
  required int nowMs,
  String Function()? idOf,
}) {
  LegacyConversion held(String why) => LegacyConversion._(null, why);
  final spec = e.kind == null ? null : lookupKind(e.kind!, e.kindVersion);
  if (e.outcome != LegacyOutcome.mapped ||
      e.store != LegacyStore.drift ||
      spec == null) {
    return held('not mapped to a kind');
  }
  if (!isClaimedOwnerRef(ownerRef)) return held('no claimed owner');
  final columns = {for (final k in e.carries.keys) legacyColumnOf(k): k};
  for (final c in row.keys) {
    if (!columns.containsKey(c)) return held('column $c is not in the map');
  }
  final env = <String, Object?>{};
  final payload = <String, Object?>{...e.sets};
  for (final MapEntry(key: old, value: target) in e.carries.entries) {
    final v = row[legacyColumnOf(old)];
    if (_secondsTargets.contains(target)) {
      if (v == null) {
        if (target == 'deletedAt') continue;
        return held('$old is empty');
      }
      if (v is! int || v < 0 || v > _maxSafeInt ~/ 1000) {
        return held('$old is not a time in seconds');
      }
      (target == 'updatedAt' ? payload : env)[target] = v * 1000;
      continue;
    }
    switch (target) {
      case 'id':
        if (v is! String || v.isEmpty) return held('id is not a uuid');
        final id = _uuid.hasMatch(v) ? v : idOf?.call();
        if (id == null || !_uuid.hasMatch(id)) return held('id is not a uuid');
        env['id'] = id;
      case 'ownerRef':
        if (v != ownerRef) return held('the row names another owner');
      case 'localDay':
        final day = v is String ? LocalDay.tryParse(v) : null;
        if (day == null || day.toString() != v) {
          return held('$old is not a day YYYY-MM-DD');
        }
        env['localDay'] = v;
      default:
        if (v == null) continue;
        final f = spec.field(target);
        final out = f == null ? null : _payloadValue(f.type, v);
        if (out == null) return held('$old does not fit ${f?.type.name}');
        payload[target] = out;
    }
  }
  final recordedAt = env['recordedAt'] as int?;
  if (recordedAt == null) return held('no creation time');
  if (recordedAt > nowMs) return held('created in the future');
  final day = env['localDay'] as String?;
  final int occurredAt;
  final String localDay;
  if (day != null) {
    // The record's own day: its first instant in UTC (offset 0, derived).
    final d = LocalDay.parse(day);
    occurredAt = DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch;
    localDay = day;
    if (occurredAt < 0) return held('$day lies before 1970');
  } else {
    occurredAt = recordedAt;
    localDay = LocalDay.fromUtc(recordedAt, 0).toString();
  }
  final record = RegistryEnvelope(
    id: env['id']! as String,
    ownerRef: ownerRef,
    kind: e.kind!,
    kindVersion: e.kindVersion,
    occurredAt: occurredAt,
    recordedAt: recordedAt,
    localDay: localDay,
    utcOffsetMinutes: 0,
    // Made by a fixed rule from an old row, not said again by the person.
    source: RegistrySource.deterministic,
    revision: 1,
    deletedAt: env['deletedAt'] as int?,
    payload: payload,
  );
  final bad = RegistryValidator(nowMs: () => nowMs).validate(record);
  if (bad.isNotEmpty) return held('not valid: ${bad.map((b) => b.name)}');
  return LegacyConversion._(record, null);
}

/// An old column value as the payload type [t] holds it; null = it does not
/// fit without loss (the row is held).
Object? _payloadValue(PayloadFieldType t, Object v) => switch (t) {
  PayloadFieldType.text || PayloadFieldType.string => v is String ? v : null,
  PayloadFieldType.integer => v is int && v.abs() <= _maxSafeInt ? v : null,
  PayloadFieldType.number => v is num && v.isFinite ? v.toDouble() : null,
  PayloadFieldType.boolean => switch (v) {
    final bool b => b,
    0 => false,
    1 => true,
    _ => null,
  },
  _ => null,
};

/// The old row of [e] as the double read compares it: every carried column,
/// booleans as bool, numbers of number fields as double, `deleted_at` as
/// "deleted or not" (the record store keeps the flag; the exact time stays in
/// the hold, never lost). Root tables also name their owner.
Map<String, Object?> legacyComparableRow(
  LegacyKindEntry e,
  Map<String, Object?> row,
) {
  final spec = lookupKind(e.kind!, e.kindVersion)!;
  final out = <String, Object?>{};
  for (final MapEntry(key: old, value: target) in e.carries.entries) {
    final c = legacyColumnOf(old);
    final v = row[c];
    if (target == 'deletedAt') {
      out[c] = v != null;
      continue;
    }
    final t = spec.field(target)?.type;
    out[c] = v == null || t == null ? v : (_payloadValue(t, v) ?? v);
  }
  return out;
}

/// The old row a [record] of [e] stands for, in the form of
/// [legacyComparableRow]; [deleted] is the store's flag. [rowId]: the old id
/// when the record has one of its own.
Map<String, Object?> legacyRowOfRecord(
  LegacyKindEntry e,
  RegistryEnvelope record, {
  required bool deleted,
  String? rowId,
}) {
  final out = <String, Object?>{};
  for (final MapEntry(key: old, value: target) in e.carries.entries) {
    final c = legacyColumnOf(old);
    out[c] = switch (target) {
      'id' => rowId ?? record.id,
      'ownerRef' => record.ownerRef,
      'localDay' => record.localDay,
      'recordedAt' => record.recordedAt ~/ 1000,
      'deletedAt' => deleted,
      'updatedAt' => switch (record.payload['updatedAt']) {
        final int ms => ms ~/ 1000,
        final other => other,
      },
      _ => record.payload[target],
    };
  }
  return out;
}

/// Columns whose old value and record value differ; empty = equal. Values
/// are compared exactly ([legacyDeepEquals]: type and value).
List<String> legacyRowDifferences(
  LegacyKindEntry e,
  Map<String, Object?> oldRow,
  RegistryEnvelope record, {
  required bool deleted,
  String? rowId,
}) {
  final a = legacyComparableRow(e, oldRow);
  final b = legacyRowOfRecord(e, record, deleted: deleted, rowId: rowId);
  return [
    for (final c in {...a.keys, ...b.keys})
      if (!legacyDeepEquals(a[c], b[c])) c,
  ];
}

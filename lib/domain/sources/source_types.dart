/// L2-151 — records that come from a source (Apple Health, Health Connect, a
/// file of another app or a bank) before they become items of the confirm
/// strip. Pure Dart: no platform, no storage, no write.
///
/// Rules every source keeps:
/// - read only; nothing is written before the person chooses;
/// - a day the source did not give is "no data", never 0;
/// - a refused or revoked type stops only that type;
/// - a row that cannot be read is counted with its reason, never dropped.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';

/// 'healthkit', 'health_connect', 'file:fuelio', 'file:daylio', ...
typedef SourceId = String;

/// Where one record came from outside a story.
class SourceRecordRef {
  const SourceRecordRef({
    required this.sourceId,
    required this.externalId,
    required this.readAt,
    this.line,
    this.origin,
  });

  final SourceId sourceId;

  /// Stable over re-reads: the platform's record id, or for a file a hash of
  /// the row's normalised content plus its occurrence number among equal rows
  /// ([fileRowIds]); never a line number alone.
  final String externalId;
  final DateTime readAt;

  /// Line of a file row, shown to the person.
  final int? line;

  /// App or device inside the platform ("Watch"); shown, never used to decide.
  final String? origin;

  /// Idempotency key of the write of this record for [ownerRef] (attempt 1,
  /// +1 after an undo): the same record read twice is written once, and two
  /// accounts of one phone never share a key (journal ids are global).
  String key(String ownerRef, {int attempt = 1}) =>
      'src:$ownerRef:$sourceId:$externalId:$attempt';

  @override
  bool operator ==(Object other) =>
      other is SourceRecordRef &&
      other.sourceId == sourceId &&
      other.externalId == externalId;

  @override
  int get hashCode => Object.hash(sourceId, externalId);
}

/// One record as a source gives it, before a kind turns it into a proposal.
class SourceRecord {
  const SourceRecord({
    required this.ref,
    required this.type,
    required this.day,
    this.start,
    this.end,
    this.value,
    this.text,
    this.fields = const {},
  });

  final SourceRecordRef ref;

  /// The adapter's own type name ('steps', 'workout', 'mood', 'movement').
  final String type;

  /// Local day 'yyyy-MM-dd' in the person's zone at reading.
  final String day;
  final DateTime? start;
  final DateTime? end;

  /// A money or quantity value, or null (a text entry, a habit mark).
  final Object? value;
  final String? text;

  /// The row's other columns, each kept: no field is dropped silently.
  final Map<String, Object?> fields;
}

enum TypeAccess { granted, refused, revoked, notAsked, unavailable }

enum SourceState {
  notConnected,
  reading,
  ok,
  partial,
  refused,
  revoked,
  cancelled,
  error,
}

/// A row the adapter could not read: counted and shown with its reason.
class SourceReject {
  const SourceReject(this.line, this.reason, {this.detail});
  final int? line;
  final String reason;
  final String? detail;
}

/// The result of one read.
class SourceRead {
  const SourceRead({
    required this.sourceId,
    required this.readAt,
    required this.records,
    this.access = const {},
    this.rejects = const [],
    this.cancelled = false,
    this.error,
  });

  final SourceId sourceId;
  final DateTime readAt;
  final List<SourceRecord> records;

  /// type -> access at this read. A refused or revoked type gives no record.
  final Map<String, TypeAccess> access;
  final List<SourceReject> rejects;

  /// The person cancelled: nothing of this read becomes an item.
  final bool cancelled;

  /// Error code; the items of earlier reads stay as they were.
  final String? error;

  /// Records of the types that were granted at this read. A record of a
  /// refused or revoked type is never offered, even when the platform sent it.
  List<SourceRecord> get usable => cancelled || error != null
      ? const []
      : [
          for (final r in records)
            if ((access[r.type] ?? TypeAccess.granted) == TypeAccess.granted) r,
        ];
}

enum SourceChoice { readNow, pause, forget }

/// One status row per (owner, source) in the strip. It holds counts, times,
/// access and the choice; never a value of a record.
class SourceStatus {
  const SourceStatus({
    required this.sourceId,
    required this.state,
    this.lastReadAt,
    this.access = const {},
    this.newCount = 0,
    this.knownCount = 0,
    this.undoneCount = 0,
    this.conflictCount = 0,
    this.rejectCount = 0,
    this.errorCode,
    this.choice,
    this.kept = const {},
    this.runs = const {},
    this.readTypes,
    this.readDays,
  });

  final SourceId sourceId;
  final SourceState state;

  /// Conflicts the person answered with "keep existing": keyed id of the
  /// record -> keyed hash of the refused value ([keptRefId], [keptValue]),
  /// both with the owner's own key. Never a value in the clear. The same
  /// value is not offered again; another value is asked again.
  final Map<String, String> kept;

  /// Import runs of a file source: journal id of the run -> marks of the
  /// keyed row ids it wrote (`runRowMark`). Never a value. A row of a run
  /// the person undid stays known and is counted as undone, also after the
  /// run's rows are gone (requests/L2-151.md section 10 point 2).
  final Map<String, List<String>> runs;

  /// This row with [runs] instead of its own.
  SourceStatus withRuns(Map<String, List<String>> runs) => SourceStatus(
    sourceId: sourceId,
    state: state,
    lastReadAt: lastReadAt,
    access: access,
    newCount: newCount,
    knownCount: knownCount,
    undoneCount: undoneCount,
    conflictCount: conflictCount,
    rejectCount: rejectCount,
    errorCode: errorCode,
    choice: choice,
    kept: kept,
    runs: runs,
    readTypes: readTypes,
    readDays: readDays,
  );

  /// The types the person chose to read; null until a choice was made.
  /// Part of the choice: kept while it reads, gone with "forget".
  final Set<String>? readTypes;

  /// The days back the person chose to read; null until a choice.
  final int? readDays;

  /// This row with the person's choice of types and period.
  SourceStatus withRead(Set<String> types, int days) => SourceStatus(
    sourceId: sourceId,
    state: state,
    lastReadAt: lastReadAt,
    access: access,
    newCount: newCount,
    knownCount: knownCount,
    undoneCount: undoneCount,
    conflictCount: conflictCount,
    rejectCount: rejectCount,
    errorCode: errorCode,
    choice: choice,
    kept: kept,
    runs: runs,
    readTypes: types,
    readDays: days,
  );

  /// Time of the last read that finished (not cancelled, no error).
  final DateTime? lastReadAt;
  final Map<String, TypeAccess> access;
  final int newCount;
  final int knownCount;

  /// Of [knownCount]: records the person had undone (offered again on ask).
  final int undoneCount;
  final int conflictCount;
  final int rejectCount;
  final String? errorCode;
  final SourceChoice? choice;
}

/// State of a read: cancelled and error first; then refused when no asked
/// type is granted, revoked when a type that was granted before is revoked
/// now, partial when some asked types are not granted, else ok.
SourceState stateOf(SourceRead read) {
  if (read.cancelled) return SourceState.cancelled;
  if (read.error != null) return SourceState.error;
  final values = read.access.values;
  if (values.isEmpty) return SourceState.ok;
  final granted = values.where((a) => a == TypeAccess.granted).length;
  if (values.contains(TypeAccess.revoked)) return SourceState.revoked;
  if (granted == 0) return SourceState.refused;
  if (granted < values.length) return SourceState.partial;
  return SourceState.ok;
}

/// [read] with a type that is refused now but was granted (or revoked)
/// at the last finished read shown as revoked: the person took the access
/// back between two reads. Its records are never offered either way.
SourceRead withRevoked(SourceRead read, SourceStatus? before) {
  final was = before?.access ?? const <String, TypeAccess>{};
  if (!read.access.values.contains(TypeAccess.refused)) return read;
  return SourceRead(
    sourceId: read.sourceId,
    readAt: read.readAt,
    records: read.records,
    rejects: read.rejects,
    cancelled: read.cancelled,
    error: read.error,
    access: {
      for (final e in read.access.entries)
        e.key:
            e.value == TypeAccess.refused &&
                (was[e.key] == TypeAccess.granted ||
                    was[e.key] == TypeAccess.revoked)
            ? TypeAccess.revoked
            : e.value,
    },
  );
}

/// The status after [read]. [known], [conflicts] come from the doubles rules
/// (`source_duplicates.dart`); new = usable records that are neither
/// ([usableCount]: the usable records after removing repeats of one ref). A
/// cancelled or failed read keeps the last finished time of [before].
SourceStatus statusAfter(
  SourceRead read, {
  SourceStatus? before,
  int known = 0,
  int conflicts = 0,
  int? usableCount,
  int undone = 0,
}) {
  final state = stateOf(read);
  final finished = state != SourceState.cancelled && state != SourceState.error;
  final usable = usableCount ?? read.usable.length;
  if (known < 0 || conflicts < 0 || known + conflicts > usable) {
    throw ArgumentError('known $known + conflicts $conflicts > usable $usable');
  }
  if (undone < 0 || undone > known) {
    throw ArgumentError('undone $undone > known $known');
  }
  return SourceStatus(
    sourceId: read.sourceId,
    state: state,
    lastReadAt: finished ? read.readAt : before?.lastReadAt,
    access: finished ? read.access : (before?.access ?? const {}),
    newCount: finished ? usable - known - conflicts : 0,
    knownCount: finished ? known : 0,
    undoneCount: finished ? undone : 0,
    conflictCount: finished ? conflicts : 0,
    rejectCount: finished ? read.rejects.length : 0,
    errorCode: read.error,
    choice: before?.choice,
    kept: before?.kept ?? const {},
    runs: before?.runs ?? const {},
    readTypes: before?.readTypes,
    readDays: before?.readDays,
  );
}

/// Keyed id of a source record for [SourceStatus.kept] (owner's key).
String keptRefId(SourceRecordRef ref, {required List<int> key}) =>
    _mac(key, ['kept-ref', ref.sourceId, ref.externalId]);

/// Keyed hash of the value a source brought for [SourceStatus.kept]: the
/// proposal's JSON with its keys in order.
String keptValue(Map<String, Object?> proposalJson, {required List<int> key}) =>
    _mac(key, [
      'kept-value',
      jsonEncode(_sorted(proposalJson), toEncodable: (o) => '$o'),
    ]);

Object? _sorted(Object? v) => switch (v) {
  final Map<Object?, Object?> m => {
    for (final e
        in m.entries.toList()..sort((a, b) => '${a.key}'.compareTo('${b.key}')))
      '${e.key}': _sorted(e.value),
  },
  final List<Object?> l => [for (final e in l) _sorted(e)],
  final DateTime d => d.toUtc().toIso8601String(),
  final double d when d.isFinite && d == d.roundToDouble() => d.toInt(),
  _ => v,
};

String _mac(List<int> key, List<String> parts) {
  if (key.length < 16) {
    throw ArgumentError('a source key has at least 16 bytes');
  }
  return Hmac(
    sha256,
    key,
  ).convert(utf8.encode(parts.join('\u001f'))).toString().substring(0, 32);
}

/// Stable ids of file rows: a keyed hash (HMAC-SHA-256 with the owner's own
/// random key, `SourceRowKeys`) of the row's normalised content plus its
/// occurrence number among equal rows, so two equal coffees of one day stay
/// two records and a newer export with the same old rows gives the same ids.
/// The id stays in the journal after a record is erased for good; without the
/// owner's key it cannot be guessed back from a short row (day and amount).
/// [rows]: each row's fields that make it what it is (day, amount, text...),
/// in a fixed order. Line numbers are never part of it.
List<String> fileRowIds(List<List<Object?>> rows, {required List<int> key}) {
  if (key.length < 16) {
    throw ArgumentError('a file row key has at least 16 bytes');
  }
  final mac = Hmac(sha256, key);
  final seen = <String, int>{};
  return [
    for (final r in rows)
      () {
        final h = mac
            .convert(utf8.encode(r.map(_norm).join('\u001f')))
            .toString()
            .substring(0, 32);
        final n = (seen[h] ?? 0) + 1;
        seen[h] = n;
        return '$h#$n';
      }(),
  ];
}

String _norm(Object? v) => switch (v) {
  null => '',
  final double d =>
    d.isFinite && d == d.roundToDouble() ? d.toInt().toString() : '$d',
  final String s => s.trim().replaceAll(RegExp(r'\s+'), ' ').toLowerCase(),
  _ => '$v',
};

/// The owner's random key of [fileRowIds], kept in the secure store of the
/// device, erased with the account, never in a log, a backup or an export.
/// When it is lost, old file rows are no longer known and the doubles rule
/// "likely" decides; nothing is written without the person's choice.
abstract interface class SourceRowKeys {
  Future<List<int>> keyFor(String ownerRef);
}

/// L2-151 — one status row per (owner, source): counts, times, access and the
/// person's choice, never a value of a record (requests/L2-151.md 3.4).
/// [MemorySourceStatusStore] serves the tests and the strip while the switch
/// is off; the store in the personal meta of the scope (key
/// `source_status/<sourceId>`) is the last step of this row.
library;

import 'package:lifeos/domain/sources/source_types.dart';

abstract interface class SourceStatusStore {
  Future<SourceStatus?> get(String ownerRef, SourceId sourceId);
  Future<void> put(String ownerRef, SourceStatus status);

  /// The person's "forget": the status row goes; saved records stay.
  Future<void> forget(String ownerRef, SourceId sourceId);
}

/// The status as plain JSON: only counts, times, access and the choice.
Map<String, Object?> sourceStatusToJson(SourceStatus s) => {
  'sourceId': s.sourceId,
  'state': s.state.name,
  'lastReadAt': s.lastReadAt?.toUtc().toIso8601String(),
  'access': {for (final e in s.access.entries) e.key: e.value.name},
  'new': s.newCount,
  'known': s.knownCount,
  'undone': s.undoneCount,
  'conflicts': s.conflictCount,
  'rejects': s.rejectCount,
  'error': s.errorCode,
  'choice': s.choice?.name,
};

/// Null for a row this version cannot read (it is then read again).
SourceStatus? sourceStatusFromJson(Map<String, Object?> j) {
  T? by<T extends Enum>(List<T> values, Object? n) {
    for (final v in values) {
      if (v.name == n) return v;
    }
    return null;
  }

  final id = j['sourceId'];
  final state = by(SourceState.values, j['state']);
  if (id is! String || state == null) return null;
  final access = <String, TypeAccess>{};
  final rawAccess = j['access'];
  if (rawAccess is Map) {
    for (final e in rawAccess.entries) {
      final a = by(TypeAccess.values, e.value);
      if (e.key is String && a != null) access[e.key as String] = a;
    }
  }
  int n(String k) => j[k] is int ? j[k]! as int : 0;
  final at = j['lastReadAt'];
  return SourceStatus(
    sourceId: id,
    state: state,
    lastReadAt: at is String ? DateTime.tryParse(at) : null,
    access: access,
    newCount: n('new'),
    knownCount: n('known'),
    undoneCount: n('undone'),
    conflictCount: n('conflicts'),
    rejectCount: n('rejects'),
    errorCode: j['error'] is String ? j['error']! as String : null,
    choice: by(SourceChoice.values, j['choice']),
  );
}

class MemorySourceStatusStore implements SourceStatusStore {
  final _rows = <(String, SourceId), Map<String, Object?>>{};

  @override
  Future<SourceStatus?> get(String ownerRef, SourceId sourceId) async {
    final j = _rows[(ownerRef, sourceId)];
    return j == null ? null : sourceStatusFromJson(j);
  }

  @override
  Future<void> put(String ownerRef, SourceStatus status) async {
    _rows[(ownerRef, status.sourceId)] = sourceStatusToJson(status);
  }

  @override
  Future<void> forget(String ownerRef, SourceId sourceId) async {
    _rows.remove((ownerRef, sourceId));
  }
}

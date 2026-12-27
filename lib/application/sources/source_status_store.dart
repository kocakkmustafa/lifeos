/// L2-151 — one status row per (owner, source): counts, times, access and the
/// person's choice, never a value of a record (requests/L2-151.md 3.4).
/// [PersonalMetaSourceStatusStore] keeps them in the personal meta of the
/// owner's scope (key [sourceStatusKey], encrypted box `app_meta_personal`):
/// another account on the phone sees its own rows, a deleted account takes
/// them with it. [MemorySourceStatusStore] serves tests.
library;

import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/domain/sources/source_types.dart';

/// Personal meta key: sourceId -> status JSON ([sourceStatusToJson]).
const String sourceStatusKey = 'source_status';

/// The scope of an owner key ('guest' or 'acct:<scope>').
String scopeOfSourceOwner(String ownerRef) {
  if (ownerRef == 'guest') return 'guest';
  if (ownerRef.startsWith('acct:') && ownerRef.length > 5) {
    return ownerRef.substring(5);
  }
  throw ArgumentError.value(ownerRef, 'ownerRef', 'not an owner key');
}

/// The rows in the personal meta of each owner's scope. Writes run one after
/// another (read, change, write), so two quick writes never lose one.
class PersonalMetaSourceStatusStore implements SourceStatusStore {
  const PersonalMetaSourceStatusStore({
    this.read = PersonalMetaBox.read,
    this.write = PersonalMetaBox.write,
    this.ensureOpen = PersonalMetaBox.ensureOpen,
  });

  /// [PersonalMetaBox.read]; tests give their own.
  final Map<String, dynamic> Function({String? scope}) read;

  /// [PersonalMetaBox.write]; tests give their own.
  final Future<void> Function(Map<String, dynamic> data, {String? scope}) write;

  /// Before a read: a box that did not open at the start is opened now. While
  /// it stays closed, [PersonalMetaBox.write] replaces nothing unread.
  final Future<bool> Function() ensureOpen;

  static Future<void> _queue = Future<void>.value();

  Map<String, Object?> _rows(String scope) {
    final raw = read(scope: scope)[sourceStatusKey];
    return raw is Map
        ? {
            for (final e in raw.entries)
              if (e.key is String) e.key as String: e.value,
          }
        : {};
  }

  @override
  Future<SourceStatus?> get(String ownerRef, SourceId sourceId) async {
    await ensureOpen();
    final j = _rows(scopeOfSourceOwner(ownerRef))[sourceId];
    return j is Map
        ? sourceStatusFromJson({
            for (final e in j.entries)
              if (e.key is String) e.key as String: e.value,
          })
        : null;
  }

  Future<void> _change(
    String ownerRef,
    void Function(Map<String, Object?> rows) change,
  ) {
    final scope = scopeOfSourceOwner(ownerRef);
    final done = _queue.then((_) async {
      await ensureOpen();
      final rows = _rows(scope);
      change(rows);
      await write({sourceStatusKey: rows}, scope: scope);
    });
    _queue = done.catchError((Object _) {});
    return done;
  }

  @override
  Future<void> put(String ownerRef, SourceStatus status) => _change(
    ownerRef,
    (rows) => rows[status.sourceId] = sourceStatusToJson(status),
  );

  @override
  Future<void> forget(String ownerRef, SourceId sourceId) =>
      _change(ownerRef, (rows) => rows.remove(sourceId));

  @override
  Future<SourceStatus> update(
    String ownerRef,
    SourceId sourceId,
    SourceStatus Function(SourceStatus? current) change,
  ) async {
    late SourceStatus out;
    await _change(ownerRef, (rows) {
      final j = rows[sourceId];
      final cur = j is Map
          ? sourceStatusFromJson({
              for (final e in j.entries)
                if (e.key is String) e.key as String: e.value,
            })
          : null;
      out = change(cur);
      rows[sourceId] = sourceStatusToJson(out);
    });
    return out;
  }

  @override
  Future<SourceStatus?> updateIf(
    String ownerRef,
    SourceId sourceId,
    SourceStatus? Function(SourceStatus? current) change,
  ) async {
    SourceStatus? out;
    await _change(ownerRef, (rows) {
      final j = rows[sourceId];
      final cur = j is Map
          ? sourceStatusFromJson({
              for (final e in j.entries)
                if (e.key is String) e.key as String: e.value,
            })
          : null;
      final next = change(cur);
      out = next ?? cur;
      if (next != null) rows[sourceId] = sourceStatusToJson(next);
    });
    return out;
  }
}

abstract interface class SourceStatusStore {
  Future<SourceStatus?> get(String ownerRef, SourceId sourceId);
  Future<void> put(String ownerRef, SourceStatus status);

  /// The person's "forget": the status row goes; saved records stay.
  Future<void> forget(String ownerRef, SourceId sourceId);

  /// Read, change and write one row in one step: a read that ends never
  /// overwrites a choice or an answer given while it ran.
  Future<SourceStatus> update(
    String ownerRef,
    SourceId sourceId,
    SourceStatus Function(SourceStatus? current) change,
  );

  /// As [update], but [change] may answer null: then nothing is written and
  /// the row as it is now comes back (null when there is none).
  Future<SourceStatus?> updateIf(
    String ownerRef,
    SourceId sourceId,
    SourceStatus? Function(SourceStatus? current) change,
  );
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
  if (s.kept.isNotEmpty) 'kept': s.kept,
  if (s.runs.isNotEmpty) 'runs': s.runs,
  if (s.readTypes != null) 'readTypes': (s.readTypes!.toList()..sort()),
  if (s.readDays != null) 'readDays': s.readDays,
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
  final rawKept = j['kept'];
  final kept = <String, String>{
    if (rawKept is Map)
      for (final e in rawKept.entries)
        if (e.key is String && e.value is String)
          e.key as String: e.value as String,
  };
  final rawRuns = j['runs'];
  final runs = <String, List<String>>{
    if (rawRuns is Map)
      for (final e in rawRuns.entries)
        if (e.key is String && e.value is List)
          e.key as String: [
            for (final m in e.value as List)
              if (m is String) m,
          ],
  };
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
    kept: kept,
    runs: runs,
    readTypes: j['readTypes'] is List
        ? {
            for (final t in j['readTypes']! as List)
              if (t is String) t,
          }
        : null,
    readDays: j['readDays'] is int ? j['readDays']! as int : null,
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

  @override
  Future<SourceStatus> update(
    String ownerRef,
    SourceId sourceId,
    SourceStatus Function(SourceStatus? current) change,
  ) async {
    final out = change(await get(ownerRef, sourceId));
    await put(ownerRef, out);
    return out;
  }

  @override
  Future<SourceStatus?> updateIf(
    String ownerRef,
    SourceId sourceId,
    SourceStatus? Function(SourceStatus? current) change,
  ) async {
    final cur = await get(ownerRef, sourceId);
    final next = change(cur);
    if (next == null) return cur;
    await put(ownerRef, next);
    return next;
  }
}

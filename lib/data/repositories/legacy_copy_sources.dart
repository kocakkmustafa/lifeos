// L2-045: the old stores as copy sources (`requests/L2-045.md` section 2).
// Every source only reads; the owner of a value comes from its own owner
// source (key, row column, stamp), never from the active account.
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/database/finance_rollback_point.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/write_gate_startup.dart'
    show kInverseRetention;
import 'package:lifeos/data/repositories/legacy_erasure_log.dart';
import 'package:lifeos/domain/migration/legacy_copy_codec.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';

/// Turns a stored Hive value into one the codec holds: typed objects become
/// [LegacyTyped] with every field by its adapter's index.
typedef LegacyHiveValue = Object? Function(Object? value);

/// One Hive box, open or read once. Keys are read in the order of their source ref
/// (`s:<text>` / `i:<int>`), so the cursor is stable across starts.
class HiveBoxCopySource implements LegacyCopySource {
  HiveBoxCopySource(Box<dynamic> box, {LegacyHiveValue? plain})
    : this._(box.name, () => box.keys, box.containsKey, box.get, plain);

  /// A box read once and closed again (one the app opens late): its keys
  /// and stored values as they were at the read.
  HiveBoxCopySource.snapshot(
    String name,
    Map<dynamic, dynamic> entries, {
    LegacyHiveValue? plain,
  }) : this._(
         name,
         () => entries.keys,
         entries.containsKey,
         (k) => entries[k],
         plain,
         (
           mark: LegacyErasureLog.mark,
           at: DateTime.now().toUtc().millisecondsSinceEpoch,
         ),
       );

  HiveBoxCopySource._(
    this.name,
    this._keys,
    this._has,
    this._get,
    LegacyHiveValue? plain, [
    this.snapshotRead,
  ]) : _plain = plain ?? legacyHivePlain;

  /// Where [LegacyErasureLog] ended, and the time, when a snapshot was taken;
  /// null for an open box, which is read anew with every page.
  final ({int mark, int at})? snapshotRead;

  final Iterable<dynamic> Function() _keys;
  final bool Function(Object key) _has;
  final Object? Function(Object key) _get;
  final LegacyHiveValue _plain;

  @override
  String get store => 'hive';

  @override
  final String name;

  @override
  Future<LegacyCopyPage> read({String? after, required int limit}) async {
    final keys = [for (final k in _keys()) (legacyHiveKeyRef(k as Object), k)]
      ..sort((a, b) => a.$1.compareTo(b.$1));
    final from = after == null
        ? 0
        : keys.indexWhere((k) => k.$1.compareTo(after) > 0);
    if (from < 0) return const LegacyCopyPage([], null, done: true);
    final slice = keys.skip(from).take(limit).toList();
    final values = <LegacyCopyValue>[];
    for (final (ref, key) in slice) {
      values.addAll(_valuesOf(ref, key));
    }
    return LegacyCopyPage(
      values,
      slice.isEmpty ? null : slice.last.$1,
      done: from + slice.length >= keys.length,
    );
  }

  /// The value the box holds now under [sourceRef]; null when it is gone.
  LegacyCopyValue? valueOf(String sourceRef) {
    final Iterable<Object> keys;
    if (name == 'app_meta') {
      // One key gives several values there, each under a longer ref.
      keys = _keys().cast<Object>();
    } else {
      final ref = sourceRef.substring('hive/$name/'.length);
      final text = ref.substring(2);
      final key = ref.startsWith('i:') ? int.parse(text) : text;
      keys = [if (_has(key)) key];
    }
    for (final k in keys) {
      final ref = legacyHiveKeyRef(k);
      if (!sourceRef.startsWith('hive/$name/$ref')) continue;
      for (final v in _valuesOf(ref, k)) {
        if (v.sourceRef == sourceRef) return v;
      }
    }
    return null;
  }

  List<LegacyCopyValue> _valuesOf(String ref, Object key) {
    final textKey = '$key';
    final source = 'hive/$name/$ref';
    if (name == 'app_meta') {
      return _appMeta(source, textKey, _plain(_get(key)));
    }
    final area = switch (name) {
      'secure_settings' => LegacySettingsArea.secureSettings,
      'app_meta_personal' => LegacySettingsArea.personalMeta,
      _ => null,
    };
    final entry = area != null
        ? legacySettingEntry(area, textKey)
        : legacyBoxEntry(name, textKey);
    // A box the map does not know is held whole, unclaimed: doubt goes to
    // the protected area, never dropped.
    final e = entry ?? _unknownBox;
    // Exempt values (key material, caches) and secret-like ones are never
    // read: only the key decides.
    final read =
        e.outcome != LegacyOutcome.exempt && e.name != kLegacySecretLikeKey;
    final value = read ? _plain(_get(key)) : null;
    return [
      LegacyCopyValue(
        sourceRef: source,
        entry: e,
        ownerRef: legacyOwnerOf(e, textKey, value),
        value: value,
        aside: legacyIsAsideKey(textKey),
      ),
    ];
  }

  /// `app_meta`: top-level keys by their part; the per-scope slices key by
  /// key, each with the owner of its slice (L2-037 parts).
  List<LegacyCopyValue> _appMeta(String source, String key, Object? value) {
    final out = <LegacyCopyValue>[];
    void add(String ref, String part, String owner, Object? v) {
      final e = lookupLegacyKind(LegacyStore.box, part) ?? _unknownBox;
      out.add(
        LegacyCopyValue(
          sourceRef: ref,
          entry: e,
          ownerRef: heldOwnerRef(e, owner),
          value: v,
        ),
      );
    }

    // An empty map is held too: its being there is kept.
    if (value is! Map || value.isEmpty) {
      add(source, 'app_meta#other', '', value);
      return out;
    }
    for (final MapEntry(key: k, value: v) in value.entries) {
      final ref = '$source/${legacyEncode(k)}';
      if (k is! String) {
        add(ref, 'app_meta#other', '', v);
      } else if (k != kLegacySliceContainer) {
        add(ref, legacyAppMetaPart(k), '', v);
      } else if (v is! Map || v.isEmpty) {
        add(ref, legacyAppMetaContainerPart(v) ?? 'app_meta#other', '', v);
      } else {
        for (final MapEntry(key: scope, value: slice) in v.entries) {
          final sref = '$ref/${legacyEncode(scope)}';
          final owner = readOwnerRef(LegacyOwnerSource.sliceKey, '$scope');
          if (slice is! Map || slice.isEmpty) {
            add(sref, 'app_meta#scopes.other', owner, slice);
            continue;
          }
          for (final MapEntry(key: sk, value: sv) in slice.entries) {
            add(
              '$sref/${legacyEncode(sk)}',
              legacyAppMetaPart('$sk', inSlice: true),
              owner,
              sv,
            );
          }
        }
      }
    }
    return out;
  }
}

const LegacyKindEntry _unknownBox = LegacyKindEntry.protect(
  LegacyStore.box,
  'unknown box',
  'box the map does not name; kept whole, unclaimed',
  LegacyOwnerSource.device,
);

/// Typed Hive objects of the app, as [LegacyTyped]: the adapter's own write
/// is recorded (field count, then index and value per field), so every
/// field the class holds is kept. A field the class no longer reads was
/// already dropped by its adapter's read; it stays only in the old file.
Object? legacyHivePlain(Object? v) {
  if (v == null || v is bool || v is String || v is num || v is DateTime) {
    return v;
  }
  if (v is Uint8List) return v;
  if (v is List) return [for (final e in v) legacyHivePlain(e)];
  if (v is Set) return {for (final e in v) legacyHivePlain(e)};
  if (v is Map) {
    return {
      for (final e in v.entries)
        legacyHivePlain(e.key): legacyHivePlain(e.value),
    };
  }
  final adapter = legacyAdapterFor(v);
  if (adapter == null) return v; // the codec refuses it; reported
  final w = _RecordingWriter();
  try {
    adapter.write(w, v);
  } on Object {
    // A write the recorder cannot follow (a writer method it lacks): the
    // value is refused by the codec and reported, the run goes on.
    return v;
  }
  return LegacyTyped(v.runtimeType.toString(), w.fields());
}

/// Adapter of a typed value; set at start from the registered adapters.
TypeAdapter<dynamic>? Function(Object value) legacyAdapterFor = (_) => null;

/// Records what a generated adapter writes: `writeByte(n)`, then
/// `writeByte(index)` and `write(value)` per field. An enum adapter writes
/// one byte: kept as field -1.
class _RecordingWriter implements BinaryWriter {
  final List<Object?> _ops = [];

  Map<int, Object?> fields() {
    if (_ops.length == 1 && _ops.first is int) return {-1: _ops.first};
    final out = <int, Object?>{};
    if (_ops.isEmpty || _ops.first is! int) return {-2: _ops};
    final n = _ops.first! as int;
    if (_ops.length != 1 + 2 * n) return {-2: _ops};
    for (var i = 0; i < n; i++) {
      final idx = _ops[1 + 2 * i];
      if (idx is! int) return {-2: _ops};
      out[idx] = _ops[2 + 2 * i];
    }
    return out;
  }

  void _add(Object? v) => _ops.add(legacyHivePlain(v));

  @override
  void writeByte(int byte) => _ops.add(byte);
  @override
  void writeWord(int value) => _ops.add(value);
  @override
  void writeInt32(int value) => _ops.add(value);
  @override
  void writeUint32(int value) => _ops.add(value);
  @override
  void writeInt(int value) => _ops.add(value);
  @override
  void writeDouble(double value) => _ops.add(value);
  @override
  void writeBool(bool value) => _ops.add(value);
  @override
  void writeString(
    String value, {
    bool writeByteCount = true,
    Converter<String, List<int>> encoder = BinaryWriter.utf8Encoder,
  }) => _ops.add(value);
  @override
  void writeByteList(List<int> bytes, {bool writeLength = true}) =>
      _ops.add(Uint8List.fromList(bytes));
  @override
  void writeIntList(List<int> list, {bool writeLength = true}) => _add(list);
  @override
  void writeDoubleList(List<double> list, {bool writeLength = true}) =>
      _add(list);
  @override
  void writeBoolList(List<bool> list, {bool writeLength = true}) => _add(list);
  @override
  void writeStringList(
    List<String> list, {
    bool writeLength = true,
    Converter<String, List<int>> encoder = BinaryWriter.utf8Encoder,
  }) => _add(list);
  @override
  void writeList(List list, {bool writeLength = true}) => _add(list);
  @override
  void writeMap(Map map, {bool writeLength = true}) => _add(map);
  @override
  // Part of the writer's interface; old values may hold such a list.
  // ignore: experimental_member_use
  void writeHiveList(HiveList list, {bool writeLength = true}) =>
      _add([for (final o in list) o.key]);
  @override
  void write<T>(T value, {bool withTypeId = true}) => _add(value);
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('${invocation.memberName}');
}

/// One table of a Drift database, read by `rowid`. The owner comes from
/// `owner_ref` of a root table, from the parent row of a child table, and is
/// `''` for an archive table (OwnedRows).
///
/// [withoutOver]: a row that is only marked as deleted (`deleted_at`) is not
/// given any more once nothing can bring it back: its journal row has no undo
/// data left. A row of an unknown owner is always given.
class DriftTableCopySource implements LegacyCopySource {
  DriftTableCopySource(
    this.db,
    this.table,
    this.entry, {
    this.withoutOver = false,
  });

  final bool withoutOver;

  final GeneratedDatabase db;
  final String table;
  final LegacyKindEntry entry;

  @override
  String get store => 'drift';

  @override
  String get name => table;

  @override
  Future<LegacyCopyPage> read({String? after, required int limit}) =>
      _read(after: after, limit: limit);

  /// The row the table holds now under the ref of its key [id] (one value
  /// per column of the key); null when it is gone.
  Future<LegacyCopyValue?> rowOf(List<Object?> id) async =>
      (await _read(limit: 1, id: id)).values.firstOrNull;

  Future<LegacyCopyPage> _read({
    String? after,
    required int limit,
    List<Object?>? id,
  }) async {
    final pk = [
      for (final c
          in await db.customSelect('PRAGMA table_info("$table")').get())
        if (c.read<int>('pk') > 0) (c.read<int>('pk'), c.read<String>('name')),
    ]..sort((a, b) => a.$1.compareTo(b.$1));
    if (id != null && id.length != pk.length) {
      throw StateError('The key of a row of $table does not fit');
    }
    final child = OwnedRows.children[table];
    // The row's own owner column wins wherever the table has one (also
    // tables that are not OwnedRows roots, e.g. finance_transactions).
    final hasOwner = await _hasOwnerColumn(table);
    final ownerSql = hasOwner
        ? 't."${OwnedRows.column}"'
        : child != null
        ? '(SELECT p."${OwnedRows.column}" FROM "${child.parent}" p '
              'WHERE p."id" = t."${child.key}")'
        : "''";
    final rows = await db
        .customSelect(
          'SELECT t.rowid AS "__rowid", $ownerSql AS "__owner", t.* '
          'FROM "$table" t ${after == null ? '' : 'WHERE t.rowid > ? '}'
          '${id == null ? '' : 'WHERE ${pk.map((c) => 't."${c.$2}" = ?').join(' AND ')} '}'
          'ORDER BY t.rowid LIMIT ?',
          variables: [
            if (after != null) Variable.withInt(_rowidOf(after)),
            if (id != null)
              for (final v in id) Variable(v),
            Variable.withInt(limit),
          ],
        )
        .get();
    final values = <LegacyCopyValue>[];
    final over = withoutOver ? await _overIn(rows) : const <QueryRow>{};
    for (final r in rows) {
      if (over.contains(r)) continue;
      final data = Map<String, Object?>.of(r.data)
        ..remove('__rowid')
        ..remove('__owner');
      final key = pk.isEmpty
          ? 'rowid:${r.data['__rowid']}'
          : legacyEncode([for (final (_, c) in pk) data[c]]);
      final owner = '${r.data['__owner'] ?? ''}';
      values.add(
        LegacyCopyValue(
          sourceRef: 'drift/$table/$key',
          entry: entry,
          ownerRef: heldOwnerRef(
            entry,
            readOwnerRef(LegacyOwnerSource.ownerColumn, owner),
          ),
          value: data,
        ),
      );
    }
    return LegacyCopyPage(
      values,
      rows.isEmpty ? null : _cursor(rows.last.data['__rowid']! as int),
      done: rows.length < limit,
    );
  }

  /// The write that marked a row has its undo data for as long as it can be
  /// undone. A money row is named by it; elsewhere it may name only the record
  /// the row went with, so a write of the same moment counts too.
  static const _sameWriteMs = 60000;

  Future<Set<QueryRow>> _overIn(List<QueryRow> rows) async {
    final marked = [
      for (final r in rows)
        if (r.data['deleted_at'] != null &&
            isClaimedOwnerRef('${r.data['__owner'] ?? ''}'))
          r,
    ];
    if (marked.isEmpty) return const {};
    final rowsOf = [
      for (final j
          in await db
              .customSelect(
                "SELECT owner_ref, record_id, ts, length(inverse_enc) > 0 AS "
                "undoable FROM write_journals WHERE length(inverse_enc) > 0 "
                "OR op = 'delete' AND status = 'applied'",
              )
              .get())
        (
          owner: j.read<String>('owner_ref'),
          records: recordIdsOfJournal(j.read<String>('record_id')),
          ts: j.read<int>('ts'),
          undoable: j.read<bool>('undoable'),
        ),
    ];
    // A mark of which the journal knows no deletion waits as long as one that
    // can be undone, counted from the mark.
    final long = DateTime.now().subtract(kInverseRetention);
    final named = financeRollbackTables.contains(table);
    return {
      for (final r in marked)
        if (_timeOf(r.data['deleted_at']) case final at?)
          if ([
                for (final j in rowsOf)
                  if (j.owner.isEmpty || j.owner == r.data['__owner'])
                    // Erased for good, the row of a deletion names nobody.
                    if (j.records.contains('${r.data['id']}') ||
                        (!named || j.records.contains('')) &&
                            (j.ts - at).abs() <= _sameWriteMs)
                      j,
              ]
              case final mine
              when !mine.any((j) => j.undoable) &&
                  (at < long.millisecondsSinceEpoch ||
                      mine.any((j) => j.ts >= at - _sameWriteMs)))
            r,
    };
  }

  /// Epoch ms of a stored `deleted_at`; null when it is not a time.
  static int? _timeOf(Object? stored) => switch (stored) {
    final int s => s * 1000,
    final String s => DateTime.tryParse(s)?.millisecondsSinceEpoch,
    _ => null,
  };

  Future<bool> _hasOwnerColumn(String table) async =>
      (await db.customSelect('PRAGMA table_info("$table")').get()).any(
        (c) => c.read<String>('name') == OwnedRows.column,
      );

  // The cursor sorts as text in the same order as the rowid, negative
  // rowids included: rowid + 2^63 as 20 unsigned digits.
  static final BigInt _shift = BigInt.one << 63;
  static String _cursor(int rowid) =>
      (BigInt.from(rowid) + _shift).toString().padLeft(20, '0');
  static int _rowidOf(String cursor) => (BigInt.parse(cursor) - _shift).toInt();
}

/// Keys and values of one settings area read as a map (preferences). The
/// key name decides the entry (`legacySettingEntry`); a secret-like key is
/// held by its name only.
class SettingsCopySource implements LegacyCopySource {
  SettingsCopySource(this.area, this.label, this._keys, this._value);

  final LegacySettingsArea area;

  /// Area name in the source ref (`preferences`).
  final String label;
  final Future<List<String>> Function() _keys;

  /// Read only for a key whose entry is copied and not secret-like.
  final Future<Object?> Function(String key) _value;

  @override
  String get store => 'setting';

  @override
  String get name => label;

  /// The value a hold under [sourceRef] is of, null when its key is gone.
  Future<LegacyCopyValue?> valueOf(String sourceRef) async {
    final key = sourceRef.substring('setting/$label/'.length);
    return (await _keys()).contains(key) ? _valueAt(key) : null;
  }

  Future<LegacyCopyValue> _valueAt(String k) async {
    final e = legacySettingEntry(area, k);
    final read =
        e.outcome != LegacyOutcome.exempt && e.name != kLegacySecretLikeKey;
    return LegacyCopyValue(
      sourceRef: 'setting/$label/$k',
      entry: e,
      ownerRef: legacyOwnerOf(e, k, null),
      value: read ? await _value(k) : null,
    );
  }

  @override
  Future<LegacyCopyPage> read({String? after, required int limit}) async {
    final keys = (await _keys()).toList()..sort();
    final rest = after == null
        ? keys
        : keys.where((k) => k.compareTo(after) > 0).toList();
    final slice = rest.take(limit).toList();
    final values = <LegacyCopyValue>[];
    for (final k in slice) {
      values.add(await _valueAt(k));
    }
    return LegacyCopyPage(
      values,
      slice.isEmpty ? null : slice.last,
      done: slice.length >= rest.length,
    );
  }
}

/// Entry of a Drift table by its SQL name (the map names the Dart class).
LegacyKindEntry? legacyDriftEntry(String table) {
  for (final e in kLegacyKindMap) {
    if (e.store != LegacyStore.drift) continue;
    final snake = e.name
        .replaceAllMapped(RegExp('(?<=[a-z0-9])([A-Z])'), (m) => '_${m[1]}')
        .toLowerCase();
    if (snake == table) return e;
  }
  return null;
}

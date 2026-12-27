/// L2-044 — the one place the brain's tables (`cells`, `edges`, `vectors` of
/// the brain database) are written, and the gate's executor of brain targets
/// (contract `requests/L2-038.md` sections 4 and 5).
///
/// The brain database is its own file: a brain write is a journaled steps
/// plan (`StoreKind.brain`, journal `intent` with sealed prior rows, the
/// steps, then `applied`; Recovery finishes or rolls back a cut). Targets are
/// `<table>/<physical id>`. Rows travel as plain maps of their columns
/// (snake case), so prior and written state compare exactly.
///
/// The old way (no gate) and the maintenance paths (review batches, the
/// owner move, permanent erasure, erasure of everything) write through the
/// same methods here; which caller may use which is listed with its reason in
/// `test/data/write_families/families_044_inventory_test.dart`.
library;

// Private fields, named constructor parameters.
// ignore_for_file: prefer_initializing_formals

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/data/repositories/gate_writes.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Journal kinds of the brain (never a `TxFamily` name).
abstract final class BrainKinds {
  static const cell = 'brain_cell';
  static const edge = 'brain_edge';
  static const vector = 'brain_vector';
}

class BrainRows {
  BrainRows(this._db);
  final GeneratedDatabase _db;

  /// The brain database the gate's brain executor writes; set when the
  /// brain store opens, cleared when it closes. Null: brain targets are not
  /// reachable (a Recovery row waits for the next start; writers write the
  /// old way).
  static BrainRows? bound;

  static void bind(GeneratedDatabase db) => bound = BrainRows(db);

  static void unbind(GeneratedDatabase db) {
    if (identical(bound?._db, db)) bound = null;
  }

  bool isOn(GeneratedDatabase db) => identical(_db, db);

  static const tables = {
    'cells': [
      'id',
      'family',
      'domain',
      'kind',
      'label',
      'occurred_at',
      'recorded_at',
      'provenance',
      'confidence',
      'data_json',
      'vector_json',
    ],
    'edges': [
      'id',
      'from_cell_id',
      'to_cell_id',
      'type',
      'weight',
      'confidence',
      'provenance',
      'rationale',
      'valid_from',
      'valid_to',
    ],
    'vectors': ['cell_id', 'vector_json'],
  };

  static String _key(String table) => table == 'vectors' ? 'cell_id' : 'id';

  static List<String> _cols(String table) =>
      tables[table] ?? (throw FormatException('brain table unknown: $table'));

  static Variable<Object> _v(Object? v) => switch (v) {
    null => const Variable(null),
    final int i => Variable<int>(i),
    final double d => Variable<double>(d),
    final String s => Variable<String>(s),
    _ => throw FormatException('brain column value ${v.runtimeType}'),
  };

  /// The row of [table] with key [id] as a column map; null when absent.
  Future<Map<String, Object?>?> row(String table, String id) async {
    final cols = _cols(table);
    final r = await _db
        .customSelect(
          'SELECT ${cols.join(', ')} FROM $table WHERE ${_key(table)} = ?',
          variables: [Variable<String>(id)],
        )
        .getSingleOrNull();
    return r == null ? null : {for (final c in cols) c: r.data[c]};
  }

  /// Writes [values] (columns of [table], key included). Columns not named
  /// keep their stored value when the row exists ([replace] false), or are
  /// set to null ([replace] true: the row becomes exactly [values]).
  Future<void> put(
    String table,
    Map<String, Object?> values, {
    bool replace = false,
  }) async {
    final cols = _cols(table);
    final key = _key(table);
    final named = [
      for (final c in cols)
        if (values.containsKey(c)) c,
    ];
    if (!named.contains(key) || values.keys.any((k) => !cols.contains(k))) {
      throw FormatException('brain row of $table: unknown or missing column');
    }
    final set = [
      for (final c in replace ? cols : named)
        if (c != key) '$c = excluded.$c',
    ];
    final insertCols = replace ? cols : named;
    await _db.customInsert(
      'INSERT INTO $table (${insertCols.join(', ')}) '
      'VALUES (${insertCols.map((_) => '?').join(', ')}) '
      'ON CONFLICT($key) DO ${set.isEmpty ? 'NOTHING' : 'UPDATE SET ${set.join(', ')}'}',
      variables: [for (final c in insertCols) _v(values[c])],
      updates: {_table(table)},
    );
  }

  /// Plain insert (fails when the key exists): review batches.
  Future<void> insert(String table, Map<String, Object?> values) async {
    final cols = _cols(table);
    final named = [
      for (final c in cols)
        if (values.containsKey(c)) c,
    ];
    await _db.customInsert(
      'INSERT INTO $table (${named.join(', ')}) '
      'VALUES (${named.map((_) => '?').join(', ')})',
      variables: [for (final c in named) _v(values[c])],
      updates: {_table(table)},
    );
  }

  /// Deletes the rows of [table] whose [column] is one of [ids].
  Future<void> deleteIn(
    String table,
    String column,
    Iterable<String> ids,
  ) async {
    final list = ids.toList();
    if (list.isEmpty) return;
    if (!_cols(table).contains(column)) {
      throw const FormatException('brain delete: unknown column');
    }
    await _db.customUpdate(
      'DELETE FROM $table WHERE $column IN '
      '(${list.map((_) => '?').join(', ')})',
      variables: [for (final id in list) Variable<String>(id)],
      updates: {_table(table)},
      updateKind: UpdateKind.delete,
    );
  }

  /// Deletes edges whose id or one end is one of [ids].
  Future<void> deleteEdgesTouching(Iterable<String> ids) async {
    final list = ids.toList();
    if (list.isEmpty) return;
    final q = list.map((_) => '?').join(', ');
    await _db.customUpdate(
      'DELETE FROM edges WHERE from_cell_id IN ($q) OR to_cell_id IN ($q)',
      variables: [
        for (final _ in [0, 1])
          for (final id in list) Variable<String>(id),
      ],
      updates: {_table('edges')},
      updateKind: UpdateKind.delete,
    );
  }

  /// Deletes every edge whose id or one end lies in [from, to).
  Future<void> deleteEdgesInRange(String from, String to) => _db.customUpdate(
    'DELETE FROM edges WHERE (id >= ?1 AND id < ?2) '
    'OR (from_cell_id >= ?1 AND from_cell_id < ?2) '
    'OR (to_cell_id >= ?1 AND to_cell_id < ?2)',
    variables: [Variable<String>(from), Variable<String>(to)],
    updates: {_table('edges')},
    updateKind: UpdateKind.delete,
  );

  /// Renames the key of a row in place (owner move); other columns stay,
  /// [set] changes named columns as well.
  Future<void> changeId(
    String table,
    String from,
    String to, {
    Map<String, Object?> set = const {},
  }) async {
    final key = _key(table);
    final cols = _cols(table);
    if (set.keys.any((k) => !cols.contains(k) || k == key)) {
      throw const FormatException('brain rename: unknown column');
    }
    await _db.customUpdate(
      'UPDATE $table SET $key = ?'
      '${set.keys.map((c) => ', $c = ?').join()} WHERE $key = ?',
      variables: [
        Variable<String>(to),
        for (final v in set.values) _v(v),
        Variable<String>(from),
      ],
      updates: {_table(table)},
    );
  }

  /// Erasure of everything (whole-account erasure, local reset).
  Future<void> deleteAll() async {
    for (final t in ['edges', 'vectors', 'cells']) {
      await _db.customUpdate(
        'DELETE FROM $t',
        updates: {_table(t)},
        updateKind: UpdateKind.delete,
      );
    }
  }

  TableInfo<Table, dynamic> _table(String name) =>
      _db.allTables.firstWhere((t) => t.actualTableName == name);
}

/// The gate's executor of brain targets `<table>/<physical id>`; any other
/// target goes to the next executor of the chain.
/// The brain database is not open (not yet bound at start, or closed while
/// a write ran). An [Exception], not an Error: the gate then fails the write
/// cleanly (nothing half written) and Recovery leaves the row for the next
/// run instead of skipping it.
final class BrainRowsClosed implements Exception {
  const BrainRowsClosed();
  @override
  String toString() => 'brain database is not open';
}

class BrainRowsExecutor implements StoreExecutor {
  BrainRowsExecutor({
    required StoreExecutor others,
    BrainRows? Function()? rows,
  }) : _others = others,
       _rows = rows ?? (() => BrainRows.bound);

  final StoreExecutor _others;

  /// The next executor of the gate's chain (read by its composition test).
  StoreExecutor get others => _others;

  final BrainRows? Function() _rows;

  static String target(String table, String id) => '$table/$id';

  static (String, String)? route(StoreKind store, String target) {
    if (store != StoreKind.brain) return null;
    final i = target.indexOf('/');
    if (i <= 0 || i == target.length - 1) return null;
    final table = target.substring(0, i);
    if (!BrainRows.tables.containsKey(table)) return null;
    return (table, target.substring(i + 1));
  }

  /// Not open: an Error, so Recovery leaves the row for the next start.
  BrainRows _open() => _rows() ?? (throw const BrainRowsClosed());

  @override
  Future<Map<String, Object?>?> read(StoreKind store, String target) {
    final r = route(store, target);
    if (r == null) return _others.read(store, target);
    return _open().row(r.$1, r.$2);
  }

  @override
  Future<void> write(
    StoreKind store,
    String target,
    Map<String, Object?> payload,
  ) {
    final r = route(store, target);
    if (r == null) return _others.write(store, target, payload);
    final key = r.$1 == 'vectors' ? 'cell_id' : 'id';
    if (payload[key] != r.$2) {
      throw const FormatException('brain row key differs from its target');
    }
    return _open().put(r.$1, payload, replace: true);
  }

  @override
  Future<void> delete(StoreKind store, String target) {
    final r = route(store, target);
    if (r == null) return _others.delete(store, target);
    return _open().deleteIn(r.$1, r.$1 == 'vectors' ? 'cell_id' : 'id', [r.$2]);
  }

  @override
  Future<void> putJournal(JournalEntry entry) => _others.putJournal(entry);
  @override
  Future<JournalEntry?> getJournal(String journalId) =>
      _others.getJournal(journalId);
  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus status) =>
      _others.journalByStatus(status);
  @override
  Future<bool> isStepDone(String idempotencyKey, int stepNo) =>
      _others.isStepDone(idempotencyKey, stepNo);
  @override
  Future<void> markStepDone(String idempotencyKey, int stepNo) =>
      _others.markStepDone(idempotencyKey, stepNo);
}

/// One brain row to write through the gate: [values] are the columns the
/// writer owns; columns it does not name keep their stored value.
class BrainRowWrite {
  const BrainRowWrite(this.table, this.id, this.values);
  final String table;
  final String id;
  final Map<String, Object?> values;
}

/// Brain writes of one record of one owner under one journal row.
abstract final class BrainGateWrites {
  /// True when a write into [db] can go through the gate now.
  static bool ready(GeneratedDatabase db) =>
      TrackerEntryGateWriter.executor != null &&
      JournaledWriters.current != null &&
      (BrainRows.bound?.isOn(db) ?? false);

  /// Upserts [rows] as ONE journaled plan of record [recordId] (the logical
  /// id) of [ownerRef]. Each row is merged with the stored one first (inside
  /// the same lease of the caller), so the step writes the whole row and an
  /// undo or a rollback puts back exactly the row before. Throws when the
  /// gate refused or failed; nothing is written the old way here.
  static Future<WriteResult> upsert(
    GeneratedDatabase db, {
    required String kind,
    required String recordId,
    required String ownerRef,
    required List<BrainRowWrite> rows,
    WriteSource source = WriteSource.ui,
    String? idempotencyKey,
    DateTime Function()? clock,
  }) async {
    final ex = TrackerEntryGateWriter.executor!;
    final store = BrainRows(db);
    final steps = <WriteStep>[];
    for (final r in rows) {
      final saved = await store.row(r.table, r.id);
      final full = <String, Object?>{
        for (final c in BrainRows.tables[r.table]!) c: saved?[c],
        ...r.values,
      };
      steps.add(
        WriteStep(
          stepNo: steps.length,
          store: StoreKind.brain,
          op: saved == null ? WriteOp.create : WriteOp.update,
          target: BrainRowsExecutor.target(r.table, r.id),
          payload: full,
        ),
      );
    }
    final now = (clock ?? DateTime.now)();
    final res = await GateWrites.steps(
      StepsWriteRequest(
        kind: kind,
        op: steps.every((s) => s.op == WriteOp.create)
            ? WriteOp.create
            : WriteOp.update,
        recordId: recordId,
        ownerRef: ownerRef,
        source: source,
        occurredAt: now.millisecondsSinceEpoch,
        idempotencyKey: idempotencyKey ?? _key(kind, recordId, now),
        steps: steps,
      ),
      ex,
      clock: clock,
    );
    if (!res.ok) {
      throw StateError('brain write ${res.status.name} (${res.error})');
    }
    return res;
  }

  /// Deletes the cells [ids] (the forms of ONE record) with their vectors and
  /// relations as ONE journaled plan of [recordId], so an undo puts back
  /// every row. Null when none of them is stored.
  static Future<WriteResult?> deleteCells(
    GeneratedDatabase db, {
    required String kind,
    required String recordId,
    required String ownerRef,
    required List<String> ids,
    required List<String> edgeIds,
    required String idempotencyKey,
    WriteSource source = WriteSource.ui,
  }) async {
    final store = BrainRows(db);
    final rows = [
      for (final id in edgeIds) ('edges', id),
      for (final id in ids) ...[('vectors', id), ('cells', id)],
    ];
    final steps = <WriteStep>[];
    for (final (table, id) in rows) {
      if (await store.row(table, id) == null) continue;
      steps.add(
        WriteStep(
          stepNo: steps.length,
          store: StoreKind.brain,
          op: WriteOp.delete,
          target: BrainRowsExecutor.target(table, id),
          payload: const {},
        ),
      );
    }
    if (steps.isEmpty) return null;
    return GateWrites.steps(
      StepsWriteRequest(
        kind: kind,
        op: WriteOp.delete,
        recordId: recordId,
        ownerRef: ownerRef,
        source: source,
        occurredAt: DateTime.now().millisecondsSinceEpoch,
        idempotencyKey: idempotencyKey,
        steps: steps,
      ),
      TrackerEntryGateWriter.executor!,
    );
  }

  static const _uuid = Uuid();
  static String _key(String kind, String id, DateTime now) =>
      '$kind:${_uuid.v4()}';
}

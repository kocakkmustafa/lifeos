/// L2-229 — the rows of an old table kept as records of the record store,
/// and the mark that says which store holds them.
///
/// Whoever reads or writes the rows of a family
/// ([SingleStoreFamily]) asks [SingleStoreMarks.isOn] for the owner first:
/// off (no mark: every build that never handed the owner over) = the old
/// table, exactly as before; on = [SingleStoreRows], and the old table is
/// not written any more. The mark decides, never the build switch: a build
/// without the switch still finds what an owner wrote after the handover.
///
/// A row looks the same to its screens in both stores: the same data class
/// with the same id. The id a screen, a story or the journal knows (the row
/// id) is the tail of the record's source ref; the record's own id is a uuid
/// and equals the row id whenever that is one.
///
/// A row of a child table ([OwnedRows.children]) has no owner of its own: it
/// belongs to the owner of its parent row. Its record names that owner, and
/// is only written while the owner has a record of the parent.
library;

import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/earlier_guest.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart'
    show legacyDriftEntry;
import 'package:lifeos/domain/migration/legacy_copy_codec.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart'
    show legacyHiveKeyRef;
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/migration/legacy_record_convert.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';

/// Which owners were handed over, per family. Rows of `legacy_copy_runs`
/// (run id and store below): only added, the newest one is the state.
abstract final class SingleStoreMarks {
  static const runId = EarlierGuest.runId;

  /// `store` of the marks of [family]; null = the check of the whole old
  /// store (L2-047), by which no screen reads.
  static String storeOf(SingleStoreFamily? family) =>
      EarlierGuest.storeOf(family);

  /// Begins the reason of a guest's mark made while the phone had no account:
  /// what this guest writes is what rows without a named owner were before,
  /// the first account's (`LegacyHandover.takeGuestRecords`).
  static const beforeFirstAccount = EarlierGuest.mark;

  /// True when the newest mark hands [owner]'s rows of [family] over. The
  /// mark of a guest from before the first account is no later guest's: as
  /// soon as the phone has an account the guest's rows are those of the old
  /// table again, whether or not the records have moved ([EarlierGuest]).
  static Future<bool> isOn(
    GeneratedDatabase db,
    String owner,
    SingleStoreFamily family,
  ) async {
    final reason = await reasonOf(db, owner, family);
    if (reason == null) return false;
    if (owner != FinanceOwnerRefs.guest ||
        !reason.startsWith(beforeFirstAccount)) {
      return true;
    }
    // Not readable: neither store is a safe answer, for a read or a write.
    return !(EarlierGuest.phoneHasAccount ??
        (throw const SingleStoreRefused('whose the phone is cannot be read')));
  }

  /// The reason of the newest mark of [owner] when it hands [family] over,
  /// else null.
  static Future<String?> reasonOf(
    GeneratedDatabase db,
    String owner,
    SingleStoreFamily family,
  ) async {
    final rows = await db
        .customSelect(
          'SELECT name, last_key FROM legacy_copy_runs WHERE run_id = ? AND store = ? '
          'AND owner_ref = ? ORDER BY rowid DESC LIMIT 1',
          variables: [
            Variable.withString(runId),
            Variable.withString(storeOf(family)),
            Variable.withString(owner),
          ],
        )
        .get();
    return rows.isEmpty || rows.single.read<String>('name') != 'on'
        ? null
        : rows.single.read<String?>('last_key') ?? '';
  }
}

/// A row the record store cannot hold without loss: nothing was written.
final class SingleStoreRefused implements Exception {
  const SingleStoreRefused(this.reason);

  /// One line, names no value of the person.
  final String reason;
  @override
  String toString() => 'SingleStoreRefused($reason)';
}

/// The rows of one table of a [SingleStoreFamily] as records.
class SingleStoreRows<T extends Table, D> {
  SingleStoreRows(this._db, this._table, {int Function()? nowMs})
    : _nowMs = nowMs ?? (() => DateTime.now().toUtc().millisecondsSinceEpoch),
      _entry = legacyDriftEntry(_table.actualTableName)!,
      form = recordFormOfTable(_table.actualTableName)!,
      family = SingleStoreFamily.ofTable(_table.actualTableName);

  final AppDatabase _db;
  final TableInfo<T, D> _table;
  final int Function() _nowMs;
  final LegacyKindEntry _entry;
  final RecordForm form;

  /// Null: the screens of this table still read the table.
  final SingleStoreFamily? family;

  static const _uuid = Uuid();

  /// Finds the records of one day among many of a form. Made with the first
  /// handover that needs it: a phone without one keeps its file as it is.
  static const dayIndex =
      'CREATE INDEX IF NOT EXISTS idx_records_owner_form_day '
      'ON records (owner_ref, form, local_day)';

  String get _name => _table.actualTableName;

  /// Whether [owner]'s rows are records now.
  Future<bool> holds(String owner) async {
    final f = family;
    return f != null && await SingleStoreMarks.isOn(_db, owner, f);
  }

  SimpleSelectStatement<$RecordsTable, RecordRow> _of(String owner) =>
      _db.select(_db.records)
        ..where((r) => r.ownerRef.equals(owner) & r.form.equals(form.form));

  /// The sources a record of the row [rowId] of [table] can name.
  static List<String> sourceRefsOf(String table, String rowId) => [
    legacyDriftSourceRef(table, rowId),
    'new/$rowId',
    if (kLegacyBoxOfTable[table] case final box?)
      '$box${legacyHiveKeyRef(rowId)}',
  ];

  /// The sources of every row of [table] whose id begins with [prefix], each
  /// as a range `from <= ref < to` of the key owner and source. [prefix] is
  /// plain text that JSON writes as it is.
  static List<(String, String)> _sourceRangesOf(String table, String prefix) {
    final whole = legacyDriftSourceRef(table, prefix);
    return [
      for (final from in [
        whole.substring(0, whole.length - 2),
        'new/$prefix',
        if (kLegacyBoxOfTable[table] case final box?) '${box}s:$prefix',
      ])
        (from, '$from\u{10FFFF}'),
    ];
  }

  Future<RecordRow?> _record(String owner, String rowId) =>
      (_of(owner)..where((r) => r.sourceRef.isIn(sourceRefsOf(_name, rowId))))
          .getSingleOrNull();

  /// Whether someone else than [owner] has a record of the row [rowId].
  Future<bool> othersHold(String owner, String rowId) async {
    final rows =
        await (_db.select(_db.records)..where(
              (r) =>
                  CustomExpression<bool>(
                    'NOT ${OwnedRows.recordsShownTo(owner)}',
                  ) &
                  r.form.equals(form.form) &
                  r.sourceRef.isIn(sourceRefsOf(_name, rowId)),
            ))
            .get();
    return rows.any((r) => !_empty(r));
  }

  /// Whether [owner] has a record of the parent that [values] name, deleted
  /// or not; true for a table without a parent.
  Future<bool> _parentIsOf(String owner, Map<String, Object?> values) async {
    final child = OwnedRows.children[_name];
    if (child == null) return true;
    final id = values[child.key];
    if (id is! String) return false;
    final rows =
        await (_db.select(_db.records)..where(
              (r) =>
                  r.ownerRef.equals(owner) &
                  r.form.equals(recordFormOfTable(child.parent)!.form) &
                  r.sourceRef.isIn(sourceRefsOf(child.parent, id)),
            ))
            .get();
    return rows.any((r) => !_empty(r));
  }

  /// A record whose creation was undone: only its id is left.
  static bool _empty(RecordRow r) => r.deleted && r.payload == '{}';

  /// The rows of [owner] that are not deleted, by the text of the column
  /// [by], else in the order they were made; equal ones in stored order.
  /// With [thenByMade] equal ones in the order they were made, the same way.
  /// Of a child table with [of] only those of that parent row; with [day]
  /// only those of that day; deleted ones too with [deletedToo].
  Future<List<D>> active(
    String owner, {
    String? by,
    bool descending = false,
    bool thenByMade = false,
    String? of,
    String? day,
    bool deletedToo = false,
  }) async {
    final query = _of(owner)
      ..orderBy([
        (r) => OrderingTerm(
          expression: by == null ? r.recordedAt : _field(r, by),
          mode: descending ? OrderingMode.desc : OrderingMode.asc,
        ),
        if (thenByMade)
          (r) => OrderingTerm(
            expression: r.recordedAt,
            mode: descending ? OrderingMode.desc : OrderingMode.asc,
          ),
        (r) => OrderingTerm(expression: r.rowId),
      ]);
    if (!deletedToo) query.where((r) => r.deleted.not());
    if (day != null) query.where((r) => r.localDay.equals(day));
    if (of != null) {
      final key = OwnedRows.children[_name]!.key;
      query.where((r) => _field<String>(r, key).equals(of));
    }
    return [
      for (final r in await query.get())
        if (!_empty(r)) await _table.map(_rowOf(r)),
    ];
  }

  /// The rows of [owner] with the payload fields no column carries, in the
  /// order the records were written: only days [from] to [to] (both with),
  /// only ids that begin with [idPrefix], only what [where] accepts; deleted
  /// ones too with [deletedToo].
  Future<List<(D, Map<String, Object?>)>> whole(
    String owner, {
    String? from,
    String? to,
    String? idPrefix,
    Expression<bool> Function($RecordsTable r)? where,
    bool deletedToo = false,
  }) async {
    final query = _of(owner)
      ..orderBy([(r) => OrderingTerm(expression: r.rowId)]);
    if (!deletedToo) query.where((r) => r.deleted.not());
    if (from != null) query.where((r) => r.localDay.isBiggerOrEqualValue(from));
    if (to != null) query.where((r) => r.localDay.isSmallerOrEqualValue(to));
    if (where != null) query.where(where);
    if (idPrefix != null) {
      query.where(
        (r) => Expression.or([
          for (final (a, b) in _sourceRangesOf(_name, idPrefix))
            r.sourceRef.isBiggerOrEqualValue(a) &
                r.sourceRef.isSmallerThanValue(b),
        ]),
      );
    }
    return [
      for (final r in await query.get())
        if (!_empty(r)) (await _table.map(_rowOf(r)), _beside(r)),
    ];
  }

  /// What the record [r] holds beside the columns.
  Map<String, Object?> _beside(RecordRow r) => {
    for (final f in (jsonDecode(r.payload) as Map).entries)
      if (!_carried.contains(f.key)) '${f.key}': f.value,
  };

  /// The row [rowId] of [owner], deleted or not, with the payload fields no
  /// column carries.
  Future<(D, Map<String, Object?>)?> wholeById(
    String owner,
    String rowId,
  ) async {
    final r = await _record(owner, rowId);
    return r == null || _empty(r)
        ? null
        : (await _table.map(_rowOf(r)), _beside(r));
  }

  /// The place in the record that carries the table's [column].
  Expression<V> _field<V extends Object>($RecordsTable r, String column) {
    final target = _entry.carries.entries
        .firstWhere((c) => legacyColumnOf(c.key) == column)
        .value;
    return target == 'localDay'
        ? r.localDay as Expression<V>
        : CustomExpression<V>("json_extract(payload, '\$.$target')");
  }

  /// The columns of every row of [owner], deleted ones too, as the table
  /// would hold them.
  Future<List<Map<String, Object?>>> rawRows(String owner) async => [
    for (final r in await (_of(
      owner,
    )..orderBy([(r) => OrderingTerm(expression: r.rowId)])).get())
      if (!_empty(r)) _rowOf(r),
  ];

  /// Why no record of [owner] can hold [row]; null = one can.
  String? refusalOf(String owner, Insertable<D> row) => legacyRecordOf(
    _entry,
    owner,
    _whole(row),
    nowMs: _nowMs(),
    idOf: _uuid.v4,
  ).held;

  /// Keeps [row], which no record can hold ([refusalOf]), in the old store
  /// of [owner], unchanged: in its table beside its parent's old row, or in
  /// the protected area when the parent was never there. No screen reads it
  /// there; [leftBehind] does.
  Future<void> keepAside(String owner, Insertable<D> row) async {
    final values = _whole(row);
    if (!await _parentIsOf(owner, values)) {
      throw const SingleStoreRefused('its parent is no record of the owner');
    }
    final child = OwnedRows.children[_name];
    if (child != null) {
      final parent = await _db
          .customSelect(
            'SELECT 1 FROM "${child.parent}" WHERE "id" = ? AND '
            '${OwnedRows.condition(child.parent, OwnedRows.scopeOf(owner))}',
            variables: [Variable.withString(values[child.key]! as String)],
          )
          .get();
      if (parent.isEmpty) {
        await _db
            .into(_db.legacyHolds)
            .insert(
              LegacyHoldsCompanion.insert(
                id: _uuid.v4(),
                ownerRef: Value(owner),
                sourceRef:
                    '${EarlierGuest.keptPrefix(_name)}'
                    '${legacyEncode([values['id']])}',
                legacyStore: 'import',
                legacyName: _name,
                reason: 'no record can hold it',
                payload: legacyEncode(values),
                heldAt: _nowMs(),
              ),
            );
        return;
      }
    }
    await _db.into(_table).insert(row);
  }

  /// The rows of [owner] no record holds ([keepAside]), as the table holds
  /// them. One whose parent is deleted counts as deleted with it.
  /// A row without a named owner is only meant where the screens show it.
  Future<List<Map<String, Object?>>> leftBehind(String owner) async {
    final scope = OwnedRows.scopeOf(owner);
    final named = family?.showsUnnamed ?? false
        ? ''
        : ' AND "${OwnedRows.column}" <> \'\'';
    final recorded = {
      for (final r
          in await _db
              .customSelect(
                'SELECT source_ref FROM records WHERE owner_ref = ? '
                'AND form = ?',
                variables: [
                  Variable.withString(owner),
                  Variable.withString(form.form),
                ],
              )
              .get())
        rowIdOfSource(_name, r.read<String>('source_ref')),
    };
    final prefix = EarlierGuest.keptPrefix(_name);
    final left = [
      for (final r
          in await _db
              .customSelect(
                'SELECT * FROM "$_name" WHERE '
                '${OwnedRows.condition(_name, scope)}$named ORDER BY rowid',
              )
              .get())
        if (!recorded.contains(r.data['id'])) {...r.data},
      for (final r
          in await _db
              .customSelect(
                'SELECT payload FROM legacy_holds WHERE owner_ref = ? '
                'AND substr(source_ref, 1, ?) = ? ORDER BY rowid',
                variables: [
                  Variable.withString(owner),
                  Variable.withInt(prefix.length),
                  Variable.withString(prefix),
                ],
              )
              .get())
        Map<String, Object?>.from(
          legacyDecode(r.read<String>('payload'))! as Map,
        ),
    ];
    final child = OwnedRows.children[_name];
    if (child == null || left.isEmpty) return left;
    for (final row in left) {
      if (row['deleted_at'] != null) continue;
      final gone =
          await (_db.select(_db.records)..where(
                (r) =>
                    r.ownerRef.equals(owner) &
                    r.deleted &
                    r.form.equals(recordFormOfTable(child.parent)!.form) &
                    r.sourceRef.isIn(
                      sourceRefsOf(child.parent, '${row[child.key]}'),
                    ),
              ))
              .getSingleOrNull();
      if (gone != null) {
        row['deleted_at'] = (gone.deletedAt ?? gone.recordedAt) ~/ 1000;
      }
    }
    return left;
  }

  /// The row [rowId] of [owner], deleted or not.
  Future<D?> byId(String owner, String rowId) async {
    final r = await _record(owner, rowId);
    return r == null || _empty(r) ? null : await _table.map(_rowOf(r));
  }

  /// Adds [row] as [owner]'s new record. Columns [row] leaves out take the
  /// table's own defaults. [beside]: payload fields no column carries.
  Future<void> insert(
    String owner,
    Insertable<D> row, {
    Map<String, Object?> beside = const {},
  }) => _write(owner, _whole(row), was: null, create: true, beside: beside);

  /// Writes [row] over [owner]'s row of the same id, deleted or not; adds it
  /// when there is none. Columns [row] leaves out take the table's defaults.
  /// [beside]: payload fields no column carries; null takes one away, one
  /// that is not named stays.
  Future<void> replace(
    String owner,
    Insertable<D> row, {
    Map<String, Object?> beside = const {},
  }) async {
    final values = _whole(row);
    final id = values['id'];
    final r = id is String ? await _record(owner, id) : null;
    final stands = r != null && !_empty(r);
    await _write(
      owner,
      values,
      was: stands ? r : null,
      create: !stands,
      beside: beside,
    );
  }

  Map<String, Object?> _whole(Insertable<D> row) {
    final given = _values(row);
    return {
      for (final c in _table.$columns)
        c.name: given.containsKey(c.name) ? given[c.name] : _defaultOf(c),
    };
  }

  /// Writes the columns [change] names over [owner]'s row [rowId]; a deleted
  /// row only with [deletedToo], and only when [when] accepts the row. False:
  /// there is no such row, nothing was written.
  Future<bool> update(
    String owner,
    String rowId,
    Insertable<D> change, {
    bool deletedToo = false,
    bool Function(D row)? when,
  }) async {
    final r = await _record(owner, rowId);
    if (r == null || _empty(r) || (r.deleted && !deletedToo)) return false;
    final old = _rowOf(r);
    if (when != null && !when(await _table.map(old))) return false;
    await _write(owner, {...old, ..._values(change)}, was: r);
    return true;
  }

  /// Puts the row [rowId] back as [state]; null = it was never made. For the
  /// gate's undo. The record keeps its id and gets a new revision, so a
  /// change is never mistaken for an older one; of an undone creation only
  /// the id stays, without a word of it.
  Future<void> put(String owner, String rowId, Insertable<D>? state) async {
    final r = await _record(owner, rowId);
    if (state != null) {
      await _write(owner, _values(state, absentIsNull: true), was: r);
      return;
    }
    if (r == null) return;
    final now = _stamp(r);
    await _replace(
      r,
      RecordsCompanion(
        payload: const Value('{}'),
        naturalKey: const Value(null),
        deleted: const Value(true),
        deletedAt: Value(now),
        updatedAt: Value(now),
        revision: Value(r.revision + 1),
      ),
    );
  }

  /// The time of a change to [r]: later than the one before, also when the
  /// clock went back.
  int _stamp(RecordRow? r) => math.max(_nowMs(), (r?.updatedAt ?? -1) + 1);

  Future<void> _replace(RecordRow r, RecordsCompanion to) async {
    final n =
        await (_db.update(_db.records)..where(
              (x) =>
                  x.ownerRef.equals(r.ownerRef) &
                  x.id.equals(r.id) &
                  x.revision.equals(r.revision),
            ))
            .write(to);
    if (n != 1) throw const SingleStoreRefused('changed meanwhile');
  }

  Future<void> _write(
    String owner,
    Map<String, Object?> values, {
    required RecordRow? was,
    bool create = false,
    Map<String, Object?> beside = const {},
  }) async {
    final rowId = values['id'];
    if (rowId is! String || rowId.isEmpty) {
      throw const SingleStoreRefused('no id');
    }
    if (!await _parentIsOf(owner, values)) {
      throw const SingleStoreRefused('its parent is no record of the owner');
    }
    var old = was;
    if (create) {
      old = await _record(owner, rowId);
      if (old != null && !_empty(old)) {
        throw const SingleStoreRefused('the id is taken');
      }
    }
    final now = _stamp(old);
    final created = values['created_at'];
    final made = legacyRecordOf(
      _entry,
      owner,
      values,
      // The record's own time is never "in the future" of its writer: the
      // clock may have been set back since it was made.
      nowMs: created is int ? math.max(now, created * 1000) : now,
      idOf: () => old?.id ?? _uuid.v4(),
    );
    final record = made.record;
    if (record == null) throw SingleStoreRefused(made.held!);
    final payload = {
      // Fields this version does not know stay with the record.
      if (old != null) ..._beside(old),
      ...beside,
      ...record.payload,
    }..removeWhere((k, v) => v == null && beside.containsKey(k));
    final key = naturalKeyOf(
      form,
      localDay: record.localDay,
      payload: record.payload,
    );
    final to = RecordsCompanion(
      kind: Value(record.kind),
      kindVersion: Value(record.kindVersion),
      occurredAt: Value(record.occurredAt),
      recordedAt: Value(record.recordedAt),
      localDay: Value(record.localDay),
      deleted: Value(record.deletedAt != null),
      deletedAt: Value(record.deletedAt),
      payload: Value(jsonEncode(payload)),
      form: Value(form.form),
      naturalKey: Value(key),
      updatedAt: Value(now),
    );
    if (old != null) {
      await _replace(old, to.copyWith(revision: Value(old.revision + 1)));
      return;
    }
    await _db
        .into(_db.records)
        .insert(
          to.copyWith(
            id: Value(record.id),
            ownerRef: Value(owner),
            sourceRef: Value('new/$rowId'),
            utcOffsetMinutes: Value(record.utcOffsetMinutes),
            source: Value(RegistrySource.userStated.name),
          ),
        );
  }

  Set<String> get _carried => {..._entry.carries.values, ..._entry.sets.keys};

  /// The columns of the row a record stands for, as the table holds them.
  Map<String, Object?> _rowOf(RecordRow r) {
    final payload = Map<String, Object?>.from(jsonDecode(r.payload) as Map);
    final updated = payload['updatedAt'];
    return {
      for (final MapEntry(key: old, value: target) in _entry.carries.entries)
        legacyColumnOf(old): switch (target) {
          'id' =>
            rowIdOfSource(_name, r.sourceRef) ??
                (throw FormatException('not a source of $_name')),
          'ownerRef' => r.ownerRef,
          'localDay' => r.localDay,
          'recordedAt' => r.recordedAt ~/ 1000,
          'updatedAt' => updated is int ? updated ~/ 1000 : null,
          'deletedAt' =>
            r.deleted
                ? (r.deletedAt ?? r.updatedAt ?? r.recordedAt) ~/ 1000
                : null,
          _ => switch (payload[target]) {
            final bool b => b ? 1 : 0,
            final v => v,
          },
        },
    };
  }

  /// The columns [row] sets, as the database holds them.
  Map<String, Object?> _values(Insertable<D> row, {bool absentIsNull = false}) {
    final out = <String, Object?>{
      if (absentIsNull)
        for (final c in _table.$columns) c.name: null,
    };
    for (final MapEntry(key: name, value: e) in row.toColumns(false).entries) {
      out[name] = _plain(e, name);
    }
    return out;
  }

  Object? _plain(Expression<Object> e, String column) => switch (e) {
    Variable(:final value) => _db.typeMapping.mapToSqlVariable(value),
    Constant(:final value) => _db.typeMapping.mapToSqlVariable(value),
    _ => throw SingleStoreRefused('$column is not a plain value'),
  };

  Object? _defaultOf(GeneratedColumn<Object> c) {
    final client = c.clientDefault;
    if (client != null) return _db.typeMapping.mapToSqlVariable(client());
    final d = c.defaultValue;
    return d == null ? null : _plain(d, c.name);
  }
}

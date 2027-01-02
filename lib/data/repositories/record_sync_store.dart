/// L2-132: the rows behind the sync of records. It reads and writes the lines
/// of `record_sync` and puts a state into the row of `records` that stands for
/// it; what a state becomes is decided in `record_sync_session.dart`.
///
/// Everything here runs inside the transaction of its caller.
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:lifeos/core/sync/record_sync_switch.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';
import 'package:uuid/uuid.dart';

/// One version of a row of the server: its number, and the number of the change
/// that stored it.
typedef ServerVersion = ({int revision, int? change});

/// What the sync holds of one record while a transaction runs.
final class RecordSlot {
  RecordSlot(this.id);

  final String id;

  /// What this phone holds; null: nothing is known of the id.
  RecordState? local;
  RecordState? base;
  List<RecordState> sent = [];
  bool unsent = false;
  int? serverRevision;
  int? serverFormat;

  /// The server's number of the last change of its row.
  int? serverChange;

  /// When the row of this phone was last written.
  int? writtenAt;
  String? form;
  int meet = 0;
  String? waitReason;
  int waitTries = 0;
  int nextTryAt = 0;

  /// The row says what [local] says.
  bool seen = true;

  /// The row of `records`, as it was read.
  RecordRow? row;

  /// The row has to be written from [local].
  bool rowChanged = false;

  /// Its form takes no part now: nothing of it is read, written or sent.
  bool resting = false;

  /// Erased for good on this phone.
  bool erased = false;

  /// Something here has to be written.
  bool touched = false;

  void waitsNoMore() {
    waitReason = null;
    waitTries = nextTryAt = 0;
  }
}

/// A state as JSON text, whole: with what stays on this phone.
abstract final class RecordStateText {
  static String write(RecordState state) => jsonEncode(toMap(state));

  static Map<String, Object?> toMap(RecordState state) => switch (state) {
    final RecordVersion v => {'living': v.toMap()},
    final DeletedRecord d => {
      'deleted': {
        'id': d.id,
        'deletedAt': d.deletedAt,
        'deviceId': d.deviceId,
        'sourceRef': ?d.sourceRef,
        if (d.gone.isNotEmpty) 'gone': RecordVersion.inOrder(d.gone),
        if (d.over.isNotEmpty) 'over': RecordVersion.inOrder(d.over),
        'mergedInto': ?d.mergedInto,
        if (d.unknown.isNotEmpty) 'unknown': d.unknown,
        if (d.localFields.isNotEmpty) 'localFields': d.localFields,
      },
    },
    ErasedRecord() => const {},
  };

  /// Null: nothing was written yet. Throws a [FormatException] for what this
  /// app did not write.
  static RecordState? read(String id, String text) =>
      text.isEmpty ? null : fromMap(id, jsonDecode(text));

  static RecordState fromMap(String id, Object? map) {
    switch (map) {
      case {'living': final Map<String, Object?> v}:
        return RecordVersion.fromMap(v);
      case {'deleted': final Map<String, Object?> d}:
        return DeletedRecord(
          id: d['id']! as String,
          deletedAt: d['deletedAt']! as int,
          deviceId: d['deviceId']! as String,
          sourceRef: d['sourceRef'] as String?,
          gone: RecordVersion.writingsFrom(d['gone']),
          over: RecordVersion.writingsFrom(d['over']),
          mergedInto: d['mergedInto'] as String?,
          unknown: d['unknown'] as Map<String, Object?>? ?? const {},
          localFields: d['localFields'] as Map<String, Object?>? ?? const {},
        );
      case final Map m when m.isEmpty:
        return ErasedRecord(id);
    }
    throw const FormatException('record sync state');
  }

  static String writeAll(List<RecordState> states) =>
      jsonEncode([for (final s in states) toMap(s)]);

  static List<RecordState> readAll(String id, String? text) => [
    if (text != null)
      for (final m in jsonDecode(text) as List) fromMap(id, m),
  ];
}

final class RecordSyncStore {
  RecordSyncStore(this.db, this.owner);

  final AppDatabase db;
  final String owner;

  static const _uuid = Uuid();

  /// The forms of the owner that take part: of a released family once its
  /// screens read the records, and the tasks, which always were records.
  Future<Set<String>> takingPart() async => {
    ...RecordSyncSwitch.alwaysRecords,
    for (final family in RecordSyncSwitch.families)
      if (await SingleStoreMarks.isOn(db, owner, family)) ...family.forms,
  };

  // -------------------------------------------------------------------------
  // The place of the account.

  Future<RecordSyncPlace?> place() => (db.select(
    db.recordSyncPlaces,
  )..where((p) => p.ownerRef.equals(owner))).getSingleOrNull();

  /// The place of this account on [phone]. The first time every record that is
  /// here already gets a line; a database that came from another phone gets a
  /// name of its own.
  Future<RecordSyncPlace> openPlace(String phone) async {
    final was = await place();
    if (was?.phone == phone) return was!;
    await db
        .into(db.recordSyncPlaces)
        .insertOnConflictUpdate(
          RecordSyncPlacesCompanion.insert(
            ownerRef: owner,
            deviceId: _uuid.v4(),
            phone: phone,
          ),
        );
    if (was == null) {
      await db.customUpdate(
        'INSERT INTO record_sync (owner_ref, id, state, seen, unsent, form) '
        "SELECT owner_ref, id, '', 0, 0, form FROM records r "
        'WHERE owner_ref = ? AND NOT EXISTS (SELECT 1 FROM record_sync s '
        'WHERE s.owner_ref = r.owner_ref AND s.id = r.id)',
        variables: [Variable.withString(owner)],
        updates: {db.recordSync},
      );
    }
    return (await place())!;
  }

  /// This phone was set back: it writes under a new name from now on.
  Future<void> newName() =>
      _setPlace(RecordSyncPlacesCompanion(deviceId: Value(_uuid.v4())));

  Future<void> setPlace({
    int? readUpTo,
    int? allReadAt,
    int? ranAt,
    int? newer,
    String? forms,
  }) => _setPlace(
    RecordSyncPlacesCompanion(
      readUpTo: Value.absentIfNull(readUpTo),
      allReadAt: Value.absentIfNull(allReadAt),
      ranAt: Value.absentIfNull(ranAt),
      newer: Value.absentIfNull(newer),
      forms: Value.absentIfNull(forms),
    ),
  );

  Future<void> _setPlace(RecordSyncPlacesCompanion to) => (db.update(
    db.recordSyncPlaces,
  )..where((p) => p.ownerRef.equals(owner))).write(to);

  // -------------------------------------------------------------------------
  // Lines.

  Future<RecordSlot> load(String id) async {
    final slot = RecordSlot(id);
    final line =
        await (db.select(db.recordSync)
              ..where((r) => r.ownerRef.equals(owner) & r.id.equals(id)))
            .getSingleOrNull();
    if (line != null) {
      slot
        ..local = RecordStateText.read(id, line.state)
        ..base = line.base == null ? null : RecordStateText.read(id, line.base!)
        ..sent = RecordStateText.readAll(id, line.sent)
        ..unsent = line.unsent
        ..serverRevision = line.serverRevision
        ..serverFormat = line.serverFormat
        ..serverChange = line.serverChange
        ..writtenAt = line.writtenAt
        ..form = line.form
        ..meet = line.meet
        ..waitReason = line.waitReason
        ..waitTries = line.waitTries
        ..nextTryAt = line.nextTryAt
        ..seen = line.seen;
    }
    if (line == null || !line.seen || line.meet > 0) {
      slot.row = await rowOf(id);
      if (line == null) slot.seen = slot.row == null;
    }
    return slot;
  }

  Future<RecordRow?> rowOf(String id) =>
      (db.select(db.records)
            ..where((r) => r.ownerRef.equals(owner) & r.id.equals(id)))
          .getSingleOrNull();

  /// Writes the line of [slot] with the names by which it is found.
  Future<void> save(RecordSlot slot) async {
    final state = slot.local;
    if (slot.erased && !slot.unsent || state == null) return forget(slot.id);
    final living = state is RecordVersion ? state : null;
    await db
        .into(db.recordSync)
        .insertOnConflictUpdate(
          RecordSyncCompanion.insert(
            ownerRef: owner,
            id: slot.id,
            state: RecordStateText.write(state),
            seen: slot.seen,
            unsent: slot.unsent,
            base: Value(
              slot.base == null ? null : RecordStateText.write(slot.base!),
            ),
            sent: Value(
              slot.sent.isEmpty ? null : RecordStateText.writeAll(slot.sent),
            ),
            serverRevision: Value(slot.serverRevision),
            serverFormat: Value(slot.serverFormat),
            serverChange: Value(slot.serverChange),
            form: Value(living?.form ?? slot.form),
            sourceRef: Value(oldSourceOf(state)),
            naturalKey: Value(living?.naturalKey),
            mergedInto: Value(state is DeletedRecord ? state.mergedInto : null),
            meet: Value(slot.meet),
            open: Value(living != null && living.open.isNotEmpty),
            waitReason: Value(slot.waitReason),
            waitTries: Value(slot.waitTries),
            nextTryAt: Value(slot.nextTryAt),
          ),
        );
    final names = switch (state) {
      final RecordVersion v => writingsOf(v),
      _ => state.gone,
    };
    await _deleteNames(slot.id);
    await db.batch((b) {
      b.insertAll(db.recordSyncNames, [
        for (final e in names.entries)
          RecordSyncNamesCompanion.insert(
            ownerRef: owner,
            name: e.key,
            id: slot.id,
            number: e.value,
            gone: living == null,
          ),
      ]);
    });
  }

  /// The old record a state was made from; null: born in this store.
  static String? oldSourceOf(RecordState state) => switch (state) {
    RecordVersion(:final sourceRef) =>
      sourceRef.startsWith(kNewSourcePrefix) ? null : sourceRef,
    DeletedRecord(:final sourceRef) => sourceRef,
    ErasedRecord() => null,
  };

  Future<void> _deleteNames(String id) => (db.delete(
    db.recordSyncNames,
  )..where((n) => n.ownerRef.equals(owner) & n.id.equals(id))).go();

  Future<void> forget(String id) async {
    await _deleteNames(id);
    await (db.delete(
      db.recordSync,
    )..where((r) => r.ownerRef.equals(owner) & r.id.equals(id))).go();
  }

  // -------------------------------------------------------------------------
  // Rows of `records`.

  Future<void> deleteRow(String id) => (db.delete(
    db.records,
  )..where((r) => r.ownerRef.equals(owner) & r.id.equals(id))).go();

  Future<void> markDeleted(RecordRow row, int at) =>
      (db.update(
        db.records,
      )..where((r) => r.ownerRef.equals(owner) & r.id.equals(row.id))).write(
        RecordsCompanion(
          deleted: const Value(true),
          deletedAt: Value(at),
          updatedAt: Value(at),
          revision: Value(row.revision + 1),
        ),
      );

  /// Whether another row than [v]'s names the same old record: there can be
  /// one only.
  Future<bool> sourceIsTaken(RecordVersion v) async =>
      (await db
              .customSelect(
                'SELECT 1 FROM records WHERE owner_ref = ? AND source_ref = ? '
                'AND id <> ?',
                variables: [
                  Variable.withString(owner),
                  Variable.withString(v.sourceRef),
                  Variable.withString(v.id),
                ],
              )
              .get())
          .isNotEmpty;

  Future<void> putRow(RecordVersion v, RecordRow? was) => db
      .into(db.records)
      .insertOnConflictUpdate(
        RecordsCompanion.insert(
          id: v.id,
          ownerRef: Value(owner),
          sourceRef: v.sourceRef,
          kind: v.kind,
          kindVersion: v.kindVersion,
          occurredAt: v.occurredAt,
          recordedAt: v.recordedAt,
          localDay: v.localDay,
          utcOffsetMinutes: v.utcOffsetMinutes,
          source: v.source,
          // Never 1: that is an untouched copy of this phone's old table,
          // which the way back of a family may drop.
          revision: Value((was?.revision ?? 1) + 1),
          deleted: const Value(false),
          payload: jsonEncode(v.payload),
          form: Value(v.form),
          naturalKey: Value(v.naturalKey),
          updatedAt: Value(v.updatedAt),
          deletedAt: const Value(null),
        ),
      );

  Future<void> markSeen(String id) =>
      (db.update(db.recordSync)
            ..where((r) => r.ownerRef.equals(owner) & r.id.equals(id)))
          .write(const RecordSyncCompanion(seen: Value(true)));

  // -------------------------------------------------------------------------
  // Questions.

  Future<List<String>> _ids(String where, List<Variable> variables) async => [
    for (final r
        in await db
            .customSelect(
              'SELECT id FROM record_sync WHERE owner_ref = ? AND $where',
              variables: [Variable.withString(owner), ...variables],
            )
            .get())
      r.read<String>('id'),
  ];

  /// Records with an open choice.
  Future<List<String>> openIds() => _ids('open = 1 ORDER BY id', const []);

  static String _marks(int n) => List.filled(n, '?').join(', ');

  static List<Variable> _texts(Iterable<String> all) => [
    for (final s in all) Variable.withString(s),
  ];

  /// Lines after [after] whose row was written since and whose form is one of
  /// [forms].
  Future<List<String>> unseen(
    Set<String> forms, {
    required String after,
    required int limit,
  }) => _ids(
    'seen = 0 AND (form IS NULL OR form IN (${_marks(forms.length)})) '
    'AND id > ? ORDER BY id LIMIT ?',
    [..._texts(forms), Variable.withString(after), Variable.withInt(limit)],
  );

  Future<List<String>> toMeet({required String after, required int limit}) =>
      _ids('meet > 0 AND id > ? ORDER BY id LIMIT ?', [
        Variable.withString(after),
        Variable.withInt(limit),
      ]);

  /// Lines to send; those that wait only when their time has come.
  Future<List<String>> toSend(
    Set<String> forms, {
    required String after,
    required int limit,
    required int? now,
  }) => _ids(
    'unsent = 1 AND (form IS NULL OR form IN (${_marks(forms.length)})) '
    "AND state <> '' AND state <> '{}' "
    'AND (? IS NULL OR next_try_at <= ? OR next_try_at > ? + 86400000) '
    'AND id > ? ORDER BY id LIMIT ?',
    [
      ..._texts(forms),
      // A clock that was set back must not stretch the wait.
      for (var i = 0; i < 3; i++) Variable<int>(now),
      Variable.withString(after),
      Variable.withInt(limit),
    ],
  );

  /// Ids this phone erased for good and the server was not told of.
  Future<List<String>> toErase({required int limit}) => _ids(
    "unsent = 1 AND state = '{}' ORDER BY id LIMIT ?",
    [Variable.withInt(limit)],
  );

  /// The ids that may be the same thing as [state]: by the old record, by the
  /// natural key, and by a writing that one deleted and the other is made of.
  Future<Set<String>> mayBeSame(RecordState state) async {
    final source = oldSourceOf(state);
    final living = state is RecordVersion ? state : null;
    final key = living?.naturalKey;
    final names = living == null ? state.gone : writingsOf(living);
    final out = <String>{
      if (source != null)
        ...await _ids('source_ref = ?', [Variable.withString(source)]),
      if (key != null)
        ...await _ids('natural_key = ? AND form = ?', [
          Variable.withString(key),
          Variable.withString(living!.form),
        ]),
    };
    final all = names.entries.toList();
    for (var i = 0; i < all.length; i += 200) {
      final some = {for (final e in all.skip(i).take(200)) e.key: e.value};
      final found = await db
          .customSelect(
            'SELECT id, name, number FROM record_sync_names '
            'WHERE owner_ref = ? AND gone = ? AND name IN (${_marks(some.length)})',
            variables: [
              Variable.withString(owner),
              Variable.withBool(living != null),
              ..._texts(some.keys),
            ],
          )
          .get();
      for (final r in found) {
        final here = some[r.read<String>('name')]!;
        final there = r.read<int>('number');
        // The deletion knew this writing or a later one of the same writer.
        if (living == null ? here >= there : there >= here) {
          out.add(r.read<String>('id'));
        }
      }
    }
    return out..remove(state.id);
  }

  /// Deleted id → the id it became part of.
  Future<Map<String, String>> mergedInto() async => {
    for (final r
        in await db
            .customSelect(
              'SELECT id, merged_into FROM record_sync '
              'WHERE owner_ref = ? AND merged_into IS NOT NULL',
              variables: [Variable.withString(owner)],
            )
            .get())
      r.read<String>('id'): r.read<String>('merged_into'),
  };

  /// Living records of [forms] that name [id] somewhere.
  Future<List<String>> naming(String id, Set<String> forms) => _ids(
    'form IN (${_marks(forms.length)}) AND id <> ? AND instr(state, ?) > 0',
    [..._texts(forms), Variable.withString(id), Variable.withString(id)],
  );

  Future<Map<String, ServerVersion>> _versions(
    String where,
    List<Variable> variables,
  ) async => {
    for (final r
        in await db
            .customSelect(
              'SELECT id, server_revision, server_change FROM record_sync '
              'WHERE owner_ref = ? AND server_revision IS NOT NULL $where',
              variables: [Variable.withString(owner), ...variables],
            )
            .get())
      r.read<String>('id'): (
        revision: r.read<int>('server_revision'),
        change: r.readNullable<int>('server_change'),
      ),
  };

  /// The server's version of each of [ids] this phone knows.
  Future<Map<String, ServerVersion>> versionsOf(Iterable<String> ids) async {
    final all = ids.toList();
    return {
      for (var i = 0; i < all.length; i += 400)
        ...await _versions(
          'AND id IN (${_marks(all.skip(i).take(400).length)})',
          _texts(all.skip(i).take(400)),
        ),
    };
  }

  /// Every id the server had when this phone last heard of it.
  Future<Map<String, ServerVersion>> knownThere() => _versions('', const []);

  /// What waits, by reason.
  Future<Map<String, int>> waiting(Set<String> forms) async => {
    for (final r
        in await db
            .customSelect(
              'SELECT wait_reason, COUNT(*) AS n FROM record_sync '
              'WHERE owner_ref = ? AND unsent = 1 AND wait_reason IS NOT NULL '
              'AND (form IS NULL OR form IN (${_marks(forms.length)})) '
              'GROUP BY wait_reason',
              variables: [Variable.withString(owner), ..._texts(forms)],
            )
            .get())
      r.read<String>('wait_reason'): r.read<int>('n'),
  };
}

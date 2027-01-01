/// L2-081 — tasks told in a story, kept in the new record store (`records`,
/// kind [kTaskKind]): the app has no task table of its own. ONE journaled
/// write through the gate the strip hands over, with the story key as
/// idempotency key, so the strip gets the journal id back and the gate's
/// undo restores the state before.
///
/// A task is one row. Its payload holds the words and the state:
/// `{"title", "state": "open"|"done", "due": "yyyy-MM-dd"|null,
/// "week": "yyyy-Www"|null, "doneOn": "yyyy-MM-dd"|null}`. Open and done are
/// one field of the same row: a task closed later is the SAME record (an
/// update), never a second one. An open task stays open until it is closed,
/// whatever day it is now: a change of day loses nothing.
///
/// The row names its owner (`owner_ref` of the store is never `''`); every
/// read and change below carries the owner condition of [OwnedRows].
library;

import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Journal and store kind of a task.
const kTaskKind = 'task';

/// Version of the payload above.
const kTaskKindVersion = 1;

/// Why a write was refused: it names a record only another owner holds.
const kTaskOfAnotherOwner = 'another owner';

/// Record id made from the story's record id: never random, so a retry finds
/// the same row.
String taskRecordIdOf(String storyRecordId) =>
    const Uuid().v5(Namespace.url.value, 'lifeos:task:$storyRecordId');

/// A task row as the store keeps it.
class TaskRow {
  const TaskRow({
    required this.id,
    required this.title,
    required this.done,
    required this.localDay,
    this.due,
    this.week,
    this.doneOn,
  });

  final String id;
  final String title;
  final bool done;

  /// The row's day: the done day of a done task, else its due day.
  final String localDay;
  final String? due;
  final String? week;
  final String? doneOn;

  static TaskRow? of(RecordRow r) {
    if (r.kind != kTaskKind || r.deleted) return null;
    final Object? p;
    try {
      p = jsonDecode(r.payload);
    } on FormatException {
      return null;
    }
    if (p is! Map) return null;
    final title = p['title'], state = p['state'];
    if (title is! String || (state != 'open' && state != 'done')) return null;
    String? s(Object? v) => v is String ? v : null;
    return TaskRow(
      id: r.id,
      title: title,
      done: state == 'done',
      localDay: r.localDay,
      due: s(p['due']),
      week: s(p['week']),
      doneOn: s(p['doneOn']),
    );
  }
}

/// The owner of one write, taken once from the scope.
final class TaskOwner {
  TaskOwner(this.scope) : ownerRef = FinanceOwnerRefs.forScope(scope);
  final String scope;

  /// Journal owner AND value of the row's owner column (never '').
  final String ownerRef;

  Expression<bool> get owns =>
      CustomExpression<bool>(OwnedRows.condition('records', scope));
}

/// One story write of a task.
class TaskStoryWrite {
  const TaskStoryWrite({
    required this.gate,
    required this.owner,
    required this.key,
    required this.storyRecordId,
    required this.source,
    required this.occurredAt,
  });
  final JournaledWriter gate;
  final TaskOwner owner;
  final String key;
  final String storyRecordId;
  final WriteSource source;
  final DateTime occurredAt;
}

/// Nothing was written (the strip may try again).
final class _Refused implements Exception {
  const _Refused(this.why);
  final String why;
}

/// The rows of [table] that belong to [o] (taken once). Every read and
/// change of the store for an owner starts here, so none of them can miss
/// the owner condition (`owned_rows_test`).
SimpleSelectStatement<T, D> _selectOf<T extends Table, D>(
  AppDatabase db,
  TaskOwner o,
  TableInfo<T, D> table,
) => db.select(table)..where((_) => o.owns);

/// Like [_selectOf], for changes.
UpdateStatement<T, D> _updateOf<T extends Table, D>(
  AppDatabase db,
  TaskOwner o,
  TableInfo<T, D> table,
) => db.update(table)..where((_) => o.owns);

/// The record [id] of [ownerRef], also a deleted one or one of another kind:
/// for the gate's own state read and for the check that a new id is free.
/// Two owners may hold the same id (schema 30).
SimpleSelectStatement<$RecordsTable, RecordRow> _recordOf(
  AppDatabase db,
  String ownerRef,
  String id,
) =>
    db.select(db.records)
      ..where((t) => t.ownerRef.equals(ownerRef) & t.id.equals(id));

class TaskStoryWrites {
  TaskStoryWrites(this._db);
  final AppDatabase _db;

  SimpleSelectStatement<$RecordsTable, RecordRow> _own(TaskOwner o) =>
      _selectOf(_db, o, _db.records)
        ..where((t) => t.kind.equals(kTaskKind) & t.deleted.not());

  /// Every task of the owner (open and done), oldest first.
  Future<List<TaskRow>> tasks(TaskOwner o) async => [
    for (final r in await (_own(
      o,
    )..orderBy([(t) => OrderingTerm(expression: t.recordedAt)])).get())
      ?TaskRow.of(r),
  ];

  /// Open tasks of the owner due on or before [day], or without a due day:
  /// an open task of an earlier day is still open (nothing is lost at the
  /// change of day).
  Future<List<TaskRow>> openOn(TaskOwner o, String day) async => [
    for (final t in await tasks(o))
      if (!t.done && (t.due == null || t.due!.compareTo(day) <= 0)) t,
  ];

  /// Tasks the owner closed on [day].
  Future<List<TaskRow>> doneOn(TaskOwner o, String day) async => [
    for (final t in await tasks(o))
      if (t.done && t.doneOn == day) t,
  ];

  /// Whether the owner has the task row [id].
  Future<bool> has(TaskOwner o, String id) async =>
      await (_own(o)..where((t) => t.id.equals(id))).getSingleOrNull() != null;

  /// Whether only another owner holds the record [id]: the words were never
  /// about it, nothing is written for them.
  Future<bool> _foreign(TaskOwner o, String id) async =>
      (await (_db.select(_db.records)
                ..where((t) => t.id.equals(id))
                ..where((t) => t.ownerRef.equals(o.ownerRef).not())
                ..limit(1))
              .get())
          .isNotEmpty;

  /// The applied journal row of [o] that last changed [taskId] (the close
  /// that made it done), or null.
  Future<String?> lastChangeOf(TaskOwner o, String taskId) async {
    final rows =
        await (_db.select(_db.writeJournals)
              ..where(
                (j) =>
                    j.ownerRef.equals(o.ownerRef) &
                    j.recordId.equals(taskId) &
                    j.undoOf.isNull() &
                    j.status.equals(JournalStatus.applied.name),
              )
              ..orderBy([(j) => OrderingTerm.desc(j.ts)])
              ..limit(1))
            .get();
    return rows.isEmpty ? null : rows.single.journalId;
  }

  /// A new task (open with its due day, or done on [day]).
  Future<WriteResult> create(
    TaskStoryWrite w, {
    required String title,
    required bool done,
    required String day,
    String? week,
    required DateTime now,
  }) {
    final id = taskRecordIdOf(w.storyRecordId);
    return _run(
      w,
      op: WriteOp.create,
      recordId: id,
      body: () async {
        final there = await _recordOf(
          _db,
          w.owner.ownerRef,
          id,
        ).getSingleOrNull();
        if (there != null) throw const _Refused('exists');
        await _db
            .into(_db.records)
            .insert(
              RecordsCompanion.insert(
                id: id,
                ownerRef: Value(w.owner.ownerRef),
                sourceRef: 'new/$id',
                kind: kTaskKind,
                kindVersion: kTaskKindVersion,
                form: const Value(kTaskKind),
                occurredAt: w.occurredAt.toUtc().millisecondsSinceEpoch,
                recordedAt: now.toUtc().millisecondsSinceEpoch,
                localDay: day,
                utcOffsetMinutes: w.occurredAt.timeZoneOffset.inMinutes,
                source: w.source.name,
                payload: _payload(title, done, day, week),
              ),
            );
      },
    );
  }

  /// Closes the owner's open task [taskId] on [day]: the same row, now done.
  /// Refused when it is gone, done already or another owner's.
  Future<WriteResult> close(
    TaskStoryWrite w, {
    required String taskId,
    required String day,
    required DateTime now,
  }) => _run(
    w,
    op: WriteOp.update,
    recordId: taskId,
    body: () async {
      final row = await (_own(
        w.owner,
      )..where((t) => t.id.equals(taskId))).getSingleOrNull();
      if (row == null && await _foreign(w.owner, taskId)) {
        throw const _Refused(kTaskOfAnotherOwner);
      }
      final task = row == null ? null : TaskRow.of(row);
      if (row == null || task == null) throw const _Refused('gone');
      if (task.done) throw const _Refused('done');
      final p = Map<String, Object?>.from(jsonDecode(row.payload) as Map)
        ..['state'] = 'done'
        ..['doneOn'] = day;
      final n =
          await (_updateOf(_db, w.owner, _db.records)..where(
                (t) => t.id.equals(taskId) & t.revision.equals(row.revision),
              ))
              .write(
                RecordsCompanion(
                  payload: Value(jsonEncode(p)),
                  localDay: Value(day),
                  recordedAt: Value(now.toUtc().millisecondsSinceEpoch),
                  revision: Value(row.revision + 1),
                ),
              );
      if (n != 1) throw const _Refused('gone');
    },
  );

  /// The owner's saved task [taskId] rewritten with these words (the strip's
  /// "replace" of a task told twice): the same row, a new revision.
  Future<WriteResult> rewrite(
    TaskStoryWrite w, {
    required String taskId,
    required String title,
    required bool done,
    required String day,
    String? week,
    required DateTime now,
  }) => _run(
    w,
    op: WriteOp.update,
    recordId: taskId,
    body: () async {
      final row = await (_own(
        w.owner,
      )..where((t) => t.id.equals(taskId))).getSingleOrNull();
      if (row == null || TaskRow.of(row) == null) {
        throw const _Refused('gone');
      }
      final n =
          await (_updateOf(_db, w.owner, _db.records)..where(
                (t) => t.id.equals(taskId) & t.revision.equals(row.revision),
              ))
              .write(
                RecordsCompanion(
                  payload: Value(_payload(title, done, day, week)),
                  localDay: Value(day),
                  recordedAt: Value(now.toUtc().millisecondsSinceEpoch),
                  revision: Value(row.revision + 1),
                ),
              );
      if (n != 1) throw const _Refused('gone');
    },
  );

  /// The owner's standing task [taskId]; null when there is none.
  Future<TaskRow?> standing(TaskOwner o, String taskId) async {
    final row = await (_own(
      o,
    )..where((t) => t.id.equals(taskId))).getSingleOrNull();
    return row == null ? null : TaskRow.of(row);
  }

  /// The owner's standing task [taskId] with these values over it: the rest
  /// of its payload and its place in the list stay. [same]: another standing
  /// task is the corrected one already.
  Future<WriteResult> amend(
    TaskStoryWrite w, {
    required String taskId,
    required String title,
    required bool done,
    required String day,
    String? week,
    required bool Function(TaskRow other) same,
  }) => _run(
    w,
    op: WriteOp.update,
    recordId: taskId,
    body: () async {
      final row = await (_own(
        w.owner,
      )..where((t) => t.id.equals(taskId))).getSingleOrNull();
      if (row == null || TaskRow.of(row) == null) {
        throw const _Refused('gone');
      }
      for (final t in await tasks(w.owner)) {
        if (t.id != taskId && same(t)) throw const _Refused('exists');
      }
      final p = Map<String, Object?>.from(jsonDecode(row.payload) as Map)
        ..['title'] = title
        ..['state'] = done ? 'done' : 'open'
        ..['doneOn'] = done ? day : null;
      if (!done) {
        p
          ..['due'] = day
          ..['week'] = week;
      }
      await _change(
        w,
        row,
        RecordsCompanion(payload: Value(jsonEncode(p)), localDay: Value(day)),
      );
    },
  );

  /// Marks the owner's standing task [taskId] deleted (the flag the task
  /// screens read); its row stays for the undo.
  Future<WriteResult> remove(TaskStoryWrite w, {required String taskId}) =>
      _run(
        w,
        op: WriteOp.delete,
        recordId: taskId,
        body: () async {
          final row = await (_own(
            w.owner,
          )..where((t) => t.id.equals(taskId))).getSingleOrNull();
          if (row == null) throw const _Refused('gone');
          await _change(w, row, const RecordsCompanion(deleted: Value(true)));
        },
      );

  Future<void> _change(
    TaskStoryWrite w,
    RecordRow row,
    RecordsCompanion to,
  ) async {
    final n =
        await (_updateOf(_db, w.owner, _db.records)..where(
              (t) => t.id.equals(row.id) & t.revision.equals(row.revision),
            ))
            .write(to.copyWith(revision: Value(row.revision + 1)));
    if (n != 1) throw const _Refused('gone');
  }

  static String _payload(String title, bool done, String day, String? week) =>
      jsonEncode({
        'title': title,
        'state': done ? 'done' : 'open',
        'due': done ? null : day,
        'week': done ? null : week,
        'doneOn': done ? day : null,
      });

  Future<WriteResult> _run(
    TaskStoryWrite w, {
    required WriteOp op,
    required String recordId,
    required Future<void> Function() body,
  }) async {
    _Refused? refused;
    final r = await w.gate.run(
      TxWrite(
        kind: kTaskKind,
        op: op,
        recordId: recordId,
        ownerRef: w.owner.ownerRef,
        source: w.source,
        occurredAt: w.occurredAt.toUtc().millisecondsSinceEpoch,
        idempotencyKey: w.key,
      ),
      () async {
        try {
          await body();
        } on _Refused catch (e) {
          refused = e;
          rethrow;
        }
      },
    );
    final why = refused;
    if (why != null && !r.ok) {
      return WriteResult(status: WriteStatus.failed, error: why.why);
    }
    return r;
  }
}

/// The gate's family of [kTaskKind]: the task row as plain JSON (its owner
/// under [kTxOwnerField]) and its restore for undo. Joins the list of L2-044
/// (`families044`) with its release step.
class TaskRecordFamily implements OwnedTxFamily {
  TaskRecordFamily(this._db);
  final AppDatabase _db;

  @override
  String get kind => kTaskKind;

  /// The gate asks with the owner ([readOf]): an id alone names no record.
  @override
  Future<Map<String, Object?>?> read(String recordId) =>
      throw UnsupportedError('a task is read by its owner');

  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) =>
      throw UnsupportedError('a task is restored for its owner');

  @override
  Future<Map<String, Object?>?> readOf(String ownerRef, String recordId) async {
    final r = await _recordOf(_db, ownerRef, recordId).getSingleOrNull();
    // Another kind's row is no task: the gate sees it as absent and never
    // restores over it.
    if (r == null || r.kind != kTaskKind) return null;
    return r.toJson();
  }

  @override
  Future<void> restoreOf(
    String ownerRef,
    String recordId,
    Map<String, Object?>? state,
  ) async {
    if (state == null) {
      await (_db.delete(_db.records)..where(
            (t) =>
                t.ownerRef.equals(ownerRef) &
                t.id.equals(recordId) &
                t.kind.equals(kTaskKind),
          ))
          .go();
      return;
    }
    await _db
        .into(_db.records)
        .insertOnConflictUpdate(RecordRow.fromJson(state));
  }
}

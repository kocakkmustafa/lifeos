/// L2-042 — the Drift writes of routines and their day logs,
/// each behind the write gate ([ownedGateWrite]): the rows and their journal
/// row in one transaction.
///
/// Owner rule as before: a create stamps the owner taken once; a change only
/// touches a row of the same owner; a log only goes to a routine of the owner. A missing or foreign id changes nothing and
/// leaves no journal row.
library;

import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/domain/write_gate/write_types.dart'
    show WriteOp, WriteStatus;

class RoutineWrites {
  RoutineWrites(this._db);
  final AppDatabase _db;

  /// Inserts routine [row] (its `id` set) for [owner].
  Future<void> createRoutine(OwnerAtWrite owner, RoutinesCompanion row) =>
      ownedGateWrite<void>(
        _db,
        kind: Kinds042.routine,
        op: WriteOp.create,
        recordId: row.id.value,
        owner: owner,
        body: () => _db
            .into(_db.routines)
            .insert(row.copyWith(ownerRef: Value(owner.rowOwner))),
      );

  /// Inserts [row] unless an active routine of [owner] already comes from
  /// the template [templateId]. True when it was inserted.
  Future<bool> ensureFromTemplate(
    OwnerAtWrite owner,
    String templateId,
    RoutinesCompanion row,
  ) async {
    try {
      await ownedGateWrite<void>(
        _db,
        kind: Kinds042.routine,
        op: WriteOp.create,
        recordId: row.id.value,
        owner: owner,
        body: () async {
          final active =
              await (selectOf(_db, owner, _db.routines)
                    ..where((r) => owner.owns(_db.routines))
                    ..where((r) => r.deletedAt.isNull()))
                  .get();
          for (final r in active) {
            if (_templateOf(r.metadataJson) == templateId) {
              throw const _Exists();
            }
          }
          await _db
              .into(_db.routines)
              .insert(row.copyWith(ownerRef: Value(owner.rowOwner)));
        },
      );
      return true;
    } on _Exists {
      return false;
    }
  }

  static String? _templateOf(String metadataJson) {
    try {
      final m = jsonDecode(metadataJson);
      if (m is Map && m['templateSource'] is Map) {
        final id = (m['templateSource'] as Map)['templateId'];
        return id is String ? id : null;
      }
    } on FormatException {
      // Malformed older metadata cannot identify a matching template.
    }
    return null;
  }

  /// Writes [row] over routine [id] of [owner]. False (nothing written, no
  /// journal row) for a missing or foreign id.
  Future<bool> updateRoutine(
    OwnerAtWrite owner,
    String id,
    RoutinesCompanion row, {
    WriteOp op = WriteOp.update,
  }) => ownedOnly(
    ownedGateWrite<void>(
      _db,
      kind: Kinds042.routine,
      op: op,
      recordId: id,
      owner: owner,
      body: () async {
        final n = await (updateOf(
          _db,
          owner,
          _db.routines,
        )..where((r) => r.id.equals(id) & owner.owns(_db.routines))).write(row);
        if (n != 1) throw const NotOwnedRecord();
      },
    ),
  );

  /// Records the day of [row] (its `id` set) for a routine of [owner]: one
  /// tick per day. The rows of that day are looked at inside the write, as
  /// the chat's and the file's writers do (`RoutineStoryWrites.writeLog`,
  /// `RoutineCheckWrites.write`):
  ///
  ///  * none stands: [row] is inserted,
  ///  * a done day stays done: a done [row] brings only a new value or note,
  ///    a skip nothing,
  ///  * a day skipped (or with no answer) takes the answer of [row] in the
  ///    row that stands.
  ///
  /// A value or note that [row] does not have takes none away. Days that
  /// stand twice already stay as they are, one row of them takes the change.
  ///
  /// True when something was written; false (nothing written, no journal
  /// row) when the day says it already and for a missing or foreign routine.
  Future<bool> logDay(OwnerAtWrite owner, RoutineLogsCompanion row) async {
    // The journal names its record before the day is read. So the write
    // starts as a new row; one that meets another row ends, unwritten, and
    // starts again as a change of that row.
    String? standing;
    for (var i = 0; i < _maxStarts; i++) {
      try {
        return await _logDayAs(owner, row, standing);
      } on _DayStandsAt catch (e) {
        standing = e.logId;
      } on _DaySaysIt {
        return false;
      }
    }
    throw const GateWriteFailed(WriteStatus.failed, 'day_changes');
  }

  /// Starts of one [logDay]; each further one needs another write of the
  /// same day in between.
  static const _maxStarts = 8;

  /// [standing] null: a new row, else the change of that row. Ends with
  /// [_DayStandsAt] when the day looks otherwise inside the transaction.
  Future<bool> _logDayAs(
    OwnerAtWrite owner,
    RoutineLogsCompanion row,
    String? standing,
  ) => ownedOnly(
    ownedGateWrite<void>(
      _db,
      kind: Kinds042.routineLog,
      op: standing == null ? WriteOp.create : WriteOp.update,
      recordId: standing ?? row.id.value,
      owner: owner,
      body: () async {
        final parent =
            await (selectOf(_db, owner, _db.routines)
                  ..where(
                    (r) =>
                        r.id.equals(row.routineId.value) &
                        owner.owns(_db.routines),
                  )
                  ..limit(1))
                .getSingleOrNull();
        if (parent == null) throw const NotOwnedRecord();
        final there = await _standingOn(owner, row);
        if (there?.id != standing) throw _DayStandsAt(there?.id);
        if (there == null) {
          // A plain insert: an id that exists (of anyone) is never
          // replaced or moved under this routine.
          await _db.into(_db.routineLogs).insert(row);
          return;
        }
        final to = _changeOf(there, row);
        if (to == null) throw const _DaySaysIt();
        final n =
            await (updateOf(_db, owner, _db.routineLogs)
                  ..where((l) => l.id.equals(there.id) & l.deletedAt.isNull()))
                .write(to);
        if (n != 1) throw const NotOwnedRecord();
      },
    ),
  );

  /// The row that speaks for the day of [row]: a done one before any other,
  /// of several the one written last. Null when none stands.
  Future<RoutineLogData?> _standingOn(
    OwnerAtWrite owner,
    RoutineLogsCompanion row,
  ) =>
      (selectOf(_db, owner, _db.routineLogs)
            ..where(
              (l) =>
                  l.routineId.equals(row.routineId.value) &
                  l.date.equals(row.date.value) &
                  l.deletedAt.isNull(),
            )
            ..orderBy([
              (l) => OrderingTerm.desc(l.completed),
              (l) => OrderingTerm.desc(l.updatedAt),
              (l) => OrderingTerm.desc(l.id),
            ])
            ..limit(1))
          .getSingleOrNull();

  /// What [row] changes in [there]; null when nothing.
  static RoutineLogsCompanion? _changeOf(
    RoutineLogData there,
    RoutineLogsCompanion row,
  ) {
    final done = row.completed.value;
    if (there.completed && !done) return null;
    final skipped = !done;
    final value = row.value.present ? row.value.value : null;
    final note = row.note.present ? row.note.value : null;
    final newValue = value != null && value != there.value;
    final newNote = note != null && note.isNotEmpty && note != there.note;
    final saysIt = done ? there.completed : there.skipped;
    if (saysIt && !newValue && !newNote) return null;
    return RoutineLogsCompanion(
      completed: Value(done),
      skipped: Value(skipped),
      value: newValue ? Value(value) : const Value.absent(),
      note: newNote ? Value(note) : const Value.absent(),
      updatedAt: row.updatedAt,
    );
  }
}

/// The day's row is [logId] (null: there is none), not the one the write
/// was started for.
final class _DayStandsAt implements Exception {
  const _DayStandsAt(this.logId);
  final String? logId;
}

/// The day says already what was to be written.
final class _DaySaysIt implements Exception {
  const _DaySaysIt();
}

final class _Exists implements Exception {
  const _Exists();
}

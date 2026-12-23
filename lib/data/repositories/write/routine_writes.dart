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
import 'package:lifeos/domain/write_gate/write_types.dart' show WriteOp;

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

  /// Inserts day log [row] (its `id` set) when its routine is one of
  /// [owner]. False (nothing written, no journal row) otherwise.
  Future<bool> createLog(OwnerAtWrite owner, RoutineLogsCompanion row) =>
      ownedOnly(
        ownedGateWrite<void>(
          _db,
          kind: Kinds042.routineLog,
          op: WriteOp.create,
          recordId: row.id.value,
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
            // A plain insert: an id that exists (of anyone) is never
            // replaced or moved under this routine.
            await _db.into(_db.routineLogs).insert(row);
          },
        ),
      );
}

final class _Exists implements Exception {
  const _Exists();
}

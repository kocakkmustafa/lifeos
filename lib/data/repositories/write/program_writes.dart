/// L2-042 — the Drift writes of programs: the runs (enrollments) of a person
/// behind the write gate, one record per program and owner
/// ([Kinds042.programRuns]), so a restart that ends one run and starts the
/// next is one write; and the built-in program catalogue.
///
/// L2-229: for an owner handed over to the record store the runs go there,
/// and only there; asked inside each write.
///
/// The catalogue (`programs`, `program_days`) has no owner column: it is the
/// same content on every device, written from the app's own list, not a
/// person's record. It is written directly, in one transaction per program.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/domain/write_gate/write_types.dart' show WriteOp;

class ProgramWrites {
  ProgramWrites(this._db)
    : _records = SingleStoreRows(_db, _db.programEnrollments);
  final AppDatabase _db;
  final SingleStoreRows<$ProgramEnrollmentsTable, ProgramEnrollmentData>
  _records;

  /// Catalogue: one built-in program with its days, all or nothing.
  Future<void> insertCatalogueProgram(
    ProgramsCompanion program,
    List<ProgramDaysCompanion> days,
  ) => _db.transaction(() async {
    await _db.into(_db.programs).insert(program);
    for (final d in days) {
      await _db.into(_db.programDays).insert(d);
    }
  });

  Future<T?> _runs<T>(
    OwnerAtWrite owner,
    String programId,
    WriteOp op,
    Future<T> Function() body,
  ) => ownedGateWrite<T>(
    _db,
    kind: Kinds042.programRuns,
    op: op,
    recordId: Kinds042.programRunsId(owner.scope, programId),
    owner: owner,
    body: body,
  );

  Future<ProgramEnrollmentData?> _active(
    OwnerAtWrite owner,
    String programId,
  ) async => await _records.holds(owner.ownerRef)
      ? (await _activeRecords(owner, programId)).firstOrNull
      : (selectOf(_db, owner, _db.programEnrollments)
              ..where(
                (e) =>
                    e.programId.equals(programId) &
                    e.deletedAt.isNull() &
                    e.status.equals('active') &
                    owner.owns(_db.programEnrollments),
              )
              ..limit(1))
            .getSingleOrNull();

  Future<List<ProgramEnrollmentData>> _activeRecords(
    OwnerAtWrite owner,
    String programId,
  ) async => [
    for (final r in await _records.active(owner.ownerRef))
      if (r.programId == programId && r.status == 'active') r,
  ];

  /// Starts a run of [programId] for [owner] unless one is active; returns
  /// the id of the active run. Nothing is written (and no journal row) when
  /// one is active already.
  Future<String> enroll(
    OwnerAtWrite owner,
    String programId,
    ProgramEnrollmentsCompanion newRun,
  ) async {
    try {
      await _runs<void>(owner, programId, WriteOp.create, () async {
        final active = await _active(owner, programId);
        if (active != null) throw _Active(active.id);
        await _insertRun(owner, newRun);
      });
      return newRun.id.value;
    } on _Active catch (a) {
      return a.id;
    }
  }

  /// Ends the active run of [programId] (status `completed`, history kept)
  /// and starts [newRun], in one write. Returns the id of the new run.
  Future<String> restart(
    OwnerAtWrite owner,
    String programId,
    ProgramEnrollmentsCompanion newRun,
    DateTime now,
  ) async {
    await _runs<void>(owner, programId, WriteOp.update, () async {
      final ended = ProgramEnrollmentsCompanion(
        status: const Value('completed'),
        updatedAt: Value(now),
      );
      if (await _records.holds(owner.ownerRef)) {
        for (final r in await _activeRecords(owner, programId)) {
          await _records.update(owner.ownerRef, r.id, ended);
        }
        return _insertRun(owner, newRun);
      }
      await (updateOf(_db, owner, _db.programEnrollments)..where(
            (e) =>
                e.programId.equals(programId) &
                e.deletedAt.isNull() &
                e.status.equals('active') &
                owner.owns(_db.programEnrollments),
          ))
          .write(ended);
      await _insertRun(owner, newRun);
    });
    return newRun.id.value;
  }

  Future<void> _insertRun(
    OwnerAtWrite owner,
    ProgramEnrollmentsCompanion r,
  ) async {
    if (await _records.holds(owner.ownerRef)) {
      return _records.insert(
        owner.ownerRef,
        r.copyWith(ownerRef: Value(owner.ownerRef)),
      );
    }
    await _db
        .into(_db.programEnrollments)
        .insert(r.copyWith(ownerRef: Value(owner.rowOwner)));
  }

  /// Changes run [enrollmentId] of [owner]: [change] gets the row as it is
  /// inside the write and returns the change, or null for none. False
  /// (nothing written, no journal row) for a missing or foreign run, or
  /// when [change] returns null.
  Future<bool> changeRun(
    OwnerAtWrite owner,
    String enrollmentId,
    ProgramEnrollmentsCompanion? Function(ProgramEnrollmentData run) change,
  ) async {
    Future<ProgramEnrollmentData?> own() async =>
        await _records.holds(owner.ownerRef)
        ? _records.byId(owner.ownerRef, enrollmentId)
        : (selectOf(_db, owner, _db.programEnrollments)
                ..where(
                  (e) =>
                      e.id.equals(enrollmentId) &
                      owner.owns(_db.programEnrollments),
                )
                ..limit(1))
              .getSingleOrNull();
    final first = await own();
    if (first == null) return false;
    return ownedOnly(
      _runs<void>(owner, first.programId, WriteOp.update, () async {
        final run = await own();
        if (run == null || run.programId != first.programId) {
          throw const NotOwnedRecord();
        }
        final c = change(run);
        if (c == null) throw const NotOwnedRecord();
        if (await _records.holds(owner.ownerRef)) {
          await _records.update(
            owner.ownerRef,
            enrollmentId,
            c,
            deletedToo: true,
          );
          return;
        }
        await (updateOf(
          _db,
          owner,
          _db.programEnrollments,
        )..where((e) => e.id.equals(enrollmentId))).write(c);
      }),
    );
  }
}

final class _Active implements Exception {
  const _Active(this.id);
  final String id;
}

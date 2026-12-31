/// L2-044 — the remaining Drift writes of a day (day closure, AI entries)
/// behind the gate of the main database (contract `requests/L2-038.md`
/// sections 0, 4 and 5). One record per call, the owner taken once by the
/// caller ([OwnerAtWrite]); without a gate the change runs as before.
///
/// Kinds: the day summary row ([Kinds044.dailyEntry]), the day's alignment
/// ([Kinds044.dailyAlignment]), the closed day's status
/// ([Kinds044.dailyStatus]; the table has no owner column: one row per
/// date on the device, the journal row carries the closing owner); the
/// health row of a day reuses L2-042's kind, a money movement L2-043's.
library;

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/finance_gate_write.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/data/write_families/families_043.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/domain/write_gate/write_types.dart'
    show WriteOp, WriteSource;

class DayWrites {
  DayWrites(this._db, {bool Function(String scope)? ownsBare})
    : _ownsBare = ownsBare ?? OwnedBox.ownsBare;
  final AppDatabase _db;

  /// Whether [scope] owns the rows without an owner column (the rule of
  /// `OwnedRows.condition` for the archive tables, `daily_status` among them).
  final bool Function(String scope) _ownsBare;

  static const _uuid = Uuid();

  /// The row of [owner] and [date] as the screens show it: the owner's own
  /// row first; a row without an owner (the owner's on this device) only
  /// when there is no own row. Both may stand on one day (unique key is
  /// owner and date), so a single-row read would throw.
  static R? shown<R>(List<R> rows, String Function(R) ownerOf, String own) {
    for (final r in rows) {
      if (ownerOf(r) == own) return r;
    }
    return rows.isEmpty ? null : rows.first;
  }

  /// Writes the health row of [date] of [owner]: [build] gets the saved row
  /// (or null) inside the write and returns the row to store (a throw there
  /// rolls all of it back).
  Future<void> upsertHealthDay(
    OwnerAtWrite owner,
    String date,
    HealthDailyLogsCompanion Function(HealthDailyLogData? saved) build,
  ) async {
    HealthValueConsent.check(owner.scope);
    await ownedGateWrite<void>(
      _db,
      kind: Kinds042.healthDay,
      op: WriteOp.update,
      recordId: Kinds042.healthDayId(owner.scope, date),
      owner: owner,
      body: () async {
        final saved = shown(
          await (selectOf(
            _db,
            owner,
            _db.healthDailyLogs,
          )..where((t) => t.date.equals(date))).get(),
          (r) => r.ownerRef,
          owner.rowOwner,
        );
        // A row without an owner is never changed in place (its family
        // sees only the owner's rows, so undo could not put it back): the
        // change becomes the owner's own row of the day, shown first; the
        // old row stays as it is.
        final bare = saved != null && saved.ownerRef != owner.rowOwner;
        var row = build(saved).copyWith(ownerRef: Value(owner.rowOwner));
        if (bare) row = row.copyWith(id: Value(_uuid.v4()));
        await _db.into(_db.healthDailyLogs).insertOnConflictUpdate(row);
      },
    );
  }

  /// Adds one money movement of [ownerRef] (its id is minted here).
  Future<String> insertFinanceTx(
    String ownerRef,
    FinanceTransactionsCompanion Function(String id) build,
  ) async {
    final id = _uuid.v4();
    await financeGateWrite<void>(
      kind: FinanceKinds.transaction,
      op: WriteOp.create,
      recordId: id,
      ownerRef: ownerRef,
      body: () async {
        await _db
            .into(_db.financeTransactions)
            .insert(
              build(id).copyWith(id: Value(id), ownerRef: Value(ownerRef)),
            );
      },
    );
    return id;
  }

  /// Sets the alignment of [date] of [owner] (one row per owner and day:
  /// a second value replaces the first, its id and creation time stay).
  Future<void> upsertAlignment(
    OwnerAtWrite owner,
    String date,
    double score,
    DateTime now,
  ) async {
    await ownedGateWrite<void>(
      _db,
      kind: Kinds044.dailyAlignment,
      op: WriteOp.update,
      recordId: Kinds044.dailyAlignmentId(owner.scope, date),
      owner: owner,
      body: () async {
        final saved = shown(
          await (selectOf(
            _db,
            owner,
            _db.dailyAlignmentLogs,
          )..where((t) => t.date.equals(date))).get(),
          (r) => r.ownerRef,
          owner.rowOwner,
        );
        await _db
            .into(_db.dailyAlignmentLogs)
            .insertOnConflictUpdate(
              DailyAlignmentLogsCompanion.insert(
                ownerRef: Value(saved?.ownerRef ?? owner.rowOwner),
                id: saved?.id ?? _uuid.v4(),
                date: date,
                alignmentScore: score,
                createdAt: saved?.createdAt ?? now,
                updatedAt: now,
              ),
            );
      },
    );
  }

  /// Writes the day summary row of [date] of [owner] when there is none;
  /// an existing row stays as it is. True when a row was written.
  Future<bool> ensureDailyEntry(
    OwnerAtWrite owner,
    String date,
    DateTime now, {
    bool health = false,
    bool finance = false,
    bool education = false,
    bool life = false,
  }) async {
    var wrote = false;
    // Most calls find the day's row (every start, every closure): no gate
    // run and no journal row for a write that writes nothing.
    final before = await (selectOf(
      _db,
      owner,
      _db.dailyEntries,
    )..where((t) => t.date.equals(date))).get();
    if (before.isNotEmpty) return false;
    await ownedGateWrite<void>(
      _db,
      kind: Kinds044.dailyEntry,
      op: WriteOp.create,
      recordId: Kinds044.dailyEntryId(owner.scope, date),
      owner: owner,
      // The app's own row, not an entry of the person.
      source: WriteSource.automatic,
      body: () async {
        final saved = await (selectOf(
          _db,
          owner,
          _db.dailyEntries,
        )..where((t) => t.date.equals(date))).get();
        if (saved.isNotEmpty) return;
        await _db
            .into(_db.dailyEntries)
            .insert(
              DailyEntriesCompanion.insert(
                ownerRef: Value(owner.rowOwner),
                id: _uuid.v4(),
                date: date,
                hasHealthEntry: health,
                hasFinanceEntry: finance,
                hasEducationEntry: education,
                hasLifeEntry: life,
                createdAt: now,
                updatedAt: now,
              ),
            );
        wrote = true;
      },
    );
    return wrote;
  }

  /// Marks [date] closed with [aligned] (one row per date on the device,
  /// written by [owner]'s closure). The table has no owner column: only the
  /// owner of the rows without an owner writes it (the one who also reads
  /// it); for anyone else nothing is written, no journal row, false. A
  /// second closure of the same day replaces the first (undoable).
  Future<bool> closeDay(
    OwnerAtWrite owner,
    String date,
    bool aligned,
    DateTime now,
  ) async {
    if (!_ownsBare(owner.scope)) return false;
    await ownedGateWrite<void>(
      _db,
      kind: Kinds044.dailyStatus,
      op: WriteOp.update,
      recordId: Kinds044.dailyStatusId(date),
      owner: owner,
      body: () async {
        final saved = await (_db.select(
          _db.dailyStatus,
        )..where((t) => t.date.equals(date))).getSingleOrNull();
        await _db
            .into(_db.dailyStatus)
            .insertOnConflictUpdate(
              DailyStatusCompanion.insert(
                id: saved?.id ?? now.millisecondsSinceEpoch.toString(),
                date: date,
                dayAligned: Value(aligned),
                closed: const Value(true),
                createdAt: saved?.createdAt ?? now,
                updatedAt: now,
              ),
            );
      },
    );
    return true;
  }
}

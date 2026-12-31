/// L2-042 — water of the first onboarding step added to the health row of
/// one day, behind the write gate ([Kinds042.healthDay]: the row of one owner
/// and date, unique together).
library;

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/day_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// L2-080 — one number a health row of a day holds; 0 is none.
enum HealthDayFigure {
  calories,
  protein,
  carbs,
  fat,
  water,
  sleep;

  num of(HealthDailyLogData r) => switch (this) {
    calories => r.caloriesConsumed,
    protein => r.protein,
    carbs => r.carbs,
    fat => r.fats,
    water => r.waterMl,
    sleep => r.sleepHours,
  };

  HealthDailyLogData _put(HealthDailyLogData r, num v) => switch (this) {
    calories => r.copyWith(caloriesConsumed: v.round()),
    protein => r.copyWith(protein: v.round()),
    carbs => r.copyWith(carbs: v.round()),
    fat => r.copyWith(fats: v.round()),
    water => r.copyWith(waterMl: v.round()),
    sleep => r.copyWith(sleepHours: v.toDouble()),
  };
}

/// The figure is not what the caller saw: nothing was written.
final class _NotAsSeen implements Exception {
  const _NotAsSeen();
}

class HealthDayWrites {
  HealthDayWrites(this._db);
  final AppDatabase _db;

  static const _uuid = Uuid();

  /// The standing row of [date] as the screens show it to [owner], or null.
  Future<HealthDailyLogData?> standing(OwnerAtWrite owner, String date) async {
    final r = DayWrites.shown(
      await (selectOf(
        _db,
        owner,
        _db.healthDailyLogs,
      )..where((t) => t.date.equals(date))).get(),
      (r) => r.ownerRef,
      owner.rowOwner,
    );
    return r == null || r.deletedAt != null ? null : r;
  }

  /// L2-080 — ONE journaled write: [figure] of [date] becomes [value] (0:
  /// none) while it still is what [asSeen] accepts; the rest of the row
  /// stays. Null: it is not, and nothing was written.
  Future<WriteResult?> changeFigure(
    JournaledWriter gate,
    OwnerAtWrite owner,
    String date,
    HealthDayFigure figure, {
    required bool Function(num now) asSeen,
    required num value,
  }) async {
    if (value != 0) HealthValueConsent.check(owner.scope);
    final seen = await standing(owner, date);
    if (seen == null || !asSeen(figure.of(seen))) return null;
    var refused = false;
    final r = await gate.run(
      TxWrite(
        kind: Kinds042.healthDay,
        op: WriteOp.update,
        recordId: Kinds042.healthDayId(owner.scope, date),
        ownerRef: owner.ownerRef,
        source: WriteSource.ui,
        occurredAt: DateTime.now().toUtc().millisecondsSinceEpoch,
        idempotencyKey: 'list-health-day-${_uuid.v4()}',
      ),
      () async {
        // Read again inside the write.
        final now = await standing(owner, date);
        if (now == null || !asSeen(figure.of(now))) {
          refused = true;
          throw const _NotAsSeen();
        }
        // A row without an owner stays as it is; the change is the owner's
        // own row of the day, shown before it (as in [DayWrites]).
        final bare = now.ownerRef != owner.rowOwner;
        await _db
            .into(_db.healthDailyLogs)
            .insertOnConflictUpdate(
              figure
                  ._put(now, value)
                  .copyWith(
                    ownerRef: owner.rowOwner,
                    id: bare ? _uuid.v4() : now.id,
                    updatedAt: DateTime.now(),
                  ),
            );
      },
    );
    return refused ? null : r;
  }

  /// Adds [ml] to the water of [date] of [owner] (a new row when there is
  /// none; an archived day is not brought back). [check] runs before and
  /// after the change inside the write; a throw there rolls all of it back.
  Future<void> addWater(
    OwnerAtWrite owner,
    String date,
    int ml,
    DateTime now, {
    void Function()? check,
  }) async {
    HealthValueConsent.check(owner.scope);
    await ownedGateWrite<void>(
      _db,
      kind: Kinds042.healthDay,
      op: WriteOp.update,
      recordId: Kinds042.healthDayId(owner.scope, date),
      owner: owner,
      occurredAt: now,
      body: () async {
        check?.call();
        final saved = await _db
            .into(_db.healthDailyLogs)
            .insertReturning(
              HealthDailyLogsCompanion.insert(
                ownerRef: Value(owner.rowOwner),
                date: date,
                caloriesConsumed: 0,
                protein: 0,
                carbs: 0,
                fats: 0,
                waterMl: ml,
                sleepHours: 0,
                workoutCompleted: false,
                cardioMinutes: 0,
                stretchCompleted: false,
                id: const Uuid().v4(),
                createdAt: now,
                updatedAt: now,
              ),
              onConflict: DoUpdate(
                (old) => HealthDailyLogsCompanion.custom(
                  waterMl: old.waterMl + Variable(ml),
                  updatedAt: Variable(now),
                ),
                target: [
                  _db.healthDailyLogs.ownerRef,
                  _db.healthDailyLogs.date,
                ],
                // An archived day is not permission to restore private data.
                where: (old) => old.deletedAt.isNull(),
              ),
            );
        check?.call();
        final actual =
            await (selectOf(_db, owner, _db.healthDailyLogs)..where(
                  (row) =>
                      row.date.equals(date) &
                      row.ownerRef.equals(owner.rowOwner),
                ))
                .getSingleOrNull();
        if (actual != saved) throw StateError('Water record was not saved');
        check?.call();
      },
    );
  }
}

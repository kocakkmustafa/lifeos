/// L2-042 — water of the first onboarding step added to the health row of
/// one day, behind the write gate ([Kinds042.healthDay]: the row of one owner
/// and date, unique together).
library;

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/domain/write_gate/write_types.dart' show WriteOp;

class HealthDayWrites {
  HealthDayWrites(this._db);
  final AppDatabase _db;

  /// Adds [ml] to the water of [date] of [owner] (a new row when there is
  /// none; an archived day is not brought back). [check] runs before and
  /// after the change inside the write; a throw there rolls all of it back.
  Future<void> addWater(
    OwnerAtWrite owner,
    String date,
    int ml,
    DateTime now, {
    void Function()? check,
  }) => ownedGateWrite<void>(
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
              target: [_db.healthDailyLogs.ownerRef, _db.healthDailyLogs.date],
              // An archived day is not permission to restore private data.
              where: (old) => old.deletedAt.isNull(),
            ),
          );
      check?.call();
      final actual =
          await (selectOf(_db, owner, _db.healthDailyLogs)..where(
                (row) =>
                    row.date.equals(date) & row.ownerRef.equals(owner.rowOwner),
              ))
              .getSingleOrNull();
      if (actual != saved) throw StateError('Water record was not saved');
      check?.call();
    },
  );
}

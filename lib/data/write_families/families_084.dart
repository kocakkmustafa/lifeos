/// L2-084 — the gate families of a life plan told in a story: the plan (one
/// long-term goal row with its progress rows) and one progress row under a
/// plan. Join the gate's families with the release step; until then only the
/// strip's own gate in tests holds them.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/life_plan_story_writes.dart'
    show kLifePlanKind, kLifePlanProgressKind;
import 'package:lifeos/data/write_families/families_042.dart'
    show kTxOwnerNowField, txOwnerNow;
import 'package:lifeos/domain/write_gate/journaled_write.dart';

/// The gate's own read of ONE record, whatever its owner: [TxFamily.read]
/// and [TxFamily.restore] run inside the gate's transaction and must see the
/// record as it is, so that the gate compares its owner key with the write's
/// or the undo's (`kTxOwnerField`, [kTxOwnerNowField]). A writer reads
/// through `selectOf`.
SimpleSelectStatement<T, D> _recordSelect<T extends Table, D>(
  AppDatabase db,
  TableInfo<T, D> table,
) => db.select(table);

DeleteStatement<T, D> _recordDelete<T extends Table, D>(
  AppDatabase db,
  TableInfo<T, D> table,
) => db.delete(table);

/// The gate's family of [kLifePlanKind]: the goal row with its progress
/// rows, `{"ownerRef": .., "_owner_now": .., "goal": {...}, "progress":
/// [...]}` ordered by id, or null when none of it exists. A progress step
/// written after the plan, or bare rows taken over by an account, change the
/// plan's state, so the gate refuses an undo that would take them away.
class LifePlanFamily implements TxFamily {
  LifePlanFamily(this._db);
  final AppDatabase _db;

  @override
  String get kind => kLifePlanKind;

  @override
  Future<Map<String, Object?>?> read(String recordId) async {
    final goal = await (_recordSelect(
      _db,
      _db.longTermGoals,
    )..where((t) => t.id.equals(recordId))).getSingleOrNull();
    final logs =
        await (_recordSelect(_db, _db.goalProgressLogs)
              ..where((t) => t.goalId.equals(recordId))
              ..orderBy([(t) => OrderingTerm(expression: t.id)]))
            .get();
    if (goal == null && logs.isEmpty) return null;
    return {
      if (goal != null) kTxOwnerField: goal.ownerRef,
      if (goal != null) kTxOwnerNowField: txOwnerNow(goal.ownerRef),
      'goal': goal?.toJson(),
      'progress': [for (final l in logs) l.toJson()],
    };
  }

  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    await (_recordDelete(
      _db,
      _db.goalProgressLogs,
    )..where((t) => t.goalId.equals(recordId))).go();
    await (_recordDelete(
      _db,
      _db.longTermGoals,
    )..where((t) => t.id.equals(recordId))).go();
    if (state == null) return;
    final goal = state['goal'];
    if (goal is Map) {
      await _db
          .into(_db.longTermGoals)
          .insert(LongTermGoalData.fromJson(Map<String, dynamic>.from(goal)));
    }
    final logs = state['progress'];
    if (logs is List) {
      for (final l in logs) {
        await _db
            .into(_db.goalProgressLogs)
            .insert(
              GoalProgressLogData.fromJson(Map<String, dynamic>.from(l as Map)),
            );
      }
    }
  }
}

/// The gate's family of [kLifePlanProgressKind]: one progress row with the
/// owner of its plan under [kTxOwnerField] and [kTxOwnerNowField] (the row
/// has no owner column of its own), or null.
class LifePlanProgressFamily implements TxFamily {
  LifePlanProgressFamily(this._db);
  final AppDatabase _db;

  @override
  String get kind => kLifePlanProgressKind;

  @override
  Future<Map<String, Object?>?> read(String recordId) async {
    final log = await (_recordSelect(
      _db,
      _db.goalProgressLogs,
    )..where((t) => t.id.equals(recordId))).getSingleOrNull();
    if (log == null) return null;
    final goal = await (_recordSelect(
      _db,
      _db.longTermGoals,
    )..where((t) => t.id.equals(log.goalId))).getSingleOrNull();
    return {
      if (goal != null) kTxOwnerField: goal.ownerRef,
      if (goal != null) kTxOwnerNowField: txOwnerNow(goal.ownerRef),
      'progress': log.toJson(),
    };
  }

  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    await (_recordDelete(
      _db,
      _db.goalProgressLogs,
    )..where((t) => t.id.equals(recordId))).go();
    final log = state?['progress'];
    if (log is Map) {
      await _db
          .into(_db.goalProgressLogs)
          .insert(GoalProgressLogData.fromJson(Map<String, dynamic>.from(log)));
    }
  }
}

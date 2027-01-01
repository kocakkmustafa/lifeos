/// L2-084 — the gate families of a life plan told in a story: the plan (one
/// long-term goal row with its progress rows) and one progress row under a
/// plan. The gate of the start holds them (`life_plan_binding.dart`). For an
/// owner handed over to the record store (L2-229) the same states are read
/// from and put back to the records.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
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
class LifePlanFamily implements OwnedTxFamily {
  LifePlanFamily(this._db)
    : _goals = SingleStoreRows(_db, _db.longTermGoals),
      _steps = SingleStoreRows(_db, _db.goalProgressLogs);
  final AppDatabase _db;
  final SingleStoreRows<$LongTermGoalsTable, LongTermGoalData> _goals;
  final SingleStoreRows<$GoalProgressLogsTable, GoalProgressLogData> _steps;

  @override
  Future<Map<String, Object?>?> readOf(String ownerRef, String recordId) async {
    if (!await _goals.holds(ownerRef)) return read(recordId);
    return _state(
      await _goals.byId(ownerRef, recordId),
      [...await _steps.active(ownerRef, of: recordId, deletedToo: true)]
        ..sort((a, b) => a.id.compareTo(b.id)),
    );
  }

  @override
  Future<void> restoreOf(
    String ownerRef,
    String recordId,
    Map<String, Object?>? state,
  ) async {
    if (!await _goals.holds(ownerRef)) return restore(recordId, state);
    final (goal, logs) = _rowsOf(state);
    // The goal first: a step needs it.
    if (goal != null) await _goals.put(ownerRef, recordId, goal);
    // What the state does not know was made after it: taken back.
    for (final l in await _steps.active(
      ownerRef,
      of: recordId,
      deletedToo: true,
    )) {
      if (!logs.any((x) => x.id == l.id)) {
        await _steps.put(ownerRef, l.id, null);
      }
    }
    for (final l in logs) {
      await _steps.put(ownerRef, l.id, l);
    }
    if (goal == null) await _goals.put(ownerRef, recordId, null);
  }

  static Map<String, Object?>? _state(
    LongTermGoalData? goal,
    List<GoalProgressLogData> logs,
  ) => goal == null && logs.isEmpty
      ? null
      : {
          if (goal != null) kTxOwnerField: goal.ownerRef,
          if (goal != null) kTxOwnerNowField: txOwnerNow(goal.ownerRef),
          'goal': goal?.toJson(),
          'progress': [for (final l in logs) l.toJson()],
        };

  static (LongTermGoalData?, List<GoalProgressLogData>) _rowsOf(
    Map<String, Object?>? state,
  ) {
    final goal = state?['goal'], logs = state?['progress'];
    return (
      goal is Map
          ? LongTermGoalData.fromJson(Map<String, dynamic>.from(goal))
          : null,
      [
        if (logs is List)
          for (final l in logs)
            GoalProgressLogData.fromJson(Map<String, dynamic>.from(l as Map)),
      ],
    );
  }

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
    return _state(goal, logs);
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
    final (goal, logs) = _rowsOf(state);
    if (goal != null) await _db.into(_db.longTermGoals).insert(goal);
    for (final l in logs) {
      await _db.into(_db.goalProgressLogs).insert(l);
    }
  }
}

/// The gate's family of [kLifePlanProgressKind]: one progress row with the
/// owner of its plan under [kTxOwnerField] and [kTxOwnerNowField] (the row
/// has no owner column of its own), or null.
class LifePlanProgressFamily implements OwnedTxFamily {
  LifePlanProgressFamily(this._db)
    : _steps = SingleStoreRows(_db, _db.goalProgressLogs);
  final AppDatabase _db;
  final SingleStoreRows<$GoalProgressLogsTable, GoalProgressLogData> _steps;

  @override
  Future<Map<String, Object?>?> readOf(String ownerRef, String recordId) async {
    if (!await _steps.holds(ownerRef)) return read(recordId);
    final log = await _steps.byId(ownerRef, recordId);
    return log == null
        ? null
        : {
            kTxOwnerField: ownerRef,
            kTxOwnerNowField: ownerRef,
            'progress': log.toJson(),
          };
  }

  @override
  Future<void> restoreOf(
    String ownerRef,
    String recordId,
    Map<String, Object?>? state,
  ) async {
    if (!await _steps.holds(ownerRef)) return restore(recordId, state);
    final log = state?['progress'];
    await _steps.put(
      ownerRef,
      recordId,
      log is Map
          ? GoalProgressLogData.fromJson(Map<String, dynamic>.from(log))
          : null,
    );
  }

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

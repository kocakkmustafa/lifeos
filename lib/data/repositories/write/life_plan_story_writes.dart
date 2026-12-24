/// L2-084 — the Drift writes of a life plan told in a story: a project, a
/// vision or an education plan (one long-term goal row) and a progress step
/// under one of the owner's plans (one goal progress row). Each is ONE
/// journaled write through the gate the strip hands over, with the story key
/// as idempotency key, so the strip gets the journal id back and the gate's
/// undo restores the state before.
///
/// A plan is a life goal, never a finance goal: nothing here touches the
/// finance tables.
library;

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Journal kind of a plan with its progress rows (record id = the goal id).
const kLifePlanKind = 'life_plan';

/// Journal kind of one progress row under a plan (record id = the row id).
const kLifePlanProgressKind = 'life_plan_progress';

/// What a plan is, kept in the goal's `linked_module` column.
const lifePlanTypes = ['project', 'vision', 'education'];

/// Record ids made from the story's record id: never random, so a retry
/// finds the same rows.
String lifePlanIdOf(String storyRecordId) =>
    const Uuid().v5(Namespace.url.value, 'lifeos:life_plan:$storyRecordId');
String lifePlanProgressIdOf(String storyRecordId) => const Uuid().v5(
  Namespace.url.value,
  'lifeos:life_plan_progress:$storyRecordId',
);

/// The plan a write needs is gone, or one of that name came meanwhile:
/// nothing was written.
final class _Refused implements Exception {
  const _Refused(this.why);
  final String why;
}

/// One story write of a plan or a progress step.
class LifePlanStoryWrite {
  const LifePlanStoryWrite({
    required this.gate,
    required this.owner,
    required this.key,
    required this.storyRecordId,
    required this.source,
    required this.occurredAt,
  });
  final JournaledWriter gate;

  /// Taken once by the caller; its [OwnerAtWrite.ownerRef] is the journal's.
  final OwnerAtWrite owner;
  final String key;
  final String storyRecordId;
  final WriteSource source;
  final DateTime occurredAt;
}

class LifePlanStoryWrites {
  LifePlanStoryWrites(this._db);
  final AppDatabase _db;

  /// The owner's plans of the three types (not deleted), oldest first.
  Future<List<LongTermGoalData>> activePlans(OwnerAtWrite owner) =>
      (selectOf(_db, owner, _db.longTermGoals)
            ..where(
              (t) => t.deletedAt.isNull() & t.linkedModule.isIn(lifePlanTypes),
            )
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
          .get();

  /// Progress rows (not deleted) of the owner's plan [goalId], oldest first;
  /// empty for a plan that is not the owner's.
  Future<List<GoalProgressLogData>> progressOf(
    OwnerAtWrite owner,
    String goalId,
  ) =>
      (selectOf(_db, owner, _db.goalProgressLogs)
            ..where((t) => t.goalId.equals(goalId) & t.deletedAt.isNull())
            ..orderBy([
              (t) => OrderingTerm(expression: t.date),
              (t) => OrderingTerm(expression: t.createdAt),
            ]))
          .get();

  /// A new plan; refused when the owner has an active plan of the same name
  /// ([keyOf], any type) that this item did not make itself: a progress step
  /// names its plan by name, so two plans never share one.
  Future<WriteResult> writePlan(
    LifePlanStoryWrite w, {
    required String type,
    required String title,
    required String Function(String) keyOf,
    required String horizon,
    required String targetDate,
    required DateTime now,
  }) {
    final id = lifePlanIdOf(w.storyRecordId);
    return _run(
      w,
      kind: kLifePlanKind,
      recordId: id,
      body: () async {
        final same = (await activePlans(
          w.owner,
        )).where((g) => g.id != id && keyOf(g.title) == keyOf(title));
        if (same.isNotEmpty) throw const _Refused('exists');
        final earlier = await (selectOf(
          _db,
          w.owner,
          _db.longTermGoals,
        )..where((t) => t.id.equals(id))).getSingleOrNull();
        if (earlier != null) throw const _Refused('exists');
        await _db
            .into(_db.longTermGoals)
            .insert(
              LongTermGoalsCompanion.insert(
                id: id,
                horizon: horizon,
                title: Value(title),
                description: title,
                targetDate: targetDate,
                linkedModule: Value(type),
                createdAt: now,
                updatedAt: now,
                ownerRef: Value(w.owner.rowOwner),
              ),
            );
      },
    );
  }

  /// A progress step under the owner's active plan [goalId] on [day].
  Future<WriteResult> writeProgress(
    LifePlanStoryWrite w, {
    required String goalId,
    required double percent,
    required String day,
    required DateTime now,
  }) {
    final id = lifePlanProgressIdOf(w.storyRecordId);
    return _run(
      w,
      kind: kLifePlanProgressKind,
      recordId: id,
      body: () async {
        final plan =
            await (selectOf(_db, w.owner, _db.longTermGoals)..where(
                  (t) =>
                      t.id.equals(goalId) &
                      t.deletedAt.isNull() &
                      t.linkedModule.isIn(lifePlanTypes),
                ))
                .getSingleOrNull();
        if (plan == null) throw const _Refused('gone');
        await _db
            .into(_db.goalProgressLogs)
            .insert(
              GoalProgressLogsCompanion.insert(
                id: id,
                goalId: goalId,
                date: day,
                progressPercent: percent,
                createdAt: now,
                updatedAt: now,
              ),
            );
      },
    );
  }

  Future<WriteResult> _run(
    LifePlanStoryWrite w, {
    required String kind,
    required String recordId,
    required Future<void> Function() body,
  }) async {
    _Refused? refused;
    final r = await w.gate.run(
      TxWrite(
        kind: kind,
        op: WriteOp.create,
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
      // A refusal wrote nothing and is no fault to try again.
      return WriteResult(status: WriteStatus.rejected, error: why.why);
    }
    return r;
  }
}

/// The gate's family of [kLifePlanKind]: the goal row with its progress
/// rows, `{"ownerRef": .., "goal": {...}, "progress": [...]}` ordered by id,
/// or null when none of it exists. A progress step written after the plan
/// changes the plan's state, so the gate refuses an undo of the plan that
/// would take it away. Joins the gate's families with the release step.
class LifePlanFamily implements TxFamily {
  LifePlanFamily(this._db);
  final AppDatabase _db;

  @override
  String get kind => kLifePlanKind;

  @override
  Future<Map<String, Object?>?> read(String recordId) async {
    final goal = await (_db.select(
      _db.longTermGoals,
    )..where((t) => t.id.equals(recordId))).getSingleOrNull();
    final logs =
        await (_db.select(_db.goalProgressLogs)
              ..where((t) => t.goalId.equals(recordId))
              ..orderBy([(t) => OrderingTerm(expression: t.id)]))
            .get();
    if (goal == null && logs.isEmpty) return null;
    return {
      if (goal != null) kTxOwnerField: goal.ownerRef,
      'goal': goal?.toJson(),
      'progress': [for (final l in logs) l.toJson()],
    };
  }

  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    await (_db.delete(
      _db.goalProgressLogs,
    )..where((t) => t.goalId.equals(recordId))).go();
    await (_db.delete(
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
/// owner of its plan under [kTxOwnerField] (the row has no owner column of
/// its own), or null. Joins the gate's families with the release step.
class LifePlanProgressFamily implements TxFamily {
  LifePlanProgressFamily(this._db);
  final AppDatabase _db;

  @override
  String get kind => kLifePlanProgressKind;

  @override
  Future<Map<String, Object?>?> read(String recordId) async {
    final log = await (_db.select(
      _db.goalProgressLogs,
    )..where((t) => t.id.equals(recordId))).getSingleOrNull();
    if (log == null) return null;
    final goal = await (_db.select(
      _db.longTermGoals,
    )..where((t) => t.id.equals(log.goalId))).getSingleOrNull();
    return {
      if (goal != null) kTxOwnerField: goal.ownerRef,
      'progress': log.toJson(),
    };
  }

  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    await (_db.delete(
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

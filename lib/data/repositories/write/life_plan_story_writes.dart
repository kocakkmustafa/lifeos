/// L2-084 — the Drift writes of a life plan told in a story: a project, a
/// vision or an education plan (one long-term goal row) and a progress step
/// under one of the owner's plans (one goal progress row). Each is ONE
/// journaled write through the gate the strip hands over, with the story key
/// as idempotency key, so the strip gets the journal id back and the gate's
/// undo restores the state before.
///
/// L2-229: for an owner handed over to the record store the same writes go
/// there, and only there; asked inside each write.
///
/// A plan is a life goal, never a finance goal: nothing here touches the
/// finance tables.
library;

import 'package:drift/drift.dart';
import 'package:lifeos/application/story/circumflex.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/life_plan_rows.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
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
  LifePlanStoryWrites(this._db)
    : _rows = LifePlanRows(_db),
      _plans = SingleStoreRows(_db, _db.longTermGoals),
      _steps = SingleStoreRows(_db, _db.goalProgressLogs);
  final AppDatabase _db;
  final LifePlanRows _rows;
  final SingleStoreRows<$LongTermGoalsTable, LongTermGoalData> _plans;
  final SingleStoreRows<$GoalProgressLogsTable, GoalProgressLogData> _steps;

  /// The owner's plans of the three types (not deleted), oldest first.
  Future<List<LongTermGoalData>> activePlans(OwnerAtWrite owner) async => [
    for (final g in await _rows.goals(owner, byMade: true))
      if (lifePlanTypes.contains(g.linkedModule)) g,
  ];

  /// Progress rows (not deleted) of the owner's plan [goalId], oldest first;
  /// empty for a plan that is not the owner's.
  Future<List<GoalProgressLogData>> progressOf(
    OwnerAtWrite owner,
    String goalId,
  ) => _rows.steps(owner, of: goalId);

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
        final earlier = await _rows.goal(w.owner, id);
        if (earlier != null) throw const _Refused('exists');
        final moved = await _plans.holds(w.owner.ownerRef);
        final row = LongTermGoalsCompanion.insert(
          id: id,
          horizon: horizon,
          title: Value(title),
          description: title,
          targetDate: targetDate,
          linkedModule: Value(type),
          createdAt: now,
          updatedAt: now,
          ownerRef: Value(moved ? w.owner.ownerRef : w.owner.rowOwner),
        );
        if (moved) return _plans.insert(w.owner.ownerRef, row);
        await _db.into(_db.longTermGoals).insert(row);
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
        if (!(await activePlans(w.owner)).any((p) => p.id == goalId)) {
          throw const _Refused('gone');
        }
        final row = GoalProgressLogsCompanion.insert(
          id: id,
          goalId: goalId,
          date: day,
          progressPercent: percent,
          createdAt: now,
          updatedAt: now,
        );
        if (await _steps.holds(w.owner.ownerRef)) {
          return _steps.insert(w.owner.ownerRef, row);
        }
        await _db.into(_db.goalProgressLogs).insert(row);
      },
    );
  }

  /// The owner's standing step [id] with its standing plan; null when one of
  /// them is gone.
  Future<({LongTermGoalData plan, GoalProgressLogData step})?> standingStep(
    OwnerAtWrite owner,
    String id,
  ) async {
    final step = await _rows.step(owner, id);
    if (step == null) return null;
    for (final g in await activePlans(owner)) {
      if (g.id == step.goalId) return (plan: g, step: step);
    }
    return null;
  }

  Future<LongTermGoalData> _standingPlan(LifePlanStoryWrite w) async =>
      (await activePlans(
        w.owner,
      )).where((g) => g.id == w.storyRecordId).firstOrNull ??
      (throw const _Refused('gone'));

  Future<void> _writePlanRow(
    LifePlanStoryWrite w,
    LongTermGoalsCompanion change,
  ) async {
    if (await _plans.holds(w.owner.ownerRef)) {
      if (!await _plans.update(w.owner.ownerRef, w.storyRecordId, change)) {
        throw const _Refused('gone');
      }
      return;
    }
    final n = await (updateOf(
      _db,
      w.owner,
      _db.longTermGoals,
    )..where((t) => t.id.equals(w.storyRecordId))).write(change);
    if (n != 1) throw const _Refused('gone');
  }

  Future<void> _writeStepRow(
    LifePlanStoryWrite w,
    GoalProgressLogsCompanion change,
  ) async {
    if (await standingStep(w.owner, w.storyRecordId) == null) {
      throw const _Refused('gone');
    }
    if (await _steps.holds(w.owner.ownerRef)) {
      if (!await _steps.update(w.owner.ownerRef, w.storyRecordId, change)) {
        throw const _Refused('gone');
      }
      return;
    }
    final n = await (updateOf(
      _db,
      w.owner,
      _db.goalProgressLogs,
    )..where((t) => t.id.equals(w.storyRecordId))).write(change);
    if (n != 1) throw const _Refused('gone');
  }

  /// L2-080 — a correction of the owner's standing plan
  /// [LifePlanStoryWrite.storyRecordId]. Refused when another plan has the
  /// name. A description of its own and, with the horizon unchanged, the
  /// target day stay.
  Future<WriteResult> amendPlan(
    LifePlanStoryWrite w, {
    required String type,
    required String title,
    required String Function(String) keyOf,
    required String horizon,
    required String Function(DateTime made) targetDateFrom,
    required DateTime now,
  }) => _run(
    w,
    kind: kLifePlanKind,
    op: WriteOp.update,
    recordId: w.storyRecordId,
    body: () async {
      final old = await _standingPlan(w);
      // Only a new name can meet another plan's.
      if (renameMeets(title, old.title, [
        for (final g in await activePlans(w.owner))
          if (g.id != old.id) g.title,
      ], keyOf)) {
        throw const _Refused('exists');
      }
      await _writePlanRow(
        w,
        LongTermGoalsCompanion(
          title: Value(title),
          description: old.description == old.title
              ? Value(title)
              : const Value.absent(),
          linkedModule: Value(type),
          horizon: Value(horizon),
          targetDate: old.horizon == horizon
              ? const Value.absent()
              : Value(targetDateFrom(old.createdAt)),
          updatedAt: Value(now),
        ),
      );
    },
  );

  /// Marks the owner's standing plan deleted; its progress rows stay.
  Future<WriteResult> removePlan(
    LifePlanStoryWrite w, {
    required DateTime now,
  }) => _run(
    w,
    kind: kLifePlanKind,
    op: WriteOp.delete,
    recordId: w.storyRecordId,
    body: () async {
      await _standingPlan(w);
      await _writePlanRow(
        w,
        LongTermGoalsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
      );
    },
  );

  /// A correction of the owner's standing progress step.
  Future<WriteResult> amendProgress(
    LifePlanStoryWrite w, {
    required double percent,
    required String day,
    required DateTime now,
  }) => _run(
    w,
    kind: kLifePlanProgressKind,
    op: WriteOp.update,
    recordId: w.storyRecordId,
    body: () => _writeStepRow(
      w,
      GoalProgressLogsCompanion(
        progressPercent: Value(percent),
        date: Value(day),
        updatedAt: Value(now),
      ),
    ),
  );

  /// Marks the owner's standing progress step deleted.
  Future<WriteResult> removeProgress(
    LifePlanStoryWrite w, {
    required DateTime now,
  }) => _run(
    w,
    kind: kLifePlanProgressKind,
    op: WriteOp.delete,
    recordId: w.storyRecordId,
    body: () => _writeStepRow(
      w,
      GoalProgressLogsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    ),
  );

  Future<WriteResult> _run(
    LifePlanStoryWrite w, {
    required String kind,
    required String recordId,
    WriteOp op = WriteOp.create,
    required Future<void> Function() body,
  }) async {
    _Refused? refused;
    final r = await w.gate.run(
      TxWrite(
        kind: kind,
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
      // A refusal wrote nothing and is no fault to try again.
      return WriteResult(status: WriteStatus.rejected, error: why.why);
    }
    return r;
  }
}

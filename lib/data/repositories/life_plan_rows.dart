/// L2-229 — the long-term goals of one owner, the steps towards them and the
/// runs of programs, for every screen, story and question that reads them:
/// from the record store once the owner was handed over, else from the old
/// tables.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';

class LifePlanRows {
  LifePlanRows(this._db)
    : _goals = SingleStoreRows(_db, _db.longTermGoals),
      _steps = SingleStoreRows(_db, _db.goalProgressLogs),
      _runs = SingleStoreRows(_db, _db.programEnrollments);

  final AppDatabase _db;
  final SingleStoreRows<$LongTermGoalsTable, LongTermGoalData> _goals;
  final SingleStoreRows<$GoalProgressLogsTable, GoalProgressLogData> _steps;
  final SingleStoreRows<$ProgramEnrollmentsTable, ProgramEnrollmentData> _runs;

  /// Every goal; the one made first comes first with [byMade].
  Future<List<LongTermGoalData>> goals(
    OwnerAtWrite o, {
    bool byMade = false,
  }) async {
    if (await _goals.holds(o.ownerRef)) return _goals.active(o.ownerRef);
    final rows = selectOf(_db, o, _db.longTermGoals)
      ..where((t) => t.deletedAt.isNull());
    if (byMade) rows.orderBy([(t) => OrderingTerm(expression: t.createdAt)]);
    return rows.get();
  }

  /// The goal [id], deleted or not.
  Future<LongTermGoalData?> goal(OwnerAtWrite o, String id) async =>
      await _goals.holds(o.ownerRef)
      ? _goals.byId(o.ownerRef, id)
      : (selectOf(
          _db,
          o,
          _db.longTermGoals,
        )..where((t) => t.id.equals(id))).getSingleOrNull();

  /// Every step, or those of the goal [of], by day and by the time each was
  /// made.
  Future<List<GoalProgressLogData>> steps(
    OwnerAtWrite o, {
    String? of,
    bool newestFirst = false,
  }) async {
    if (await _steps.holds(o.ownerRef)) {
      return _steps.active(
        o.ownerRef,
        of: of,
        by: 'date',
        thenByMade: true,
        descending: newestFirst,
      );
    }
    final mode = newestFirst ? OrderingMode.desc : OrderingMode.asc;
    final rows = selectOf(_db, o, _db.goalProgressLogs)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([
        (t) => OrderingTerm(expression: t.date, mode: mode),
        (t) => OrderingTerm(expression: t.createdAt, mode: mode),
      ]);
    if (of != null) rows.where((t) => t.goalId.equals(of));
    return rows.get();
  }

  /// The standing step [id].
  Future<GoalProgressLogData?> step(OwnerAtWrite o, String id) async {
    if (await _steps.holds(o.ownerRef)) {
      final row = await _steps.byId(o.ownerRef, id);
      return row?.deletedAt == null ? row : null;
    }
    return (selectOf(
      _db,
      o,
      _db.goalProgressLogs,
    )..where((t) => t.id.equals(id) & t.deletedAt.isNull())).getSingleOrNull();
  }

  /// Every run of a program, the newest first; only the active ones with
  /// [active].
  Future<List<ProgramEnrollmentData>> runs(
    OwnerAtWrite o, {
    bool active = false,
  }) async {
    if (await _runs.holds(o.ownerRef)) {
      return [
        for (final r in await _runs.active(o.ownerRef, descending: true))
          if (!active || r.status == 'active') r,
      ];
    }
    final rows = selectOf(_db, o, _db.programEnrollments)
      ..where((e) => e.deletedAt.isNull())
      ..orderBy([(e) => OrderingTerm.desc(e.createdAt)]);
    if (active) rows.where((e) => e.status.equals('active'));
    return rows.get();
  }
}

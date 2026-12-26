/// L2-072 — the finance goal port of the story over the finance goals table
/// the goals screen reads (never the life goals). Reads serve the signed-in
/// owner only; the write runs inside the gate's transaction, and the goal
/// family of L2-043 puts the row back on undo. A new goal has nothing saved
/// yet (no amount, contribution or date is guessed); a change touches only
/// the target, in the goal's own currency.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/application/story/kinds/expense_kind.dart'
    show fromMinor;
import 'package:lifeos/application/story/kinds/finance_story_words.dart'
    show StoryRowEditor;
import 'package:lifeos/application/story/kinds/finance_goal_kind.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/story/finance_story_rows.dart';

class DriftFinanceGoalPort
    implements FinanceGoalPort, StoryRowEditor<FinanceGoalRecord> {
  DriftFinanceGoalPort(
    this._db, {
    String Function()? scope,
    DateTime Function()? clock,
  }) : _scope = scope ?? ScopeService.currentScope,
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final String Function() _scope;
  final DateTime Function() _clock;

  Expression<bool> _active($FinanceGoalsTable t, OwnerAtWrite o) =>
      t.deletedAt.isNull() & t.ownerRef.equals(o.ownerRef);

  @override
  Future<List<FinanceGoalRecord>> goals(String ownerRef) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    final rows = await (selectOf(
      _db,
      o,
      _db.financeGoals,
    )..where((t) => _active(t, o))).get();
    return [
      for (final r in rows)
        FinanceGoalRecord(
          id: r.id,
          name: r.name,
          target: savedMoney(r.targetAmount, r.currency),
        ),
    ];
  }

  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    FinanceGoalRecord row, {
    required bool create,
  }) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    final now = _clock().toUtc();
    final target = fromMinor(row.target.minor, row.target.currency);
    if (create) {
      await _db
          .into(_db.financeGoals)
          .insert(
            FinanceGoalsCompanion.insert(
              id: recordId,
              ownerRef: Value(o.ownerRef),
              name: row.name,
              targetAmount: target,
              currency: Value(row.target.currency),
              createdAt: now,
              updatedAt: now,
            ),
          );
      return;
    }
    // Only the target, and only in the goal's own currency: its saved
    // amount is never put under another currency.
    final n =
        await (updateOf(_db, o, _db.financeGoals)..where(
              (t) =>
                  t.id.equals(recordId) &
                  t.currency.equals(row.target.currency) &
                  _active(t, o),
            ))
            .write(
              FinanceGoalsCompanion(
                targetAmount: Value(target),
                updatedAt: Value(now),
              ),
            );
    if (n != 1) throw const FinanceStoryRowGone();
  }

  /// L2-080 — a correction asked in the history: every told value of the
  /// row, by its id. An amount that did not change stays exactly as saved.
  @override
  Future<void> amend(
    String ownerRef,
    String recordId,
    FinanceGoalRecord row,
  ) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    final old = (await goals(
      ownerRef,
    )).where((r) => r.id == recordId).firstOrNull;
    if (old == null) throw const FinanceStoryRowGone();
    final n =
        await (updateOf(_db, o, _db.financeGoals)..where(
              (t) =>
                  t.id.equals(recordId) &
                  t.currency.equals(row.target.currency) &
                  _active(t, o),
            ))
            .write(
              FinanceGoalsCompanion(
                name: Value(row.name),
                targetAmount: row.target == old.target
                    ? const Value.absent()
                    : Value(fromMinor(row.target.minor, row.target.currency)),
                updatedAt: Value(_clock().toUtc()),
              ),
            );
    if (n != 1) throw const FinanceStoryRowGone();
  }

  @override
  Future<void> remove(String ownerRef, String recordId) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    final now = _clock().toUtc();
    final n =
        await (updateOf(
          _db,
          o,
          _db.financeGoals,
        )..where((t) => t.id.equals(recordId) & _active(t, o))).write(
          FinanceGoalsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
        );
    if (n != 1) throw const FinanceStoryRowGone();
  }
}

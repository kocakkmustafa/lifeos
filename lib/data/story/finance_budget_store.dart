/// L2-071 — the budget port of the story over the budgets table the budget
/// screen reads (one monthly limit per category). Reads serve the signed-in
/// owner only; the write runs inside the gate's transaction (the kind's
/// writer calls it from `gatedStoryWrite`), and the budget family of L2-043
/// puts the row back on undo.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart'
    show fromMinor;
import 'package:lifeos/application/story/kinds/finance_story_words.dart'
    show StoryRowEditor;
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/story/finance_story_rows.dart';

class DriftFinanceBudgetPort
    implements FinanceBudgetPort, StoryRowEditor<BudgetRecord> {
  DriftFinanceBudgetPort(
    this._db, {
    String Function()? scope,
    DateTime Function()? clock,
  }) : _scope = scope ?? ScopeService.currentScope,
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final String Function() _scope;
  final DateTime Function() _clock;

  @override
  Future<List<BudgetRecord>> budgets(String ownerRef) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    final rows =
        await (selectOf(_db, o, _db.financeBudgets)..where(
              (t) => t.deletedAt.isNull() & t.ownerRef.equals(o.ownerRef),
            ))
            .get();
    return [
      for (final r in rows)
        BudgetRecord(
          id: r.id,
          category: r.category,
          limit: savedMoney(r.monthlyLimit, r.currency),
        ),
    ];
  }

  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    BudgetRecord row, {
    required bool create,
  }) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    final now = _clock().toUtc();
    final limit = fromMinor(row.limit.minor, row.limit.currency);
    if (create) {
      await _db
          .into(_db.financeBudgets)
          .insert(
            FinanceBudgetsCompanion.insert(
              id: recordId,
              ownerRef: Value(o.ownerRef),
              category: row.category,
              monthlyLimit: limit,
              currency: Value(row.limit.currency),
              createdAt: now,
              updatedAt: now,
            ),
          );
      return;
    }
    // The limit only, in the budget's own currency: never silently another.
    final n =
        await (updateOf(_db, o, _db.financeBudgets)..where(
              (t) =>
                  t.id.equals(recordId) &
                  t.currency.equals(row.limit.currency) &
                  t.deletedAt.isNull() &
                  t.ownerRef.equals(o.ownerRef),
            ))
            .write(
              FinanceBudgetsCompanion(
                monthlyLimit: Value(limit),
                updatedAt: Value(now),
              ),
            );
    if (n != 1) throw const FinanceStoryRowGone();
  }

  /// L2-080 — a correction asked in the history: every told value of the
  /// row, by its id. An amount that did not change stays exactly as saved.
  @override
  Future<void> amend(String ownerRef, String recordId, BudgetRecord row) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    final old = (await budgets(
      ownerRef,
    )).where((r) => r.id == recordId).firstOrNull;
    if (old == null) throw const FinanceStoryRowGone();
    final n =
        await (updateOf(_db, o, _db.financeBudgets)..where(
              (t) =>
                  t.id.equals(recordId) &
                  t.currency.equals(row.limit.currency) &
                  t.deletedAt.isNull() &
                  t.ownerRef.equals(o.ownerRef),
            ))
            .write(
              FinanceBudgetsCompanion(
                category: Value(row.category),
                monthlyLimit: row.limit == old.limit
                    ? const Value.absent()
                    : Value(fromMinor(row.limit.minor, row.limit.currency)),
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
        await (updateOf(_db, o, _db.financeBudgets)..where(
              (t) =>
                  t.id.equals(recordId) &
                  t.deletedAt.isNull() &
                  t.ownerRef.equals(o.ownerRef),
            ))
            .write(
              FinanceBudgetsCompanion(
                deletedAt: Value(now),
                updatedAt: Value(now),
              ),
            );
    if (n != 1) throw const FinanceStoryRowGone();
  }
}

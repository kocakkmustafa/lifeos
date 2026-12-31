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
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/story/finance_story_rows.dart';

class DriftFinanceBudgetPort
    implements FinanceBudgetPort, StoryRowEditor<BudgetRecord> {
  DriftFinanceBudgetPort(
    this._db, {
    String Function()? scope,
    DateTime Function()? clock,
  }) : _scope = scope ?? ScopeService.currentScope,
       _clock = clock ?? DateTime.now,
       _records = SingleStoreRows(_db, _db.financeBudgets);

  final AppDatabase _db;
  final String Function() _scope;
  final DateTime Function() _clock;

  /// The rows of an owner that was handed over to the record store (L2-229).
  final SingleStoreRows<$FinanceBudgetsTable, FinanceBudgetData> _records;

  Future<List<FinanceBudgetData>> _active(OwnerAtWrite o) async =>
      await _records.holds(o.ownerRef)
      ? _records.active(o.ownerRef)
      : (selectOf(_db, o, _db.financeBudgets)..where(
              (t) => t.deletedAt.isNull() & t.ownerRef.equals(o.ownerRef),
            ))
            .get();

  /// Writes [to] over the owner's active row [id] (in [currency], when one is
  /// named: a saved amount is never put under another currency).
  Future<void> _change(
    OwnerAtWrite o,
    String id,
    FinanceBudgetsCompanion to, {
    String? currency,
  }) async {
    if (await _records.holds(o.ownerRef)) {
      final done = await _records.update(
        o.ownerRef,
        id,
        to,
        when: (r) => currency == null || r.currency == currency,
      );
      if (!done) throw const FinanceStoryRowGone();
      return;
    }
    final n =
        await (updateOf(_db, o, _db.financeBudgets)..where(
              (t) =>
                  t.id.equals(id) &
                  (currency == null
                      ? const Constant(true)
                      : t.currency.equals(currency)) &
                  t.deletedAt.isNull() &
                  t.ownerRef.equals(o.ownerRef),
            ))
            .write(to);
    if (n != 1) throw const FinanceStoryRowGone();
  }

  @override
  Future<List<BudgetRecord>> budgets(String ownerRef) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    final rows = await _active(o);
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
      final made = FinanceBudgetsCompanion.insert(
        id: recordId,
        ownerRef: Value(o.ownerRef),
        category: row.category,
        monthlyLimit: limit,
        currency: Value(row.limit.currency),
        createdAt: now,
        updatedAt: now,
      );
      if (await _records.holds(o.ownerRef)) {
        await _records.insert(o.ownerRef, made);
      } else {
        await _db.into(_db.financeBudgets).insert(made);
      }
      return;
    }
    // The limit only, in the budget's own currency: never silently another.
    await _change(
      o,
      recordId,
      FinanceBudgetsCompanion(
        monthlyLimit: Value(limit),
        updatedAt: Value(now),
      ),
      currency: row.limit.currency,
    );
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
    await _change(
      o,
      recordId,
      FinanceBudgetsCompanion(
        category: Value(row.category),
        monthlyLimit: row.limit == old.limit
            ? const Value.absent()
            : Value(fromMinor(row.limit.minor, row.limit.currency)),
        updatedAt: Value(_clock().toUtc()),
      ),
      currency: row.limit.currency,
    );
  }

  @override
  Future<void> remove(String ownerRef, String recordId) async {
    final o = financeStoryOwner(_scope(), ownerRef);
    final now = _clock().toUtc();
    await _change(
      o,
      recordId,
      FinanceBudgetsCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
  }
}

/// L2-062 — binds the expense kind to the finance family: one journaled
/// movement per expense, derived rows by its settle, sums read by the finance
/// screens' own repository. Built without Riverpod from the database passed
/// to the write gate start; bound at start whatever the release switch says.
library;

import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/finance_story_words.dart'
    show activeFinanceOwner;
import 'package:lifeos/core/services/finance_rules_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/money_entry_rows.dart';
import 'package:lifeos/data/sources/saved_movements.dart';
import 'package:lifeos/data/repositories/write/finance_story_expense_store.dart';
import 'package:lifeos/domain/finance/finance_rule.dart' as rules;
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_story_expense.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/story/finance_expense_port.dart';

/// The profile currency is read from the database (asynchronous) while the
/// port asks for it synchronously: it is read just before each call that
/// needs it and handed over through [_Currency].
class _Currency {
  String code = 'USD';
}

class _ProfileCurrencyExpensePort extends FinanceExpensePort {
  _ProfileCurrencyExpensePort(
    super.expense,
    super.planning,
    _Currency cur, {
    super.movements,
  }) : _planning = planning,
       _cur = cur,
       super(currency: () => cur.code);

  final FinancePlanningRepository _planning;
  final _Currency _cur;

  Future<void> _refresh() async {
    // The finance profile's currency; the finance screens' default without
    // a profile is USD.
    _cur.code = await _planning.profileCurrency() ?? 'USD';
  }

  @override
  Future<WriteResult> writeMovement(
    KindWriteContext c, {
    required Money amount,
    required String day,
    required bool income,
    required String note,
  }) async {
    await _refresh();
    return super.writeMovement(
      c,
      amount: amount,
      day: day,
      income: income,
      note: note,
    );
  }

  @override
  Future<Map<String, num>> spend(
    String ownerRef,
    String day,
    TotalPeriod p,
  ) async {
    await _refresh();
    return super.spend(ownerRef, day, p);
  }
}

/// A brain cell that keeps nothing: the brain store lives in the widget tree
/// (Riverpod) and is not reachable from the start; the strip row and the
/// movement are unaffected.
class _NoBrainCell implements SpendingBrainCell {
  const _NoBrainCell();
  @override
  Future<void> add(double amount, DateTime day, String mutationId) async {}
  @override
  Future<void> remove(DateTime day, String mutationId) async {}
}

/// The category the signed-in owner's rules give an expense with [note], or
/// null. A new service each time: one kept from before a reset reads nothing.
String? financeRuleCategory(String note, double amount) => FinanceRulesService()
    .apply(
      rules.FinanceTransaction(
        merchant: note,
        description: note,
        amount: amount,
      ),
    )
    .category;

/// Binds the finance expense port over [db]. [brain] is the derived brain
/// cell of the day's spending (default: none).
void bindExpensePort(AppDatabase db, {SpendingBrainCell? brain}) {
  final planning = FinancePlanningRepository(db);
  ExpenseMovementPorts.current = _ProfileCurrencyExpensePort(
    FinanceStoryExpense(
      FinanceStoryExpenseStore(db),
      FinanceRepository(money: MoneyEntryRows(db)),
      brain ?? const _NoBrainCell(),
      FinanceBridgeJournal(),
      categoryOf: financeRuleCategory,
    ),
    planning,
    _Currency(),
    // L2-160: the same expense told again meets the saved one (a conflict,
    // never a second movement by default); only the signed-in owner's rows.
    movements: SavedMovementsOn(
      db,
      currency: (owner) async => owner == activeFinanceOwner()
          ? await planning.profileCurrency() ?? 'USD'
          : null,
    ).call,
  );
}

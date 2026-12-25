/// L2-071 — the budget kind meets the budgets table of the finance family.
/// Bound at start whatever the release switch says; the switch only decides
/// whether the story offers the kind.
library;

import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/story/finance_budget_store.dart';

void bindFinanceBudget(AppDatabase db) {
  FinanceBudgetPorts.current = DriftFinanceBudgetPort(db);
}

void unbindFinanceBudget() {
  FinanceBudgetPorts.current = null;
}

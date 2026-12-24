/// L2-072 — the finance goal kind meets the finance goals table. Bound at
/// start whatever the release switch says; the switch only decides whether
/// the story offers the kind.
library;

import 'package:lifeos/application/story/kinds/finance_goal_kind.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/story/finance_goal_store.dart';

void bindFinanceGoal(AppDatabase db) {
  FinanceGoalPorts.current = DriftFinanceGoalPort(db);
}

void unbindFinanceGoal() {
  FinanceGoalPorts.current = null;
}

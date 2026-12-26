/// L2-080 — the history's readers by kind id:
/// budget, savings goal, subscription, holding, category rule.
library;

import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/kinds/finance_goal_kind.dart';
import 'package:lifeos/application/story/kinds/finance_rule_kind.dart';
import 'package:lifeos/application/story/kinds/portfolio_kind.dart';
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/story/finance_record_readers.dart';

/// The readers go through the ports the kinds write with, so they need no
/// handle of their own.
Map<String, StoryRecordReader> financeRecordReaders(AppDatabase db) => {
  budgetKind: const BudgetRecordReader(),
  financeGoalKind: const FinanceGoalRecordReader(),
  subscriptionKind: const SubscriptionRecordReader(),
  portfolioKind: const PortfolioRecordReader(),
  financeRuleKind: FinanceRuleRecordReader(),
};

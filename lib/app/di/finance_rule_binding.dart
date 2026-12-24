/// L2-070 — the rule kind meets the finance rules box: its store, its gate
/// family (so a rule told in chat is journaled and undone whole) and the
/// owner's movements its preview reads. Bound at start whatever the release
/// switch says; the switch only decides whether the story offers the kind.
library;

import 'package:lifeos/application/story/kinds/finance_rule_kind.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/story/finance_rule_store.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';

/// The gate family of the rules, over the store bound at the time of the
/// write or the undo.
List<TxFamily> financeRuleFamilies() => const [
  FinanceRuleFamily(BoundFinanceRuleStore()),
];

void bindFinanceRules(AppDatabase db) {
  FinanceRuleStores.current = const HiveFinanceRuleStore();
  FinanceRulePreviewSources.current = DriftRulePreviewRows(db);
}

void unbindFinanceRules() {
  FinanceRuleStores.current = null;
  FinanceRulePreviewSources.current = null;
}

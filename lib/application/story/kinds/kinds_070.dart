import 'package:lifeos/application/story/kinds/finance_rule_kind.dart';
import 'package:lifeos/domain/story/story_kind.dart';

/// Kinds of L2-070 for the story slice (requests/L2-062.md section 5).
/// Only the session of L2-070 writes this file. The rule kind is off; its
/// store and the preview's rows are bound at start (`bindFinanceRules`).
List<StoryKind> kinds070() => [
  FinanceRuleKind(store: const BoundFinanceRuleStore()),
];

import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/domain/story/story_kind.dart';

/// Kinds of L2-071 for the story slice (requests/L2-062.md section 5).
/// Only the session of L2-071 writes this file. The budget is off; its store
/// is bound through [FinanceBudgetPorts] at start.
List<StoryKind> kinds071() => [BudgetKind()];

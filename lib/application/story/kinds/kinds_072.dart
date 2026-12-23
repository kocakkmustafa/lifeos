import 'package:lifeos/application/story/kinds/finance_goal_kind.dart';
import 'package:lifeos/domain/story/story_kind.dart';

/// Kinds of L2-072 for the story slice (requests/L2-062.md section 5).
/// Only the session of L2-072 writes this file. The finance goal is off; its
/// store is bound through [FinanceGoalPorts] at start.
List<StoryKind> kinds072() => [FinanceGoalKind()];

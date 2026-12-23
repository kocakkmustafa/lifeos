import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/domain/story/story_kind.dart';

/// Kinds of L2-062 for the story slice (requests/L2-062.md section 5): the
/// expense and the measure. Both are off.
List<StoryKind> kinds062() => [ExpenseKind(), MeasureKind()];

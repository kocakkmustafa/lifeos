import 'package:lifeos/application/story/kinds/meal_kind.dart';
import 'package:lifeos/domain/story/story_kind.dart';

/// Kinds of L2-076 for the story slice (requests/L2-062.md section 5): the
/// meal. Off.
/// Only the session of L2-076 writes this file.
List<StoryKind> kinds076() => [MealKind()];

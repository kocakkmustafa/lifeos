import 'package:lifeos/application/story/kinds/workout_kind.dart';
import 'package:lifeos/domain/story/story_kind.dart';

/// Kinds of L2-075 for the story slice (requests/L2-062.md section 5): the
/// workout. Off.
/// Only the session of L2-075 writes this file.
List<StoryKind> kinds075() => [WorkoutKind()];

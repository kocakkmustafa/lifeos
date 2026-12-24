import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/domain/story/story_kind.dart';

/// Kinds of L2-081 for the story slice (requests/L2-062.md section 5).
/// Only the session of L2-081 writes this file. Off until its release step.
List<StoryKind> kinds081() => [TaskKind()];

import 'package:lifeos/application/story/kinds/person_kind.dart';
import 'package:lifeos/domain/story/story_kind.dart';

/// Kinds of L2-083 for the story slice (requests/L2-062.md section 5).
/// Only the session of L2-083 writes this file. Off until its release step.
List<StoryKind> kinds083() => [PersonKind()];

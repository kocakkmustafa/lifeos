import 'package:lifeos/application/story/kinds/body_kind.dart';
import 'package:lifeos/domain/story/story_kind.dart';

/// Kinds of L2-077 for the story slice (requests/L2-062.md section 5): the
/// body measure. Off.
/// Only the session of L2-077 writes this file.
List<StoryKind> kinds077() => [BodyKind()];

import 'package:lifeos/application/story/kinds/tracker_kind.dart';
import 'package:lifeos/domain/story/story_kind.dart';

/// Kinds of L2-068 for the story slice (requests/L2-062.md section 5): the
/// tracker. Off; its store port is bound at the start of the write gate.
/// Only the session of L2-068 writes this file.
List<StoryKind> kinds068() => [TrackerKind()];

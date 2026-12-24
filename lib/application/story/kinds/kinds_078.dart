import 'package:lifeos/application/story/kinds/vitals_kind.dart';
import 'package:lifeos/domain/story/story_kind.dart';

/// Kinds of L2-078 for the story slice (requests/L2-062.md section 5): pulse
/// and blood pressure. Off.
/// Only the session of L2-078 writes this file.
List<StoryKind> kinds078() => [VitalsKind()];

import 'package:lifeos/application/story/kinds/life_plan_kind.dart';
import 'package:lifeos/domain/story/story_kind.dart';

/// Kinds of L2-084 for the story slice (requests/L2-062.md section 5).
/// Only the session of L2-084 writes this file. Off until its release step;
/// the port ([LifePlanStoryPorts]) and the gate families
/// (`LifePlanFamily`, `LifePlanProgressFamily`) are bound at start
/// (`life_plan_binding.dart`) whatever the release says.
List<StoryKind> kinds084() => [LifePlanKind(), LifePlanProgressKind()];

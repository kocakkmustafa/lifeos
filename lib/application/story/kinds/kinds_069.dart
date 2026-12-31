import 'package:lifeos/application/story/kinds/category_kind.dart';
import 'package:lifeos/application/story/kinds/plan_kind.dart';
import 'package:lifeos/domain/story/story_kind.dart';

/// Kinds of L2-069 for the story slice (requests/L2-062.md section 5): the
/// category and the plan of an existing category. Off; their store ports are
/// bound at the start of the write gate.
/// Only the session of L2-069 writes this file.
List<StoryKind> kinds069() => [CategoryKind(), PlanKind()];

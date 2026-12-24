/// L2-082 — binds the routine kind (a routine or meditation said in the
/// story) to the routines family. The writes go through the gate bound at
/// start; nothing in this path touches notifications. Bound at start
/// whatever the release switch says.
library;

import 'package:lifeos/application/story/kinds/routine_kind.dart';
import 'package:lifeos/application/story/kinds/routine_story_port.dart';
import 'package:lifeos/data/database/app_database.dart';

void bindRoutineStoryPort(AppDatabase db) {
  RoutineStoryPorts.current = GateRoutineStoryPort(db);
}

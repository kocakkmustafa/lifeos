/// L2-081 — binds the task kind to the record store: one journaled write per
/// told task through the gate (its family [TaskRecordFamily] joins the gate's
/// families), reads of open and done tasks for the active owner only. Bound
/// whatever the release switch says; the switch only decides whether the
/// kind is offered.
library;

import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/application/story/kinds/task_story_port.dart';
import 'package:lifeos/data/database/app_database.dart';

void bindTaskStoryPort(AppDatabase db) {
  TaskStoryPorts.current = GateTaskStoryPort(db);
}

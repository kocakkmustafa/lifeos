/// L2-068, L2-069 — the tracker, category and plan kinds of the story meet
/// the stores of the trackers and plans screens: the same free limit, the
/// same queue and the same sync after a write. One port serves trackers and
/// categories, they live in one store. Bound at the write gate start whatever
/// the release of the kinds says; without it each kind answers noGate.
library;

import 'package:lifeos/application/story/kinds/category_kind.dart';
import 'package:lifeos/application/story/kinds/plan_kind.dart';
import 'package:lifeos/application/story/kinds/plan_story_port.dart';
import 'package:lifeos/application/story/kinds/tracker_kind.dart';
import 'package:lifeos/application/story/kinds/tracker_story_port.dart';

void bindTrackerStoryPorts() {
  final trackers = GateTrackerStoryPort.product();
  TrackerStoryPorts.current = trackers;
  CategoryStoryPorts.current = trackers;
  PlanStoryPorts.current = GatePlanStoryPort.product();
}

/// Drops the ports (a new database, a test).
void unbindTrackerStoryPorts() {
  TrackerStoryPorts.current = null;
  CategoryStoryPorts.current = null;
  PlanStoryPorts.current = null;
}

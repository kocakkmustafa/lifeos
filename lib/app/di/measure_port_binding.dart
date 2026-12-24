/// L2-062 — binds the measure kind (water, sleep, source workouts) to the
/// health day-entry family. The writes go through the gate bound at start
/// (`TrackerEntryGateWriter.executor`); without it the kind answers noGate.
/// Bound at start whatever the release switch says.
library;

import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/features/story/health_measure_port.dart';

void bindMeasurePort() {
  MeasureEntryPorts.current = HealthMeasurePort();
}

/// L2-084 — the life plan kinds meet the long-term goals table: their port
/// and their two gate families (a plan with its progress, one progress step),
/// so that a plan told in chat is journaled and undone exactly. Bound at
/// start whatever the release of the kinds says; the release only decides
/// whether the story offers them.
library;

import 'package:lifeos/application/story/kinds/life_plan_kind.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/story/life_plan_story_port.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';

/// The gate families of the plan kinds over [db].
List<TxFamily> lifePlanFamilies(AppDatabase db) => [
  LifePlanFamily(db),
  LifePlanProgressFamily(db),
];

void bindLifePlan(AppDatabase db) {
  LifePlanStoryPorts.current = GateLifePlanStoryPort(db);
}

void unbindLifePlan() {
  LifePlanStoryPorts.current = null;
}

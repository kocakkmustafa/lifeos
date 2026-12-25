/// L2-224 — the stores of the decision screens, per owner.
library;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/data/decisions/experiment_store.dart';
import 'package:lifeos/data/decisions/weekly_goal_store.dart';

final weeklyGoalStoreProvider = Provider<WeeklyGoalStore>(
  (ref) => const WeeklyGoalStore(),
);

final experimentStoreProvider = Provider<ExperimentStore>(
  (ref) => const ExperimentStore(),
);

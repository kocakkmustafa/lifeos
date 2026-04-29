import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/application/providers/compute_providers.dart';
import 'package:lifeos/application/compute/day_closure_service.dart';

/// Composition root: routine compute (pure) and day closure (DB). Domain does not import DB.


final dayClosureServiceProvider = Provider<DayClosureService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  final compute = ref.watch(routineComputeProvider);
  return DayClosureService(db, compute);
});

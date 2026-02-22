import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/database/database_provider.dart';
import 'routine_compute_service.dart';
import 'day_closure_service.dart';

// ── Pure compute ──────────────────────────────────────────────────────

final routineComputeProvider = Provider<RoutineComputeService>((ref) {
  return const RoutineComputeService();
});

// ── Day closure (DB access) ───────────────────────────────────────────

final dayClosureServiceProvider = Provider<DayClosureService>((ref) {
  final db = ref.watch(appDatabaseV2Provider);
  final compute = ref.watch(routineComputeProvider);
  return DayClosureService(db, compute);
});

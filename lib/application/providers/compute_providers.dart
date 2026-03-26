import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/domain/compute/routine_compute_service.dart';

final routineComputeProvider = Provider<RoutineComputeService>((ref) {
  return const RoutineComputeService();
});

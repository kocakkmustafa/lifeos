import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/features/health/data/models/routine_model.dart';

class RoutineManagementState {
  final List<RoutineModel> routines;
  final bool isLoading;
  final AppFailure? error;

  const RoutineManagementState({
    this.routines = const [],
    this.isLoading = false,
    this.error,
  });

  RoutineManagementState copyWith({
    List<RoutineModel>? routines,
    bool? isLoading,
    AppFailure? error,
  }) => RoutineManagementState(
    routines: routines ?? this.routines,
    isLoading: isLoading ?? this.isLoading,
    error: error,
  );
}

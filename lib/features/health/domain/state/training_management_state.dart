import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/features/health/data/models/training_program_model.dart';

class TrainingManagementState {
  final List<TrainingProgramModel> programs;
  final bool isLoading;
  final AppFailure? error;

  const TrainingManagementState({
    this.programs = const [],
    this.isLoading = false,
    this.error,
  });

  TrainingManagementState copyWith({
    List<TrainingProgramModel>? programs,
    bool? isLoading,
    AppFailure? error,
  }) => TrainingManagementState(
    programs: programs ?? this.programs,
    isLoading: isLoading ?? this.isLoading,
    error: error,
  );
}

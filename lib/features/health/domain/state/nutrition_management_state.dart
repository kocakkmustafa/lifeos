import 'package:lifeos/core/error/app_failure.dart';
import 'package:lifeos/features/health/data/models/nutrition_plan_model.dart';

class NutritionManagementState {
  final List<NutritionPlanModel> plans;
  final bool isLoading;
  final AppFailure? error;

  const NutritionManagementState({
    this.plans = const [],
    this.isLoading = false,
    this.error,
  });

  NutritionManagementState copyWith({
    List<NutritionPlanModel>? plans,
    bool? isLoading,
    AppFailure? error,
  }) => NutritionManagementState(
    plans: plans ?? this.plans,
    isLoading: isLoading ?? this.isLoading,
    error: error,
  );
}

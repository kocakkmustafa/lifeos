import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/models/health_dashboard_state.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/unified_health_index_engine.dart';

/// Clamp and normalize a nullable score 0–100 to progress 0.0–1.0.
double safePercent(double? value) {
  if (value == null || value.isNaN || !value.isFinite) return 0.0;
  return (value / 100.0).clamp(0.0, 1.0);
}

/// ViewModel for the Health Dashboard. All dashboard calculations live here;
/// UI only reads [HealthDashboardState] and never mutates it.
class HealthDashboardNotifier extends StateNotifier<HealthDashboardState> {
  HealthDashboardNotifier() : super(HealthDashboardState.initial);

  void setFromUhi(UHIv2Result result) {
    state = HealthDashboardState(
      activityProgress:
          safePercent(result.adjustedSubScores[HealthDimension.fitness]),
      dietProgress:
          safePercent(result.adjustedSubScores[HealthDimension.nutrition]),
      recoveryProgress:
          safePercent(result.adjustedSubScores[HealthDimension.strength]),
      sleepProgress:
          safePercent(result.adjustedSubScores[HealthDimension.sleep]),
      isLoading: false,
      errorMessage: null,
    );
  }

  void setLoading(bool loading) {
    state = state.copyWith(isLoading: loading);
  }

  void setError(String message) {
    state = state.copyWith(
      isLoading: false,
      errorMessage: message,
    );
  }
}

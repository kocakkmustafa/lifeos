import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';

/// Resolves conflicts between manual and automatic health data entries.
///
/// Strategy:
/// - Continuous biometric readings (HR, HRV, steps): auto/wearable wins
/// - Subjective ratings (mood, stress, RPE): manual wins
/// - Workouts: manual wins (user may have corrected auto-detected data)
/// - Nutrition: manual always (no auto source for nutrition)
class HealthConflictResolver {
  HealthConflictResolver._();

  /// Resolve which biometric reading to keep when both exist.
  static BiometricReading resolveBiometric(
    BiometricReading manual,
    BiometricReading auto,
  ) {
    // For continuous biometrics, auto-detected is more accurate
    if (_isContinuousMetric(auto.metricKey)) {
      return auto;
    }
    // For subjective metrics, manual is authoritative
    return manual;
  }

  /// Resolve workout record conflicts.
  static WorkoutRecord resolveWorkout(
    WorkoutRecord manual,
    WorkoutRecord auto,
  ) {
    // Manual entry takes precedence for workouts
    return manual;
  }

  /// Check if a metric key represents continuous/objective data.
  static bool _isContinuousMetric(String metricKey) {
    const continuousMetrics = {
      'heart_rate',
      'hrv',
      'resting_hr',
      'steps',
      'blood_oxygen',
      'active_minutes',
      'calories_burned',
    };
    return continuousMetrics.contains(metricKey.toLowerCase());
  }

  /// Determine the preferred source for a given metric type.
  static MetricDataSource preferredSource(String metricKey) {
    if (_isContinuousMetric(metricKey)) {
      return MetricDataSource.healthApi;
    }
    return MetricDataSource.manual;
  }
}

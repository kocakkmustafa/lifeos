/// Immutable state for the Health Dashboard.
///
/// All progress values are in [0.0, 1.0]. Never null; use 0.0 as fallback.
/// UI must not render when [isValid] is false (e.g. critical error).
class HealthDashboardState {
  final double activityProgress;
  final double dietProgress;
  final double recoveryProgress;
  final double sleepProgress;
  final bool isLoading;
  final String? errorMessage;

  const HealthDashboardState({
    this.activityProgress = 0.0,
    this.dietProgress = 0.0,
    this.recoveryProgress = 0.0,
    this.sleepProgress = 0.0,
    this.isLoading = false,
    this.errorMessage,
  });

  static HealthDashboardState get initial => const HealthDashboardState();

  /// Safe for UI: no null progress, no invalid numbers.
  bool get isValid =>
      errorMessage == null &&
      activityProgress >= 0.0 &&
      activityProgress <= 1.0 &&
      dietProgress >= 0.0 &&
      dietProgress <= 1.0 &&
      recoveryProgress >= 0.0 &&
      recoveryProgress <= 1.0 &&
      sleepProgress >= 0.0 &&
      sleepProgress <= 1.0;

  HealthDashboardState copyWith({
    double? activityProgress,
    double? dietProgress,
    double? recoveryProgress,
    double? sleepProgress,
    bool? isLoading,
    String? errorMessage,
  }) {
    return HealthDashboardState(
      activityProgress: activityProgress ?? this.activityProgress,
      dietProgress: dietProgress ?? this.dietProgress,
      recoveryProgress: recoveryProgress ?? this.recoveryProgress,
      sleepProgress: sleepProgress ?? this.sleepProgress,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

/// Nervous System Balance View — Autonomic Balance State Detection.
///
/// Provides a simplified autonomic nervous system balance insight
/// based on HRV trend, stress trend, and sleep trend.
///
/// States:
/// - RecoveryDominant: HRV up + stress low + sleep adequate
///   (parasympathetic-leaning)
/// - Balanced: stable HRV + adequate sleep
/// - SympatheticElevated: HRV down + stress up + sleep low
///   (sympathetic-leaning)
///
/// DISCLAIMER: This is a behavioral insight, not a clinical autonomic
/// nervous system assessment. It does not measure actual vagal tone.

/// Autonomic balance states.
enum AutonomicState { recoveryDominant, balanced, sympatheticElevated }

/// Result of autonomic balance analysis.
class AutonomicBalanceState {
  final double hrvTrend; // -100..+100 (negative = declining)
  final double stressTrend; // 0..100 (inverted: 100 = high stress)
  final double sleepTrend; // 0..100 (100 = excellent)
  final AutonomicState state;
  final String description;
  final String disclaimer;

  const AutonomicBalanceState({
    required this.hrvTrend,
    required this.stressTrend,
    required this.sleepTrend,
    required this.state,
    required this.description,
    this.disclaimer =
        'Behavioral insight based on trends. Not a clinical autonomic '
        'nervous system assessment.',
  });

  /// Label for UI display.
  String get stateLabel {
    switch (state) {
      case AutonomicState.recoveryDominant:
        return 'Recovery Dominant';
      case AutonomicState.balanced:
        return 'Balanced';
      case AutonomicState.sympatheticElevated:
        return 'Sympathetic Elevated';
    }
  }

  Map<String, dynamic> toJson() => {
        'hrvTrend': hrvTrend,
        'stressTrend': stressTrend,
        'sleepTrend': sleepTrend,
        'state': state.name,
        'description': description,
      };
}

/// Service for detecting autonomic balance state.
class AutonomicBalanceService {
  AutonomicBalanceService._();

  /// Detect autonomic balance state.
  ///
  /// [hrvValues]: recent HRV readings (ms) for trend computation
  /// [stressScore]: current stress health score (0-100, where 100 = no stress)
  /// [sleepAvgHours]: recent average sleep hours
  static AutonomicBalanceState detect({
    required List<double> hrvValues,
    required double stressScore,
    required double sleepAvgHours,
  }) {
    // Compute HRV trend as percentage change from baseline
    double hrvTrend = 0;
    if (hrvValues.length >= 7) {
      final baseline = _median(hrvValues.sublist(0, hrvValues.length ~/ 2));
      final recent = _median(hrvValues.sublist(hrvValues.length ~/ 2));
      if (baseline > 0) {
        hrvTrend = (recent - baseline) / baseline * 100;
      }
    }

    // Normalize inputs for state detection
    final hrvUp = hrvTrend > 5; // HRV improving
    final hrvDown = hrvTrend < -10; // HRV declining
    final stressHigh = stressScore < 40; // Low health score = high stress
    final stressLow = stressScore > 70; // High health score = low stress
    final sleepGood = sleepAvgHours >= 7.0;
    final sleepPoor = sleepAvgHours < 6.0;

    // State detection logic
    AutonomicState state;
    String description;

    if (hrvDown && stressHigh && sleepPoor) {
      state = AutonomicState.sympatheticElevated;
      description =
          'HRV declining, stress elevated, sleep insufficient. '
          'System shows signs of increased sympathetic activity. '
          'Consider prioritizing recovery.';
    } else if (hrvUp && stressLow && sleepGood) {
      state = AutonomicState.recoveryDominant;
      description =
          'HRV improving, stress well-managed, sleep adequate. '
          'System in favorable recovery state.';
    } else if (hrvDown && stressHigh) {
      state = AutonomicState.sympatheticElevated;
      description =
          'HRV declining and stress elevated. '
          'Consider stress management and sleep optimization.';
    } else if (hrvUp && stressLow) {
      state = AutonomicState.recoveryDominant;
      description =
          'HRV trending up with low stress. '
          'Favorable autonomic balance.';
    } else {
      state = AutonomicState.balanced;
      description =
          'Autonomic indicators within normal variation. '
          'No significant imbalance detected.';
    }

    // Normalize sleep to 0-100 for UI
    final sleepTrend = (sleepAvgHours / 9.0 * 100).clamp(0.0, 100.0);

    return AutonomicBalanceState(
      hrvTrend: hrvTrend,
      stressTrend: 100 - stressScore, // Invert: higher = more stress
      sleepTrend: sleepTrend,
      state: state,
      description: description,
    );
  }

  static double _median(List<double> values) {
    if (values.isEmpty) return 0;
    final sorted = [...values]..sort();
    final mid = sorted.length ~/ 2;
    return sorted.length.isOdd
        ? sorted[mid]
        : (sorted[mid - 1] + sorted[mid]) / 2;
  }
}

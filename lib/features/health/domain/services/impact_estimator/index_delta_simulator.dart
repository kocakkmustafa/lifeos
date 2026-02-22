/// Per-component delta from a behavioral change.
class ComponentDelta {
  final String componentName;
  final double deltaScore;
  final double weight;

  const ComponentDelta({
    required this.componentName,
    required this.deltaScore,
    required this.weight,
  });
}

/// Simulates UHIv2 index delta from behavioral changes.
///
/// Uses: targetChange * historicalSensitivity * componentWeight.
/// Clamps to realistic bounds (max ±8 for 30 days, ±3 for 7 days).
class IndexDeltaSimulator {
  IndexDeltaSimulator._();

  /// Max absolute delta for 30-day scenario.
  static const double maxDelta30Days = 8.0;

  /// Max absolute delta for 7-day scenario.
  static const double maxDelta7Days = 3.0;

  /// Simulate index delta from component sensitivities.
  ///
  /// [targetChange]: magnitude of behavior change (e.g., +30 min sleep).
  /// [historicalSensitivity]: ΔComponentScore per ΔBehavior unit (from 90-day data).
  /// [weight]: UHIv2 component weight from goal profile.
  static double simulateComponentDelta({
    required double targetChange,
    required double historicalSensitivity,
    required double weight,
  }) {
    final componentDelta = targetChange * historicalSensitivity;
    return componentDelta * weight;
  }

  /// Combine weighted deltas from multiple components (e.g., sleep affects Sleep + Stress).
  static double combineDeltas(List<ComponentDelta> deltas) {
    return deltas.fold(0.0, (sum, d) => sum + d.deltaScore * d.weight);
  }

  /// Clamp to realistic bounds per timeframe.
  static double clampDelta(double rawDelta, int timeframeDays) {
    final max = timeframeDays <= 7 ? maxDelta7Days : maxDelta30Days;
    return rawDelta.clamp(-max, max);
  }
}

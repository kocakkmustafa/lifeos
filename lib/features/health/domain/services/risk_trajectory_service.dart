/// Direction of a health metric trend.
enum TrendDirection { improving, stable, worsening }

/// Risk trend projection using rolling linear regression.
///
/// Uses ordinary least-squares linear regression over 90–180 day windows.
/// Projects 6-month forward trajectory for any time-series metric.
///
/// All projections are non-diagnostic trend indicators.
class RiskTrendProjection {
  final String metricType;
  final double slope;
  final TrendDirection direction;
  final double projection6Months;
  final double currentValue;
  final double confidence;
  final int dataPointCount;
  final String disclaimer;

  const RiskTrendProjection({
    required this.metricType,
    required this.slope,
    required this.direction,
    required this.projection6Months,
    required this.currentValue,
    required this.confidence,
    required this.dataPointCount,
    this.disclaimer = 'Projection based on trend. Not medical advice.',
  });

  /// Human-readable summary.
  String get summary {
    final pctChange = currentValue > 0
        ? ((projection6Months - currentValue) / currentValue * 100)
              .toStringAsFixed(1)
        : '0';
    final dirLabel = direction == TrendDirection.improving
        ? 'improving'
        : direction == TrendDirection.worsening
        ? 'worsening'
        : 'stable';
    return 'Current trajectory: $metricType $dirLabel '
        '($pctChange% projected over 6 months). '
        'Confidence: ${(confidence * 100).toStringAsFixed(0)}%.';
  }

  Map<String, dynamic> toJson() => {
    'metricType': metricType,
    'slope': slope,
    'direction': direction.name,
    'projection6Months': projection6Months,
    'currentValue': currentValue,
    'confidence': confidence,
    'dataPointCount': dataPointCount,
  };
}

/// Service for computing risk trajectory projections.
class RiskTrajectoryService {
  RiskTrajectoryService._();

  /// Minimum data points required for reasonable confidence.
  static const int minDataPoints = 5;

  /// Compute a risk trend projection for a time-series metric.
  ///
  /// [values]: list of (dayOffset, value) pairs where dayOffset is days
  ///           from the earliest measurement.
  /// [metricType]: label for the metric (e.g., 'systolic_bp', 'hba1c')
  /// [higherIsBetter]: if true, upward slope = improving; if false, upward = worsening
  static RiskTrendProjection computeProjection({
    required List<RiskDataPoint> values,
    required String metricType,
    bool higherIsBetter = false,
  }) {
    if (values.isEmpty) {
      return RiskTrendProjection(
        metricType: metricType,
        slope: 0,
        direction: TrendDirection.stable,
        projection6Months: 0,
        currentValue: 0,
        confidence: 0,
        dataPointCount: 0,
      );
    }

    if (values.length < minDataPoints) {
      final lastVal = values.last.value;
      return RiskTrendProjection(
        metricType: metricType,
        slope: 0,
        direction: TrendDirection.stable,
        projection6Months: lastVal,
        currentValue: lastVal,
        confidence: values.length / minDataPoints * 0.3,
        dataPointCount: values.length,
      );
    }

    // Ordinary least-squares linear regression
    final n = values.length;
    double sumX = 0, sumY = 0, sumXY = 0, sumX2 = 0;
    for (final p in values) {
      sumX += p.dayOffset;
      sumY += p.value;
      sumXY += p.dayOffset * p.value;
      sumX2 += p.dayOffset * p.dayOffset;
    }

    final denom = n * sumX2 - sumX * sumX;
    if (denom.abs() < 1e-10) {
      final lastVal = values.last.value;
      return RiskTrendProjection(
        metricType: metricType,
        slope: 0,
        direction: TrendDirection.stable,
        projection6Months: lastVal,
        currentValue: lastVal,
        confidence: 0.5,
        dataPointCount: n,
      );
    }

    final slope = (n * sumXY - sumX * sumY) / denom;
    final intercept = (sumY - slope * sumX) / n;

    // R-squared for confidence
    final meanY = sumY / n;
    double ssTot = 0, ssRes = 0;
    for (final p in values) {
      final predicted = intercept + slope * p.dayOffset;
      ssTot += (p.value - meanY) * (p.value - meanY);
      ssRes += (p.value - predicted) * (p.value - predicted);
    }
    final rSquared = ssTot > 0 ? 1 - (ssRes / ssTot) : 0.0;

    // Project 180 days forward from latest data point
    final latestDay = values.last.dayOffset;
    final projectedValue = intercept + slope * (latestDay + 180);
    final currentValue = intercept + slope * latestDay;

    // Determine direction
    // Threshold: slope must be > 0.5% of current value per 30 days to be non-stable
    final monthlyChange = slope * 30;
    final threshold = currentValue.abs() * 0.005;

    TrendDirection direction;
    if (monthlyChange.abs() < threshold) {
      direction = TrendDirection.stable;
    } else if (higherIsBetter) {
      direction = slope > 0
          ? TrendDirection.improving
          : TrendDirection.worsening;
    } else {
      direction = slope < 0
          ? TrendDirection.improving
          : TrendDirection.worsening;
    }

    // Confidence based on R², data count, and time span
    final timeSpan = values.last.dayOffset - values.first.dayOffset;
    final timeConfidence = (timeSpan / 90).clamp(0.0, 1.0);
    final countConfidence = (n / 10).clamp(0.0, 1.0);
    final confidence =
        (rSquared * 0.5 + timeConfidence * 0.25 + countConfidence * 0.25).clamp(
          0.0,
          1.0,
        );

    return RiskTrendProjection(
      metricType: metricType,
      slope: slope,
      direction: direction,
      projection6Months: projectedValue,
      currentValue: currentValue,
      confidence: confidence,
      dataPointCount: n,
    );
  }

  /// Helper to create data points from a list of (DateTime, double) pairs.
  static List<RiskDataPoint> toDataPoints(
    List<MapEntry<DateTime, double>> raw,
  ) {
    if (raw.isEmpty) return [];
    raw.sort((a, b) => a.key.compareTo(b.key));
    final origin = raw.first.key;
    return raw.map((e) {
      final days = e.key.difference(origin).inDays.toDouble();
      return RiskDataPoint(days, e.value);
    }).toList();
  }
}

/// Data point for regression computation.
class RiskDataPoint {
  final double dayOffset;
  final double value;
  const RiskDataPoint(this.dayOffset, this.value);
}

import 'package:lifeos/features/health/domain/services/risk_trajectory_service.dart';

/// Inflammation Watch — CRP Trend Monitoring.
///
/// Monitors C-Reactive Protein (CRP) trends over time.
/// Detects spikes beyond personal baseline and correlates with
/// training load and illness logs.
///
/// CRP reference ranges (general adult, hs-CRP):
///   < 1.0 mg/L — Low cardiovascular risk
///   1.0-3.0 mg/L — Moderate risk
///   > 3.0 mg/L — High risk (or acute inflammation)
///   > 10.0 mg/L — Likely acute cause (infection, injury)
///
/// DISCLAIMER: CRP interpretation requires clinical context.
/// This is a trend monitoring tool, not a diagnostic system.

/// Result of inflammation trend analysis.
class InflammationTrend {
  final List<CRPReading> crpValues;
  final TrendDirection trendDirection;
  final bool spikeDetected;
  final double? latestCRP;
  final double? baselineCRP;
  final String interpretation;
  final List<String> possibleCorrelations;
  final String disclaimer;

  const InflammationTrend({
    required this.crpValues,
    required this.trendDirection,
    required this.spikeDetected,
    this.latestCRP,
    this.baselineCRP,
    required this.interpretation,
    this.possibleCorrelations = const [],
    this.disclaimer =
        'CRP trends are for awareness only. Clinical interpretation '
        'requires healthcare provider evaluation.',
  });
}

/// A single CRP lab value.
class CRPReading {
  final DateTime date;
  final double valueMgL;
  const CRPReading({required this.date, required this.valueMgL});
}

/// Service for inflammation trend monitoring.
class InflammationWatchService {
  InflammationWatchService._();

  /// Analyze CRP trend.
  ///
  /// [crpReadings]: historical CRP values with dates
  /// [recentTrainingLoadSpike]: whether a training load spike was detected
  /// [recentIllnessLogged]: whether user logged a recent illness
  static InflammationTrend analyze({
    required List<CRPReading> crpReadings,
    bool recentTrainingLoadSpike = false,
    bool recentIllnessLogged = false,
  }) {
    if (crpReadings.isEmpty) {
      return const InflammationTrend(
        crpValues: [],
        trendDirection: TrendDirection.stable,
        spikeDetected: false,
        interpretation: 'No CRP data available.',
      );
    }

    final sorted = [...crpReadings]..sort((a, b) => a.date.compareTo(b.date));

    final latest = sorted.last.valueMgL;

    // Compute baseline (median of all except most recent)
    double baseline;
    if (sorted.length >= 3) {
      final older = sorted.sublist(0, sorted.length - 1);
      final vals = older.map((e) => e.valueMgL).toList()..sort();
      baseline = vals.length.isOdd
          ? vals[vals.length ~/ 2]
          : (vals[vals.length ~/ 2 - 1] + vals[vals.length ~/ 2]) / 2;
    } else {
      baseline = latest;
    }

    // Spike detection: latest > 2x baseline OR latest > 3.0 mg/L when baseline < 1.5
    final spikeDetected =
        (baseline > 0 && latest > baseline * 2) ||
        (baseline < 1.5 && latest > 3.0);

    // Trend direction
    TrendDirection direction;
    if (sorted.length < 3) {
      direction = TrendDirection.stable;
    } else {
      final dataPoints = RiskTrajectoryService.toDataPoints(
        sorted.map((r) => MapEntry(r.date, r.valueMgL)).toList(),
      );
      final projection = RiskTrajectoryService.computeProjection(
        values: dataPoints,
        metricType: 'crp',
        higherIsBetter: false,
      );
      direction = projection.direction;
    }

    // Interpretation
    String interpretation;
    if (spikeDetected) {
      interpretation =
          'CRP spike detected: ${latest.toStringAsFixed(1)} mg/L '
          '(baseline: ${baseline.toStringAsFixed(1)} mg/L). '
          'May indicate acute inflammation.';
    } else if (latest > 3.0) {
      interpretation =
          'CRP elevated at ${latest.toStringAsFixed(1)} mg/L (>3.0 mg/L). '
          'Consider discussing with healthcare provider.';
    } else if (latest > 1.0) {
      interpretation =
          'CRP in moderate range: ${latest.toStringAsFixed(1)} mg/L.';
    } else {
      interpretation =
          'CRP in normal range: ${latest.toStringAsFixed(1)} mg/L.';
    }

    // Possible correlations
    final correlations = <String>[];
    if (spikeDetected && recentTrainingLoadSpike) {
      correlations.add(
        'Training load spike detected around same period — '
        'may contribute to transient CRP elevation.',
      );
    }
    if (spikeDetected && recentIllnessLogged) {
      correlations.add(
        'Recent illness logged — likely contributor to CRP elevation.',
      );
    }

    return InflammationTrend(
      crpValues: sorted,
      trendDirection: direction,
      spikeDetected: spikeDetected,
      latestCRP: latest,
      baselineCRP: baseline,
      interpretation: interpretation,
      possibleCorrelations: correlations,
    );
  }
}

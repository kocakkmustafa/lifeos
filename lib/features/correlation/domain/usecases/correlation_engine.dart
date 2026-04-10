import 'dart:math';

/// Pearson correlation calculator and pattern detection engine.
class CorrelationEngine {
  /// Calculates Pearson correlation coefficient between two series.
  /// Returns a value between -1.0 and 1.0.
  /// Returns 0.0 if data is insufficient.
  double pearson(List<double> x, List<double> y) {
    if (x.length != y.length || x.length < 3) return 0.0;

    final n = x.length;
    final meanX = x.reduce((a, b) => a + b) / n;
    final meanY = y.reduce((a, b) => a + b) / n;

    double sumXY = 0, sumX2 = 0, sumY2 = 0;
    for (int i = 0; i < n; i++) {
      final dx = x[i] - meanX;
      final dy = y[i] - meanY;
      sumXY += dx * dy;
      sumX2 += dx * dx;
      sumY2 += dy * dy;
    }

    final denominator = sqrt(sumX2) * sqrt(sumY2);
    if (denominator == 0) return 0.0;
    return (sumXY / denominator).clamp(-1.0, 1.0);
  }

  /// Detects a negative spiral: 3+ consecutive days of decline in a metric.
  bool detectNegativeSpiral(List<double> values, {int threshold = 3}) {
    if (values.length < threshold + 1) return false;

    int consecutiveDeclines = 0;
    for (int i = 1; i < values.length; i++) {
      if (values[i] < values[i - 1]) {
        consecutiveDeclines++;
        if (consecutiveDeclines >= threshold) return true;
      } else {
        consecutiveDeclines = 0;
      }
    }
    return false;
  }

  /// Converts daily data into a correlation-ready matrix.
  /// Each key is a metric name, value is the daily series.
  Map<String, List<double>> buildMatrix({
    required List<double?> moods,
    required List<double?> energies,
    required List<double?> sleepQualities,
    required List<double?> sleepHours,
    required List<double?> workoutMinutes,
    required List<double?> spending,
  }) {
    final n = moods.length;
    final metrics = <String, List<double?>>{
      'mood': moods,
      'energy': energies,
      'sleep_quality': sleepQualities,
      'sleep_hours': sleepHours,
      'workout_minutes': workoutMinutes,
      'spending': spending,
    };

    // Fill nulls with series mean
    final result = <String, List<double>>{};
    for (final entry in metrics.entries) {
      final nonNull = entry.value.whereType<double>().toList();
      final mean = nonNull.isEmpty ? 0.0 : nonNull.reduce((a, b) => a + b) / nonNull.length;
      result[entry.key] = List.generate(
        n,
        (i) => entry.value[i] ?? mean,
      );
    }
    return result;
  }

  /// Calculates all pairwise correlations from a matrix.
  /// Returns a list of (metricA, metricB, coefficient) tuples.
  List<(String, String, double)> allPairwise(Map<String, List<double>> matrix) {
    final keys = matrix.keys.toList();
    final results = <(String, String, double)>[];

    for (int i = 0; i < keys.length; i++) {
      for (int j = i + 1; j < keys.length; j++) {
        final coeff = pearson(matrix[keys[i]]!, matrix[keys[j]]!);
        if (coeff.abs() > 0.3) {
          results.add((keys[i], keys[j], coeff));
        }
      }
    }

    results.sort((a, b) => b.$3.abs().compareTo(a.$3.abs()));
    return results;
  }
}

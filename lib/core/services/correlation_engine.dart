import 'dart:math';

// ─── MODEL CLASSES ──────────────────────────────────────────────────────────

class MetricSeries {
  final String id; // e.g., 'sleep_duration', 'stress_level'
  final String label; // e.g., 'Uyku Suresi'
  final String module; // 'health', 'education', 'finance', 'life'
  final Map<DateTime, double> values; // date -> value

  const MetricSeries({
    required this.id,
    required this.label,
    required this.module,
    required this.values,
  });

  /// Normalizes DateTime keys to date-only (strips time component).
  MetricSeries normalized() {
    final normalized = <DateTime, double>{};
    for (final entry in values.entries) {
      final dateOnly = DateTime(
        entry.key.year,
        entry.key.month,
        entry.key.day,
      );
      normalized[dateOnly] = entry.value;
    }
    return MetricSeries(
      id: id,
      label: label,
      module: module,
      values: normalized,
    );
  }
}

class CorrelationResult {
  final String metricA;
  final String metricB;
  final String labelA;
  final String labelB;
  final double coefficient; // -1 to 1
  final int sampleSize;
  final String insight; // human-readable Turkish string
  final DateTime computedAt;

  const CorrelationResult({
    required this.metricA,
    required this.metricB,
    required this.labelA,
    required this.labelB,
    required this.coefficient,
    required this.sampleSize,
    required this.insight,
    required this.computedAt,
  });

  /// Absolute strength of the correlation.
  double get strength => coefficient.abs();

  @override
  String toString() =>
      'CorrelationResult($metricA <-> $metricB, r=$coefficient, n=$sampleSize)';
}

// ─── CORRELATION ENGINE ─────────────────────────────────────────────────────

class CorrelationEngine {
  /// Minimum absolute r-value to consider a correlation significant.
  static const double significanceThreshold = 0.3;

  /// Minimum number of overlapping data points required.
  static const int minimumSampleSize = 7;

  /// Duration after which cached results are considered stale.
  static const Duration cacheTtl = Duration(hours: 6);

  // Cache
  List<CorrelationResult>? _cachedResults;
  DateTime? _cachedAt;

  /// Returns cached results if still fresh, otherwise `null`.
  List<CorrelationResult>? get cachedResults {
    if (_cachedResults != null && _cachedAt != null) {
      if (DateTime.now().difference(_cachedAt!) < cacheTtl) {
        return _cachedResults;
      }
    }
    return null;
  }

  /// Clears the internal cache.
  void clearCache() {
    _cachedResults = null;
    _cachedAt = null;
  }

  /// Computes correlations between all pairs of the given [metrics].
  ///
  /// Returns a descending-sorted list of significant correlations
  /// (|r| > [significanceThreshold], sample size >= [minimumSampleSize]).
  List<CorrelationResult> computeCorrelations(List<MetricSeries> metrics) {
    // Return cache if valid
    final cached = cachedResults;
    if (cached != null) return cached;

    final normalizedMetrics = metrics.map((m) => m.normalized()).toList();
    final results = <CorrelationResult>[];
    final now = DateTime.now();

    for (int i = 0; i < normalizedMetrics.length; i++) {
      for (int j = i + 1; j < normalizedMetrics.length; j++) {
        final a = normalizedMetrics[i];
        final b = normalizedMetrics[j];

        // Find overlapping dates
        final commonDates =
            a.values.keys.toSet().intersection(b.values.keys.toSet());

        if (commonDates.length < minimumSampleSize) continue;

        final valuesA = commonDates.map((d) => a.values[d]!).toList();
        final valuesB = commonDates.map((d) => b.values[d]!).toList();

        final r = _pearsonCorrelation(valuesA, valuesB);

        // Skip NaN (e.g., zero-variance series)
        if (r.isNaN) continue;

        if (r.abs() < significanceThreshold) continue;

        results.add(CorrelationResult(
          metricA: a.id,
          metricB: b.id,
          labelA: a.label,
          labelB: b.label,
          coefficient: double.parse(r.toStringAsFixed(3)),
          sampleSize: commonDates.length,
          insight: _generateInsight(a.label, b.label, r),
          computedAt: now,
        ));
      }
    }

    // Sort by absolute correlation strength (strongest first)
    results.sort((a, b) => b.strength.compareTo(a.strength));

    // Cache
    _cachedResults = results;
    _cachedAt = now;

    return results;
  }

  /// Returns the top [n] correlations from the computed results.
  List<CorrelationResult> topCorrelations(
    List<MetricSeries> metrics, {
    int n = 10,
  }) {
    final all = computeCorrelations(metrics);
    return all.take(n).toList();
  }

  // ─── PEARSON CORRELATION ────────────────────────────────────────────────

  /// Computes Pearson correlation coefficient between two value lists.
  ///
  /// Returns a value in [-1, 1]. Returns NaN if either series has zero variance.
  static double _pearsonCorrelation(List<double> x, List<double> y) {
    assert(x.length == y.length);

    final n = x.length;
    if (n == 0) return double.nan;

    final meanX = x.reduce((a, b) => a + b) / n;
    final meanY = y.reduce((a, b) => a + b) / n;

    double sumXY = 0;
    double sumX2 = 0;
    double sumY2 = 0;

    for (int i = 0; i < n; i++) {
      final dx = x[i] - meanX;
      final dy = y[i] - meanY;
      sumXY += dx * dy;
      sumX2 += dx * dx;
      sumY2 += dy * dy;
    }

    final denominator = sqrt(sumX2) * sqrt(sumY2);
    if (denominator == 0) return double.nan;

    return sumXY / denominator;
  }

  // ─── INSIGHT GENERATION ─────────────────────────────────────────────────

  /// Generates a human-readable Turkish insight string.
  static String _generateInsight(String labelA, String labelB, double r) {
    final strength = _strengthLabel(r.abs());
    final directionNoun = r > 0 ? 'pozitif' : 'negatif';

    // Strong correlations get a direct cause-like phrasing
    if (r.abs() >= 0.7) {
      if (r > 0) {
        return '$labelA arttiginda $labelB de belirgin sekilde artiyor ($strength $directionNoun iliski)';
      } else {
        return '$labelA arttiginda $labelB belirgin sekilde azaliyor ($strength $directionNoun iliski)';
      }
    }

    // Moderate correlations
    if (r.abs() >= 0.5) {
      if (r > 0) {
        return '$labelA ile $labelB arasinda orta duzey pozitif iliski var';
      } else {
        return '$labelA arttiginda $labelB azalma egilimi gosteriyor';
      }
    }

    // Weak correlations (0.3 - 0.5)
    if (r > 0) {
      return '$labelA ile $labelB arasinda hafif pozitif baglanti gozlemleniyor';
    } else {
      return '$labelA ile $labelB arasinda hafif negatif baglanti gozlemleniyor';
    }
  }

  /// Returns a Turkish strength descriptor for the given |r| value.
  static String _strengthLabel(double absR) {
    if (absR >= 0.8) return 'cok guclu';
    if (absR >= 0.6) return 'guclu';
    if (absR >= 0.4) return 'orta';
    return 'zayif';
  }
}

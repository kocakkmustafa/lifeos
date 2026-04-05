import 'dart:math' as math;
import 'package:lifeos/core/storage/hive_service.dart';

/// PERMA Wellbeing Model service.
///
/// Based on Seligman 2011: Five dimensions of wellbeing
/// References:
/// - Seligman, M. E. (2011). Flourish: A visionary new understanding of happiness and well-being.
///   New York: Free Press.
///
/// The five dimensions:
/// - Positive Emotion (pleasure, joy, satisfaction)
/// - Engagement (flow, absorption, concentration)
/// - Relationships (social connection, love, support)
/// - Meaning (purpose, values, contribution)
/// - Accomplishment (achievement, growth, mastery)
class PERMAService {
  const PERMAService();

  // ─── Dimension Definitions ──────────────────────────────────────────────

  static const List<String> dimensions = [
    'positive_emotion',
    'engagement',
    'relationships',
    'meaning',
    'accomplishment',
  ];

  static const Map<String, String> dimensionLabelsEn = {
    'positive_emotion': 'Positive Emotion',
    'engagement': 'Engagement',
    'relationships': 'Relationships',
    'meaning': 'Meaning',
    'accomplishment': 'Accomplishment',
  };

  static const Map<String, String> dimensionLabelsTr = {
    'positive_emotion': 'Pozitif Duygular',
    'engagement': 'Meşguliyet',
    'relationships': 'İlişkiler',
    'meaning': 'Anlam',
    'accomplishment': 'Başarı',
  };

  static const Map<String, String> dimensionDescriptionsEn = {
    'positive_emotion': 'Experience joy, pleasure, satisfaction, and contentment',
    'engagement': 'Find flow and deep absorption in activities',
    'relationships': 'Build meaningful connections and social bonds',
    'meaning': 'Live with purpose and align with values',
    'accomplishment': 'Achieve goals and develop mastery',
  };

  static const Map<String, String> dimensionDescriptionsTr = {
    'positive_emotion': 'Sevinç, zevk, tatmin ve huzur yaşayın',
    'engagement': 'Aktivitelerde akış ve derin konsantrasyon bulun',
    'relationships': 'Anlamlı bağlantılar ve sosyal ilişkiler kurun',
    'meaning': 'Amaçla yaşayın ve değerlerinize uygun davranın',
    'accomplishment': 'Hedeflere ulaşın ve ustalık geliştirin',
  };

  // ─── Daily Rating & Storage ────────────────────────────────────────────

  /// Save daily PERMA scores for all dimensions
  Future<void> saveDailyScores(PERMADailyEntry entry) async {
    final meta = HiveService.readAppMeta() ?? {};
    final entries = _readEntries(meta);

    final dateKey = _getDateKey(entry.date);
    entries[dateKey] = entry.toMap();

    await HiveService.writeAppMeta({
      ...meta,
      'permaScores': entries,
    });
  }

  /// Get today's PERMA entry
  PERMADailyEntry? getTodayEntry() {
    final meta = HiveService.readAppMeta() ?? {};
    final entries = _readEntries(meta);

    final dateKey = _getDateKey(DateTime.now());
    final data = entries[dateKey];

    return data != null ? PERMADailyEntry.fromMap(data) : null;
  }

  /// Get entries for last N days
  List<PERMADailyEntry> getRecentEntries(int days) {
    final meta = HiveService.readAppMeta() ?? {};
    final entries = _readEntries(meta);

    final result = <PERMADailyEntry>[];
    for (int i = 0; i < days; i++) {
      final date = DateTime.now().subtract(Duration(days: i));
      final dateKey = _getDateKey(date);
      final data = entries[dateKey];
      if (data != null) {
        result.add(PERMADailyEntry.fromMap(data));
      }
    }

    return result;
  }

  // ─── PERMA Index Calculation ───────────────────────────────────────────

  /// Calculate PERMA Index (average of 5 dimensions, 0-10)
  double calculatePERMAIndex(Map<String, int> scores) {
    if (scores.isEmpty) return 0.0;

    double sum = 0;
    for (final dim in dimensions) {
      sum += scores[dim] ?? 0;
    }

    return sum / dimensions.length;
  }

  /// Get today's PERMA Index
  double getTodayPERMAIndex() {
    final entry = getTodayEntry();
    if (entry == null) return 0.0;
    return calculatePERMAIndex(entry.scores);
  }

  // ─── Trend Analysis ────────────────────────────────────────────────────

  /// Analyze weekly PERMA trends
  Map<String, double> analyzeWeeklyTrends() {
    return _analyzeTrends(7);
  }

  /// Analyze monthly PERMA trends
  Map<String, double> analyzeMonthlyTrends() {
    return _analyzeTrends(30);
  }

  Map<String, double> _analyzeTrends(int days) {
    final entries = getRecentEntries(days);
    if (entries.isEmpty) {
      return {for (final dim in dimensions) dim: 0.0};
    }

    final trends = <String, double>{};
    for (final dim in dimensions) {
      final scores = entries.map((e) => (e.scores[dim] ?? 0).toDouble()).toList();
      final avgScore = scores.fold(0.0, (a, b) => a + b) / scores.length;

      // Trend: first vs last
      final trend = entries.length > 1
          ? (entries.first.scores[dim] ?? 0).toDouble() -
              (entries.last.scores[dim] ?? 0).toDouble()
          : 0.0;

      trends[dim] = trend;
    }

    return trends;
  }

  /// Get dimension health summary (avg, min, max for each dimension)
  Map<String, DimensionHealth> getDimensionHealth(int days) {
    final entries = getRecentEntries(days);

    final health = <String, DimensionHealth>{};

    for (final dim in dimensions) {
      final scores = entries
          .map((e) => (e.scores[dim] ?? 0).toDouble())
          .where((s) => s > 0)
          .toList();

      if (scores.isEmpty) {
        health[dim] = const DimensionHealth(
          avg: 0,
          min: 0,
          max: 0,
          dataPoints: 0,
        );
        continue;
      }

      scores.sort();
      final avg = scores.fold(0.0, (a, b) => a + b) / scores.length;

      health[dim] = DimensionHealth(
        avg: avg,
        min: scores.first,
        max: scores.last,
        dataPoints: scores.length,
      );
    }

    return health;
  }

  // ─── Cross-Domain Correlation ────────────────────────────────────────

  /// Link PERMA scores to health metrics (steps, sleep hours, workout minutes)
  /// Returns correlation coefficient (-1 to 1) for each dimension
  Map<String, CorrelationResult> correlateWithHealth({
    required Map<String, dynamic> healthMetrics,
  }) {
    final entries = getRecentEntries(30);
    if (entries.length < 7) {
      return {
        for (final dim in dimensions)
          dim: const CorrelationResult(coefficient: 0, dataPoints: 0)
      };
    }

    final results = <String, CorrelationResult>{};

    for (final dim in dimensions) {
      final permaScores = entries
          .map((e) => (e.scores[dim] ?? 0).toDouble())
          .toList();

      // Try to correlate with various health metrics
      double bestCorr = 0;
      int bestPoints = 0;

      // Check steps
      if (healthMetrics['steps'] != null) {
        final steps = (healthMetrics['steps'] as List?)
                ?.map((s) => (s as num).toDouble())
                .toList() ??
            [];
        if (steps.length == permaScores.length) {
          final corr = _calculateCorrelation(permaScores, steps);
          if (corr.abs() > bestCorr.abs()) {
            bestCorr = corr;
            bestPoints = steps.length;
          }
        }
      }

      // Check sleep hours
      if (healthMetrics['sleepHours'] != null) {
        final sleep = (healthMetrics['sleepHours'] as List?)
                ?.map((s) => (s as num).toDouble())
                .toList() ??
            [];
        if (sleep.length == permaScores.length) {
          final corr = _calculateCorrelation(permaScores, sleep);
          if (corr.abs() > bestCorr.abs()) {
            bestCorr = corr;
            bestPoints = sleep.length;
          }
        }
      }

      results[dim] = CorrelationResult(
        coefficient: bestCorr,
        dataPoints: bestPoints,
      );
    }

    return results;
  }

  /// Link PERMA scores to education metrics (study hours, learning streak)
  Map<String, CorrelationResult> correlateWithEducation({
    required Map<String, dynamic> educationMetrics,
  }) {
    final entries = getRecentEntries(30);
    if (entries.length < 7) {
      return {
        for (final dim in dimensions)
          dim: const CorrelationResult(coefficient: 0, dataPoints: 0)
      };
    }

    final results = <String, CorrelationResult>{};

    for (final dim in dimensions) {
      final permaScores = entries
          .map((e) => (e.scores[dim] ?? 0).toDouble())
          .toList();

      // Correlate with study hours
      double bestCorr = 0;
      int bestPoints = 0;

      if (educationMetrics['studyHours'] != null) {
        final studyHours = (educationMetrics['studyHours'] as List?)
                ?.map((s) => (s as num).toDouble())
                .toList() ??
            [];
        if (studyHours.length == permaScores.length) {
          final corr = _calculateCorrelation(permaScores, studyHours);
          if (corr.abs() > bestCorr.abs()) {
            bestCorr = corr;
            bestPoints = studyHours.length;
          }
        }
      }

      results[dim] = CorrelationResult(
        coefficient: bestCorr,
        dataPoints: bestPoints,
      );
    }

    return results;
  }

  /// Link PERMA scores to finance metrics (savings, budget adherence)
  Map<String, CorrelationResult> correlateWithFinance({
    required Map<String, dynamic> financeMetrics,
  }) {
    final entries = getRecentEntries(30);
    if (entries.length < 7) {
      return {
        for (final dim in dimensions)
          dim: const CorrelationResult(coefficient: 0, dataPoints: 0)
      };
    }

    final results = <String, CorrelationResult>{};

    for (final dim in dimensions) {
      final permaScores = entries
          .map((e) => (e.scores[dim] ?? 0).toDouble())
          .toList();

      double bestCorr = 0;
      int bestPoints = 0;

      // Correlate with savings amount
      if (financeMetrics['savings'] != null) {
        final savings = (financeMetrics['savings'] as List?)
                ?.map((s) => (s as num).toDouble())
                .toList() ??
            [];
        if (savings.length == permaScores.length) {
          final corr = _calculateCorrelation(permaScores, savings);
          if (corr.abs() > bestCorr.abs()) {
            bestCorr = corr;
            bestPoints = savings.length;
          }
        }
      }

      results[dim] = CorrelationResult(
        coefficient: bestCorr,
        dataPoints: bestPoints,
      );
    }

    return results;
  }

  // ─── Radar Chart Data Generation ──────────────────────────────────────

  /// Generate radar chart data for hexagon visualization
  /// Returns normalized scores (0-10) and labels for each dimension
  Map<String, dynamic> getRadarChartData({
    bool turkish = true,
  }) {
    final entry = getTodayEntry();
    if (entry == null) {
      return {
        'dimensions': dimensions,
        'scores': {for (final dim in dimensions) dim: 0.0},
        'labels': turkish
            ? dimensionLabelsTr.values.toList()
            : dimensionLabelsEn.values.toList(),
        'permaIndex': 0.0,
      };
    }

    final scores = <String, double>{};
    final labels = <String>[];

    for (final dim in dimensions) {
      scores[dim] = ((entry.scores[dim] ?? 0) / 10.0).clamp(0.0, 1.0);
      labels.add(
        turkish ? dimensionLabelsTr[dim] ?? '' : dimensionLabelsEn[dim] ?? '',
      );
    }

    return {
      'dimensions': dimensions,
      'scores': scores,
      'labels': labels,
      'permaIndex': calculatePERMAIndex(entry.scores),
      'normalized': true,
    };
  }

  // ─── Helper Methods ────────────────────────────────────────────────────

  String _getDateKey(DateTime date) {
    return DateTime(date.year, date.month, date.day)
        .toIso8601String()
        .split('T')[0];
  }

  Map<String, Map<String, dynamic>> _readEntries(
      Map<String, dynamic> meta) {
    try {
      final raw = meta['permaScores'] as Map<dynamic, dynamic>? ?? {};
      return raw.map((k, v) =>
          MapEntry(k.toString(), Map<String, dynamic>.from(v as Map)));
    } catch (_) {
      return {};
    }
  }

  /// Calculate Pearson correlation coefficient between two lists
  double _calculateCorrelation(List<double> x, List<double> y) {
    if (x.length != y.length || x.isEmpty) return 0.0;

    final n = x.length;
    final meanX = x.fold(0.0, (a, b) => a + b) / n;
    final meanY = y.fold(0.0, (a, b) => a + b) / n;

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

    final denominator = math.sqrt(sumX2 * sumY2);
    if (denominator == 0) return 0.0;

    return sumXY / denominator;
  }
}

// ─── Data Models ────────────────────────────────────────────────────────

class PERMADailyEntry {
  final DateTime date;
  final Map<String, int> scores; // dimension -> score (0-10)
  final String? notes;

  PERMADailyEntry({
    required this.date,
    required this.scores,
    this.notes,
  });

  Map<String, dynamic> toMap() => {
        'date': DateTime(date.year, date.month, date.day).toIso8601String(),
        'scores': scores,
        'notes': notes,
      };

  factory PERMADailyEntry.fromMap(Map<String, dynamic> map) => PERMADailyEntry(
        date: DateTime.parse(map['date'] as String),
        scores: Map<String, int>.from(map['scores'] as Map? ?? {}),
        notes: map['notes'] as String?,
      );
}

class DimensionHealth {
  final double avg;
  final double min;
  final double max;
  final int dataPoints;

  const DimensionHealth({
    required this.avg,
    required this.min,
    required this.max,
    required this.dataPoints,
  });
}

class CorrelationResult {
  final double coefficient; // -1 to 1
  final int dataPoints;

  const CorrelationResult({
    required this.coefficient,
    required this.dataPoints,
  });

  String getInterpretation() {
    final absCoeff = coefficient.abs();
    if (absCoeff < 0.2) return 'Negligible';
    if (absCoeff < 0.4) return 'Weak';
    if (absCoeff < 0.6) return 'Moderate';
    if (absCoeff < 0.8) return 'Strong';
    return 'Very Strong';
  }

  String getDirection() {
    if (coefficient > 0) return 'Positive';
    if (coefficient < 0) return 'Negative';
    return 'None';
  }
}

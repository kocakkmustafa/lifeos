import 'dart:math';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';

/// An AI-generated health insight.
class HealthInsight {
  final String id;
  final String
      category; // training / nutrition / sleep / stress / medical / general
  final String severity; // info / warning / critical
  final String title;
  final String body;
  final String? actionLabel;
  final DateTime generatedAt;

  const HealthInsight({
    required this.id,
    required this.category,
    required this.severity,
    required this.title,
    required this.body,
    this.actionLabel,
    required this.generatedAt,
  });
}

/// Cross-metric correlation result.
class MetricCorrelation {
  final String metricA;
  final String metricB;
  final double correlationCoefficient;
  final String interpretation;

  const MetricCorrelation({
    required this.metricA,
    required this.metricB,
    required this.correlationCoefficient,
    required this.interpretation,
  });
}

/// Centralized rule-based + statistical health insight engine.
class AIHealthEngine {
  AIHealthEngine._();

  /// Generate all relevant health insights from current data snapshot.
  static List<HealthInsight> generateInsights({
    required double? healthIndex,
    required double? sleepDebtHours,
    required double? readinessScore,
    required double? currentHRV,
    required double? baselineHRV,
    required int? restingHR,
    required int? baselineRHR,
    required double? weeklyTrainingVolume,
    required double? previousWeekVolume,
    required double? avgDailyCalories,
    required double? calorieTarget,
    required double? proteinPerKg,
    required double? bodyweightTrend, // positive = gaining
    required int? anxietyScore,
    required int? burnoutScore,
    required List<BloodTestMarker>? recentBloodMarkers,
  }) {
    final insights = <HealthInsight>[];
    final now = DateTime.now();

    // 1. Overtraining detection
    _detectOvertraining(
      insights: insights,
      now: now,
      weeklyVolume: weeklyTrainingVolume,
      previousVolume: previousWeekVolume,
      hrv: currentHRV,
      baselineHRV: baselineHRV,
      rhr: restingHR,
      baselineRHR: baselineRHR,
      readiness: readinessScore,
    );

    // 2. Sleep optimization
    _sleepInsights(
      insights: insights,
      now: now,
      sleepDebt: sleepDebtHours,
      readiness: readinessScore,
    );

    // 3. Calorie adjustment
    _calorieInsights(
      insights: insights,
      now: now,
      avgCalories: avgDailyCalories,
      target: calorieTarget,
      weightTrend: bodyweightTrend,
    );

    // 4. Protein adequacy
    if (proteinPerKg != null && proteinPerKg < 1.4) {
      insights.add(HealthInsight(
        id: 'protein_low',
        category: 'nutrition',
        severity: proteinPerKg < 1.0 ? 'warning' : 'info',
        title: 'Protein Intake Low',
        body:
            'Averaging ${proteinPerKg.toStringAsFixed(1)}g/kg. Target 1.6-2.2g/kg for muscle maintenance.',
        actionLabel: 'Adjust meals',
        generatedAt: now,
      ));
    }

    // 5. Stress warning
    if (anxietyScore != null && anxietyScore >= 7) {
      insights.add(HealthInsight(
        id: 'anxiety_high',
        category: 'stress',
        severity: anxietyScore >= 9 ? 'critical' : 'warning',
        title: 'Elevated Anxiety',
        body:
            'Anxiety score at $anxietyScore/10. Consider breathwork or meditation.',
        actionLabel: 'Start breathwork',
        generatedAt: now,
      ));
    }
    if (burnoutScore != null && burnoutScore >= 7) {
      insights.add(HealthInsight(
        id: 'burnout_risk',
        category: 'stress',
        severity: 'warning',
        title: 'Burnout Risk Detected',
        body:
            'Burnout score at $burnoutScore/10. Schedule recovery activities.',
        generatedAt: now,
      ));
    }

    // 6. Blood test anomalies
    _bloodTestInsights(
        insights: insights, now: now, markers: recentBloodMarkers);

    // 7. General health index
    if (healthIndex != null && healthIndex < 50) {
      insights.add(HealthInsight(
        id: 'health_low',
        category: 'general',
        severity: 'warning',
        title: 'Health Index Below Threshold',
        body:
            'Your Health Index is ${healthIndex.toStringAsFixed(0)}/100. Focus on the lowest scoring dimensions.',
        generatedAt: now,
      ));
    }

    return insights;
  }

  /// Detect overtraining signals.
  static void _detectOvertraining({
    required List<HealthInsight> insights,
    required DateTime now,
    double? weeklyVolume,
    double? previousVolume,
    double? hrv,
    double? baselineHRV,
    int? rhr,
    int? baselineRHR,
    double? readiness,
  }) {
    int signals = 0;
    final reasons = <String>[];

    // Volume spike
    if (weeklyVolume != null && previousVolume != null && previousVolume > 0) {
      final increase = (weeklyVolume - previousVolume) / previousVolume;
      if (increase > 0.25) {
        signals++;
        reasons.add('+${(increase * 100).toStringAsFixed(0)}% volume spike');
      }
    }

    // HRV decline
    if (hrv != null && baselineHRV != null && baselineHRV > 0) {
      if (hrv / baselineHRV < 0.8) {
        signals++;
        reasons.add('HRV suppressed');
      }
    }

    // Elevated RHR
    if (rhr != null && baselineRHR != null && rhr > baselineRHR + 6) {
      signals++;
      reasons.add('Resting HR elevated');
    }

    // Low readiness
    if (readiness != null && readiness < 40) {
      signals++;
      reasons.add('Low readiness score');
    }

    if (signals >= 2) {
      insights.add(HealthInsight(
        id: 'overtraining_risk',
        category: 'training',
        severity: signals >= 3 ? 'critical' : 'warning',
        title: 'Overtraining Risk Detected',
        body: 'Multiple signals: ${reasons.join(", ")}. Consider a deload.',
        actionLabel: 'Plan deload',
        generatedAt: now,
      ));
    }
  }

  /// Sleep-related insights.
  static void _sleepInsights({
    required List<HealthInsight> insights,
    required DateTime now,
    double? sleepDebt,
    double? readiness,
  }) {
    if (sleepDebt != null && sleepDebt > 5) {
      insights.add(HealthInsight(
        id: 'sleep_debt_high',
        category: 'sleep',
        severity: 'warning',
        title: 'Sleep Debt Accumulated',
        body:
            '${sleepDebt.toStringAsFixed(1)} hours of sleep debt. Aim for 8+ hours tonight.',
        actionLabel: 'Set bedtime reminder',
        generatedAt: now,
      ));
    } else if (sleepDebt != null && sleepDebt > 2) {
      insights.add(HealthInsight(
        id: 'sleep_debt_moderate',
        category: 'sleep',
        severity: 'info',
        title: 'Moderate Sleep Debt',
        body:
            '${sleepDebt.toStringAsFixed(1)} hours of accumulated debt. Prioritize sleep.',
        generatedAt: now,
      ));
    }
  }

  /// Calorie adjustment suggestions.
  static void _calorieInsights({
    required List<HealthInsight> insights,
    required DateTime now,
    double? avgCalories,
    double? target,
    double? weightTrend,
  }) {
    if (avgCalories == null || target == null) return;

    final diff = avgCalories - target;
    if (diff.abs() > 300) {
      final direction = diff > 0 ? 'over' : 'under';
      insights.add(HealthInsight(
        id: 'calorie_deviation',
        category: 'nutrition',
        severity: 'info',
        title:
            'Calorie ${direction == "over" ? "Surplus" : "Deficit"} Detected',
        body:
            'Averaging ${avgCalories.toStringAsFixed(0)} kcal vs ${target.toStringAsFixed(0)} target (${diff.abs().toStringAsFixed(0)} $direction).',
        actionLabel: 'Adjust target',
        generatedAt: now,
      ));
    }

    // Weight trend + calorie mismatch
    if (weightTrend != null && weightTrend > 0.5 && diff < -200) {
      insights.add(HealthInsight(
        id: 'weight_calorie_mismatch',
        category: 'nutrition',
        severity: 'info',
        title: 'Unexpected Weight Gain',
        body:
            'Weight trending up despite calorie deficit. Check water retention, sodium, or logging accuracy.',
        generatedAt: now,
      ));
    }
  }

  /// Blood test anomaly detection.
  static void _bloodTestInsights({
    required List<HealthInsight> insights,
    required DateTime now,
    List<BloodTestMarker>? markers,
  }) {
    if (markers == null) return;

    for (final m in markers) {
      if (m.isLow) {
        insights.add(HealthInsight(
          id: 'blood_low_${m.name.toLowerCase().replaceAll(' ', '_')}',
          category: 'medical',
          severity: 'warning',
          title: '${m.name} Below Range',
          body:
              '${m.name}: ${m.value} ${m.unit} (ref: ${m.refLow}-${m.refHigh} ${m.unit})',
          actionLabel: 'Consult doctor',
          generatedAt: now,
        ));
      } else if (m.isHigh) {
        insights.add(HealthInsight(
          id: 'blood_high_${m.name.toLowerCase().replaceAll(' ', '_')}',
          category: 'medical',
          severity: 'warning',
          title: '${m.name} Above Range',
          body:
              '${m.name}: ${m.value} ${m.unit} (ref: ${m.refLow}-${m.refHigh} ${m.unit})',
          actionLabel: 'Consult doctor',
          generatedAt: now,
        ));
      }
    }
  }

  /// Compute Pearson correlation between two time-series.
  static MetricCorrelation? computeCorrelation({
    required String nameA,
    required String nameB,
    required List<double> seriesA,
    required List<double> seriesB,
  }) {
    final n = min(seriesA.length, seriesB.length);
    if (n < 7) return null;

    double sumA = 0, sumB = 0, sumAB = 0, sumA2 = 0, sumB2 = 0;
    for (int i = 0; i < n; i++) {
      sumA += seriesA[i];
      sumB += seriesB[i];
      sumAB += seriesA[i] * seriesB[i];
      sumA2 += seriesA[i] * seriesA[i];
      sumB2 += seriesB[i] * seriesB[i];
    }

    final num = n * sumAB - sumA * sumB;
    final den = sqrt((n * sumA2 - sumA * sumA) * (n * sumB2 - sumB * sumB));
    if (den == 0) return null;

    final r = num / den;

    String interp;
    if (r.abs() > 0.7) {
      interp = 'Strong ${r > 0 ? "positive" : "negative"} correlation';
    } else if (r.abs() > 0.4) {
      interp = 'Moderate ${r > 0 ? "positive" : "negative"} correlation';
    } else {
      interp = 'Weak/no significant correlation';
    }

    return MetricCorrelation(
      metricA: nameA,
      metricB: nameB,
      correlationCoefficient: r,
      interpretation: interp,
    );
  }
}

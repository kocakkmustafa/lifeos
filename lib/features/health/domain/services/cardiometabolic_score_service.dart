import 'package:lifeos/features/health/domain/value_objects/computed_score.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';

/// Evidence-based Cardiometabolic Snapshot scoring.
///
/// Only included when the user has actual measurements.
/// Uses net threshold metrics from established public health guidelines:
///
/// Blood Pressure (AHA/ACC 2017):
///   Normal:    SBP < 120 AND DBP < 80
///   Elevated:  SBP 120-129 AND DBP < 80
///   Stage 1:   SBP 130-139 OR DBP 80-89
///   Stage 2:   SBP >= 140 OR DBP >= 90
///
/// HbA1c (ADA Standards of Care):
///   Normal:     < 5.7%
///   Prediabetes: 5.7 - 6.4%
///   Diabetes:   >= 6.5%
///
/// DISCLAIMER: These scores are informational trend indicators only.
/// They do not constitute a medical diagnosis. Users should consult
/// healthcare providers for clinical interpretation.
class CardiometabolicScoreService {
  CardiometabolicScoreService._();

  /// Keys of [SubScore.measured] for this score.
  static const systolicKey = 'systolic';
  static const diastolicKey = 'diastolic';
  static const hba1cKey = 'hba1c';

  /// Blood pressure outside the normal range (AHA/ACC 2017: normal is
  /// SBP < 120 and DBP < 80).
  static bool bloodPressureOutOfRange(double systolic, double diastolic) =>
      !(systolic < 120 && diastolic < 80);

  /// HbA1c outside the normal range (ADA: normal is < 5.7 %).
  static bool hba1cOutOfRange(double hba1c) => hba1c >= 5.7;

  /// Compute cardiometabolic subscore.
  ///
  /// [systolicBP]: rolling average systolic blood pressure (mmHg)
  /// [diastolicBP]: rolling average diastolic blood pressure (mmHg)
  /// [bpMeasurementCount]: number of BP measurements in the period
  /// [hba1c]: most recent HbA1c value (%)
  ///
  /// Returns null if no data is available (caller should omit this dimension).
  static SubScore? compute({
    double? systolicBP,
    double? diastolicBP,
    int bpMeasurementCount = 0,
    double? hba1c,
    List<String> sources = const [],
  }) {
    final bool hasBP =
        systolicBP != null && diastolicBP != null && bpMeasurementCount > 0;
    final bool hasHba1c = hba1c != null;

    if (!hasBP && !hasHba1c) return null;

    final explain = <String>[];
    double totalScore = 0;
    double totalWeight = 0;

    // Blood Pressure scoring (0..100)
    if (systolicBP != null && diastolicBP != null && bpMeasurementCount > 0) {
      double bpScore;
      String category;
      final sbp = systolicBP;
      final dbp = diastolicBP;

      if (!bloodPressureOutOfRange(sbp, dbp)) {
        bpScore = 100;
        category = 'Normal';
      } else if (sbp < 130 && dbp < 80) {
        bpScore = 75;
        category = 'Elevated';
      } else if (sbp < 140 || dbp < 90) {
        bpScore = 50;
        category = 'Stage 1 Hypertension';
      } else {
        bpScore = 20;
        category = 'Stage 2 Hypertension';
      }

      totalScore += bpScore * 0.6;
      totalWeight += 0.6;

      explain.add(
        'BP: ${sbp.round()}/${dbp.round()} mmHg ($category) '
        '[$bpMeasurementCount measurements]',
      );
      explain.add('Not a diagnosis. Consult your healthcare provider.');
    }

    // HbA1c scoring (0..100)
    if (hba1c != null) {
      double hba1cScore;
      String category;
      final a1c = hba1c;

      if (!hba1cOutOfRange(a1c)) {
        hba1cScore = 100;
        category = 'Normal';
      } else if (a1c < 6.5) {
        hba1cScore = 75 - (a1c - 5.7) / 0.8 * 45;
        category = 'Prediabetes range';
      } else {
        hba1cScore = 20;
        category = 'Diabetes range';
      }

      totalScore += hba1cScore * 0.4;
      totalWeight += 0.4;

      explain.add('HbA1c: ${a1c.toStringAsFixed(1)}% ($category)');
      explain.add('Not a diagnosis. Consult your healthcare provider.');
    }

    final score = totalWeight > 0
        ? (totalScore / totalWeight).clamp(0, 100).toDouble()
        : 50.0;

    // Confidence: based on measurement count and recency
    double confidence = 0.5;
    if (hasBP && bpMeasurementCount >= 3) confidence += 0.25;
    if (hasHba1c) confidence += 0.25;
    confidence = confidence.clamp(0, 1);

    return SubScore(
      dimension: HealthDimension.cardiometabolic,
      value: score,
      confidence: confidence,
      explain: explain,
      sourcesUsed: sources,
      guidelineRef: 'AHA/ACC 2017 (BP); ADA Standards of Care (HbA1c)',
      measured: {
        if (hasBP) systolicKey: systolicBP,
        if (hasBP) diastolicKey: diastolicBP,
        if (hasHba1c) hba1cKey: hba1c,
      },
    );
  }
}

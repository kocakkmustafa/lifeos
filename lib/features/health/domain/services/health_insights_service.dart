import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/value_objects/computed_score.dart';
import 'package:lifeos/features/health/domain/services/system_strain_service.dart';
import 'package:lifeos/features/health/domain/services/autonomic_balance_service.dart';
import 'package:lifeos/features/health/domain/services/cardiometabolic_risk_service.dart';
import 'package:lifeos/features/health/domain/services/cardiometabolic_score_service.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/features/health/domain/services/inflammation_watch_service.dart';
import 'package:lifeos/features/health/domain/services/preventive_screening_service.dart';
import 'package:lifeos/features/health/domain/services/uhi_v2/unified_health_index_engine.dart';

/// Severity levels for health insights.
enum InsightSeverity { info, nudge, warning, alert }

/// A single non-diagnostic health insight.
///
/// All insights include:
/// - [reason]: why this insight was generated
/// - [dataUsed]: what metrics were analyzed
/// - [confidence]: how confident the system is (0..1)
/// - [actionableSteps]: safe behavioral recommendations
/// - [disclaimer]: medical disclaimer if applicable
class HealthInsight {
  final String id;
  final String title;
  final String reason;
  final List<String> dataUsed;
  final double confidence;
  final List<String> actionableSteps;
  final InsightSeverity severity;
  final String? disclaimer;
  final DateTime generatedAt;

  const HealthInsight({
    required this.id,
    required this.title,
    required this.reason,
    this.dataUsed = const [],
    this.confidence = 0.5,
    this.actionableSteps = const [],
    this.severity = InsightSeverity.info,
    this.disclaimer,
    required this.generatedAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'reason': reason,
    'dataUsed': dataUsed,
    'confidence': confidence,
    'actionableSteps': actionableSteps,
    'severity': severity.name,
    'disclaimer': disclaimer,
    'generatedAt': generatedAt.toIso8601String(),
  };
}

/// Non-diagnostic Health Insights Service.
///
/// Generates behavioral recommendations based on evidence-based subscores.
/// NEVER makes medical diagnoses or clinical recommendations.
/// `SubScore.explain` lines are written in the code in Turkish or English
/// (mixed, with the percent sign put by hand), so they are NOT put on the
/// screen: the insight reason is the sentence of the ARB file with the score,
/// and the cardiometabolic warning names the measured value that is out of
/// range from `SubScore.measured`, in the format of the app language.
/// (`health_score_detail_screen.dart` leaves the explain lines out too.)

class HealthInsightsService {
  HealthInsightsService._();

  /// Generate insights from the health index.
  ///
  /// Which score may be shown, and its number, is [UHIv2Result.scoreOf], as on
  /// the score screen; a warning that names the score is decided by that same
  /// number. The cardiometabolic warning names no score, only the measured
  /// values when they are known, so it is decided by the value before it is
  /// drawn toward the middle, and little data does not silence it.
  static List<HealthInsight> generate({
    required AppLocalizations l10n,
    required UHIv2Result uhi,
    double? sleepDebtHours,
    List<double>? weeklyLoads,
    List<double>? previousWeekLoads,
  }) {
    final insights = <HealthInsight>[];
    final now = DateTime.now();

    // Sleep debt warning (AASM threshold)
    if (sleepDebtHours != null && sleepDebtHours > 5) {
      insights.add(
        HealthInsight(
          id: 'sleep_debt_warning',
          title: l10n.healthInsightSleepDebtTitle,
          reason: l10n.healthInsightSleepDebtReason(
            sleepDebtHours.toStringAsFixed(1),
          ),
          dataUsed: ['sleep_duration'],
          confidence: 0.8,
          actionableSteps: [
            l10n.healthInsightSleepDebtStep1,
            l10n.healthInsightSleepDebtStep2,
            l10n.healthInsightSleepDebtStep3,
          ],
          severity: sleepDebtHours > 10
              ? InsightSeverity.warning
              : InsightSeverity.nudge,
          generatedAt: now,
        ),
      );
    }

    // Training load spike (session-RPE trend)
    if (weeklyLoads != null && previousWeekLoads != null) {
      final currentTotal = weeklyLoads.fold(0.0, (a, b) => a + b);
      final prevTotal = previousWeekLoads.fold(0.0, (a, b) => a + b);
      if (prevTotal > 0 && currentTotal / prevTotal > 1.5) {
        insights.add(
          HealthInsight(
            id: 'load_spike_warning',
            title: l10n.healthInsightLoadSpikeTitle,
            reason: l10n.healthInsightLoadSpikeReason(
              ((currentTotal / prevTotal - 1) * 100).round(),
            ),
            dataUsed: ['session_rpe', 'workout_duration'],
            confidence: 0.7,
            actionableSteps: [
              l10n.healthInsightLoadSpikeStep1,
              l10n.healthInsightLoadSpikeStep2,
              l10n.healthInsightLoadSpikeStep3,
            ],
            severity: InsightSeverity.warning,
            generatedAt: now,
          ),
        );
      }
    }

    // Per-dimension insights
    for (final entry in uhi.subScores.entries) {
      final dim = entry.key;
      final sub = entry.value;
      final score = uhi.scoreOf(dim);
      if (score == null) continue;

      if (score < 40) {
        insights.add(_lowScoreInsight(l10n, dim, sub, score, now));
      } else if (score < 60) {
        insights.add(_moderateScoreInsight(l10n, dim, sub, score, now));
      }
    }

    // Stress-specific insight
    final stress = uhi.subScores[HealthDimension.stress];
    final stressScore = uhi.scoreOf(HealthDimension.stress);
    if (stress != null && stressScore != null && stressScore < 50) {
      insights.add(
        HealthInsight(
          id: 'stress_high',
          title: l10n.healthInsightStressHighTitle,
          reason: l10n.healthInsightStressHighReason(stressScore),
          dataUsed: ['pss10', 'daily_stress'],
          confidence: stress.confidence,
          actionableSteps: [
            l10n.healthInsightStressHighStep1,
            l10n.healthInsightStressHighStep2,
            l10n.healthInsightStressHighStep3,
          ],
          severity: stressScore < 30
              ? InsightSeverity.alert
              : InsightSeverity.nudge,
          generatedAt: now,
        ),
      );
    }

    // Nutrition compliance nudge
    final nutrition = uhi.subScores[HealthDimension.nutrition];
    final nutritionScore = uhi.scoreOf(HealthDimension.nutrition);
    if (nutrition != null && nutritionScore != null && nutritionScore < 50) {
      insights.add(
        HealthInsight(
          id: 'nutrition_compliance',
          title: l10n.healthInsightNutritionTitle,
          reason: l10n.healthInsightNutritionReason(nutritionScore),
          dataUsed: ['calorie_log', 'macro_log'],
          confidence: nutrition.confidence,
          actionableSteps: [
            l10n.healthInsightNutritionStep1,
            l10n.healthInsightNutritionStep2,
            l10n.healthInsightNutritionStep3,
          ],
          severity: InsightSeverity.nudge,
          generatedAt: now,
        ),
      );
    }

    // Cardiometabolic disclaimer
    final cardio = uhi.subScores[HealthDimension.cardiometabolic];
    if (cardio != null && cardio.value < 60) {
      insights.add(
        HealthInsight(
          id: 'cardiometabolic_attention',
          title: l10n.healthInsightCardioTitle,
          reason: _cardioReason(l10n, cardio),
          dataUsed: ['blood_pressure', 'hba1c'],
          confidence: cardio.confidence,
          actionableSteps: [
            l10n.healthInsightCardioStep1,
            l10n.healthInsightCardioStep2,
          ],
          severity: InsightSeverity.alert,
          disclaimer: l10n.healthInsightCardioDisclaimer,
          generatedAt: now,
        ),
      );
    }

    return insights;
  }

  // ─── Advanced Intelligence Insights ──────────────────────────────────────

  /// Generate insights from the advanced health intelligence systems.
  static List<HealthInsight> generateAdvanced({
    required AppLocalizations l10n,
    SystemStrainScore? systemStrain,
    AutonomicBalanceState? autonomicBalance,
    CardiometabolicRiskModel? cardioRisk,
    InflammationTrend? inflammationTrend,
    List<PreventiveReminder>? screeningReminders,
  }) {
    final insights = <HealthInsight>[];
    final now = DateTime.now();

    // System strain insight
    if (systemStrain != null &&
        (systemStrain.category == StrainCategory.elevated ||
            systemStrain.category == StrainCategory.high)) {
      insights.add(
        HealthInsight(
          id: 'system_strain_elevated',
          title: systemStrain.category == StrainCategory.high
              ? l10n.healthInsightSystemStrainTitleHigh
              : l10n.healthInsightSystemStrainTitleElevated,
          reason: l10n.healthInsightSystemStrainReason(
            systemStrain.finalScore.floor(),
            systemStrain.contributingFactors.isNotEmpty
                ? systemStrain.contributingFactors.first
                : l10n.healthInsightSystemStrainFallbackFactor,
          ),
          dataUsed: [
            'resting_hr',
            'hrv',
            'sleep_debt',
            'stress',
            'training_load',
          ],
          confidence: 0.7,
          actionableSteps: [
            l10n.healthInsightSystemStrainStep1,
            l10n.healthInsightSystemStrainStep2,
            l10n.healthInsightSystemStrainStep3,
          ],
          severity: systemStrain.category == StrainCategory.high
              ? InsightSeverity.alert
              : InsightSeverity.warning,
          generatedAt: now,
        ),
      );
    }

    // Autonomic balance insight
    if (autonomicBalance != null &&
        autonomicBalance.state == AutonomicState.sympatheticElevated) {
      insights.add(
        HealthInsight(
          id: 'autonomic_sympathetic',
          title: l10n.healthInsightAutonomicTitle,
          reason: autonomicBalance.description,
          dataUsed: ['hrv_trend', 'stress_trend', 'sleep_trend'],
          confidence: 0.6,
          actionableSteps: [
            l10n.healthInsightAutonomicStep1,
            l10n.healthInsightAutonomicStep2,
            l10n.healthInsightAutonomicStep3,
          ],
          severity: InsightSeverity.nudge,
          disclaimer: autonomicBalance.disclaimer,
          generatedAt: now,
        ),
      );
    }

    // Cardiometabolic risk insight
    if (cardioRisk != null &&
        cardioRisk.category == CardiometabolicRiskCategory.elevated) {
      insights.add(
        HealthInsight(
          id: 'cardiometabolic_risk_elevated',
          title: l10n.healthInsightCardioRiskTitle,
          reason: l10n.healthInsightCardioRiskReason(
            cardioRisk.riskScore.round(),
            cardioRisk.factors.isNotEmpty
                ? _cardioFactorText(l10n, cardioRisk.factors.first)
                : l10n.healthInsightCardioRiskFallbackFactor,
          ),
          dataUsed: ['blood_pressure', 'hba1c', 'cholesterol', 'hdl'],
          confidence: cardioRisk.confidence,
          actionableSteps: [
            l10n.healthInsightCardioRiskStep1,
            l10n.healthInsightCardioRiskStep2,
          ],
          severity: InsightSeverity.alert,
          disclaimer: cardioRisk.disclaimer,
          generatedAt: now,
        ),
      );
    }

    // CRP spike insight
    if (inflammationTrend != null && inflammationTrend.spikeDetected) {
      insights.add(
        HealthInsight(
          id: 'crp_spike',
          title: l10n.healthInsightCrpSpikeTitle,
          reason: inflammationTrend.interpretation,
          dataUsed: ['crp_lab_values'],
          confidence: 0.65,
          actionableSteps: [
            l10n.healthInsightCrpSpikeStep1,
            l10n.healthInsightCrpSpikeStep2,
            l10n.healthInsightCrpSpikeStep3,
          ],
          severity: InsightSeverity.warning,
          disclaimer: inflammationTrend.disclaimer,
          generatedAt: now,
        ),
      );
    }

    // Screening reminders
    if (screeningReminders != null) {
      final overdueCount = screeningReminders.where((r) => r.isOverdue).length;
      if (overdueCount > 0) {
        insights.add(
          HealthInsight(
            id: 'screening_overdue',
            title: l10n.healthInsightScreeningOverdueTitle(overdueCount),
            reason: l10n.healthInsightScreeningOverdueReason(overdueCount),
            dataUsed: ['screening_schedule'],
            confidence: 0.9,
            actionableSteps: [
              l10n.healthInsightScreeningOverdueStep1,
              l10n.healthInsightScreeningOverdueStep2,
            ],
            severity: InsightSeverity.nudge,
            disclaimer: l10n.healthInsightScreeningOverdueDisclaimer,
            generatedAt: now,
          ),
        );
      }
    }

    return insights;
  }

  /// The cardiometabolic reason names what is out of range, with the number
  /// and unit as measured (blood pressure in mmHg, HbA1c in %); the general
  /// sentence only when no measured value is known (an old saved score).
  static String _cardioReason(AppLocalizations l10n, SubScore cardio) {
    final m = cardio.measured;
    final sbp = m[CardiometabolicScoreService.systolicKey];
    final dbp = m[CardiometabolicScoreService.diastolicKey];
    final a1c = m[CardiometabolicScoreService.hba1cKey];
    final bpOut =
        sbp != null &&
        dbp != null &&
        CardiometabolicScoreService.bloodPressureOutOfRange(sbp, dbp);
    final a1cOut =
        a1c != null && CardiometabolicScoreService.hba1cOutOfRange(a1c);
    final hba1cText = a1c == null
        ? ''
        : lifePercent(a1c, fractionDigits: _decimals(a1c));
    if (bpOut && a1cOut) {
      return l10n.healthInsightCardioReasonBoth(
        lifeGrouped(sbp.round()),
        lifeGrouped(dbp.round()),
        hba1cText,
      );
    }
    if (bpOut) {
      return l10n.healthInsightCardioReasonBloodPressure(
        lifeGrouped(sbp.round()),
        lifeGrouped(dbp.round()),
      );
    }
    if (a1cOut) return l10n.healthInsightCardioReasonHba1c(hba1cText);
    return l10n.healthInsightCardioReason;
  }

  /// Decimal places of a measured value (at most 3), so that 6.25 % is not
  /// shown as 6.3 %.
  static int _decimals(double value) {
    for (var d = 0; d < 3; d++) {
      final scaled = value * _pow10[d];
      if ((scaled - scaled.roundToDouble()).abs() < 1e-9) return d;
    }
    return 3;
  }

  static const _pow10 = [1, 10, 100];

  static HealthInsight _lowScoreInsight(
    AppLocalizations l10n,
    HealthDimension dim,
    SubScore sub,
    int score,
    DateTime now,
  ) {
    return HealthInsight(
      id: '${dim.name}_low',
      title: _lowScoreTitle(l10n, dim),
      reason: l10n.healthInsightDimensionScoreReason(score),
      dataUsed: sub.sourcesUsed,
      confidence: sub.confidence,
      actionableSteps: _actionsForDimension(l10n, dim),
      severity: InsightSeverity.warning,
      generatedAt: now,
    );
  }

  static HealthInsight _moderateScoreInsight(
    AppLocalizations l10n,
    HealthDimension dim,
    SubScore sub,
    int score,
    DateTime now,
  ) {
    return HealthInsight(
      id: '${dim.name}_moderate',
      title: _moderateScoreTitle(l10n, dim),
      reason: l10n.healthInsightDimensionScoreReason(score),
      dataUsed: sub.sourcesUsed,
      confidence: sub.confidence,
      actionableSteps: _actionsForDimension(l10n, dim),
      severity: InsightSeverity.nudge,
      generatedAt: now,
    );
  }

  static String _lowScoreTitle(AppLocalizations l10n, HealthDimension dim) {
    switch (dim) {
      case HealthDimension.fitness:
        return l10n.healthInsightFitnessLowTitle;
      case HealthDimension.strength:
        return l10n.healthInsightStrengthLowTitle;
      case HealthDimension.sleep:
        return l10n.healthInsightSleepLowTitle;
      case HealthDimension.nutrition:
        return l10n.healthInsightNutritionLowTitle;
      case HealthDimension.stress:
        return l10n.healthInsightStressLowTitle;
      case HealthDimension.cardiometabolic:
        return l10n.healthInsightCardiometabolicLowTitle;
    }
  }

  static String _moderateScoreTitle(
    AppLocalizations l10n,
    HealthDimension dim,
  ) {
    switch (dim) {
      case HealthDimension.fitness:
        return l10n.healthInsightFitnessModerateTitle;
      case HealthDimension.strength:
        return l10n.healthInsightStrengthModerateTitle;
      case HealthDimension.sleep:
        return l10n.healthInsightSleepModerateTitle;
      case HealthDimension.nutrition:
        return l10n.healthInsightNutritionModerateTitle;
      case HealthDimension.stress:
        return l10n.healthInsightStressModerateTitle;
      case HealthDimension.cardiometabolic:
        return l10n.healthInsightCardiometabolicModerateTitle;
    }
  }

  static List<String> _actionsForDimension(
    AppLocalizations l10n,
    HealthDimension dim,
  ) {
    switch (dim) {
      case HealthDimension.fitness:
        return [
          l10n.healthInsightFitnessActionStep1,
          l10n.healthInsightFitnessActionStep2,
        ];
      case HealthDimension.strength:
        return [
          l10n.healthInsightStrengthActionStep1,
          l10n.healthInsightStrengthActionStep2,
        ];
      case HealthDimension.sleep:
        return [
          l10n.healthInsightSleepActionStep1,
          l10n.healthInsightSleepActionStep2,
        ];
      case HealthDimension.nutrition:
        return [
          l10n.healthInsightNutritionActionStep1,
          l10n.healthInsightNutritionActionStep2,
        ];
      case HealthDimension.stress:
        return [
          l10n.healthInsightStressActionStep1,
          l10n.healthInsightStressActionStep2,
        ];
      case HealthDimension.cardiometabolic:
        return [
          l10n.healthInsightCardiometabolicActionStep1,
          l10n.healthInsightCardiometabolicActionStep2,
        ];
    }
  }
}

/// lifeos-12: localized label + language-neutral threshold; no diagnosis text.
String _cardioFactorText(AppLocalizations l10n, CardioRiskFactor f) {
  final label = switch (f.kind) {
    CardioRiskFactorKind.age => l10n.healthCardioFactorAge,
    CardioRiskFactorKind.maleSex => l10n.healthCardioFactorMaleSex,
    CardioRiskFactorKind.systolicBP => l10n.healthCardioFactorSystolic,
    CardioRiskFactorKind.hba1c => 'HbA1c',
    CardioRiskFactorKind.smoking => l10n.healthCardioFactorSmoking,
    CardioRiskFactorKind.totalCholesterol =>
      l10n.healthCardioFactorTotalCholesterol,
    CardioRiskFactorKind.hdl => 'HDL',
  };
  final from = f.percentFrom;
  final to = f.percentTo;
  final range = from == null
      ? f.range
      : to == null
      ? '≥${lifePercent(from, fractionDigits: 1)}'
      : '${lifePercent(from, fractionDigits: 1)}–'
            '${lifePercent(to, fractionDigits: 1)}';
  return range.isEmpty ? label : l10n.healthCardioFactorValue(label, range);
}

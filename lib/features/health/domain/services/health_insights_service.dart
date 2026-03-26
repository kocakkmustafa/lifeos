import 'package:lifeos/features/health/domain/entities/health_goal_profile.dart';
import 'package:lifeos/features/health/domain/value_objects/computed_score.dart';
import 'package:lifeos/features/health/domain/services/system_strain_service.dart';
import 'package:lifeos/features/health/domain/services/autonomic_balance_service.dart';
import 'package:lifeos/features/health/domain/services/cardiometabolic_risk_service.dart';
import 'package:lifeos/features/health/domain/services/inflammation_watch_service.dart';
import 'package:lifeos/features/health/domain/services/preventive_screening_service.dart';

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
class HealthInsightsService {
  HealthInsightsService._();

  /// Generate insights from the computed health score.
  static List<HealthInsight> generate({
    required ComputedHealthScore healthScore,
    double? sleepDebtHours,
    List<double>? weeklyLoads,
    List<double>? previousWeekLoads,
  }) {
    final insights = <HealthInsight>[];
    final now = DateTime.now();

    // Sleep debt warning (AASM threshold)
    if (sleepDebtHours != null && sleepDebtHours > 5) {
      insights.add(HealthInsight(
        id: 'sleep_debt_warning',
        title: 'Accumulated Sleep Debt',
        reason: 'Sleep debt of ${sleepDebtHours.toStringAsFixed(1)} hours '
            'detected over the past week. AASM recommends 7+ hours/night.',
        dataUsed: ['sleep_duration'],
        confidence: 0.8,
        actionableSteps: [
          'Aim for 30-60 minutes of extra sleep over the next few nights',
          'Maintain a consistent sleep schedule',
          'Limit screen time 1 hour before bed',
        ],
        severity: sleepDebtHours > 10
            ? InsightSeverity.warning
            : InsightSeverity.nudge,
        generatedAt: now,
      ));
    }

    // Training load spike (session-RPE trend)
    if (weeklyLoads != null && previousWeekLoads != null) {
      final currentTotal = weeklyLoads.fold(0.0, (a, b) => a + b);
      final prevTotal = previousWeekLoads.fold(0.0, (a, b) => a + b);
      if (prevTotal > 0 && currentTotal / prevTotal > 1.5) {
        insights.add(HealthInsight(
          id: 'load_spike_warning',
          title: 'Training Load Spike',
          reason: 'Weekly training load increased by '
              '${((currentTotal / prevTotal - 1) * 100).round()}% vs last week. '
              'Rapid load increases may increase injury risk.',
          dataUsed: ['session_rpe', 'workout_duration'],
          confidence: 0.7,
          actionableSteps: [
            'Consider a lighter session or active recovery day',
            'Monitor for unusual fatigue or joint discomfort',
            'Gradually increase training load by 10-15% per week',
          ],
          severity: InsightSeverity.warning,
          generatedAt: now,
        ));
      }
    }

    // Per-dimension insights
    for (final entry in healthScore.subScores.entries) {
      final dim = entry.key;
      final sub = entry.value;

      if (sub.value < 40) {
        insights.add(_lowScoreInsight(dim, sub, now));
      } else if (sub.value < 60) {
        insights.add(_moderateScoreInsight(dim, sub, now));
      }
    }

    // Stress-specific insight
    final stress = healthScore.subScores[HealthDimension.stress];
    if (stress != null && stress.value < 50) {
      insights.add(HealthInsight(
        id: 'stress_high',
        title: 'Elevated Stress Detected',
        reason: 'Your stress score is ${stress.value.toStringAsFixed(0)}/100. '
            '${stress.explain.isNotEmpty ? stress.explain.first : ""}',
        dataUsed: ['pss10', 'daily_stress'],
        confidence: stress.confidence,
        actionableSteps: [
          'Try a 5-minute breathing exercise',
          'Take a short walk outdoors if possible',
          'Consider logging what is causing stress for awareness',
        ],
        severity:
            stress.value < 30 ? InsightSeverity.alert : InsightSeverity.nudge,
        generatedAt: now,
      ));
    }

    // Nutrition compliance nudge
    final nutrition = healthScore.subScores[HealthDimension.nutrition];
    if (nutrition != null && nutrition.value < 50) {
      insights.add(HealthInsight(
        id: 'nutrition_compliance',
        title: 'Nutrition Off Target',
        reason: 'Your nutrition compliance score is '
            '${nutrition.value.toStringAsFixed(0)}/100.',
        dataUsed: ['calorie_log', 'macro_log'],
        confidence: nutrition.confidence,
        actionableSteps: [
          'Review your calorie and macro targets',
          'Plan meals ahead for the next 2-3 days',
          'Focus on protein intake first if tracking is difficult',
        ],
        severity: InsightSeverity.nudge,
        generatedAt: now,
      ));
    }

    // Cardiometabolic disclaimer
    final cardio = healthScore.subScores[HealthDimension.cardiometabolic];
    if (cardio != null && cardio.value < 60) {
      insights.add(HealthInsight(
        id: 'cardiometabolic_attention',
        title: 'Cardiometabolic Metrics',
        reason: 'Some cardiometabolic indicators are outside the '
            'normal range. ${cardio.explain.isNotEmpty ? cardio.explain.first : ""}',
        dataUsed: ['blood_pressure', 'hba1c'],
        confidence: cardio.confidence,
        actionableSteps: [
          'Discuss these trends with your healthcare provider',
          'Continue regular monitoring',
        ],
        severity: InsightSeverity.alert,
        disclaimer: 'This is not a medical diagnosis. Please consult '
            'a healthcare professional for clinical interpretation.',
        generatedAt: now,
      ));
    }

    return insights;
  }

  // ─── Advanced Intelligence Insights ──────────────────────────────────────

  /// Generate insights from the advanced health intelligence systems.
  static List<HealthInsight> generateAdvanced({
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
      insights.add(HealthInsight(
        id: 'system_strain_elevated',
        title:
            'System Strain ${systemStrain.category == StrainCategory.high ? "High" : "Elevated"}',
        reason:
            'Composite strain score: ${systemStrain.finalScore.toStringAsFixed(0)}/100. '
            '${systemStrain.contributingFactors.isNotEmpty ? systemStrain.contributingFactors.first : "Multiple stress signals detected."}',
        dataUsed: [
          'resting_hr',
          'hrv',
          'sleep_debt',
          'stress',
          'training_load'
        ],
        confidence: 0.7,
        actionableSteps: [
          'Prioritize 8+ hours of sleep tonight',
          'Consider a rest or active recovery day',
          'Reduce caffeine and stimulant intake',
        ],
        severity: systemStrain.category == StrainCategory.high
            ? InsightSeverity.alert
            : InsightSeverity.warning,
        generatedAt: now,
      ));
    }

    // Autonomic balance insight
    if (autonomicBalance != null &&
        autonomicBalance.state == AutonomicState.sympatheticElevated) {
      insights.add(HealthInsight(
        id: 'autonomic_sympathetic',
        title: 'Sympathetic Activity Elevated',
        reason: autonomicBalance.description,
        dataUsed: ['hrv_trend', 'stress_trend', 'sleep_trend'],
        confidence: 0.6,
        actionableSteps: [
          'Practice deep breathing or box breathing (4-7-8 pattern)',
          'Limit high-intensity training temporarily',
          'Focus on parasympathetic activation: nature walks, meditation',
        ],
        severity: InsightSeverity.nudge,
        disclaimer: autonomicBalance.disclaimer,
        generatedAt: now,
      ));
    }

    // Cardiometabolic risk insight
    if (cardioRisk != null &&
        cardioRisk.category == CardiometabolicRiskCategory.elevated) {
      insights.add(HealthInsight(
        id: 'cardiometabolic_risk_elevated',
        title: 'Cardiometabolic Risk Elevated',
        reason: 'Risk score: ${cardioRisk.riskScore.toStringAsFixed(0)}/100. '
            '${cardioRisk.contributingFactors.isNotEmpty ? cardioRisk.contributingFactors.first : "Multiple risk factors identified."}',
        dataUsed: ['blood_pressure', 'hba1c', 'cholesterol', 'hdl'],
        confidence: cardioRisk.confidence,
        actionableSteps: [
          'Discuss risk profile with your healthcare provider',
          'Focus on modifiable factors: exercise, diet, stress management',
        ],
        severity: InsightSeverity.alert,
        disclaimer: cardioRisk.disclaimer,
        generatedAt: now,
      ));
    }

    // CRP spike insight
    if (inflammationTrend != null && inflammationTrend.spikeDetected) {
      insights.add(HealthInsight(
        id: 'crp_spike',
        title: 'Inflammation Spike Detected',
        reason: inflammationTrend.interpretation,
        dataUsed: ['crp_lab_values'],
        confidence: 0.65,
        actionableSteps: [
          'Monitor for symptoms and log any illness',
          'Ensure adequate rest and recovery',
          'Consider follow-up CRP test in 2-4 weeks',
        ],
        severity: InsightSeverity.warning,
        disclaimer: inflammationTrend.disclaimer,
        generatedAt: now,
      ));
    }

    // Screening reminders
    if (screeningReminders != null) {
      final overdueCount = screeningReminders.where((r) => r.isOverdue).length;
      if (overdueCount > 0) {
        insights.add(HealthInsight(
          id: 'screening_overdue',
          title: '$overdueCount Screening${overdueCount > 1 ? "s" : ""} Due',
          reason: 'You have $overdueCount preventive screening'
              '${overdueCount > 1 ? "s" : ""} that may be due for scheduling.',
          dataUsed: ['screening_schedule'],
          confidence: 0.9,
          actionableSteps: [
            'Review your screening schedule in Health Timeline',
            'Schedule overdue checkups with your provider',
          ],
          severity: InsightSeverity.nudge,
          disclaimer: 'General awareness reminders. Your provider determines '
              'actual screening schedule.',
          generatedAt: now,
        ));
      }
    }

    return insights;
  }

  static HealthInsight _lowScoreInsight(
      HealthDimension dim, SubScore sub, DateTime now) {
    return HealthInsight(
      id: '${dim.name}_low',
      title:
          '${dim.name[0].toUpperCase()}${dim.name.substring(1)} Needs Attention',
      reason: 'Score: ${sub.value.toStringAsFixed(0)}/100. '
          '${sub.explain.isNotEmpty ? sub.explain.first : ""}',
      dataUsed: sub.sourcesUsed,
      confidence: sub.confidence,
      actionableSteps: _actionsForDimension(dim),
      severity: InsightSeverity.warning,
      generatedAt: now,
    );
  }

  static HealthInsight _moderateScoreInsight(
      HealthDimension dim, SubScore sub, DateTime now) {
    return HealthInsight(
      id: '${dim.name}_moderate',
      title: '${dim.name[0].toUpperCase()}${dim.name.substring(1)} Can Improve',
      reason: 'Score: ${sub.value.toStringAsFixed(0)}/100. '
          '${sub.explain.isNotEmpty ? sub.explain.first : ""}',
      dataUsed: sub.sourcesUsed,
      confidence: sub.confidence,
      actionableSteps: _actionsForDimension(dim),
      severity: InsightSeverity.nudge,
      generatedAt: now,
    );
  }

  static List<String> _actionsForDimension(HealthDimension dim) {
    switch (dim) {
      case HealthDimension.fitness:
        return [
          'Aim for 150+ min moderate activity per week (WHO)',
          'Start with 10-minute walking sessions and build up',
        ];
      case HealthDimension.strength:
        return [
          'Target 2+ strength training days per week (WHO)',
          'Focus on compound movements for major muscle groups',
        ];
      case HealthDimension.sleep:
        return [
          'Aim for 7+ hours per night (AASM)',
          'Keep a consistent sleep schedule',
        ];
      case HealthDimension.nutrition:
        return [
          'Log meals consistently for better tracking',
          'Focus on hitting protein targets first',
        ];
      case HealthDimension.stress:
        return [
          'Consider completing PSS-10 for accurate assessment',
          'Try breathwork or meditation for 5 min daily',
        ];
      case HealthDimension.cardiometabolic:
        return [
          'Continue regular monitoring',
          'Consult healthcare provider for interpretation',
        ];
    }
  }
}

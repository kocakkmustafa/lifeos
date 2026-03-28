import 'package:flutter/material.dart';
import 'package:lifeos/core/services/streak_service.dart';

// ─── STRATEGIC RADAR ──────────────────────────────────────────────────────────

class StrategicRadarData {
  final double freedom;
  final double discipline;
  final double growth;
  final double energy;
  final double alignment;
  final double satisfaction;

  // Metadata for radar axes
  final double freedomTarget;
  final double disciplineTarget;
  final double growthTarget;
  final double energyTarget;
  final double alignmentTarget;
  final double satisfactionTarget;

  const StrategicRadarData({
    required this.freedom,
    required this.discipline,
    required this.growth,
    required this.energy,
    required this.alignment,
    required this.satisfaction,
    this.freedomTarget = 10.0,
    this.disciplineTarget = 10.0,
    this.growthTarget = 10.0,
    this.energyTarget = 10.0,
    this.alignmentTarget = 10.0,
    this.satisfactionTarget = 10.0,
  });

  factory StrategicRadarData.empty() {
    return const StrategicRadarData(
      freedom: 0,
      discipline: 0,
      growth: 0,
      energy: 0,
      alignment: 0,
      satisfaction: 0,
    );
  }
}

// ─── GLOBAL LIFE SCORE ────────────────────────────────────────────────────────

class GlobalLifeScore {
  final int currentScore;
  final double weeklyTrend; // +2.5 or -1.2
  final double monthlyTrend;
  final double stabilityIndex; // 0.0 to 1.0 (Low Volatility = High Stability)
  final double volatility; // Raw volatility metric

  const GlobalLifeScore({
    required this.currentScore,
    required this.weeklyTrend,
    required this.monthlyTrend,
    required this.stabilityIndex,
    required this.volatility,
  });

  factory GlobalLifeScore.empty() {
    return const GlobalLifeScore(
      currentScore: 0,
      weeklyTrend: 0,
      monthlyTrend: 0,
      stabilityIndex: 0,
      volatility: 0,
    );
  }
}

// ─── MILESTONES ──────────────────────────────────────────────────────────────

class Milestone {
  final String id;
  final String title;
  final double current;
  final double target;
  final String remainingText; // "18 hours left", "42 days left"
  final DateTime estimatedCompletionDate;
  final Color? color;
  final IconData? icon;

  const Milestone({
    required this.id,
    required this.title,
    required this.current,
    required this.target,
    required this.remainingText,
    required this.estimatedCompletionDate,
    this.color,
    this.icon,
  });

  double get progress => (current / target).clamp(0.0, 1.0);
}

// ─── HELPER DATA CLASSES ──────────────────────────────────────────────────────

class TopHolding {
  final String name;
  final double price;
  final double plPercent;
  const TopHolding(
      {required this.name, required this.price, required this.plPercent});
}

class EducationTask {
  final String title;
  final double progress; // 0.0–1.0
  final String nextStep;
  final bool isCompleted;
  const EducationTask(
      {required this.title,
      required this.progress,
      required this.nextStep,
      required this.isCompleted});
}

class ScheduleEntry {
  final String day;
  final String time;
  final String courseName;
  const ScheduleEntry(
      {required this.day, required this.time, required this.courseName});
}

class LongTermGoal {
  final String horizon; // '1Y', '3Y', '5Y'
  final String title;
  final double progress; // 0.0–1.0
  final String summary;
  const LongTermGoal(
      {required this.horizon,
      required this.title,
      required this.progress,
      required this.summary});
}

// ─── STRATEGIC MODULES (Cards) ────────────────────────────────────────────────

enum ModuleStatus { strong, stable, declining, critical }

abstract class StrategicModuleData {
  final String title;
  final ModuleStatus status;
  final double trendValue;
  final String insight;

  const StrategicModuleData({
    required this.title,
    required this.status,
    required this.trendValue,
    required this.insight,
  });
}

class FinanceModuleData extends StrategicModuleData {
  final double netWorth;
  final double savingsRate;
  final double financialFreedomProgress;
  final bool isGrowthMode;
  final Map<String, double> assetAllocation;
  final List<double> netWorthHistory;

  // New: Change rates
  final double todayChange;
  final double monthlyChange;
  final double yearlyChange;

  // New: Top 5 Holdings
  final List<TopHolding> topHoldings;

  // New: Mini metrics
  final String liquidityRatio;
  final String debtAssetRatio;
  final String riskLevel;

  // New: Financial Health Indicators
  final Map<String, String> healthIndicators;

  // New: AI Suggestions
  final List<String> aiSuggestions;

  const FinanceModuleData({
    required this.netWorth,
    required this.savingsRate,
    required this.financialFreedomProgress,
    required this.isGrowthMode,
    required this.assetAllocation,
    required this.netWorthHistory,
    this.todayChange = 0.0,
    this.monthlyChange = 0.0,
    this.yearlyChange = 0.0,
    this.topHoldings = const [],
    this.liquidityRatio = '--',
    this.debtAssetRatio = '--',
    this.riskLevel = '--',
    this.healthIndicators = const {},
    this.aiSuggestions = const [],
    required super.status,
    required super.trendValue,
    required super.insight,
  }) : super(title: 'Finance');
}

class DailyFocus {
  final String module; // 'health', 'education', 'finance', 'life'
  final String message;
  final String actionLabel;
  final String route; // navigation route
  final IconData icon;

  const DailyFocus({
    required this.module,
    required this.message,
    required this.actionLabel,
    required this.route,
    required this.icon,
  });
}

class HealthModuleData extends StrategicModuleData {
  final int fitnessAdherence; // 0-7
  final int dietAdherence; // 0-7
  final int sleepAdherence; // 0-7
  final int stressAdherence; // 0-7
  final int medAdherence; // 0-7
  final int totalAdherenceScore; // e.g. 28/35
  final Map<String, List<bool>>
      dailyAdherence; // Key: Tracker Name, Value: [Mon, Tue, ..., Sun]

  // Monthly Adherence (e.g. 18/30)
  final int fitnessMonthlyDays;
  final int dietMonthlyDays;
  final int sleepMonthlyDays;
  final int stressMonthlyDays;
  final int medMonthlyDays;

  // Streaks
  final int fitnessStreak;
  final int dietStreak;
  final int sleepStreak;
  final int stressStreak;
  final int medStreak;

  // Momentum Sentences
  final String weeklyMomentum;
  final String monthlyMomentum;

  // AI Suggestions
  final List<String> aiSuggestions;

  // Recovery-Aware Streak (rest/sick/injured days don't break the streak)
  final StreakResult? recoveryAwareStreak;

  const HealthModuleData({
    required this.fitnessAdherence,
    required this.dietAdherence,
    required this.sleepAdherence,
    required this.stressAdherence,
    required this.medAdherence,
    required this.totalAdherenceScore,
    required this.dailyAdherence,
    required this.fitnessMonthlyDays,
    required this.dietMonthlyDays,
    required this.sleepMonthlyDays,
    required this.stressMonthlyDays,
    required this.medMonthlyDays,
    required this.fitnessStreak,
    required this.dietStreak,
    required this.sleepStreak,
    required this.stressStreak,
    required this.medStreak,
    required this.weeklyMomentum,
    required this.monthlyMomentum,
    this.aiSuggestions = const [],
    this.recoveryAwareStreak,
    required super.status,
    required super.trendValue,
    required super.insight,
  }) : super(title: 'Health');
}

class EducationModuleData extends StrategicModuleData {
  final double weeklyHours;
  final double skillDepthIndex;
  final double learningConsistency;
  final double completionRate;
  final int consistencyStreak;
  final double momentumStability;
  final List<double> weeklyStudyHoursGraph;

  // New: Top 3 Weekly Tasks
  final List<EducationTask> topTasks;

  // New: Monthly overview
  final int monthlyCompleted;
  final int monthlyTotal;

  // New: Weekly schedule
  final List<ScheduleEntry> weeklySchedule;

  // AI Suggestions
  final List<String> aiSuggestions;

  // Recovery-Aware Streak (rest/sick/injured days don't break the streak)
  final StreakResult? recoveryAwareStreak;

  const EducationModuleData({
    required this.weeklyHours,
    required this.skillDepthIndex,
    required this.learningConsistency,
    required this.completionRate,
    required this.consistencyStreak,
    required this.momentumStability,
    required this.weeklyStudyHoursGraph,
    this.topTasks = const [],
    this.monthlyCompleted = 0,
    this.monthlyTotal = 0,
    this.weeklySchedule = const [],
    this.aiSuggestions = const [],
    this.recoveryAwareStreak,
    required super.status,
    required super.trendValue,
    required super.insight,
  }) : super(title: 'Education');
}

class LifeModuleData extends StrategicModuleData {
  final double alignmentScore;
  final double visionProgress;
  final bool strategicDriftWarning;
  final StrategicRadarData subRadarData;
  final String? currentFocusMode;

  // New: Merged Life Score
  final int lifeScore;
  final double lifeScoreTrend; // 7D delta

  // New: Short-term goal
  final String shortTermGoalTitle;
  final double shortTermGoalProgress; // 0.0–1.0

  // New: Long-term goals
  final List<LongTermGoal> longTermGoals;

  // New: Coaching
  final String coachingSentence;

  // AI Suggestions
  final List<String> aiSuggestions;

  const LifeModuleData({
    required this.alignmentScore,
    required this.visionProgress,
    required this.strategicDriftWarning,
    required this.subRadarData,
    this.currentFocusMode,
    this.lifeScore = 0,
    this.lifeScoreTrend = 0.0,
    this.shortTermGoalTitle = '',
    this.shortTermGoalProgress = 0.0,
    this.longTermGoals = const [],
    this.coachingSentence = '',
    this.aiSuggestions = const [],
    required super.status,
    required super.trendValue,
    required super.insight,
  }) : super(title: 'Life Center');
}

// ─── SUMMARY AGGREGATE ────────────────────────────────────────────────────────

class StrategicSummary {
  final StrategicRadarData radarData;
  final GlobalLifeScore lifeScore;
  final List<Milestone> milestones;
  final FinanceModuleData finance;
  final HealthModuleData health;
  final EducationModuleData education;
  final LifeModuleData life;

  /// Recovery-aware overall streak (rest/sick/injured days preserved).
  final StreakResult? overallRecoveryAwareStreak;

  const StrategicSummary({
    required this.radarData,
    required this.lifeScore,
    required this.milestones,
    required this.finance,
    required this.health,
    required this.education,
    required this.life,
    this.overallRecoveryAwareStreak,
  });
}

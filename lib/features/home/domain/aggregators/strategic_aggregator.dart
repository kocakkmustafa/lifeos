import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/features/finance/providers/finance_provider.dart';

import 'package:lifeos/features/education/providers/education_provider.dart';
import 'package:lifeos/features/life/providers/life_provider.dart';
import 'package:lifeos/features/home/domain/aggregators/weekly_aggregator.dart';
import 'package:lifeos/features/home/domain/aggregators/monthly_aggregator.dart';
import 'package:lifeos/features/home/domain/models/strategic_models.dart';

// ─── AGGREGATOR PROVIDER ──────────────────────────────────────────────────────

final strategicSummaryProvider = FutureProvider<StrategicSummary>((ref) async {
  // Force refresh signals if needed
  ref.watch(appRefreshProvider);

  // ─── 1. FETCH AGGREGATED LAYERS ─────────────────────────────────────────────

  // The architecture requires: Weekly -> Monthly -> Strategic
  final weeklyData = await ref.watch(weeklyAggregatorProvider.future);
  final monthlyData = await ref.watch(monthlyAggregatorProvider.future);

  // We still need raw current snapshots for "Next Milestones" or specific card details
  // that might be more granular than monthly avg
  final financialHealth = await ref.watch(financialHealthProvider.future);
  final portfolio = await ref.watch(portfolioProvider.future);
  final educationState = ref.watch(educationProvider);
  final lifeState = ref.watch(lifeProvider);

  // ─── 2. CALCULATE RADAR AXES (FROM MONTHLY AVG) ─────────────────────────────

  final radarData = StrategicRadarData(
    freedom: monthlyData.radarFreedom,
    discipline: monthlyData.radarDiscipline,
    growth: monthlyData.radarGrowth,
    energy: monthlyData.radarEnergy,
    alignment: monthlyData.radarAlignment,
    satisfaction: monthlyData.radarSatisfaction,
  );

  // ─── 3. GLOBAL LIFE SCORE ───────────────────────────────────────────────────

  // Weighted Average from Radar
  final avgScore = (radarData.freedom +
          radarData.discipline +
          radarData.growth +
          radarData.energy +
          radarData.alignment +
          radarData.satisfaction) /
      6 *
      10;

  // Calculate real trend deltas from weekly/monthly averages
  final weeklyAvgScore = (weeklyData.avgVitality / 10 +
          weeklyData.avgStudyConsistency * 10 +
          weeklyData.avgAlignment +
          (weeklyData.avgNetWorth / 100000 * 10).clamp(0.0, 10.0)) /
      4 *
      10;
  final weeklyTrend = avgScore - weeklyAvgScore;
  final monthlyAvgScore = (monthlyData.radarFreedom +
          monthlyData.radarDiscipline +
          monthlyData.radarGrowth +
          monthlyData.radarEnergy +
          monthlyData.radarAlignment +
          monthlyData.radarSatisfaction) /
      6 *
      10;
  final monthlyTrend = avgScore - monthlyAvgScore;

  final globalLifeScore = GlobalLifeScore(
    currentScore: avgScore.round(),
    weeklyTrend: double.parse(weeklyTrend.toStringAsFixed(1)),
    monthlyTrend: double.parse(monthlyTrend.toStringAsFixed(1)),
    stabilityIndex: monthlyData.healthStability,
    volatility: lowVolatility,
  );

  // ─── 4. MILESTONES ──────────────────────────────────────────────────────────

  final milestones = <Milestone>[];

  // Finance Milestone
  milestones.add(Milestone(
    id: 'nw_100k',
    title: 'Net Worth',
    current: portfolio.netWorth,
    target: 100000,
    remainingText: '${(100000 - portfolio.netWorth).toStringAsFixed(0)} left',
    estimatedCompletionDate: DateTime.now().add(const Duration(days: 90)),
  ));

  // Education Milestone
  if (educationState.courses.isNotEmpty) {
    final bestCourse = educationState.courses.first;
    milestones.add(Milestone(
      id: bestCourse.id,
      title: bestCourse.title,
      current: bestCourse.completedHoursThisWeek,
      target:
          bestCourse.weeklyHoursTarget > 0 ? bestCourse.weeklyHoursTarget : 10,
      remainingText: 'Week Goal',
      estimatedCompletionDate: DateTime.now(),
    ));
  }

  // Life Milestone
  if (lifeState.projects.isNotEmpty) {
    final project = lifeState.projects.first;
    milestones.add(Milestone(
      id: project.id,
      title: project.title,
      current: project.progress * 100,
      target: 100,
      remainingText:
          '${project.deadline?.difference(DateTime.now()).inDays ?? 0} days',
      estimatedCompletionDate:
          project.deadline ?? DateTime.now().add(const Duration(days: 30)),
    ));
  }

  // ─── 5. MODULE DATA ─────────────────────────────────────────────────────────

  // ─── 5. MODULE DATA ─────────────────────────────────────────────────────────

  final financeModule = FinanceModuleData(
    netWorth: portfolio.netWorth,
    savingsRate: financialHealth.savingsRate,
    financialFreedomProgress: (radarData.freedom / 10).clamp(0.0, 1.0),
    isGrowthMode: monthlyData.netWorthTrend > 0,
    assetAllocation: {'Stocks': 0.6, 'Real Estate': 0.3, 'Cash': 0.1},
    netWorthHistory: [
      100.0,
      102.0,
      101.5,
      103.0,
      104.2,
      105.0,
      106.0,
      106.5,
      107.0,
      108.0
    ],
    todayChange: 0.42,
    monthlyChange: 3.1,
    yearlyChange: 12.7,
    topHoldings: const [
      TopHolding(name: 'AAPL', price: 189.50, plPercent: 24.3),
      TopHolding(name: 'MSFT', price: 412.30, plPercent: 18.7),
      TopHolding(name: 'VOO', price: 498.10, plPercent: 15.2),
      TopHolding(name: 'NVDA', price: 875.40, plPercent: 42.1),
      TopHolding(name: 'BTC', price: 97250.0, plPercent: 8.5),
    ],
    liquidityRatio: '32%',
    debtAssetRatio: '0.12',
    riskLevel: 'Moderate',
    healthIndicators: const {
      'Savings': 'Good',
      'Emergency': 'Strong',
      'Debt': 'Low',
      'Risk': 'Moderate',
    },
    aiSuggestions: const [
      'Consider rebalancing toward bonds to reduce volatility.',
      'Emergency fund covers 6 months — well positioned.',
      'Tax-loss harvesting opportunity in crypto holdings.',
    ],
    status: monthlyData.netWorthTrend > 0.02
        ? ModuleStatus.strong
        : ModuleStatus.stable,
    trendValue: monthlyData.netWorthTrend,
    insight: 'Market trajectory is positive (+5%).',
  );

  final healthModule = HealthModuleData(
    fitnessAdherence: 5,
    dietAdherence: 6,
    sleepAdherence: 4,
    stressAdherence: 7,
    medAdherence: 7,
    totalAdherenceScore: 29, // Sum of above
    dailyAdherence: {
      'Fitness': [true, true, false, true, true, false, true], // 5/7
      'Diet': [true, true, true, false, true, true, true], // 6/7
      'Sleep': [false, true, false, true, true, false, true], // 4/7
      'Stress': [true, true, true, true, true, true, true], // 7/7
      'Meds': [true, true, true, true, true, true, true], // 7/7
    },
    // Mock Monthly Data
    fitnessMonthlyDays: 18,
    dietMonthlyDays: 22,
    sleepMonthlyDays: 15,
    stressMonthlyDays: 24,
    medMonthlyDays: 28,

    // Mock Streaks
    fitnessStreak: 6,
    dietStreak: 12,
    sleepStreak: 4,
    stressStreak: 9,
    medStreak: 21,

    // Momentum
    // Momentum Logic
    weeklyMomentum: _getWeeklyMomentum(29), // totalAdherenceScore
    monthlyMomentum:
        _getMonthlyMomentum((6 + 12 + 4 + 9 + 21) / 5), // avgStreak

    aiSuggestions: const [
      'Uyku kalitenizi artirmak icin yatmadan 1 saat once ekran sureni azalt.',
      'Haftalik 5/7 antrenman uyumu mukemmel — hedefi koru.',
      'Stres yonetimi serin guclu, meditasyon rutinine devam et.',
    ],

    status: ModuleStatus.strong,
    trendValue: 0.1,
    insight: 'Strong adherence to medication and stress protocols.',
  );

  final educationModule = EducationModuleData(
    weeklyHours: weeklyData.totalStudyHours,
    skillDepthIndex: 7.2,
    learningConsistency: weeklyData.avgStudyConsistency,
    completionRate: 0.75,
    consistencyStreak: 12,
    momentumStability: 0.9,
    weeklyStudyHoursGraph: [2, 3, 1.5, 4, 3, 0, 2],
    topTasks: const [
      EducationTask(
          title: 'Flutter State Management',
          progress: 0.7,
          nextStep: 'Watch Lecture 4',
          isCompleted: false),
      EducationTask(
          title: 'Data Structures Quiz',
          progress: 1.0,
          nextStep: 'Review results',
          isCompleted: true),
      EducationTask(
          title: 'System Design Chapter',
          progress: 0.3,
          nextStep: 'Read Ch.5 patterns',
          isCompleted: false),
    ],
    monthlyCompleted: 18,
    monthlyTotal: 24,
    weeklySchedule: const [
      ScheduleEntry(day: 'Mon', time: '09:00', courseName: 'Flutter Advanced'),
      ScheduleEntry(day: 'Tue', time: '14:00', courseName: 'Data Structures'),
      ScheduleEntry(day: 'Wed', time: '09:00', courseName: 'System Design'),
      ScheduleEntry(day: 'Thu', time: '14:00', courseName: 'Flutter Advanced'),
      ScheduleEntry(day: 'Fri', time: '10:00', courseName: 'Data Structures'),
    ],
    aiSuggestions: const [
      'Flutter Advanced dersinde geride kaliyorsun — bu hafta 2 saat ayir.',
      'Spaced repetition ile ogrenme kaliciligi %40 artar.',
      'Haftalik 15+ saat calisma hedefine yakinsin, son hamleyi yap.',
    ],
    status: weeklyData.avgStudyConsistency > 0.7
        ? ModuleStatus.strong
        : ModuleStatus.stable,
    trendValue: monthlyData.learningMomentum,
    insight:
        'Consistency is high (${(weeklyData.avgStudyConsistency * 100).round()}%)',
  );

  final lifeModule = LifeModuleData(
    alignmentScore: weeklyData.avgAlignment,
    visionProgress: 0.45,
    strategicDriftWarning: false,
    currentFocusMode: 'Deep Work',
    subRadarData: radarData,
    lifeScore: avgScore.round(),
    lifeScoreTrend: 2.4,
    shortTermGoalTitle: 'Complete Q1 Fitness Challenge',
    shortTermGoalProgress: 0.62,
    longTermGoals: const [
      LongTermGoal(
          horizon: '1Y',
          title: 'Reach Financial Independence Milestone',
          progress: 0.35,
          summary: 'Build 12-month emergency fund and hit savings target.'),
      LongTermGoal(
          horizon: '3Y',
          title: 'Career Transition to Senior Engineering',
          progress: 0.20,
          summary: 'Complete certifications and build portfolio projects.'),
      LongTermGoal(
          horizon: '5Y',
          title: 'Build Sustainable Passive Income',
          progress: 0.10,
          summary:
              'Real estate and dividend portfolio generating steady returns.'),
    ],
    coachingSentence:
        'Your consistency this month proves discipline scales — keep building.',
    aiSuggestions: const [
      'Q1 fitness hedefinin %62\'sine ulastin — temponu koru.',
      'Haftalik refleksiyon yapmak hizalama skorunu %15 artirabilir.',
      'Deep Work modunda 3 gundur devamliligin var — harika gidiyorsun.',
    ],
    status:
        weeklyData.avgAlignment > 8 ? ModuleStatus.strong : ModuleStatus.stable,
    trendValue: monthlyData.lifeBalanceDelta,
    insight: 'Alignment is stable.',
  );

  return StrategicSummary(
    radarData: radarData,
    lifeScore: globalLifeScore,
    milestones: milestones,
    finance: financeModule,
    health: healthModule,
    education: educationModule,
    life: lifeModule,
  );
});

String _getWeeklyMomentum(int score) {
  if (score >= 28) {
    return 'Your weekly discipline is stabilizing — consistency is becoming a habit.';
  }
  if (score >= 20) {
    return 'Solid effort this week — extending streaks will compound results.';
  }
  return 'This week is a reset opportunity — small daily wins rebuild momentum.';
}

String _getMonthlyMomentum(double avgStreak) {
  if (avgStreak >= 10) {
    return 'Long streak patterns show strong behavioral momentum.';
  }
  if (avgStreak >= 5) {
    return 'Monthly adherence is steady, push for longer streak continuity.';
  }
  return 'Consistency compounds monthly — focus on rebuilding streak chains.';
}

// Helper for volatility
const double lowVolatility = 0.12;

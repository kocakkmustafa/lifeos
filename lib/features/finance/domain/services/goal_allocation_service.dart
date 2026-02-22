import 'dart:math';

/// A single financial goal definition.
class FinancialGoal {
  final String id;
  final String name;
  final GoalCategory category;
  final double targetAmount;
  final int timeHorizonYears;
  final double currentAllocation;
  final double monthlyContribution;

  const FinancialGoal({
    required this.id,
    required this.name,
    required this.category,
    required this.targetAmount,
    required this.timeHorizonYears,
    this.currentAllocation = 0,
    this.monthlyContribution = 0,
  });
}

enum GoalCategory { retirement, house, vehicle, education, emergency, custom }

/// Result of goal analysis.
class GoalAnalysisResult {
  final String goalId;
  final String goalName;
  final GoalCategory category;
  final double targetAmount;
  final double currentAmount;
  final double projectedAmount;
  final double successProbability;
  final double shortfall;
  final double requiredMonthly;
  final int yearsRemaining;

  const GoalAnalysisResult({
    required this.goalId,
    required this.goalName,
    required this.category,
    required this.targetAmount,
    required this.currentAmount,
    required this.projectedAmount,
    required this.successProbability,
    required this.shortfall,
    required this.requiredMonthly,
    required this.yearsRemaining,
  });
}

/// Multi-goal capital allocation and analysis service.
class GoalAllocationService {
  /// Suggested return rate per goal category (risk-appropriate).
  static const Map<GoalCategory, double> categoryReturns = {
    GoalCategory.retirement: 0.08,
    GoalCategory.house: 0.06,
    GoalCategory.vehicle: 0.04,
    GoalCategory.education: 0.06,
    GoalCategory.emergency: 0.02,
    GoalCategory.custom: 0.07,
  };

  static const Map<GoalCategory, double> categoryVolatility = {
    GoalCategory.retirement: 0.15,
    GoalCategory.house: 0.10,
    GoalCategory.vehicle: 0.06,
    GoalCategory.education: 0.10,
    GoalCategory.emergency: 0.02,
    GoalCategory.custom: 0.12,
  };

  /// Analyze a single goal.
  static GoalAnalysisResult analyzeGoal(FinancialGoal goal) {
    final r = categoryReturns[goal.category] ?? 0.07;
    final n = goal.timeHorizonYears;
    final annualContrib = goal.monthlyContribution * 12;

    // FV projection
    final fv = _futureValue(goal.currentAllocation, annualContrib, r, n);

    // Shortfall
    final shortfall = (goal.targetAmount - fv).clamp(0, double.infinity);

    // Required monthly to meet target
    double requiredMonthly = 0;
    if (fv < goal.targetAmount && n > 0) {
      final pvOfTarget = goal.targetAmount / pow(1 + r, n);
      final deficit = pvOfTarget - goal.currentAllocation;
      if (deficit > 0 && r > 0) {
        final annuityFactor = ((pow(1 + r, n) - 1) / r);
        requiredMonthly = (deficit * pow(1 + r, n) / annuityFactor) / 12;
      }
    }

    // Success probability via simplified Monte Carlo
    final vol = categoryVolatility[goal.category] ?? 0.12;
    final successProb = _goalSuccessProbability(
      current: goal.currentAllocation,
      annualContrib: annualContrib,
      meanReturn: r,
      volatility: vol,
      target: goal.targetAmount,
      years: n,
    );

    return GoalAnalysisResult(
      goalId: goal.id,
      goalName: goal.name,
      category: goal.category,
      targetAmount: goal.targetAmount,
      currentAmount: goal.currentAllocation,
      projectedAmount: fv,
      successProbability: successProb,
      shortfall: shortfall.toDouble(),
      requiredMonthly: requiredMonthly.clamp(0.0, double.infinity).toDouble(),
      yearsRemaining: n,
    );
  }

  /// Analyze all goals and return ranked results.
  static List<GoalAnalysisResult> analyzeAllGoals(List<FinancialGoal> goals) {
    return goals.map(analyzeGoal).toList()
      ..sort((a, b) => a.successProbability.compareTo(b.successProbability));
  }

  /// Distribute available capital across goals by priority.
  static Map<String, double> distributeCapital({
    required List<FinancialGoal> goals,
    required double availableMonthly,
  }) {
    final results = analyzeAllGoals(goals);
    final distribution = <String, double>{};
    double remaining = availableMonthly;

    // Priority: lowest success probability first
    for (final result in results) {
      if (remaining <= 0) break;
      final needed = result.requiredMonthly;
      final allocated = needed.clamp(0.0, remaining);
      distribution[result.goalId] = allocated;
      remaining -= allocated;
    }

    // Distribute remainder proportionally
    if (remaining > 0 && goals.isNotEmpty) {
      final perGoal = remaining / goals.length;
      for (final g in goals) {
        distribution[g.id] = (distribution[g.id] ?? 0) + perGoal;
      }
    }

    return distribution;
  }

  static double _futureValue(double pv, double pmt, double r, int n) {
    if (r <= 0) return pv + pmt * n;
    return pv * pow(1 + r, n) + pmt * ((pow(1 + r, n) - 1) / r);
  }

  static double _goalSuccessProbability({
    required double current,
    required double annualContrib,
    required double meanReturn,
    required double volatility,
    required double target,
    required int years,
    int sims = 500,
  }) {
    final rng = Random(77);
    int success = 0;

    for (int s = 0; s < sims; s++) {
      double portfolio = current;
      for (int y = 0; y < years; y++) {
        final u1 = rng.nextDouble();
        final u2 = rng.nextDouble();
        final z = sqrt(-2 * log(u1 == 0 ? 0.0001 : u1)) * cos(2 * pi * u2);
        final r = meanReturn + volatility * z;
        portfolio = portfolio * (1 + r) + annualContrib;
        if (portfolio < 0) portfolio = 0;
      }
      if (portfolio >= target) success++;
    }

    return success / sims * 100;
  }
}

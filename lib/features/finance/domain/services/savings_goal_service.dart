import 'dart:math';

/// Projects savings goal completion timelines and required contributions.
class SavingsGoalService {
  const SavingsGoalService();

  GoalProjection projectGoalCompletion({
    required double currentAmount,
    required double targetAmount,
    required double monthlyContribution,
    double annualReturnRate = 0.0,
  }) {
    if (monthlyContribution <= 0) {
      return const GoalProjection(
        monthsToGoal: -1,
        projectedDate: null,
        onTrack: false,
        milestones: [],
      );
    }

    final remaining = targetAmount - currentAmount;
    if (remaining <= 0) {
      return GoalProjection(
        monthsToGoal: 0,
        projectedDate: DateTime.now(),
        onTrack: true,
        milestones: [],
      );
    }

    final monthlyRate = annualReturnRate / 12;
    int months = 0;
    double accumulated = currentAmount;
    final milestones = <GoalMilestone>[];
    final milestonePercents = [0.25, 0.50, 0.75, 1.0];
    int nextIdx = 0;

    while (nextIdx < milestonePercents.length &&
        (currentAmount / targetAmount) >= milestonePercents[nextIdx]) {
      nextIdx++;
    }

    while (accumulated < targetAmount && months < 600) {
      accumulated = accumulated * (1 + monthlyRate) + monthlyContribution;
      months++;

      if (nextIdx < milestonePercents.length &&
          (accumulated / targetAmount) >= milestonePercents[nextIdx]) {
        milestones.add(
          GoalMilestone(
            percent: milestonePercents[nextIdx],
            monthsFromNow: months,
            projectedDate: DateTime.now().add(Duration(days: months * 30)),
            projectedAmount: accumulated,
          ),
        );
        nextIdx++;
      }
    }

    return GoalProjection(
      monthsToGoal: months,
      projectedDate: months < 600
          ? DateTime.now().add(Duration(days: months * 30))
          : null,
      onTrack: months < 600,
      milestones: milestones,
    );
  }

  double requiredMonthlyContribution({
    required double currentAmount,
    required double targetAmount,
    required DateTime targetDate,
    double annualReturnRate = 0.0,
  }) {
    final months = targetDate.difference(DateTime.now()).inDays / 30.0;
    if (months <= 0) return targetAmount - currentAmount;

    final remaining = targetAmount - currentAmount;
    if (remaining <= 0) return 0;

    final monthlyRate = annualReturnRate / 12;
    if (monthlyRate == 0) return remaining / months;

    final n = months.ceil();
    final compoundFactor = pow(1 + monthlyRate, n).toDouble();
    final annuityFactor = (compoundFactor - 1) / monthlyRate;
    final futureCurrentValue = currentAmount * compoundFactor;

    return (targetAmount - futureCurrentValue) / annuityFactor;
  }
}

class GoalProjection {
  final int monthsToGoal;
  final DateTime? projectedDate;
  final bool onTrack;
  final List<GoalMilestone> milestones;

  const GoalProjection({
    required this.monthsToGoal,
    required this.projectedDate,
    required this.onTrack,
    required this.milestones,
  });
}

class GoalMilestone {
  final double percent;
  final int monthsFromNow;
  final DateTime projectedDate;
  final double projectedAmount;

  const GoalMilestone({
    required this.percent,
    required this.monthsFromNow,
    required this.projectedDate,
    required this.projectedAmount,
  });
}

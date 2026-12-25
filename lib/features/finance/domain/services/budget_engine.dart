/// Budget methodology engine supporting zero-based and envelope budgeting.
class BudgetEngine {
  const BudgetEngine();

  double calculateUnassigned({
    required double totalIncome,
    required List<EnvelopeState> envelopes,
  }) {
    final totalAllocated =
        envelopes.fold(0.0, (sum, e) => sum + e.allocatedAmount);
    return totalIncome - totalAllocated;
  }

  double envelopeRemaining(EnvelopeState envelope) {
    return envelope.allocatedAmount +
        envelope.rolloverAmount -
        envelope.spentAmount;
  }

  /// PocketGuard-style "Safe to Spend" calculation.
  double safeToSpend({
    required double monthlyIncome,
    required double fixedBillsTotal,
    required double savingsGoalContributions,
    required double alreadySpentDiscretionary,
  }) {
    return monthlyIncome -
        fixedBillsTotal -
        savingsGoalContributions -
        alreadySpentDiscretionary;
  }

  /// YNAB-style "Age of Money" — average days between earning and spending.
  double calculateAgeOfMoney({
    required List<DatedAmount> incomes,
    required List<DatedAmount> expenses,
  }) {
    if (incomes.isEmpty || expenses.isEmpty) return 0;

    final incomeQueue = incomes
        .map((i) => _IncomeSlot(date: i.date, remaining: i.amount))
        .toList();
    final ages = <double>[];
    int incomeIdx = 0;

    for (final expense in expenses) {
      double remaining = expense.amount;
      while (remaining > 0 && incomeIdx < incomeQueue.length) {
        final slot = incomeQueue[incomeIdx];
        final consumed =
            remaining < slot.remaining ? remaining : slot.remaining;
        final ageDays = expense.date.difference(slot.date).inDays.toDouble();
        ages.add(ageDays * consumed);
        slot.remaining -= consumed;
        remaining -= consumed;
        if (slot.remaining <= 0.01) incomeIdx++;
      }
    }

    final totalSpent = expenses.fold(0.0, (s, e) => s + e.amount);
    return totalSpent > 0
        ? ages.fold(0.0, (s, a) => s + a) / totalSpent
        : 0;
  }

  List<EnvelopeState> rolloverPeriod(List<EnvelopeState> envelopes) {
    return envelopes.map((e) {
      if (!e.allowRollover) {
        return e.copyWith(rolloverAmount: 0, spentAmount: 0);
      }
      final leftover =
          e.allocatedAmount + e.rolloverAmount - e.spentAmount;
      return e.copyWith(
        rolloverAmount: leftover > 0 ? leftover : 0,
        spentAmount: 0,
      );
    }).toList();
  }

  double budgetHealthScore({
    required double unassignedAmount,
    required List<EnvelopeState> envelopes,
  }) {
    double score = 100;

    if (unassignedAmount.abs() > 0.01) {
      score -= (unassignedAmount.abs() / 100).clamp(0, 20);
    }

    for (final e in envelopes) {
      final remaining = envelopeRemaining(e);
      if (remaining < 0) {
        final overPercent =
            remaining.abs() / (e.allocatedAmount.abs() + 0.01);
        score -= (overPercent * 20).clamp(0, 15);
      }
    }

    return score.clamp(0, 100);
  }

  /// Composite daily "Financial Pulse" score (0-100).
  double calculateFinancialPulse({
    required double budgetHealth,
    required double safeToSpendRatio,
    required double savingsRatePercent,
    required double upcomingBillsCoverage,
    required double netWorthTrendPercent,
  }) {
    return ((budgetHealth * 0.30) +
            (safeToSpendRatio.clamp(0, 100) * 0.25) +
            (savingsRatePercent.clamp(0, 50) * 2 * 0.20) +
            (upcomingBillsCoverage.clamp(0, 100) * 0.15) +
            ((netWorthTrendPercent.clamp(-10, 10) * 5 + 50).clamp(0, 100) *
                0.10))
        .clamp(0, 100);
  }
}

class EnvelopeState {
  final String id;
  final String name;
  final double allocatedAmount;
  final double spentAmount;
  final double rolloverAmount;
  final bool allowRollover;

  const EnvelopeState({
    required this.id,
    required this.name,
    required this.allocatedAmount,
    required this.spentAmount,
    required this.rolloverAmount,
    required this.allowRollover,
  });

  EnvelopeState copyWith({
    double? allocatedAmount,
    double? spentAmount,
    double? rolloverAmount,
    bool? allowRollover,
  }) =>
      EnvelopeState(
        id: id,
        name: name,
        allocatedAmount: allocatedAmount ?? this.allocatedAmount,
        spentAmount: spentAmount ?? this.spentAmount,
        rolloverAmount: rolloverAmount ?? this.rolloverAmount,
        allowRollover: allowRollover ?? this.allowRollover,
      );
}

class DatedAmount {
  final DateTime date;
  final double amount;
  const DatedAmount({required this.date, required this.amount});
}

class _IncomeSlot {
  final DateTime date;
  double remaining;
  _IncomeSlot({required this.date, required this.remaining});
}

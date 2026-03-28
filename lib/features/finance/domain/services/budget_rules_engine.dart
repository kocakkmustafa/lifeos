/// Supported budget methodologies.
enum BudgetRule { rule50_30_20, envelope, zeroBased, custom }

/// Spending category classification for the 50/30/20 rule.
enum SpendingCategory { need, want, saving }

/// Single allocation line within a budget.
class BudgetAllocation {
  final String category;
  final double allocated;
  final double spent;
  final double remaining;
  final double percentUsed;
  final bool isOverBudget;

  const BudgetAllocation({
    required this.category,
    required this.allocated,
    required this.spent,
    required this.remaining,
    required this.percentUsed,
    required this.isOverBudget,
  });

  factory BudgetAllocation.fromSpending({
    required String category,
    required double allocated,
    required double spent,
  }) {
    final remaining = allocated - spent;
    final percentUsed = allocated > 0 ? (spent / allocated) * 100 : 0.0;
    return BudgetAllocation(
      category: category,
      allocated: allocated,
      spent: spent,
      remaining: remaining,
      percentUsed: percentUsed,
      isOverBudget: remaining < 0,
    );
  }
}

/// Engine that applies various budgeting rules to income and spending data.
///
/// Supports:
/// - 50/30/20 rule (needs / wants / savings)
/// - Envelope budgeting (fixed amount per category)
/// - Zero-based budgeting (every dollar assigned)
/// - Automatic rule recommendation
class BudgetRulesEngine {
  const BudgetRulesEngine();

  // ─── Category classification for 50/30/20 ──────────────────────────

  /// Default classification of common expense categories.
  static const Map<String, SpendingCategory> defaultCategoryMap = {
    // Needs
    'kira': SpendingCategory.need,
    'rent': SpendingCategory.need,
    'mortgage': SpendingCategory.need,
    'faturalar': SpendingCategory.need,
    'utilities': SpendingCategory.need,
    'market': SpendingCategory.need,
    'groceries': SpendingCategory.need,
    'saglik': SpendingCategory.need,
    'health': SpendingCategory.need,
    'ulasim': SpendingCategory.need,
    'transport': SpendingCategory.need,
    'sigorta': SpendingCategory.need,
    'insurance': SpendingCategory.need,
    // Wants
    'yemek': SpendingCategory.want,
    'dining': SpendingCategory.want,
    'eglence': SpendingCategory.want,
    'entertainment': SpendingCategory.want,
    'alisveris': SpendingCategory.want,
    'shopping': SpendingCategory.want,
    'abonelik': SpendingCategory.want,
    'subscription': SpendingCategory.want,
    'hobi': SpendingCategory.want,
    'hobby': SpendingCategory.want,
    'seyahat': SpendingCategory.want,
    'travel': SpendingCategory.want,
    // Savings
    'birikim': SpendingCategory.saving,
    'savings': SpendingCategory.saving,
    'yatirim': SpendingCategory.saving,
    'investment': SpendingCategory.saving,
    'emeklilik': SpendingCategory.saving,
    'retirement': SpendingCategory.saving,
    'borc_odeme': SpendingCategory.saving,
    'debt': SpendingCategory.saving,
  };

  // ─── 50/30/20 Rule ─────────────────────────────────────────────────

  /// Applies the 50/30/20 rule: needs = 50%, wants = 30%, savings = 20%.
  ///
  /// [monthlyIncome] — net monthly income.
  /// [spending] — map of category name to total spent amount.
  /// [categoryMap] — optional override for category classification.
  List<BudgetAllocation> apply50_30_20(
    double monthlyIncome,
    Map<String, double> spending, {
    Map<String, SpendingCategory>? categoryMap,
  }) {
    final classMap = categoryMap ?? defaultCategoryMap;

    final needsAlloc = monthlyIncome * 0.50;
    final wantsAlloc = monthlyIncome * 0.30;
    final savingsAlloc = monthlyIncome * 0.20;

    double needsSpent = 0;
    double wantsSpent = 0;
    double savingsSpent = 0;

    for (final entry in spending.entries) {
      final key = entry.key.toLowerCase();
      final cat = classMap[key] ?? SpendingCategory.want;
      switch (cat) {
        case SpendingCategory.need:
          needsSpent += entry.value;
        case SpendingCategory.want:
          wantsSpent += entry.value;
        case SpendingCategory.saving:
          savingsSpent += entry.value;
      }
    }

    return [
      BudgetAllocation.fromSpending(
        category: 'Ihtiyaclar (50%)',
        allocated: needsAlloc,
        spent: needsSpent,
      ),
      BudgetAllocation.fromSpending(
        category: 'Istekler (30%)',
        allocated: wantsAlloc,
        spent: wantsSpent,
      ),
      BudgetAllocation.fromSpending(
        category: 'Birikim (20%)',
        allocated: savingsAlloc,
        spent: savingsSpent,
      ),
    ];
  }

  // ─── Envelope Budgeting ────────────────────────────────────────────

  /// Applies envelope budgeting where each category has a fixed allocation.
  ///
  /// [envelopes] — map of category name to allocated amount.
  /// [spending] — map of category name to spent amount.
  List<BudgetAllocation> applyEnvelope(
    Map<String, double> envelopes,
    Map<String, double> spending,
  ) {
    return envelopes.entries.map((entry) {
      final spent = spending[entry.key] ?? 0.0;
      return BudgetAllocation.fromSpending(
        category: entry.key,
        allocated: entry.value,
        spent: spent,
      );
    }).toList();
  }

  // ─── Zero-Based Budgeting ──────────────────────────────────────────

  /// Applies zero-based budgeting: every dollar of income is assigned.
  ///
  /// [income] — total monthly income.
  /// [assignments] — map of category to budgeted amount (should sum to income).
  /// [spending] — map of category to actual spent amount.
  List<BudgetAllocation> applyZeroBased(
    double income,
    Map<String, double> assignments,
    Map<String, double> spending,
  ) {
    final allocations = assignments.entries.map((entry) {
      final spent = spending[entry.key] ?? 0.0;
      return BudgetAllocation.fromSpending(
        category: entry.key,
        allocated: entry.value,
        spent: spent,
      );
    }).toList();

    // Track unassigned money
    final totalAssigned =
        assignments.values.fold(0.0, (sum, v) => sum + v);
    final unassigned = income - totalAssigned;
    if (unassigned.abs() > 0.01) {
      allocations.add(BudgetAllocation.fromSpending(
        category: 'Atanmamis',
        allocated: unassigned,
        spent: 0,
      ));
    }

    return allocations;
  }

  // ─── Rule Recommendation ───────────────────────────────────────────

  /// Analyses spending patterns and recommends the best-fit budget rule.
  ///
  /// Heuristics:
  /// 1. If spending naturally clusters near 50/30/20 -> recommend 50/30/20.
  /// 2. If categories are many and varied -> recommend envelope.
  /// 3. If user tracks nearly every dollar -> recommend zero-based.
  /// 4. Otherwise -> custom.
  BudgetRule recommendRule(
    Map<String, double> spending,
    double income, {
    Map<String, SpendingCategory>? categoryMap,
  }) {
    if (spending.isEmpty || income <= 0) return BudgetRule.custom;

    final classMap = categoryMap ?? defaultCategoryMap;

    double needsTotal = 0;
    double wantsTotal = 0;
    double savingsTotal = 0;

    for (final entry in spending.entries) {
      final key = entry.key.toLowerCase();
      final cat = classMap[key] ?? SpendingCategory.want;
      switch (cat) {
        case SpendingCategory.need:
          needsTotal += entry.value;
        case SpendingCategory.want:
          wantsTotal += entry.value;
        case SpendingCategory.saving:
          savingsTotal += entry.value;
      }
    }

    final totalSpent = needsTotal + wantsTotal + savingsTotal;
    if (totalSpent <= 0) return BudgetRule.custom;

    final needsPct = needsTotal / income;
    final wantsPct = wantsTotal / income;
    final savingsPct = savingsTotal / income;

    // Check proximity to 50/30/20
    final deviation =
        (needsPct - 0.50).abs() + (wantsPct - 0.30).abs() + (savingsPct - 0.20).abs();

    if (deviation < 0.25) return BudgetRule.rule50_30_20;

    // Many distinct categories => envelope style
    if (spending.length >= 8) return BudgetRule.envelope;

    // Near-full assignment of income => zero-based
    final coverageRatio = totalSpent / income;
    if (coverageRatio > 0.90) return BudgetRule.zeroBased;

    return BudgetRule.custom;
  }

  // ─── Helpers ───────────────────────────────────────────────────────

  /// Overall budget health score (0-100) based on allocations.
  double healthScore(List<BudgetAllocation> allocations) {
    if (allocations.isEmpty) return 100;

    double score = 100;
    for (final a in allocations) {
      if (a.isOverBudget) {
        final overRatio =
            a.allocated > 0 ? (a.spent - a.allocated) / a.allocated : 0.5;
        score -= (overRatio * 30).clamp(0, 25);
      }
    }
    return score.clamp(0, 100);
  }

  /// Friendly label for a [BudgetRule].
  static String ruleLabel(BudgetRule rule) {
    switch (rule) {
      case BudgetRule.rule50_30_20:
        return '50/30/20 Kurali';
      case BudgetRule.envelope:
        return 'Zarf Butceleme';
      case BudgetRule.zeroBased:
        return 'Sifir Tabanli Butce';
      case BudgetRule.custom:
        return 'Ozel Butce';
    }
  }
}

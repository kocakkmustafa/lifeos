import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/providers/finance_provider.dart';
import 'package:lifeos/features/finance/models/finance_models.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetsAsync = ref.watch(budgetProvider);
    final transactionsAsync = ref.watch(transactionProvider);

    return Scaffold(
      backgroundColor: GlassTheme.bgPrimary,
      appBar: AppBar(
        title: const Text("Budget Control",
            style: TextStyle(color: GlassTheme.textPrimary)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: GlassTheme.textPrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Heatmap / Progress
            const Text("Monthly Spending",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: GlassTheme.textPrimary)),
            const SizedBox(height: 16),
            budgetsAsync.when(
              data: (budgets) => Column(
                  children: budgets.map((b) => _BudgetRow(budget: b)).toList()),
              loading: () => const Center(
                  child: CircularProgressIndicator(
                      color: GlassTheme.financeColor)),
              error: (err, stack) => Text('Error: $err',
                  style: const TextStyle(color: GlassTheme.error)),
            ),

            const SizedBox(height: 32),

            // 2. Recent Transactions
            const Text("Recent Transactions",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: GlassTheme.textPrimary)),
            const SizedBox(height: 16),
            Container(
              decoration: GlassTheme.cardDecoration(radius: 16),
              child: transactionsAsync.when(
                data: (transactions) => ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: transactions.length,
                  separatorBuilder: (_, __) =>
                      const Divider(height: 1, color: GlassTheme.cardBorder),
                  itemBuilder: (context, index) {
                    final t = transactions[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: t.type == TransactionType.income
                            ? GlassTheme.success.withValues(alpha: 0.15)
                            : GlassTheme.error.withValues(alpha: 0.15),
                        child: Icon(
                          t.type == TransactionType.income
                              ? Icons.arrow_downward
                              : Icons.arrow_upward,
                          color: t.type == TransactionType.income
                              ? GlassTheme.success
                              : GlassTheme.error,
                          size: 20,
                        ),
                      ),
                      title: Text(t.description,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              color: GlassTheme.textPrimary)),
                      subtitle: Text(t.category,
                          style: const TextStyle(
                              fontSize: 12,
                              color: GlassTheme.textTertiary)),
                      trailing: Text(
                        "${t.type == TransactionType.income ? '+' : '-'}\u20BA${t.amount.toStringAsFixed(0)}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: t.type == TransactionType.income
                              ? GlassTheme.success
                              : GlassTheme.textPrimary,
                        ),
                      ),
                    );
                  },
                ),
                loading: () => const Center(
                    child: PaginationLoadingWidget()),
                error: (err, stack) => Text('Error: $err',
                    style: const TextStyle(color: GlassTheme.error)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PaginationLoadingWidget extends StatelessWidget {
  const PaginationLoadingWidget({super.key});
  @override
  Widget build(BuildContext context) => const Padding(
      padding: EdgeInsets.all(8),
      child: CircularProgressIndicator(color: GlassTheme.financeColor));
}

class _BudgetRow extends StatelessWidget {
  final BudgetCategory budget;

  const _BudgetRow({required this.budget});

  @override
  Widget build(BuildContext context) {
    final progress =
        (budget.actualAmount / budget.plannedAmount).clamp(0.0, 1.0);
    final isOver = budget.isOverBudget;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(budget.name,
                style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: GlassTheme.textPrimary)),
            Text(
              "\u20BA${budget.actualAmount.toStringAsFixed(0)} / \u20BA${budget.plannedAmount.toStringAsFixed(0)}",
              style: TextStyle(
                  color: isOver ? GlassTheme.error : GlassTheme.textSecondary,
                  fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: GlassTheme.cardGlass,
          color: isOver ? GlassTheme.error : GlassTheme.warning,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

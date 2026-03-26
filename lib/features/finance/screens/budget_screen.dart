import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/providers/finance_provider.dart';
import 'package:lifeos/features/finance/models/finance_models.dart';

class BudgetScreen extends ConsumerWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final budgetsAsync = ref.watch(budgetProvider);
    final transactionsAsync = ref.watch(transactionProvider);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(title: const Text("Budget Control")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Heatmap / Progress
            const Text("Monthly Spending",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            budgetsAsync.when(
              data: (budgets) => Column(
                  children: budgets.map((b) => _BudgetRow(budget: b)).toList()),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, stack) => Text('Error: $err'),
            ),

            const SizedBox(height: 32),

            // 2. Recent Transactions
            const Text("Recent Transactions",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 10)
                ],
              ),
              child: transactionsAsync.when(
                data: (transactions) => ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: transactions.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final t = transactions[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: t.type == TransactionType.income
                            ? Colors.green.shade50
                            : Colors.red.shade50,
                        child: Icon(
                          t.type == TransactionType.income
                              ? Icons.arrow_downward
                              : Icons.arrow_upward,
                          color: t.type == TransactionType.income
                              ? Colors.green
                              : Colors.red,
                          size: 20,
                        ),
                      ),
                      title: Text(t.description,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(t.category,
                          style: const TextStyle(fontSize: 12)),
                      trailing: Text(
                        "${t.type == TransactionType.income ? '+' : '-'}₺${t.amount.toStringAsFixed(0)}",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: t.type == TransactionType.income
                              ? Colors.green
                              : Colors.black87,
                        ),
                      ),
                    );
                  },
                ),
                loading: () => const Center(
                    child: PaginationLoadingWidget()), // Or simple loader
                error: (err, stack) => Text('Error: $err'),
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
      padding: EdgeInsets.all(8), child: CircularProgressIndicator());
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
                style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(
              "₺${budget.actualAmount.toStringAsFixed(0)} / ₺${budget.plannedAmount.toStringAsFixed(0)}",
              style: TextStyle(
                  color: isOver ? Colors.red : Colors.grey.shade700,
                  fontSize: 13),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey.shade200,
          color: isOver ? Colors.red : Colors.orange,
          minHeight: 8,
          borderRadius: BorderRadius.circular(4),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

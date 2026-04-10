import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/glass_card.dart';
import '../providers/finance_providers.dart';
import 'expense_screen.dart';

class FinanceDashboardScreen extends ConsumerWidget {
  const FinanceDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(monthlyEntriesProvider);
    final budgetAsync = ref.watch(monthlyBudgetProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Finans')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const ExpenseScreen()),
        ),
        child: const Icon(Icons.add, color: AppColors.background),
      ),
      body: SafeArea(
        child: entriesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('Hata: $e')),
          data: (entries) {
            final expenses =
                entries.where((e) => !e.isIncome).toList();
            final income =
                entries.where((e) => e.isIncome).toList();
            final totalExpense =
                expenses.fold<double>(0, (s, e) => s + e.amount);
            final totalIncome =
                income.fold<double>(0, (s, e) => s + e.amount);
            final budget = budgetAsync.value;
            final budgetAmount = budget?.monthlyBudget ?? 0;

            // Group by category
            final categoryTotals = <String, double>{};
            for (final e in expenses) {
              categoryTotals[e.category] =
                  (categoryTotals[e.category] ?? 0) + e.amount;
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Summary card
                  GlassCard(
                    child: Column(
                      children: [
                        Text('BU AY', style: AppTextStyles.label),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            Column(
                              children: [
                                Text('Gelir',
                                    style: AppTextStyles.bodySmall),
                                Text(
                                  '₺${totalIncome.toStringAsFixed(0)}',
                                  style: AppTextStyles.headlineMedium
                                      .copyWith(color: AppColors.success),
                                ),
                              ],
                            ),
                            Column(
                              children: [
                                Text('Gider',
                                    style: AppTextStyles.bodySmall),
                                Text(
                                  '₺${totalExpense.toStringAsFixed(0)}',
                                  style: AppTextStyles.headlineMedium
                                      .copyWith(color: AppColors.danger),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Budget progress
                  if (budgetAmount > 0) ...[
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Bütçe', style: AppTextStyles.titleMedium),
                          const SizedBox(height: AppSpacing.sm),
                          LinearProgressIndicator(
                            value: (totalExpense / budgetAmount)
                                .clamp(0.0, 1.0),
                            backgroundColor: AppColors.surfaceHigh,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              totalExpense > budgetAmount
                                  ? AppColors.danger
                                  : AppColors.primary,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '₺${totalExpense.toStringAsFixed(0)} / ₺${budgetAmount.toStringAsFixed(0)}',
                            style: AppTextStyles.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                  ],

                  // Category breakdown
                  if (categoryTotals.isNotEmpty) ...[
                    Text('Kategoriler', style: AppTextStyles.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    ...categoryTotals.entries.map((e) => Padding(
                          padding:
                              const EdgeInsets.only(bottom: AppSpacing.xs),
                          child: GlassCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.sm,
                            ),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Text(e.key,
                                    style: AppTextStyles.bodyLarge),
                                Text(
                                  '₺${e.value.toStringAsFixed(0)}',
                                  style: AppTextStyles.bodyLarge
                                      .copyWith(color: AppColors.danger),
                                ),
                              ],
                            ),
                          ),
                        )),
                  ],

                  if (entries.isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        child: Text(
                          'Henüz kayıt yok.\n+ butonuyla harcama ekle.',
                          style: AppTextStyles.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

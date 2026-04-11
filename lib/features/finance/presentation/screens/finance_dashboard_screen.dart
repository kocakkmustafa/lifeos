import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/atoms/app_card.dart';
import '../../../../core/widgets/molecules/metric_card.dart';
import '../../../../core/widgets/molecules/section_header.dart';
import '../../../../core/widgets/molecules/empty_state.dart';
import '../../../../core/widgets/organisms/app_bar_custom.dart';
import '../../../../core/widgets/organisms/widget_grid.dart';
import '../providers/finance_providers.dart';
import 'expense_screen.dart';
import 'net_worth_screen.dart';
import 'envelope_budget_screen.dart';
import 'debt_payoff_screen.dart';
import 'investment_screen.dart';

class FinanceDashboardScreen extends ConsumerWidget {
  const FinanceDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(financeEntriesProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AppBarCustom(title: 'Finans'),
      floatingActionButton: FloatingActionButton(onPressed: () => _push(context, const ExpenseScreen()), child: const Icon(Icons.add)),
      body: ListView(padding: AppSpacing.screenPadding, children: [
        entriesAsync.when(
          data: (entries) {
            final income = entries.where((e) => e.isIncome).fold<double>(0, (s, e) => s + e.amount);
            final expense = entries.where((e) => !e.isIncome).fold<double>(0, (s, e) => s + e.amount);
            return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              WidgetGrid(children: [
                MetricCard(label: 'Gelir', value: income.toStringAsFixed(0), unit: 'TL', icon: Icons.arrow_upward, color: AppColors.success),
                MetricCard(label: 'Gider', value: expense.toStringAsFixed(0), unit: 'TL', icon: Icons.arrow_downward, color: AppColors.error),
                MetricCard(label: 'Net', value: (income - expense).toStringAsFixed(0), unit: 'TL', icon: Icons.account_balance_wallet, color: AppColors.primary),
                MetricCard(label: 'Islem', value: '${entries.length}', icon: Icons.receipt, color: AppColors.secondary),
              ]),
              if (entries.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                const SectionHeader(title: 'Son Islemler'),
                ...entries.take(5).map((e) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                  child: AppCard(child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(e.category, style: AppTypography.bodyLarge),
                      Text(e.description ?? '', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
                    ]),
                    Text('${e.isIncome ? "+" : "-"}${e.amount.toStringAsFixed(0)} TL',
                      style: AppTypography.mono.copyWith(color: e.isIncome ? AppColors.success : AppColors.error)),
                  ])),
                )),
              ],
            ]);
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const EmptyState(icon: Icons.account_balance_wallet, title: 'Veri yuklenemedi'),
        ),
        const SizedBox(height: AppSpacing.xl),
        const SectionHeader(title: 'Moduller'),
        _NavTile(icon: Icons.account_balance, title: 'Net Worth', onTap: () => _push(context, const NetWorthScreen())),
        _NavTile(icon: Icons.mail, title: 'Zarf Butcesi', onTap: () => _push(context, const EnvelopeBudgetScreen())),
        _NavTile(icon: Icons.credit_card_off, title: 'Borc Planlama', onTap: () => _push(context, const DebtPayoffScreen())),
        _NavTile(icon: Icons.trending_up, title: 'Yatirim', onTap: () => _push(context, const InvestmentScreen())),
      ]),
    );
  }

  void _push(BuildContext ctx, Widget s) => Navigator.push(ctx, MaterialPageRoute<void>(builder: (_) => s));
}

class _NavTile extends StatelessWidget {
  const _NavTile({required this.icon, required this.title, this.onTap});
  final IconData icon; final String title; final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    return Padding(padding: const EdgeInsets.only(bottom: AppSpacing.xs), child: AppCard(onTap: onTap, child: Row(children: [
      Icon(icon, color: AppColors.secondary), const SizedBox(width: AppSpacing.sm),
      Expanded(child: Text(title, style: AppTypography.bodyLarge)),
      Icon(Icons.chevron_right, color: AppColors.textTertiary),
    ])));
  }
}

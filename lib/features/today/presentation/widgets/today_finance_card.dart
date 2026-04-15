import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';

class TodayFinanceCard extends ConsumerWidget {
  const TodayFinanceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(financeTodayDateProvider);
    final summary = ref.watch(financeSummaryProvider(date));

    final isProfit = summary.dailyGain >= 0;
    final gainColor = isProfit ? GlassTheme.success : GlassTheme.secondary;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: GlassTheme.cardDecoration(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: GlassTheme.financeColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'FINANCE',
                    style: GlassTheme.label.copyWith(letterSpacing: 1.5),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: gainColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${isProfit ? "+" : ""}${summary.dailyChangePercent.toStringAsFixed(1)}%',
                  style: TextStyle(
                    color: gainColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Portfolio Value
          Text(
            '\u20BA${_formatNumber(summary.totalPortfolio)}',
            style: GlassTheme.headingLarge.copyWith(
              fontSize: 26,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                isProfit ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                color: gainColor,
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                '${isProfit ? "+" : ""}\u20BA${summary.dailyGain.toStringAsFixed(0)}',
                style: TextStyle(
                  color: gainColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 6),
              const Text('Daily Change', style: GlassTheme.bodySmall),
            ],
          ),
          const SizedBox(height: 16),

          // Action blocks
          Row(
            children: [
              Expanded(
                child: _ActionBlock(
                  label: 'Income',
                  value: summary.dailyIncome,
                  color: GlassTheme.success,
                  icon: Icons.arrow_downward_rounded,
                  onTap: () => context.push('/today/finance/income'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionBlock(
                  label: 'Expense',
                  value: summary.dailyExpense,
                  color: GlassTheme.secondary,
                  icon: Icons.arrow_upward_rounded,
                  onTap: () => context.push('/today/finance/expense'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionBlock(
                  label: 'Savings',
                  value: summary.dailySavings,
                  color: GlassTheme.educationColor,
                  icon: Icons.savings_outlined,
                  onTap: () => context.push('/today/finance/savings'),
                ),
              ),
            ],
          ),

          // Net change
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              color: GlassTheme.cardGlass,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Daily Net  ', style: GlassTheme.bodySmall),
                Text(
                  '${summary.dailyNet >= 0 ? "+" : ""}\u20BA${summary.dailyNet.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: summary.dailyNet >= 0 ? GlassTheme.success : GlassTheme.secondary,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatNumber(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }
    return value.toStringAsFixed(0);
  }
}

class _ActionBlock extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;

  const _ActionBlock({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color.withValues(alpha: 0.6), size: 14),
                const SizedBox(width: 4),
                Text(label,
                    style: GlassTheme.label.copyWith(
                      color: color.withValues(alpha: 0.7),
                      fontSize: 10,
                    )),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '\u20BA${value.toStringAsFixed(0)}',
              style: TextStyle(
                color: color,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

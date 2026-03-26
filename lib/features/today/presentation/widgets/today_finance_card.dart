import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/home/presentation/widgets/glass_container.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';

class TodayFinanceCard extends ConsumerWidget {
  const TodayFinanceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = ref.watch(financeTodayDateProvider);
    final summary = ref.watch(financeSummaryProvider(date));

    final isProfit = summary.dailyGain >= 0;
    final gainColor = isProfit ? Colors.greenAccent : Colors.redAccent;

    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ─────────────────────────────────────────
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'FINANCE',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: gainColor.withValues(alpha: 0.12),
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
          const SizedBox(height: 12),

          // ── Portfolio Value ─────────────────────────────────
          Text(
            '₺${_formatNumber(summary.totalPortfolio)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Icon(
                isProfit ? Icons.trending_up : Icons.trending_down,
                color: gainColor,
                size: 14,
              ),
              const SizedBox(width: 4),
              Text(
                '${isProfit ? "+" : ""}₺${summary.dailyGain.toStringAsFixed(0)}',
                style: TextStyle(
                  color: gainColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 6),
              const Text(
                'Daily Change',
                style: TextStyle(color: Colors.white38, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ── Action blocks (income / expense / savings) ─────
          Row(
            children: [
              Expanded(
                child: _ActionBlock(
                  label: 'Income',
                  value: summary.dailyIncome,
                  color: Colors.greenAccent,
                  icon: Icons.arrow_downward_rounded,
                  onTap: () => context.push('/today/finance/income'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionBlock(
                  label: 'Expense',
                  value: summary.dailyExpense,
                  color: Colors.redAccent,
                  icon: Icons.arrow_upward_rounded,
                  onTap: () => context.push('/today/finance/expense'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionBlock(
                  label: 'Savings',
                  value: summary.dailySavings,
                  color: Colors.blueAccent,
                  icon: Icons.savings_outlined,
                  onTap: () => context.push('/today/finance/savings'),
                ),
              ),
            ],
          ),

          // ── Net change ─────────────────────────────────────
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Daily Net  ',
                    style: TextStyle(color: Colors.white38, fontSize: 11)),
                Text(
                  '${summary.dailyNet >= 0 ? "+" : ""}₺${summary.dailyNet.toStringAsFixed(0)}',
                  style: TextStyle(
                    color: summary.dailyNet >= 0
                        ? Colors.greenAccent
                        : Colors.redAccent,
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
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.15)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color.withValues(alpha: 0.6), size: 14),
                const SizedBox(width: 4),
                Text(label,
                    style: TextStyle(
                        color: color.withValues(alpha: 0.6),
                        fontSize: 10,
                        fontWeight: FontWeight.w600)),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '₺${value.toStringAsFixed(0)}',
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

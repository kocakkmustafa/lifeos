import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:lifeos/features/finance/domain/services/budget_rules_engine.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';

/// Displays budget allocations with progress bars and a pie-chart breakdown.
///
/// Uses [BudgetRulesEngine] allocations and renders:
/// - Colored progress bars per category (red = over, green = under budget)
/// - A pie chart showing spending distribution
class BudgetOverviewWidget extends StatelessWidget {
  final List<BudgetAllocation> allocations;
  final BudgetRule activeRule;
  final VoidCallback? onRuleTap;

  const BudgetOverviewWidget({
    super.key,
    required this.allocations,
    this.activeRule = BudgetRule.rule50_30_20,
    this.onRuleTap,
  });

  double get _totalSpent =>
      allocations.map((a) => math.max(a.spent, 0)).toList().isEmpty
          ? 0.0
          : _computeTotalSpent(allocations);

  static double _computeTotalSpent(List<BudgetAllocation> allocs) {
    var sum = 0.0;
    for (final a in allocs) {
      sum += math.max(a.spent, 0);
    }
    return sum;
  }

  static const _categoryColors = [
    Color(0xFF5B9BD5), // blue
    Color(0xFF4ECB71), // green
    Color(0xFFFF9800), // orange
    Color(0xFFE57373), // red
    Color(0xFFAB47BC), // purple
    Color(0xFF26C6DA), // cyan
    Color(0xFFFFCA28), // yellow
    Color(0xFF78909C), // grey
  ];

  @override
  Widget build(BuildContext context) {
    if (allocations.isEmpty) {
      return const SizedBox.shrink();
    }

    return GlassCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildHeader(),
          const SizedBox(height: 20),
          // Pie chart + legend
          _buildPieSection(),
          const SizedBox(height: 20),
          // Progress bars
          ...List.generate(allocations.length, (i) {
            return _AllocationBar(
              allocation: allocations[i],
              color: _categoryColors[i % _categoryColors.length],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    const engine = BudgetRulesEngine();
    final score = engine.healthScore(allocations);
    final scoreColor = score >= 80
        ? const Color(0xFF4ECB71)
        : score >= 50
            ? const Color(0xFFFF9800)
            : const Color(0xFFE57373);

    return Row(
      children: [
        const Icon(Icons.pie_chart_outline, color: Color(0xFF8A887F), size: 14),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'BUTCE DURUMU',
                style: TextStyle(
                  color: Color(0xFF8A887F),
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              GestureDetector(
                onTap: onRuleTap,
                child: Row(
                  children: [
                    Text(
                      BudgetRulesEngine.ruleLabel(activeRule),
                      style: const TextStyle(
                        color: Color(0xFF5C5A53),
                        fontSize: 12,
                      ),
                    ),
                    if (onRuleTap != null)
                      const Padding(
                        padding: EdgeInsets.only(left: 4),
                        child: Icon(Icons.swap_horiz,
                            color: Color(0xFF8A887F), size: 12),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        // Health score badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: scoreColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '${score.toInt()}',
            style: TextStyle(
              color: scoreColor,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPieSection() {
    final totalSpent = _totalSpent;

    return SizedBox(
      height: 140,
      child: Row(
        children: [
          // Pie chart
          Expanded(
            flex: 4,
            child: PieChart(
              PieChartData(
                sections: List.generate(allocations.length, (i) {
                  final a = allocations[i];
                  final pct = totalSpent > 0 ? (a.spent / totalSpent) * 100 : 0;
                  return PieChartSectionData(
                    value: a.spent > 0 ? a.spent : 0.01,
                    color: _categoryColors[i % _categoryColors.length],
                    radius: 28,
                    title: pct >= 5 ? '${pct.toInt()}%' : '',
                    titleStyle: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }),
                centerSpaceRadius: 30,
                sectionsSpace: 2,
                startDegreeOffset: -90,
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Legend
          Expanded(
            flex: 5,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(allocations.length, (i) {
                final a = allocations[i];
                final color = _categoryColors[i % _categoryColors.length];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          a.category,
                          style: const TextStyle(
                              color: Color(0xFF5C5A53), fontSize: 11),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text(
                        a.spent.toStringAsFixed(0),
                        style: TextStyle(
                          color:
                              a.isOverBudget ? const Color(0xFFA84A3A) : const Color(0xFF8A887F),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _AllocationBar extends StatelessWidget {
  final BudgetAllocation allocation;
  final Color color;

  const _AllocationBar({required this.allocation, required this.color});

  @override
  Widget build(BuildContext context) {
    final a = allocation;
    final progress =
        a.allocated > 0 ? (a.spent / a.allocated).clamp(0.0, 1.5) : 0.0;
    final barColor = a.isOverBudget
        ? const Color(0xFFA84A3A)
        : progress > 0.8
            ? const Color(0xFFFF9800)
            : const Color(0xFF4ECB71);

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        a.category,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 13),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${a.spent.toStringAsFixed(0)} / ${a.allocated.toStringAsFixed(0)}',
                style: TextStyle(
                  color: a.isOverBudget ? const Color(0xFFA84A3A) : const Color(0xFF8A887F),
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              backgroundColor: Colors.white10,
              valueColor: AlwaysStoppedAnimation(barColor),
              minHeight: 6,
            ),
          ),
          if (a.isOverBudget)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  const Icon(Icons.warning_amber_rounded,
                      color: Color(0xFFA84A3A), size: 10),
                  const SizedBox(width: 4),
                  Text(
                    'Butce asimi: ${a.remaining.abs().toStringAsFixed(0)}',
                    style:
                        const TextStyle(color: Color(0xFFA84A3A), fontSize: 10),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

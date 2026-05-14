import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// State: which lines are visible + selected timeframe.
final _portfolioLineVisibility = StateProvider<Set<String>>((ref) {
  return {'portfolio', 'income', 'debt'};
});

final _portfolioTimeframe = StateProvider<String>((ref) => '1Y');

/// Portfolio Multi-Metric Evolution Graph.
/// Shows 3 toggleable lines: Portfolio Growth, Income Ratio, Debt Ratio.
class PortfolioEvolutionGraph extends ConsumerWidget {
  final List<double> portfolioGrowth;
  final List<double> incomeRatioTrend;
  final List<double> debtRatioTrend;

  const PortfolioEvolutionGraph({
    super.key,
    required this.portfolioGrowth,
    required this.incomeRatioTrend,
    required this.debtRatioTrend,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visibleLines = ref.watch(_portfolioLineVisibility);
    final timeframe = ref.watch(_portfolioTimeframe);

    final dataLength = _dataLength(timeframe);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14161A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'PORTFOLIO EVOLUTION',
                style: TextStyle(
                  color: Color(0xFF8A887F),
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              // Timeframe selector
              Row(
                children: ['1M', '6M', '1Y', 'ALL'].map((tf) {
                  final isSelected = timeframe == tf;
                  return GestureDetector(
                    onTap: () =>
                        ref.read(_portfolioTimeframe.notifier).state = tf,
                    child: Container(
                      margin: const EdgeInsets.only(left: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white.withValues(alpha: 0.1)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        tf,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.white30,
                          fontSize: 10,
                          fontWeight:
                              isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Toggle buttons
          Row(
            children: [
              _ToggleChip(
                label: 'Portfolio',
                color: const Color(0xFF5A6B8E),
                isActive: visibleLines.contains('portfolio'),
                onTap: () => _toggle(ref, 'portfolio'),
              ),
              const SizedBox(width: 8),
              _ToggleChip(
                label: 'Income',
                color: const Color(0xFF6B8E5A),
                isActive: visibleLines.contains('income'),
                onTap: () => _toggle(ref, 'income'),
              ),
              const SizedBox(width: 8),
              _ToggleChip(
                label: 'Debt',
                color: const Color(0xFFA84A3A),
                isActive: visibleLines.contains('debt'),
                onTap: () => _toggle(ref, 'debt'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Graph
          SizedBox(
            height: 150,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => FlLine(
                      color: Colors.white.withValues(alpha: 0.04),
                      strokeWidth: 1),
                ),
                titlesData: const FlTitlesData(show: false),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  if (visibleLines.contains('portfolio'))
                    _lineBar(
                      _sliceData(portfolioGrowth, dataLength),
                      const Color(0xFF5A6B8E),
                    ),
                  if (visibleLines.contains('income'))
                    _lineBar(
                      _sliceData(incomeRatioTrend, dataLength),
                      const Color(0xFF6B8E5A),
                    ),
                  if (visibleLines.contains('debt'))
                    _lineBar(
                      _sliceData(debtRatioTrend, dataLength),
                      const Color(0xFFA84A3A),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _toggle(WidgetRef ref, String key) {
    final current = ref.read(_portfolioLineVisibility);
    final updated = Set<String>.from(current);
    if (updated.contains(key)) {
      updated.remove(key);
    } else {
      updated.add(key);
    }
    ref.read(_portfolioLineVisibility.notifier).state = updated;
  }

  int _dataLength(String tf) {
    switch (tf) {
      case '1M':
        return 4;
      case '6M':
        return 6;
      case '1Y':
        return 12;
      default:
        return 999;
    }
  }

  List<FlSpot> _sliceData(List<double> data, int maxLen) {
    final sliced =
        data.length > maxLen ? data.sublist(data.length - maxLen) : data;
    return sliced
        .asMap()
        .entries
        .map((e) => FlSpot(e.key.toDouble(), e.value))
        .toList();
  }

  LineChartBarData _lineBar(List<FlSpot> spots, Color color) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      color: color,
      barWidth: 2,
      dotData: const FlDotData(show: false),
      belowBarData: BarAreaData(
        show: true,
        color: color.withValues(alpha: 0.06),
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool isActive;
  final VoidCallback onTap;

  const _ToggleChip({
    required this.label,
    required this.color,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isActive
              ? color.withValues(alpha: 0.12)
              : Colors.white.withValues(alpha: 0.03),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isActive
                ? color.withValues(alpha: 0.3)
                : Colors.white.withValues(alpha: 0.06),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: isActive ? color : Colors.white24,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isActive ? color : Colors.white30,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

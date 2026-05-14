import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final _waterfallPeriodProvider = StateProvider<String>((ref) => 'Monthly');

/// Net Worth Waterfall — directional cashflow visualization.
class NetWorthWaterfallWidget extends ConsumerWidget {
  final double startNetWorth;
  final double income;
  final double expenses;
  final double debtPayments;
  final double investmentGains;

  const NetWorthWaterfallWidget({
    super.key,
    required this.startNetWorth,
    required this.income,
    required this.expenses,
    required this.debtPayments,
    required this.investmentGains,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final period = ref.watch(_waterfallPeriodProvider);
    final endNetWorth =
        startNetWorth + income - expenses - debtPayments + investmentGains;

    // Build waterfall segments
    final segments = <_WaterfallSegment>[
      _WaterfallSegment('Start', startNetWorth, _SegmentType.neutral),
      _WaterfallSegment('Income', income, _SegmentType.positive),
      _WaterfallSegment('Expenses', -expenses, _SegmentType.negative),
      _WaterfallSegment('Debt', -debtPayments, _SegmentType.negative),
      _WaterfallSegment('Gains', investmentGains, _SegmentType.positive),
      _WaterfallSegment('End', endNetWorth, _SegmentType.total),
    ];

    // Compute running positions for waterfall bars
    double running = 0;
    final barGroups = <BarChartGroupData>[];
    for (int i = 0; i < segments.length; i++) {
      final seg = segments[i];
      double barBottom, barTop;

      if (seg.type == _SegmentType.neutral || seg.type == _SegmentType.total) {
        barBottom = 0;
        barTop = seg.value;
        running = seg.value;
      } else {
        if (seg.value >= 0) {
          barBottom = running;
          barTop = running + seg.value;
        } else {
          barTop = running;
          barBottom = running + seg.value;
        }
        running += seg.value;
      }

      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              fromY: barBottom,
              toY: barTop,
              width: 24,
              borderRadius: BorderRadius.circular(4),
              color: seg.type == _SegmentType.positive
                  ? const Color(0xFF6B8E5A).withValues(alpha: 0.7)
                  : seg.type == _SegmentType.negative
                      ? const Color(0xFFA84A3A).withValues(alpha: 0.7)
                      : seg.type == _SegmentType.total
                          ? const Color(0xFF5A6B8E).withValues(alpha: 0.7)
                          : Colors.white.withValues(alpha: 0.15),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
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
                'NET WORTH WATERFALL',
                style: TextStyle(
                  color: Color(0xFF8A887F),
                  fontSize: 10,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: ['Monthly', 'Quarterly'].map((p) {
                  final isSelected = period == p;
                  return GestureDetector(
                    onTap: () =>
                        ref.read(_waterfallPeriodProvider.notifier).state = p,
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
                        p,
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
          const SizedBox(height: 16),

          // Chart
          SizedBox(
            height: 160,
            child: ClipRect(
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: _maxValue(segments) * 1.15,
                  minY: 0,
                  barTouchData: const BarTouchData(enabled: false),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) => const FlLine(
                      color: Color(0x0AFFFFFF),
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 24,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= segments.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              segments[idx].label,
                              style: const TextStyle(
                                  color: Colors.white30, fontSize: 8),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: barGroups,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Summary row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SummaryItem('Start', startNetWorth, const Color(0xFF8A887F)),
              _SummaryItem(
                  'Net Flow',
                  income - expenses - debtPayments + investmentGains,
                  (income - expenses - debtPayments + investmentGains) >= 0
                      ? const Color(0xFF6B8E5A)
                      : const Color(0xFFA84A3A)),
              _SummaryItem('End', endNetWorth, const Color(0xFF5A6B8E)),
            ],
          ),
        ],
      ),
    );
  }

  double _maxValue(List<_WaterfallSegment> segments) {
    double maxVal = 0;
    double running = 0;
    for (final seg in segments) {
      if (seg.type == _SegmentType.neutral || seg.type == _SegmentType.total) {
        if (seg.value > maxVal) maxVal = seg.value;
        running = seg.value;
      } else {
        running += seg.value;
        if (running > maxVal) maxVal = running;
      }
    }
    return maxVal > 0 ? maxVal : 1;
  }
}

enum _SegmentType { positive, negative, neutral, total }

class _WaterfallSegment {
  final String label;
  final double value;
  final _SegmentType type;
  const _WaterfallSegment(this.label, this.value, this.type);
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final double value;
  final Color color;
  const _SummaryItem(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white30, fontSize: 9)),
        const SizedBox(height: 2),
        Text(
          '\$${_formatCompact(value)}',
          style: TextStyle(
              color: color, fontWeight: FontWeight.w600, fontSize: 12),
        ),
      ],
    );
  }

  String _formatCompact(double v) {
    if (v.abs() >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v.abs() >= 1000) return '${(v / 1000).toStringAsFixed(1)}k';
    return v.toStringAsFixed(0);
  }
}

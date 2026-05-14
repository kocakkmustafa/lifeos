import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/finance/providers/finance_advanced_providers.dart';

/// Drawdown Analysis — max/current drawdown, recovery estimate, chart.
class DrawdownAnalysisWidget extends ConsumerWidget {
  const DrawdownAnalysisWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ddAsync = ref.watch(drawdownProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF14161A),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: ddAsync.when(
        data: (dd) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'DRAWDOWN ANALYSIS',
              style: TextStyle(
                color: Color(0xFF8A887F),
                fontSize: 10,
                letterSpacing: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),

            // Key metrics row
            Row(
              children: [
                Expanded(
                  child: _MetricBlock(
                    label: 'Max Drawdown',
                    value: '${dd.maxDrawdown.toStringAsFixed(1)}%',
                    color: const Color(0xFFA84A3A),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MetricBlock(
                    label: 'Current',
                    value: '${dd.currentDrawdown.toStringAsFixed(1)}%',
                    color: dd.currentDrawdown < -5
                        ? const Color(0xFFA84A3A)
                        : dd.currentDrawdown < -1
                            ? const Color(0xFFC86B3C)
                            : const Color(0xFF6B8E5A),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MetricBlock(
                    label: 'Recovery Est.',
                    value: dd.estimatedRecoveryMonths > 0
                        ? '${dd.estimatedRecoveryMonths} mo'
                        : 'N/A',
                    color: const Color(0xFF5A6B8E),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Drawdown curve
            if (dd.drawdownCurve.length > 2)
              SizedBox(
                height: 60,
                child: LineChart(
                  LineChartData(
                    gridData: const FlGridData(show: false),
                    titlesData: const FlTitlesData(show: false),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: dd.drawdownCurve
                            .asMap()
                            .entries
                            .map((e) => FlSpot(e.key.toDouble(), e.value))
                            .toList(),
                        isCurved: true,
                        color: const Color(0xFFA84A3A).withValues(alpha: 0.7),
                        barWidth: 1.5,
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(
                          show: true,
                          color: const Color(0xFFA84A3A).withValues(alpha: 0.06),
                        ),
                      ),
                      // Zero line
                      LineChartBarData(
                        spots: [
                          const FlSpot(0, 0),
                          FlSpot((dd.drawdownCurve.length - 1).toDouble(), 0),
                        ],
                        isCurved: false,
                        color: Colors.white.withValues(alpha: 0.1),
                        barWidth: 0.5,
                        dotData: const FlDotData(show: false),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        loading: () => const SizedBox(
          height: 80,
          child: Center(
              child: CircularProgressIndicator(
                  color: Color(0xFFE2DFD7), strokeWidth: 2)),
        ),
        error: (err, _) => Text('Error: $err',
            style: const TextStyle(color: Color(0xFFA84A3A), fontSize: 10)),
      ),
    );
  }
}

class _MetricBlock extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _MetricBlock(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white30, fontSize: 9),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 3),
          Text(value,
              style: TextStyle(
                  color: color, fontWeight: FontWeight.bold, fontSize: 13)),
        ],
      ),
    );
  }
}

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:lifeos/features/finance/domain/entities/asset.dart';
import 'package:lifeos/features/finance/domain/services/finance_projection_service.dart';

/// Efficient Frontier Mini-Graph — mean-variance optimization visualization.
class EfficientFrontierWidget extends StatelessWidget {
  final Map<AssetType, double> allocation;

  const EfficientFrontierWidget({super.key, required this.allocation});

  @override
  Widget build(BuildContext context) {
    final frontierPts = FinanceProjectionService.efficientFrontierPoints(
        allocation: allocation);
    final portfolioPos =
        FinanceProjectionService.portfolioFrontierPosition(allocation);

    final spots = frontierPts.map((p) => FlSpot(p[0], p[1])).toList();
    final portfolioSpot = FlSpot(portfolioPos[0], portfolioPos[1]);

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
          const Text(
            'EFFICIENT FRONTIER',
            style: TextStyle(
              color: Color(0xFF8A887F),
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 160,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: true,
                  getDrawingHorizontalLine: (v) => FlLine(
                    color: Colors.white.withValues(alpha: 0.04),
                    strokeWidth: 1,
                  ),
                  getDrawingVerticalLine: (v) => FlLine(
                    color: Colors.white.withValues(alpha: 0.04),
                    strokeWidth: 1,
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      getTitlesWidget: (v, _) => Text(
                        '${v.toStringAsFixed(0)}%',
                        style:
                            const TextStyle(color: Colors.white24, fontSize: 8),
                      ),
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 20,
                      getTitlesWidget: (v, _) => Text(
                        '${v.toStringAsFixed(0)}%',
                        style:
                            const TextStyle(color: Colors.white24, fontSize: 8),
                      ),
                    ),
                  ),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  // Frontier curve
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: const Color(0xFF6B8E5A).withValues(alpha: 0.7),
                    barWidth: 2,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFF6B8E5A).withValues(alpha: 0.04),
                    ),
                  ),
                ],
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: portfolioSpot.y,
                      color: const Color(0xFFC86B3C).withValues(alpha: 0.3),
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    ),
                  ],
                  verticalLines: [
                    VerticalLine(
                      x: portfolioSpot.x,
                      color: const Color(0xFFC86B3C).withValues(alpha: 0.3),
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    ),
                  ],
                ),
                lineTouchData: const LineTouchData(enabled: false),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Labels
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Risk (Volatility) →',
                  style: TextStyle(color: Colors.white24, fontSize: 8)),
              Text('↑ Return',
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.24),
                      fontSize: 8)),
            ],
          ),
          const SizedBox(height: 10),
          // Portfolio position
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFC86B3C).withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: const Color(0xFFC86B3C).withValues(alpha: 0.15)),
            ),
            child: Row(
              children: [
                const Icon(Icons.my_location,
                    color: Color(0xFFC86B3C), size: 14),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Your Portfolio: Risk ${portfolioSpot.x.toStringAsFixed(1)}% · Return ${portfolioSpot.y.toStringAsFixed(1)}%',
                    style: const TextStyle(
                        color: Color(0xFFC86B3C), fontSize: 10),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

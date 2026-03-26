import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:lifeos/features/home/domain/models/strategic_models.dart';
import 'package:lifeos/features/home/presentation/widgets/glass_container.dart';

class LifeScoreHeader extends StatelessWidget {
  final GlobalLifeScore score;
  final List<Milestone> milestones;

  const LifeScoreHeader({
    super.key,
    required this.score,
    this.milestones = const [],
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Score & Trends
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left: Score & Label
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'LIFE SCORE',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.6),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '${score.currentScore}',
                        style: const TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.w200,
                          color: Colors.white,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '/ 100',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withValues(alpha: 0.4),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Right: Trends, Sparkline & Stability
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    // Sparkline
                    SizedBox(
                      width: 60,
                      height: 30,
                      child: LineChart(
                        LineChartData(
                          gridData: const FlGridData(show: false),
                          titlesData: const FlTitlesData(show: false),
                          borderData: FlBorderData(show: false),
                          lineBarsData: [
                            LineChartBarData(
                              // Mock 7-day trend based on current score and stability
                              spots: [
                                FlSpot(0, score.currentScore * 0.95),
                                FlSpot(1, score.currentScore * 0.96),
                                FlSpot(2, score.currentScore * 0.94),
                                FlSpot(3, score.currentScore * 0.98),
                                FlSpot(4, score.currentScore * 0.99),
                                FlSpot(5, score.currentScore * 0.97),
                                FlSpot(6, score.currentScore.toDouble()),
                              ],
                              isCurved: true,
                              color: score.weeklyTrend >= 0
                                  ? const Color(0xFF4AF2A1)
                                  : const Color(0xFFFF5252),
                              barWidth: 2,
                              dotData: const FlDotData(show: false),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),

                    // Stats Column
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        _buildTrendRow('7D', score.weeklyTrend),
                        const SizedBox(height: 4),
                        _buildTrendRow('30D', score.monthlyTrend),
                        const SizedBox(height: 4),
                        _buildStabilityRow(score.stabilityIndex),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (milestones.isNotEmpty) ...[
            const SizedBox(height: 16),
            Divider(color: Colors.white.withValues(alpha: 0.1), height: 1),
            const SizedBox(height: 12),

            // Row 2: Next Milestones (Horizontal Scroll or Compact Row)
            Text(
              'NEXT MILESTONES',
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.4),
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 40, // Compact height for horizontal scrolling chips
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: milestones.take(3).length,
                separatorBuilder: (c, i) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final m = milestones[index];
                  return Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.05),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                    ),
                    child: Row(
                      children: [
                        Text(m.title,
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12)),
                        const SizedBox(width: 8),
                        Text(
                          '${(m.progress * 100).toInt()}%',
                          style: TextStyle(
                              color: Colors.blueAccent.withValues(alpha: 0.8),
                              fontSize: 12,
                              fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTrendRow(String label, double value) {
    final isPositive = value >= 0;
    final color =
        isPositive ? const Color(0xFF4AF2A1) : const Color(0xFFFF5252);
    final icon = isPositive ? Icons.trending_up : Icons.trending_down;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11),
        ),
        const SizedBox(width: 8),
        Icon(icon, color: color, size: 14),
        const SizedBox(width: 4),
        Text(
          '${value.abs().toStringAsFixed(1)}%',
          style: TextStyle(
              color: color, fontSize: 12, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildStabilityRow(double stability) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Stability',
          style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 11),
        ),
        const SizedBox(width: 8),
        Container(
          width: 50,
          height: 4,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(2),
          ),
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: stability.clamp(0.0, 1.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.blueAccent.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

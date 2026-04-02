import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:lifeos/features/life/providers/life_provider.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

class MetaScorePanel extends StatelessWidget {
  final LifeState state;

  const MetaScorePanel({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    // Preparing radar data
    final metrics = [
      state.lifeSatisfaction,
      state.disciplineIndex,
      state.growthIndex,
      state.freedomScore,
      state.energyBalance,
      state.alignmentScore,
    ];

    return Column(
      children: [
        SizedBox(
          height: 200,
          child: RadarChart(
            RadarChartData(
              radarShape: RadarShape.polygon,
              ticksTextStyle: const TextStyle(color: Colors.transparent),
              gridBorderData: const BorderSide(color: GlassTheme.textTertiary, width: 2),
              titlePositionPercentageOffset: 0.2,
              titleTextStyle: const TextStyle(
                  color: GlassTheme.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.bold),
              tickCount: 1,
              radarBorderData: const BorderSide(color: Colors.transparent),
              radarBackgroundColor: Colors.transparent,

              // Define Titles
              getTitle: (index, angle) {
                switch (index) {
                  case 0:
                    return const RadarChartTitle(text: 'Satisfaction');
                  case 1:
                    return const RadarChartTitle(text: 'Discipline');
                  case 2:
                    return const RadarChartTitle(text: 'Growth');
                  case 3:
                    return const RadarChartTitle(text: 'Freedom');
                  case 4:
                    return const RadarChartTitle(text: 'Energy');
                  case 5:
                    return const RadarChartTitle(text: 'Alignment');
                  default:
                    return const RadarChartTitle(text: '');
                }
              },

              // Define Data Sets
              dataSets: [
                RadarDataSet(
                  fillColor: GlassTheme.lifeColor.withValues(alpha: 0.2),
                  borderColor: GlassTheme.lifeColor,
                  entryRadius: 2,
                  dataEntries:
                      metrics.map((m) => RadarEntry(value: m.value)).toList(),
                  borderWidth: 2,
                ),
                // Ideal / Baseline (optional)
                RadarDataSet(
                  fillColor: Colors.transparent,
                  borderColor: GlassTheme.textTertiary,
                  entryRadius: 0,
                  dataEntries: List.generate(
                      6, (_) => const RadarEntry(value: 8.0)), // Benchmark
                  borderWidth: 1,
                )
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        // Score Summary Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildScoreItem('Freedom', state.freedomScore.value, GlassTheme.educationColor),
            _buildScoreItem(
                'Discipline', state.disciplineIndex.value, GlassTheme.healthColor),
            _buildScoreItem('Growth', state.growthIndex.value, GlassTheme.financeColor),
          ],
        )
      ],
    );
  }

  Widget _buildScoreItem(String label, double value, Color color) {
    return Column(
      children: [
        Text(value.toStringAsFixed(1),
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 10, color: GlassTheme.textTertiary)),
      ],
    );
  }
}

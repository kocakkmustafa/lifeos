import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../home/domain/models/strategic_models.dart';

class IdentityRadarChart extends StatelessWidget {
  final StrategicRadarData data;
  final int lifeOsIndex;
  final double weeklyChange;

  const IdentityRadarChart({
    super.key,
    required this.data,
    required this.lifeOsIndex,
    required this.weeklyChange,
  });

  @override
  Widget build(BuildContext context) {
    // Colors
    final radarColor = Colors.purpleAccent.withValues(alpha: 0.5);
    final axisColor = Colors.white.withValues(alpha: 0.1);

    return SizedBox(
      height: 220,
      child: RadarChart(
        RadarChartData(
          radarShape: RadarShape.polygon,
          ticksTextStyle: const TextStyle(color: Colors.transparent),
          gridBorderData: BorderSide(color: axisColor, width: 1),
          tickBorderData: BorderSide(color: axisColor, width: 1),
          tickCount: 3,
          borderData: FlBorderData(show: false),
          titlePositionPercentageOffset: 0.15,
          getTitle: (index, angle) {
            switch (index) {
              case 0: return RadarChartTitle(text: 'Freedom', angle: angle);
              case 1: return RadarChartTitle(text: 'Discipline', angle: angle);
              case 2: return RadarChartTitle(text: 'Growth', angle: angle);
              case 3: return RadarChartTitle(text: 'Energy', angle: angle);
              case 4: return RadarChartTitle(text: 'Alignment', angle: angle);
              case 5: return RadarChartTitle(text: 'Satisfaction', angle: angle);
              default: return const RadarChartTitle(text: '');
            }
          },
          titleTextStyle: const TextStyle(
            color: Colors.white70, 
            fontSize: 9, 
            fontWeight: FontWeight.bold
          ),
          dataSets: [
            // Ideal Pattern (Faint)
            RadarDataSet(
              fillColor: Colors.transparent,
              borderColor: Colors.white.withValues(alpha: 0.05),
              entryRadius: 0,
              borderWidth: 1,
              dataEntries: const [
                RadarEntry(value: 80),
                RadarEntry(value: 80),
                RadarEntry(value: 80),
                RadarEntry(value: 80),
                RadarEntry(value: 80),
                RadarEntry(value: 80),
              ],
            ),
            // Current Data
            RadarDataSet(
              fillColor: radarColor.withValues(alpha: 0.15),
              borderColor: Colors.purpleAccent,
              entryRadius: 3,
              borderWidth: 2,
              dataEntries: [
                RadarEntry(value: data.freedom ?? 0.0),
                RadarEntry(value: data.discipline ?? 0.0),
                RadarEntry(value: data.growth ?? 0.0),
                RadarEntry(value: data.energy ?? 0.0),
                RadarEntry(value: data.alignment ?? 0.0),
                RadarEntry(value: data.satisfaction ?? 0.0),
              ],
            ),
          ],
        ),
        swapAnimationDuration: const Duration(milliseconds: 800),
        swapAnimationCurve: Curves.easeOutExpo,
      ),
    );
  }
}

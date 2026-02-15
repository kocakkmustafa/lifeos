import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../domain/models/strategic_models.dart';

class StrategicRadar extends StatelessWidget {
  final StrategicRadarData data;

  const StrategicRadar({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    // Colors
    final radarColor = Colors.cyanAccent.withOpacity(0.4);
    final outlineColor = Colors.cyanAccent;
    final gridColor = Colors.white12;
    final valueStyle = TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 10);
    final titleStyle = TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 12, fontWeight: FontWeight.bold);

    return AspectRatio(
      aspectRatio: 1.3,
      child: RadarChart(
        RadarChartData(
          radarTouchData: RadarTouchData(enabled: false),
          dataSets: [
            RadarDataSet(
              fillColor: radarColor,
              borderColor: outlineColor,

              entryRadius: 3,
              borderWidth: 2,
              dataEntries: [
                RadarEntry(value: data.freedom),
                RadarEntry(value: data.discipline),
                RadarEntry(value: data.growth),
                RadarEntry(value: data.energy),
                RadarEntry(value: data.alignment),
                RadarEntry(value: data.satisfaction),
              ],
            ),
          ],
          radarBackgroundColor: Colors.transparent,
          borderData: FlBorderData(show: false),
          radarBorderData: const BorderSide(color: Colors.transparent),
          titlePositionPercentageOffset: 0.1, // Distance of titles from chart
          titleTextStyle: titleStyle,
          getTitle: (index, angle) {
            switch (index) {
              case 0: return RadarChartTitle(text: 'Freedom');
              case 1: return RadarChartTitle(text: 'Discipline');
              case 2: return RadarChartTitle(text: 'Growth');
              case 3: return RadarChartTitle(text: 'Energy');
              case 4: return RadarChartTitle(text: 'Alignment');
              case 5: return RadarChartTitle(text: 'Satisfaction');
              default: return const RadarChartTitle(text: '');
            }
          },
          tickCount: 3,
          ticksTextStyle: valueStyle,
          tickBorderData: BorderSide(color: gridColor),
          gridBorderData: BorderSide(color: gridColor, width: 1),
        ),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      ),
    );
  }
}

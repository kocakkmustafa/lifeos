import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../domain/models/life_pillar_model.dart';
import '../../../life/screens/freedom_simulator_screen.dart';
import '../../../life/models/life_models.dart' as legacy;

class LifeRadarChartWidget extends StatefulWidget {
  final List<LifePillarModel> pillars;

  const LifeRadarChartWidget({
    super.key,
    required this.pillars,
  });

  @override
  State<LifeRadarChartWidget> createState() => _LifeRadarChartWidgetState();
}

class _LifeRadarChartWidgetState extends State<LifeRadarChartWidget> {
  int _selectedPillarIndex = -1;

  @override
  Widget build(BuildContext context) {
    if (widget.pillars.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text('No pillars defined')),
      );
    }

    // Colors
    final gridColor = Theme.of(context).dividerColor.withOpacity(0.2);
    final ticketColor = Theme.of(context).colorScheme.primary;
    final ticketTextColor = Theme.of(context).colorScheme.onSurface;

    return Column(
      children: [
        GestureDetector(
          onDoubleTap: () {
            // Check if Freedom pillar exists
             final freedomPillar = widget.pillars.firstWhere(
               (p) => p.name.toLowerCase() == 'freedom', 
               orElse: () => widget.pillars.first
             );
             // Mock values for simulator
            Navigator.push(context, MaterialPageRoute(builder: (_) => FreedomSimulatorScreen(
              freedomScore: legacy.LifeMetric(label: 'Freedom', value: freedomPillar.score, unit: 'pts', trend: 0),
              currentRunway: 6.5, // Mock data
            )));
          },
          child: SizedBox(
            height: 300,
            child: RadarChart(
              RadarChartData(
              dataSets: _showingDataSets(),
              radarBackgroundColor: Colors.transparent,
              borderData: FlBorderData(show: false),
              radarBorderData: const BorderSide(color: Colors.transparent),
              titlePositionPercentageOffset: 0.2,
              titleTextStyle: TextStyle(color: ticketTextColor, fontSize: 10),
              getTitle: (index, angle) {
                if (index >= widget.pillars.length) return const RadarChartTitle(text: '');
                return RadarChartTitle(text: widget.pillars[index].name);
              },
              tickCount: 5,
              ticksTextStyle: const TextStyle(color: Colors.transparent, fontSize: 0),
              tickBorderData: BorderSide(color: gridColor),
              gridBorderData: BorderSide(color: gridColor),
            ),
            swapAnimationDuration: const Duration(milliseconds: 400),
          ),
        ),
      ), // Closing SizedBox and GestureDetector
        if (_selectedPillarIndex != -1)
          Padding(
            padding: const EdgeInsets.only(top: 16.0),
            child: _buildSelectedPillarInfo(),
          ),
      ],
    );
  }

  List<RadarDataSet> _showingDataSets() {
    return [
      RadarDataSet(
        fillColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
        borderColor: Theme.of(context).colorScheme.primary,
        entryRadius: 3,
        dataEntries: widget.pillars.map((pillar) {
          return RadarEntry(value: pillar.score);
        }).toList(),
        borderWidth: 2,
      ),
    ];
  }

  Widget _buildSelectedPillarInfo() {
    final pillar = widget.pillars[_selectedPillarIndex];
    return Card(
      elevation: 0,
       color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              pillar.name,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Score: ${pillar.score.toStringAsFixed(1)} / 10',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:lifeos/features/life/models/life_models.dart';

class CharacterDetailScreen extends StatelessWidget {
  final CharacterTrait trait;

  const CharacterDetailScreen({super.key, required this.trait});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: Text(trait.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Level Indicator
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 150,
                    height: 150,
                    child: CircularProgressIndicator(
                      value: trait.progress,
                      strokeWidth: 12,
                      backgroundColor: Colors.grey.shade100,
                      color: Colors.purple,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text("Level",
                          style: TextStyle(color: Colors.grey, fontSize: 16)),
                      Text("${trait.currentLevel}",
                          style: const TextStyle(
                              fontSize: 48,
                              fontWeight: FontWeight.bold,
                              color: Colors.purple)),
                      Text("/ ${trait.targetLevel}",
                          style: const TextStyle(color: Colors.grey)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Description
            Text(trait.description,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: Colors.grey.shade800)),
            const SizedBox(height: 32),

            // Growth Chart (Mock)
            const Align(
                alignment: Alignment.centerLeft,
                child: Text("Growth History",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (val, _) {
                              if (val.toInt() % 2 == 0) {
                                return Text("W${val.toInt()}",
                                    style: const TextStyle(fontSize: 10));
                              }
                              return const SizedBox();
                            })),
                    leftTitles:
                        const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles:
                        const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles:
                        const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: const [
                        FlSpot(0, 2),
                        FlSpot(1, 2.5),
                        FlSpot(2, 4),
                        FlSpot(3, 4.5),
                        FlSpot(4, 5.8),
                        FlSpot(5, 6)
                      ],
                      isCurved: true,
                      color: Colors.purple,
                      barWidth: 3,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                          show: true,
                          color: Colors.purple.withValues(alpha: 0.1)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Linked Habits
            const Align(
                alignment: Alignment.centerLeft,
                child: Text("Linked Habits",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
            const SizedBox(height: 8),
            if (trait.linkedHabits.isEmpty)
              const Text("No specific habits linked yet.",
                  style: TextStyle(color: Colors.grey))
            else
              ...trait.linkedHabits.map((h) => ListTile(
                    leading: const Icon(Icons.check_circle_outline,
                        color: Colors.green),
                    title: Text(h),
                  )),
          ],
        ),
      ),
    );
  }
}

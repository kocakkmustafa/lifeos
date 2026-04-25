import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';

class SkillMapCard extends ConsumerWidget {
  const SkillMapCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final skillsAsync = ref.watch(skillMetricsProvider);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      color: const Color(0xFF1E1E24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.radar, color: Colors.cyanAccent),
                    SizedBox(width: 8),
                    Text(
                      "Competency Radar",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                IconButton(
                    tooltip: 'Bilgi',
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          backgroundColor: const Color(0xFF1E1E24),
                          title: const Text('Competency Radar',
                              style: TextStyle(color: Colors.white)),
                          content: const Text(
                            'Scores are based on your activity difficulty, consistency, '
                            'and focus discipline across all tracked subjects. '
                            'Historical trends will be available in a future update.',
                            style: TextStyle(color: Colors.white70),
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                      );
                    },
                    icon: const Icon(Icons.info_outline,
                        color: Colors.grey, size: 20)),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: skillsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, s) => Center(
                    child: Text("Error: $e",
                        style: const TextStyle(color: Colors.red))),
                data: (skills) {
                  if (skills.isEmpty) {
                    return const Center(
                        child: Text("No skills analyzed yet.",
                            style: TextStyle(color: Colors.grey)));
                  }
                  return RadarChart(
                    RadarChartData(
                      dataSets: [
                        RadarDataSet(
                          fillColor: Colors.cyan.withValues(alpha: 0.2),
                          borderColor: Colors.cyanAccent,
                          entryRadius: 2,
                          dataEntries: skills
                              .map((s) => RadarEntry(value: s.score))
                              .toList(),
                          borderWidth: 2,
                        ),
                      ],
                      radarBackgroundColor: Colors.transparent,
                      borderData: FlBorderData(show: false),
                      radarBorderData:
                          const BorderSide(color: Colors.transparent),
                      titlePositionPercentageOffset: 0.2,
                      titleTextStyle:
                          const TextStyle(color: Colors.white70, fontSize: 10),
                      getTitle: (index, angle) {
                        if (index >= skills.length) {
                          return const RadarChartTitle(text: "");
                        }
                        return RadarChartTitle(text: skills[index].skillName);
                      },
                      tickCount: 1,
                      ticksTextStyle:
                          const TextStyle(color: Colors.transparent),
                      gridBorderData: BorderSide(
                          color: Colors.white.withValues(alpha: 0.1), width: 1),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              "Based on activity difficulty, consistency, and focus.",
              style: TextStyle(
                  color: Colors.grey,
                  fontSize: 11,
                  fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }
}

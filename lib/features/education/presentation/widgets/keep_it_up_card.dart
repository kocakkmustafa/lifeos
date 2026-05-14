import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/providers/education_dashboard_providers.dart';

class KeepItUpCard extends ConsumerWidget {
  const KeepItUpCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Use the new consistency provider from dashboard providers
    final metricsAsync = ref.watch(educationConsistencyProvider);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.local_fire_department, color: Color(0xFFC86B3C)),
                    SizedBox(width: 8),
                    Text("Keep it up!",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                TextButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Study history coming in a future update.')),
                    );
                  },
                  child: const Text("History"),
                ),
              ],
            ),
            const SizedBox(height: 12),
            metricsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, s) => Text("Error loading stats: $e",
                  style: const TextStyle(color: Color(0xFFA84A3A))),
              data: (metrics) => Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStat("Current Streak",
                          "${metrics.currentStreakDays} days", const Color(0xFFC86B3C)),
                      _buildStat("Best Streak",
                          "${metrics.bestStreakDays} days", const Color(0xFFA84A3A)),
                      _buildStat(
                          "Consistency",
                          "${(metrics.consistencyPercent).toStringAsFixed(0)}%",
                          const Color(0xFF5A6B8E)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Mini Heatmap Placeholder
                  Container(
                    height: 60,
                    decoration: BoxDecoration(
                      color: const Color(0xFF8A887F),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(14, (i) {
                        // Mock heatmap dots
                        return Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: const Color(0xFF6B8E5A)
                                .withValues(alpha: (i % 5 + 1) * 0.2),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Align(
                    alignment: Alignment.centerRight,
                    child: Text("Last 14 Days",
                        style: TextStyle(fontSize: 10, color: Color(0xFF8A887F))),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF8A887F))),
      ],
    );
  }
}

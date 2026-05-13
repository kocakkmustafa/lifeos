import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class EducationHistoryScreen extends ConsumerWidget {
  const EducationHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // For MVP, we don't have a full history provider.
    // We'll simulate fetching past data chunks or use EducationLogRepository directly.

    return Scaffold(
      appBar: AppBar(
        title: const Text("Study History"),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF1F1E1B),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildHeatmapSection(),
          const SizedBox(height: 24),
          const Text("Recent Weeks",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          // Mock list of past weeks
          _buildWeeklySummaryItem("This Week", "12h 30m", true),
          _buildWeeklySummaryItem("Last Week", "15h 10m", true),
          _buildWeeklySummaryItem("2 Weeks Ago", "8h 45m", false),
          _buildWeeklySummaryItem("3 Weeks Ago", "20h 00m", true),
        ],
      ),
    );
  }

  Widget _buildHeatmapSection() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Consistency Heatmap",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                Text("Last 90 Days",
                    style: TextStyle(fontSize: 12, color: Color(0xFF8A887F))),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: List.generate(90, (index) {
                // Mock intensity
                final intensity = (index % 7) / 6.0;
                return Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color:
                        Color(0xFF6B8E5A).withValues(alpha: 0.1 + (intensity * 0.9)),
                    borderRadius: BorderRadius.circular(2),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklySummaryItem(String label, String duration, bool metGoal) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(duration),
      trailing: metGoal
          ? const Icon(Icons.check_circle, color: Color(0xFF6B8E5A))
          : const Icon(Icons.warning, color: Color(0xFFB88A3E)),
    );
  }
}

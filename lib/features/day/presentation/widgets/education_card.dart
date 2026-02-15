import 'package:flutter/material.dart';
import '../../domain/snapshot_models.dart';
import 'glass_container.dart';
import 'metric_tile.dart';
import '../sheets/focus_sheet.dart';

class EducationCard extends StatelessWidget {
  final EducationSnapshot snapshot;
  final String dayId;
  const EducationCard({super.key, required this.snapshot, required this.dayId});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Education", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                MetricTile(
                  icon: Icons.timer,
                  label: "Focus",
                  value: "${snapshot.focus.effective['duration'] ?? 0}m",
                  color: Colors.blueAccent,
                  onTap: () {
                     showModalBottomSheet(
                         context: context,
                         backgroundColor: Colors.transparent,
                         isScrollControlled: true,
                         builder: (context) => FocusSheet(dayId: dayId), // Use snapshot.dayId if available or need to pass it
                     );
                  },
                ),
                 MetricTile(
                  icon: Icons.check_circle,
                  label: "Tasks",
                   // Simplified count: explicit keys minus 'source' is roughly item count if mostly items.
                   // Or just 0 for now until Task logic is solidified.
                  value: "${(snapshot.tasks.effective.length > 1) ? snapshot.tasks.effective.length - 1 : 0}",
                  color: Colors.greenAccent,
                  onTap: () {},
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

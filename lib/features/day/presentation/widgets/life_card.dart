import 'package:flutter/material.dart';
import '../../domain/snapshot_models.dart';
import 'glass_container.dart';
import 'metric_tile.dart';

class LifeCard extends StatelessWidget {
  final LifeSnapshot snapshot;
  final String dayId;
  const LifeCard({super.key, required this.snapshot, required this.dayId});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
           crossAxisAlignment: CrossAxisAlignment.start,
           children: [
             const Text("Life", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
             const SizedBox(height: 16),
             Wrap(
               spacing: 12,
               children: [
                 MetricTile(
                   icon: Icons.eco,
                   label: "Habits",
                   value: "${(snapshot.habits.effective.length > 1) ? snapshot.habits.effective.length - 1 : 0}",
                   color: Colors.green,
                   onTap: () {},
                 ),
                 MetricTile(
                   icon: Icons.book,
                   label: "Reflection",
                   value: (snapshot.reflection.effective.containsKey('text')) ? "Done" : "Pending",
                   color: Colors.purpleAccent,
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

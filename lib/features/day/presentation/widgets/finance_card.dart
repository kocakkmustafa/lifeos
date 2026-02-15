import 'package:flutter/material.dart';
import '../../domain/snapshot_models.dart';
import 'glass_container.dart';
import 'metric_tile.dart';

class FinanceCard extends StatelessWidget {
  final FinanceSnapshot snapshot;
  final String dayId;
  const FinanceCard({super.key, required this.snapshot, required this.dayId});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
           crossAxisAlignment: CrossAxisAlignment.start,
           children: [
             const Text("Finance", style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
             const SizedBox(height: 16),
             Wrap(
               children: [
                 MetricTile(
                   icon: Icons.attach_money,
                   label: "Transact.",
                   value: "${(snapshot.transactions.effective.length > 1) ? snapshot.transactions.effective.length - 1 : 0}", // Assuming count
                   color: Colors.amber,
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

import 'package:flutter/material.dart';
import '../../../../home/domain/models/strategic_models.dart';
import '../../../../home/presentation/widgets/glass_container.dart';

class StrategicPullCard extends StatelessWidget {
  final List<Milestone> milestones;

  const StrategicPullCard({super.key, required this.milestones});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'ACTIVE STRATEGIC TARGETS',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(Icons.gps_fixed, color: Colors.white.withValues(alpha: 0.2), size: 16),
            ],
          ),
          const SizedBox(height: 16),

          if (milestones.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'No active targets linked.',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                ),
              ),
            )
          else
            ...milestones.map((milestone) => _buildTargetRow(milestone)),
        ],
      ),
    );
  }

  Widget _buildTargetRow(Milestone milestone) {
    // Determine source icon/color based on ID or Context (heuristic)
    IconData icon = Icons.flag;
    Color color = Colors.white;
    
    if (milestone.id.contains('nw')) {
      icon = Icons.account_balance;
      color = Colors.blueAccent;
    } else if (milestone.remainingText.contains('Week Goal')) {
       icon = Icons.school;
       color = Colors.orangeAccent;
    } else {
      icon = Icons.rocket_launch;
      color = Colors.purpleAccent;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 16),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  milestone.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: milestone.progress,
                          backgroundColor: Colors.white.withValues(alpha: 0.05),
                          valueColor: AlwaysStoppedAnimation(color.withValues(alpha: 0.7)),
                          minHeight: 3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${(milestone.progress * 100).round()}%',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.4),
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
               Text(
                'TARGET',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 8),
               ),
               Text(
                 _formatTarget(milestone.target),
                 style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold),
               ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatTarget(double val) {
    if (val >= 1000) return '${(val/1000).toStringAsFixed(0)}k';
    return val.toStringAsFixed(0);
  }
}

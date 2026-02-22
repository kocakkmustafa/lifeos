import 'package:flutter/material.dart';
import '../../../../home/domain/models/strategic_models.dart';
import '../../../../home/presentation/widgets/glass_container.dart';

class VisionArchitectureCard extends StatelessWidget {
  final List<LongTermGoal> goals;

  const VisionArchitectureCard({super.key, required this.goals});

  @override
  Widget build(BuildContext context) {
    // Sort goals by horizon: 10Y -> 5Y -> 3Y -> 1Y (or reverse based on logic, usually top-down)
    // Request says: 10Y Vision -> 5Y Strategy -> 3Y Build -> 1Y Execution
    final sortedGoals = List<LongTermGoal>.from(goals)..sort((a, b) => _horizonSortValue(b.horizon).compareTo(_horizonSortValue(a.horizon)));

    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'VISION ARCHITECTURE',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(Icons.hub, color: Colors.white.withValues(alpha: 0.2), size: 16),
            ],
          ),
          const SizedBox(height: 16),
          
          if (sortedGoals.isEmpty)
             Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'No vision defined yet.',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.3)),
                  ),
                ),
             )
          else
            ...sortedGoals.asMap().entries.map((entry) {
              final index = entry.key;
              final goal = entry.value;
              final isLast = index == sortedGoals.length - 1;
              return _buildVisionRow(context, goal, isLast);
            }),
        ],
      ),
    );
  }

  int _horizonSortValue(String horizon) {
    if (horizon.contains('10Y')) return 40;
    if (horizon.contains('5Y')) return 30;
    if (horizon.contains('3Y')) return 20;
    return 10; // 1Y
  }

  Widget _buildVisionRow(BuildContext context, LongTermGoal goal, bool isLast) {
    return Container(
      margin: EdgeInsets.only(bottom: isLast ? 0 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Horizon Badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                ),
                child: Text(
                  goal.horizon,
                  style: const TextStyle(
                    color: Colors.purpleAccent,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  goal.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              _buildRiskBadge(goal.trajectoryStatus),
            ],
          ),
          const SizedBox(height: 8),
          
          // Progress Bar
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: goal.progress,
                    backgroundColor: Colors.white.withValues(alpha: 0.05),
                    valueColor: AlwaysStoppedAnimation(
                      _getProgressColor(goal.trajectoryStatus),
                    ),
                    minHeight: 4,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${(goal.progress * 100).round()}%',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.4),
                  fontSize: 10,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.link, size: 10, color: Colors.white.withValues(alpha: 0.3)),
              const SizedBox(width: 4),
              Text(
                '${goal.linkedGoalsCount} active goals linked',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.3),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRiskBadge(TrajectoryStatus status) {
    Color color;
    String label;
    
    switch (status) {
      case TrajectoryStatus.onTrack:
        color = Colors.greenAccent;
        label = 'ON TRACK';
        break;
      case TrajectoryStatus.slowing:
        color = Colors.orangeAccent;
        label = 'SLOWING';
        break;
      case TrajectoryStatus.delayed:
        color = Colors.redAccent;
        label = 'DELAYED';
        break;
      case TrajectoryStatus.critical:
        color = Colors.red;
        label = 'CRITICAL';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Color _getProgressColor(TrajectoryStatus status) {
    switch (status) {
      case TrajectoryStatus.onTrack: return Colors.purpleAccent;
      case TrajectoryStatus.slowing: return Colors.orangeAccent;
      case TrajectoryStatus.delayed: return Colors.redAccent;
      case TrajectoryStatus.critical: return Colors.red;
    }
  }
}

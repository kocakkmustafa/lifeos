import 'package:flutter/material.dart';
import '../../domain/models/strategic_goal_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../life/screens/project_detail_screen.dart';
import '../../../life/models/life_models.dart' as legacy;

class StrategicGoalsWidget extends ConsumerWidget {
  final Map<String, List<StrategicGoal>> goalsByDomain;

  const StrategicGoalsWidget({
    super.key,
    required this.goalsByDomain,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (goalsByDomain.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Text(
            "Strategic Goals",
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        ...goalsByDomain.entries.map((entry) {
          final domain = entry.key;
          final goals = entry.value;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Text(
                  domain.toUpperCase(),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ),
              ...goals.map((goal) => _buildGoalCard(context, goal)),
              const SizedBox(height: 16),
            ],
          );
        }),
      ],
    );
  }

  Widget _buildGoalCard(BuildContext context, StrategicGoal goal) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).dividerColor.withOpacity(0.1),
        ),
      ),
      child: InkWell(
        onTap: () {
          // Adapt new StrategicGoal to legacy LifeProject
          final legacyProject = legacy.LifeProject(
            id: goal.id,
            title: goal.title,
            // description: goal.description, // Not supported in legacy
            category: legacy.ProjectCategory.values.firstWhere(
              (c) => c.name.toLowerCase() == goal.domain.toLowerCase(),
              orElse: () => legacy.ProjectCategory.other, // Default
            ),
            progress: goal.progress,
            isCompleted: goal.progress >= 1.0,
            deadline: goal.deadline,
             milestones: goal.subGoalIds, // Using IDs as titles for now since subGoals are just IDs in new model
          );
          Navigator.push(context, MaterialPageRoute(builder: (_) => ProjectDetailScreen(project: legacyProject)));
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              _buildProgressIndicator(context, goal),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      goal.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    if (goal.description.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4.0),
                        child: Text(
                          goal.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator(BuildContext context, StrategicGoal goal) {
    if (goal.progressType == 'checkbox') {
       return Checkbox(value: goal.progress >= 1.0, onChanged: null);
    }
    
    return Stack(
      alignment: Alignment.center,
      children: [
        CircularProgressIndicator(
          value: goal.progress,
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
          strokeWidth: 4,
        ),
        Text(
          "${(goal.progress * 100).toInt()}%",
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

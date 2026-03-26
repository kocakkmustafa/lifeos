import 'package:flutter/material.dart';
import 'package:lifeos/features/education/models/education_models.dart';

class SkillTreeWidget extends StatelessWidget {
  final List<SkillNode> nodes;

  const SkillTreeWidget({super.key, required this.nodes});

  @override
  Widget build(BuildContext context) {
    if (nodes.isEmpty) {
      return const Center(
          child: Text("No skills mapped yet.",
              style: TextStyle(color: Colors.grey)));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Skill Mastery Tree",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        // Simple vertical list for now, could be a custom painter for a real "tree"
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: nodes.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            return _buildSkillNode(nodes[index]);
          },
        ),
      ],
    );
  }

  Widget _buildSkillNode(SkillNode node) {
    final isLocked = !node.isUnlocked;
    final color = _getMasteryColor(node.masteryLevel);

    return Opacity(
      opacity: isLocked ? 0.5 : 1.0,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: isLocked ? Colors.grey.shade300 : color.withValues(alpha: 0.5)),
          boxShadow: [
            if (!isLocked)
              BoxShadow(
                  color: color.withValues(alpha: 0.1),
                  blurRadius: 4,
                  offset: const Offset(0, 2))
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isLocked ? Colors.grey.shade200 : color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isLocked ? Icons.lock : _getMasteryIcon(node.masteryLevel),
                color: isLocked ? Colors.grey : color,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(node.title,
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(node.description,
                      style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
            ),
            if (!isLocked)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${(node.progressPercent * 100).toInt()}%',
                    style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 12),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 60,
                    child: LinearProgressIndicator(
                      value: node.progressPercent,
                      backgroundColor: color.withValues(alpha: 0.1),
                      color: color,
                      minHeight: 4,
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Color _getMasteryColor(SkillMasteryLevel level) {
    switch (level) {
      case SkillMasteryLevel.novice:
        return Colors.grey;
      case SkillMasteryLevel.beginner:
        return Colors.blue;
      case SkillMasteryLevel.competent:
        return Colors.green;
      case SkillMasteryLevel.proficient:
        return Colors.orange;
      case SkillMasteryLevel.expert:
        return Colors.purple;
    }
  }

  IconData _getMasteryIcon(SkillMasteryLevel level) {
    switch (level) {
      case SkillMasteryLevel.novice:
        return Icons.star_border;
      case SkillMasteryLevel.beginner:
        return Icons.star_half;
      case SkillMasteryLevel.competent:
        return Icons.star;
      case SkillMasteryLevel.proficient:
        return Icons.military_tech;
      case SkillMasteryLevel.expert:
        return Icons.workspace_premium;
    }
  }
}

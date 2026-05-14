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
              style: TextStyle(color: Color(0xFF8A887F))));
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
              color: isLocked ? const Color(0xFF8A887F) : color.withValues(alpha: 0.5)),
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
                color: isLocked ? const Color(0xFF8A887F) : color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isLocked ? Icons.lock : _getMasteryIcon(node.masteryLevel),
                color: isLocked ? const Color(0xFF8A887F) : color,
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
                      style: const TextStyle(fontSize: 12, color: Color(0xFF8A887F))),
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
        return const Color(0xFF8A887F);
      case SkillMasteryLevel.beginner:
        return const Color(0xFF5A6B8E);
      case SkillMasteryLevel.competent:
        return const Color(0xFF6B8E5A);
      case SkillMasteryLevel.proficient:
        return const Color(0xFFC86B3C);
      case SkillMasteryLevel.expert:
        return const Color(0xFF8E6BA0);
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

import 'package:flutter/material.dart';
import '../../../../home/domain/models/strategic_models.dart';
import '../../../../home/presentation/widgets/glass_container.dart';

class TrophyRoomCard extends StatelessWidget {
  final List<AchievementV3> achievements;

  const TrophyRoomCard({super.key, required this.achievements});

  @override
  Widget build(BuildContext context) {
    if (achievements.isEmpty) return const SizedBox.shrink();

    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'TROPHY ROOM 2.0',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 10,
                  letterSpacing: 2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(Icons.emoji_events, color: Colors.white.withValues(alpha: 0.2), size: 16),
            ],
          ),
          const SizedBox(height: 16),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 0.8,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemCount: achievements.length,
            itemBuilder: (context, index) {
              return _buildTrophyItem(achievements[index]);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTrophyItem(AchievementV3 achievement) {
    final isUnlocked = achievement.unlockedAt != null;
    
    return Column(
      children: [
        Container(
          height: 56,
          width: 56,
          decoration: BoxDecoration(
            color: isUnlocked 
              ? Colors.amber.withValues(alpha: 0.1) 
              : Colors.white.withValues(alpha: 0.03),
            shape: BoxShape.circle,
            border: Border.all(
              color: isUnlocked 
                ? Colors.amber.withValues(alpha: 0.5) 
                : Colors.white.withValues(alpha: 0.1),
            ),
          ),
          child: Icon(
            achievement.isSecret && !isUnlocked ? Icons.lock : Icons.emoji_events,
            color: isUnlocked ? Colors.amber : Colors.white24,
            size: 24,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          achievement.isSecret && !isUnlocked ? '???' : achievement.title,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: isUnlocked ? Colors.white : Colors.white38,
            fontSize: 9,
            fontWeight: isUnlocked ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}

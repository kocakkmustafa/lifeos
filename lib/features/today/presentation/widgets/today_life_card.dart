import 'package:flutter/material.dart';
import '../../domain/models/daily_models.dart';
import '../../../home/presentation/widgets/glass_container.dart';

class TodayLifeCard extends StatelessWidget {
  final DailyLifeData data;

  const TodayLifeCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      child: Column(
        children: [
          const Text('DAILY ALIGNMENT SCORE', style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 2)),
          const SizedBox(height: 12),
          
          Text(
            '${data.alignmentScore}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 48,
              fontWeight: FontWeight.w200, // Thin font for elegance
              height: 1.0,
            ),
          ),
          
          const Text('/ 100', style: TextStyle(color: Colors.white30, fontSize: 12)),
          
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, color: Colors.purpleAccent, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    data.aiComment,
                    style: const TextStyle(color: Colors.white70, fontSize: 12, fontStyle: FontStyle.italic),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

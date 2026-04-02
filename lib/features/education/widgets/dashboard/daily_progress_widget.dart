import 'package:flutter/material.dart';
import 'package:lifeos/features/education/models/education_models.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

class DailyProgressWidget extends StatelessWidget {
  final EducationDailySnapshot snapshot;

  const DailyProgressWidget({
    super.key,
    required this.snapshot,
  });

  @override
  Widget build(BuildContext context) {
    final progress = snapshot.tasksTotal == 0
        ? 0.0
        : snapshot.tasksCompleted / snapshot.tasksTotal;

    return GestureDetector(
      onTap: () {
        // Navigator.push(context, MaterialPageRoute(builder: (_) => const DailyTasksDetailScreen()));
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              GlassTheme.educationColor.withValues(alpha: 0.3),
              GlassTheme.bgSecondary,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: GlassTheme.cardBorder),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${snapshot.totalStudyTimeHours.toStringAsFixed(1)}h',
                      style: const TextStyle(
                        color: GlassTheme.textPrimary,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Study Time Today',
                      style: TextStyle(
                          color: GlassTheme.textSecondary, fontSize: 12),
                    ),
                  ],
                ),
                _buildStatCircle('Tasks',
                    '${snapshot.tasksCompleted}/${snapshot.tasksTotal}'),
              ],
            ),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: GlassTheme.cardGlass,
                valueColor: const AlwaysStoppedAnimation<Color>(
                    GlassTheme.educationColor),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daily Momentum',
                  style: TextStyle(
                      color: GlassTheme.textSecondary, fontSize: 12),
                ),
                Text(
                  _getMotivationMessage(progress),
                  style: const TextStyle(
                      color: GlassTheme.educationColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCircle(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: GlassTheme.cardGlass,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: GlassTheme.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
                color: GlassTheme.textSecondary, fontSize: 10),
          ),
        ],
      ),
    );
  }

  String _getMotivationMessage(double progress) {
    if (progress == 0) return 'Let\'s start!';
    if (progress < 0.5) return 'Keep going!';
    if (progress < 1.0) return 'Almost there!';
    return 'Crushed it!';
  }
}

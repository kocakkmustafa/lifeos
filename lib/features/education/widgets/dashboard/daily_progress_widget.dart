import 'package:flutter/material.dart';
import 'package:lifeos/features/education/models/education_models.dart';
// import '../../screens/daily_tasks_detail_screen.dart'; // To be created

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
            colors: [Colors.indigo.shade600, Colors.indigo.shade900],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.indigo.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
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
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Study Time Today',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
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
                backgroundColor: Colors.white24,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(Colors.amberAccent),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Daily Momentum',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Text(
                  _getMotivationMessage(progress),
                  style: const TextStyle(
                      color: Colors.amberAccent,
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
        color: Colors.white12,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.white70, fontSize: 10),
          ),
        ],
      ),
    );
  }

  String _getMotivationMessage(double progress) {
    if (progress == 0) return 'Let\'s start! 🚀';
    if (progress < 0.5) return 'Keep going! 🔥';
    if (progress < 1.0) return 'Almost there! 💪';
    return 'Crushed it! 🏆';
  }
}

import 'package:flutter/material.dart';
import '../../domain/models/daily_models.dart';
import '../../../home/presentation/widgets/glass_container.dart';

class TodayEducationCard extends StatelessWidget {
  final DailyEducationData data;

  const TodayEducationCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Focused Time
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${data.focusedMinutes / 60}h Focused Today',
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Goal: ${data.goalMinutes / 60}h',
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.blueAccent.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: const Icon(Icons.school, color: Colors.blueAccent, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Focus Progress Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: (data.focusedMinutes / data.goalMinutes).clamp(0.0, 1.0),
              backgroundColor: Colors.white10,
              color: Colors.blueAccent,
              minHeight: 6,
            ),
          ),
          const SizedBox(height: 20),

          // Task List Title
          const Text('TODAY\'S TASKS', style: TextStyle(color: Colors.white70, fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),

          // Tasks
          if (data.activeTasks.isEmpty)
            const Text('No active tasks for today.', style: TextStyle(color: Colors.white38, fontStyle: FontStyle.italic))
          else
            ...data.activeTasks.take(3).map((task) => _buildTaskRow(task)),
            
          if (data.activeTasks.isNotEmpty && data.activeTasks.length > 3)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text('+ ${data.activeTasks.length - 3} more active tasks', style: const TextStyle(color: Colors.white54, fontSize: 12)),
            ),

          if (data.completedTasks.isNotEmpty) ...[
             const SizedBox(height: 16),
             const Divider(color: Colors.white10),
             const SizedBox(height: 8),
             ExpansionTile(
               title: Text('Completed (${data.completedTasks.length})', style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
               collapsedIconColor: Colors.white54,
               iconColor: Colors.greenAccent,
               dense: true,
               tilePadding: EdgeInsets.zero,
               children: data.completedTasks.map((task) => _buildTaskRow(task)).toList(),
             ),
          ]
        ],
      ),
    );
  }

  Widget _buildTaskRow(DailyTask task) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 36,
            decoration: BoxDecoration(
              color: task.isCompleted ? Colors.greenAccent : Colors.blueAccent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                    decorationColor: Colors.white54,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(2),
                        child: LinearProgressIndicator(
                          value: task.progress,
                          backgroundColor: Colors.white10,
                          color: task.isCompleted ? Colors.greenAccent.withValues(alpha: 0.7) : Colors.blueAccent.withValues(alpha: 0.7),
                          minHeight: 2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${(task.progress * 100).toInt()}%', style: const TextStyle(color: Colors.white38, fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

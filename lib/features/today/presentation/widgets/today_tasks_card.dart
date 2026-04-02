import 'package:flutter/material.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

/// Today's task checklist aggregated from all modules.
/// Uses static/mock data for now.
class TodayTasksCard extends StatefulWidget {
  const TodayTasksCard({super.key});

  @override
  State<TodayTasksCard> createState() => _TodayTasksCardState();
}

class _TodayTasksCardState extends State<TodayTasksCard> {
  final List<_MockTask> _tasks = [
    _MockTask('Morning workout', 'Health', GlassTheme.healthColor, true),
    _MockTask('Review Flutter state management', 'Education', GlassTheme.educationColor, true),
    _MockTask('Log breakfast & lunch', 'Health', GlassTheme.healthColor, false),
    _MockTask('Check portfolio updates', 'Finance', GlassTheme.financeColor, false),
    _MockTask('Read 20 pages', 'Education', GlassTheme.educationColor, false),
    _MockTask('Evening journaling', 'Life', GlassTheme.lifeColor, false),
  ];

  @override
  Widget build(BuildContext context) {
    final done = _tasks.where((t) => t.done).length;
    final total = _tasks.length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: GlassTheme.cardDecoration(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.task_alt_rounded, color: GlassTheme.primary, size: 18),
                  const SizedBox(width: 8),
                  Text("Today's Tasks", style: GlassTheme.headingSmall.copyWith(fontSize: 15)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: GlassTheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '$done/$total',
                  style: GlassTheme.label.copyWith(color: GlassTheme.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(3),
            child: LinearProgressIndicator(
              value: total > 0 ? done / total : 0,
              backgroundColor: GlassTheme.cardGlass,
              valueColor: const AlwaysStoppedAnimation<Color>(GlassTheme.primary),
              minHeight: 3,
            ),
          ),
          const SizedBox(height: 12),
          // Task list
          ...List.generate(_tasks.length, (i) {
            final task = _tasks[i];
            return _buildTaskItem(task, i);
          }),
        ],
      ),
    );
  }

  Widget _buildTaskItem(_MockTask task, int index) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _tasks[index] = _MockTask(task.title, task.module, task.color, !task.done);
          });
        },
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: task.done
                    ? task.color.withValues(alpha: 0.15)
                    : Colors.transparent,
                border: Border.all(
                  color: task.done ? task.color : GlassTheme.textTertiary,
                  width: 1.5,
                ),
              ),
              child: task.done
                  ? Icon(Icons.check_rounded, size: 14, color: task.color)
                  : null,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                task.title,
                style: GlassTheme.bodyMedium.copyWith(
                  color: task.done ? GlassTheme.textTertiary : GlassTheme.textPrimary,
                  decoration: task.done ? TextDecoration.lineThrough : null,
                  decorationColor: GlassTheme.textTertiary,
                ),
              ),
            ),
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: task.color,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MockTask {
  final String title;
  final String module;
  final Color color;
  final bool done;

  const _MockTask(this.title, this.module, this.color, this.done);
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/providers/education_provider.dart';
import 'package:lifeos/features/education/models/education_models.dart';
import 'package:lifeos/features/education/widgets/common/expandable_dashboard_widget.dart';
import 'package:intl/intl.dart';

class AssignmentsTasksWidget extends ConsumerWidget {
  const AssignmentsTasksWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(educationProvider);
    final tasks = state.tasks;
    final upcoming = state.upcomingTasks.take(3).toList();

    // Calculate total pending
    final pendingCount = tasks
        .where((t) =>
            t.status != TaskStatus.completed && t.status != TaskStatus.archived)
        .length;

    return ExpandableDashboardWidget(
      title: 'Assignments & Tasks ($pendingCount)',
      icon: Icons.assignment,
      color: Colors.orangeAccent,
      collapsedChild: Column(
        children: upcoming.isEmpty
            ? [
                const Text("No upcoming deadlines.",
                    style: TextStyle(color: Colors.white70))
              ]
            : upcoming.map((task) => _TaskItem(task: task)).toList(),
      ),
      expandedChild: Column(
        children: [
          // Filter Row (Mock UI)
          const SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _FilterChip(label: 'All', isSelected: true),
                _FilterChip(label: 'Assignments', isSelected: false),
                _FilterChip(label: 'High Priority', isSelected: false),
              ],
            ),
          ),
          const SizedBox(height: 12),

          ...tasks
              .where((t) => t.status != TaskStatus.completed)
              .map((task) => _TaskItem(task: task)),

          if (tasks.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text("All caught up! 🎉",
                  style: TextStyle(color: Colors.white70)),
            ),

          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {
              // Add Task
            },
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text('Add Task / Assignment',
                style: TextStyle(color: Colors.white)),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
            ),
          ),
        ],
      ),
      onAddPressed: () {
        // Add Task
      },
    );
  }
}

class _TaskItem extends StatelessWidget {
  final EducationTask task;
  const _TaskItem({required this.task});

  @override
  Widget build(BuildContext context) {
    final isOverdue =
        task.dueDate != null && task.dueDate!.isBefore(DateTime.now());

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        children: [
          // Priority Indicator
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: _getPriorityColor(task.priority),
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
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, color: Colors.white),
                ),
                if (task.dueDate != null)
                  Text(
                    'Due ${DateFormat('MMM d, h:mm a').format(task.dueDate!)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isOverdue ? Colors.redAccent : Colors.white54,
                      fontWeight:
                          isOverdue ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
              ],
            ),
          ),
          if (task.difficultyTag != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white12,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                task.difficultyTag!,
                style: const TextStyle(fontSize: 10, color: Colors.white70),
              ),
            ),
          Checkbox(
            value: task.status == TaskStatus.completed,
            onChanged: (val) {
              // ref.read(educationProvider.notifier).completeTask(task.id);
              // Note: Cannot assume ref here easily without Consumer wrapper on item,
              // but for now keeping it stateless for simplicity.
            },
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            activeColor: Colors.green,
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(CoursePriority priority) {
    switch (priority) {
      case CoursePriority.high:
        return Colors.red;
      case CoursePriority.medium:
        return Colors.orange;
      case CoursePriority.low:
        return Colors.blue;
    }
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;

  const _FilterChip({required this.label, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Chip(
        label: Text(label),
        backgroundColor: isSelected
            ? Colors.orangeAccent.withValues(alpha: 0.2)
            : Colors.white12,
        labelStyle: TextStyle(
          color: isSelected ? Colors.orangeAccent : Colors.white70,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        side: BorderSide.none,
      ),
    );
  }
}

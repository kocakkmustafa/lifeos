import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/providers/education_provider.dart';
import 'package:lifeos/features/education/models/education_models.dart';
import 'package:lifeos/features/education/widgets/common/expandable_dashboard_widget.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';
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
      color: GlassTheme.warning,
      collapsedChild: Column(
        children: upcoming.isEmpty
            ? [
                const Text("No upcoming deadlines.",
                    style: TextStyle(color: GlassTheme.textSecondary))
              ]
            : upcoming.map((task) => _TaskItem(task: task)).toList(),
      ),
      expandedChild: Column(
        children: [
          // Filter Row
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
              child: Text("All caught up!",
                  style: TextStyle(color: GlassTheme.textSecondary)),
            ),

          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {
              // Add Task
            },
            icon: const Icon(Icons.add, color: GlassTheme.textPrimary),
            label: const Text('Add Task / Assignment',
                style: TextStyle(color: GlassTheme.textPrimary)),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              side: const BorderSide(color: GlassTheme.cardBorder),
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
      decoration: GlassTheme.cardDecoration(radius: 12),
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
                      fontWeight: FontWeight.w600,
                      color: GlassTheme.textPrimary),
                ),
                if (task.dueDate != null)
                  Text(
                    'Due ${DateFormat('MMM d, h:mm a').format(task.dueDate!)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isOverdue
                          ? GlassTheme.error
                          : GlassTheme.textTertiary,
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
                color: GlassTheme.cardGlass,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                task.difficultyTag!,
                style: const TextStyle(
                    fontSize: 10, color: GlassTheme.textSecondary),
              ),
            ),
          Checkbox(
            value: task.status == TaskStatus.completed,
            onChanged: (val) {
              // ref.read(educationProvider.notifier).completeTask(task.id);
            },
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            activeColor: GlassTheme.success,
          ),
        ],
      ),
    );
  }

  Color _getPriorityColor(CoursePriority priority) {
    switch (priority) {
      case CoursePriority.high:
        return GlassTheme.error;
      case CoursePriority.medium:
        return GlassTheme.warning;
      case CoursePriority.low:
        return GlassTheme.educationColor;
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
            ? GlassTheme.educationColor.withValues(alpha: 0.2)
            : GlassTheme.cardGlass,
        labelStyle: TextStyle(
          color: isSelected
              ? GlassTheme.educationColor
              : GlassTheme.textSecondary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        side: BorderSide.none,
      ),
    );
  }
}

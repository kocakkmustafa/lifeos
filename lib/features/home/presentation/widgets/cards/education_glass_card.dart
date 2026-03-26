import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/features/home/domain/models/strategic_models.dart';
import 'package:lifeos/features/home/presentation/widgets/strategic_grid_card.dart';

class EducationGlassCard extends StatelessWidget {
  final EducationModuleData data;

  const EducationGlassCard({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return StrategicGridCard(
      title: 'Education',
      icon: Icons.school,
      primaryKpi: '',
      kpiLabel: '',
      secondaryStats: const [],
      miniChart: _buildCollapsedContent(),
      expandedContent: _buildExpandedContent(),
      onNavigate: () => context.go('/education'),
    );
  }

  // ─────────────────────────── COLLAPSED ───────────────────────────────────────

  Widget _buildCollapsedContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Weekly Study Hours (primary KPI)
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              data.weeklyHours.toStringAsFixed(1),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w300,
                height: 1.0,
              ),
            ),
            const SizedBox(width: 4),
            const Padding(
              padding: EdgeInsets.only(bottom: 2),
              child: Text('hrs this week',
                  style: TextStyle(color: Colors.white38, fontSize: 11)),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // Top 3 Priority Tasks
        ...data.topTasks.take(3).map((task) => _buildTaskRow(task)),
      ],
    );
  }

  Widget _buildTaskRow(EducationTask task) {
    final progressColor = task.isCompleted
        ? Colors.greenAccent
        : (task.progress >= 0.5 ? Colors.orangeAccent : Colors.white38);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Status icon
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              task.isCompleted
                  ? Icons.check_circle
                  : Icons.radio_button_unchecked,
              color: task.isCompleted ? Colors.greenAccent : Colors.white24,
              size: 16,
            ),
          ),
          const SizedBox(width: 8),
          // Task details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    color: task.isCompleted ? Colors.white38 : Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    decoration:
                        task.isCompleted ? TextDecoration.lineThrough : null,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  'Next: ${task.nextStep}',
                  style: const TextStyle(color: Colors.white30, fontSize: 10),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          // Progress chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: progressColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                  color: progressColor.withValues(alpha: 0.3), width: 0.5),
            ),
            child: Text(
              '${(task.progress * 100).toStringAsFixed(0)}%',
              style: TextStyle(
                  color: progressColor,
                  fontSize: 10,
                  fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────── EXPANDED ────────────────────────────────────────

  Widget _buildExpandedContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 1. Monthly Task Completion Overview
        const Text('Monthly Completion',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13)),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              '${data.monthlyCompleted}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w300),
            ),
            Text(
              ' / ${data.monthlyTotal}',
              style: const TextStyle(color: Colors.white30, fontSize: 14),
            ),
            const SizedBox(width: 4),
            const Text('tasks completed',
                style: TextStyle(color: Colors.white30, fontSize: 11)),
          ],
        ),
        const SizedBox(height: 8),
        // Progress bar
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: data.monthlyTotal > 0
                ? data.monthlyCompleted / data.monthlyTotal
                : 0,
            backgroundColor: Colors.white.withValues(alpha: 0.05),
            valueColor: const AlwaysStoppedAnimation(Colors.orangeAccent),
            minHeight: 6,
          ),
        ),

        const SizedBox(height: 20),

        // 2. Weekly Schedule
        const Text('This Week\u2019s Schedule',
            style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13)),
        const SizedBox(height: 8),
        ...data.weeklySchedule.map((entry) => _buildScheduleRow(entry)),
      ],
    );
  }

  Widget _buildScheduleRow(ScheduleEntry entry) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 32,
            child: Text(
              entry.day,
              style: const TextStyle(
                  color: Colors.orangeAccent,
                  fontSize: 11,
                  fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(
            width: 44,
            child: Text(
              entry.time,
              style: const TextStyle(color: Colors.white38, fontSize: 11),
            ),
          ),
          Expanded(
            child: Text(
              entry.courseName,
              style: const TextStyle(color: Colors.white70, fontSize: 11),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

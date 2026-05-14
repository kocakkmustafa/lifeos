import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/features/education/domain/entities/education_task_entity.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';
import 'package:lifeos/features/education/presentation/screens/task_detail_screen.dart';
import 'package:lifeos/features/education/presentation/sheets/add_task_sheet.dart';

class TasksAssignmentsCard extends ConsumerWidget {
  const TasksAssignmentsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(educationMetricsProvider);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Deadline Radar",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                    Text("Next 3 Tasks",
                        style: TextStyle(fontSize: 12, color: Color(0xFF8A887F))),
                  ],
                ),
                TextButton.icon(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      useRootNavigator: true,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const AddTaskSheet(),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text("Task"),
                ),
              ],
            ),
            const SizedBox(height: 12),
            metricsAsync.when(
              loading: () => const Center(
                  child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator())),
              error: (e, s) => Text("Error: $e"),
              data: (metrics) {
                if (metrics.deadlineRadar.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text("No upcoming deadlines. You're clear!",
                        style: TextStyle(color: Color(0xFF8A887F))),
                  );
                }
                return Column(
                  children: metrics.deadlineRadar
                      .map((t) => _TaskRow(task: t))
                      .toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskRow extends StatelessWidget {
  final EducationTaskEntity task;
  const _TaskRow({required this.task});

  @override
  Widget build(BuildContext context) {
    final risk = task.riskLevelComputed;
    Color riskColor;
    switch (risk) {
      case TaskRiskLevel.red:
        riskColor = const Color(0xFFA84A3A);
        break;
      case TaskRiskLevel.yellow:
        riskColor = const Color(0xFFB88A3E);
        break;
      case TaskRiskLevel.green:
        riskColor = const Color(0xFF6B8E5A);
        break;
    }

    final dueStr = task.dueDateTime != null
        ? DateFormat('MMM d, HH:mm').format(task.dueDateTime!)
        : "No date";

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF8A887F)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 4,
              offset: const Offset(0, 2)),
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => TaskDetailScreen(taskId: task.id),
            ),
          );
        },
        borderRadius: BorderRadius.circular(8),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 6,
                decoration: BoxDecoration(
                  color: riskColor,
                  borderRadius:
                      const BorderRadius.horizontal(left: Radius.circular(8)),
                ),
              ),
              Expanded(
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                              child: Text(task.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600))),
                          if (risk == TaskRiskLevel.red)
                            const Text("Risk: 85%",
                                style: TextStyle(
                                    color: Color(0xFFA84A3A),
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.access_time,
                              size: 12, color: Color(0xFF8A887F)),
                          const SizedBox(width: 4),
                          Text(dueStr,
                              style: const TextStyle(
                                  color: Color(0xFF8A887F), fontSize: 12)),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF8A887F),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              task.priority.name.toUpperCase(),
                              style: const TextStyle(
                                  fontSize: 10, color: Color(0xFF5C5A53)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Checkbox(
                value: task.status == EducationTaskStatus.done,
                onChanged: (v) {
                  // Todo: toggle status via provider
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

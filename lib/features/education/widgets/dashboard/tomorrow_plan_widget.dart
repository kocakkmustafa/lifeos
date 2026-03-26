import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/providers/education_provider.dart';
import 'package:lifeos/features/education/models/education_models.dart';

class TomorrowPlanWidget extends ConsumerWidget {
  const TomorrowPlanWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(educationProvider);
    // Logic to get tomorrow's tasks specifically
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final dayAfterTomorrow = DateTime(now.year, now.month, now.day + 2);

    final tomorrowTasks = state.tasks.where((t) {
      if (t.status == TaskStatus.completed || t.status == TaskStatus.archived) {
        return false;
      }
      if (t.dueDate == null) return false;
      return t.dueDate!.isAfter(tomorrow) &&
          t.dueDate!.isBefore(dayAfterTomorrow);
    }).toList();

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D24).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.wb_twilight,
                        color: Colors.indigo, size: 20),
                    const SizedBox(width: 8),
                    const Text(
                      'Tomorrow\'s Plan',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.indigo.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text('AI Suggested',
                          style: TextStyle(
                              color: Colors.indigoAccent,
                              fontSize: 10,
                              fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                if (tomorrowTasks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle_outline, color: Colors.white54),
                        SizedBox(width: 12),
                        Text(
                          "No tasks planned for tomorrow yet.",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  )
                else
                  ...tomorrowTasks.map((task) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            const Icon(Icons.circle_outlined,
                                size: 16, color: Colors.white54),
                            const SizedBox(width: 8),
                            Expanded(
                                child: Text(task.title,
                                    style:
                                        const TextStyle(color: Colors.white))),
                          ],
                        ),
                      )),

                const SizedBox(height: 16),

                // AI Suggestion
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.indigo.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border:
                        Border.all(color: Colors.indigo.withValues(alpha: 0.3)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.auto_awesome,
                          color: Colors.indigo, size: 20),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "AI Study Tip",
                              style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.indigoAccent,
                                  fontSize: 12),
                            ),
                            SizedBox(height: 4),
                            Text(
                              "You've been consistent with Flutter! Consider scheduling 30 mins for 'State Management' tomorrow to keep the streak.",
                              style: TextStyle(
                                  color: Colors.white70, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      // Plan Tomorrow
                    },
                    icon: const Icon(Icons.edit_outlined, size: 16),
                    label: const Text('Plan Tomorrow'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.1),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      side: BorderSide(
                          color: Colors.white.withValues(alpha: 0.2)),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

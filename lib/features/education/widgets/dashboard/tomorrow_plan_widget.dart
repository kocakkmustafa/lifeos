import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/education_provider.dart';
import '../../models/education_models.dart';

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
       if (t.status == TaskStatus.completed || t.status == TaskStatus.archived) return false;
       if (t.dueDate == null) return false;
       return t.dueDate!.isAfter(tomorrow) && t.dueDate!.isBefore(dayAfterTomorrow);
    }).toList();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.wb_twilight, color: Colors.indigo, size: 20),
              const SizedBox(width: 8),
              const Text(
                'Tomorrow\'s Plan',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text('AI Suggested', style: TextStyle(color: Colors.indigo, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (tomorrowTasks.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Icon(Icons.check_circle_outline, color: Colors.grey.shade400),
                  const SizedBox(width: 12),
                  Text(
                    "No tasks planned for tomorrow yet.",
                    style: TextStyle(color: Colors.grey.shade500),
                  ),
                ],
              ),
            )
          else
            ...tomorrowTasks.map((task) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  const Icon(Icons.circle_outlined, size: 16, color: Colors.grey),
                  const SizedBox(width: 8),
                  Expanded(child: Text(task.title)),
                ],
              ),
            )),

          const SizedBox(height: 16),
          
          // AI Suggestion
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.indigo.shade100),
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, color: Colors.indigo, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "AI Study Tip",
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo, fontSize: 12),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "You've been consistent with Flutter! Consider scheduling 30 mins for 'State Management' tomorrow to keep the streak.",
                        style: TextStyle(color: Colors.indigo.shade900, fontSize: 13),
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
                backgroundColor: Colors.white,
                foregroundColor: Colors.indigo,
                elevation: 0,
                side: BorderSide(color: Colors.indigo.shade100),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

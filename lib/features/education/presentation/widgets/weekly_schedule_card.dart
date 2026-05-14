import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/education_providers.dart';
import 'package:lifeos/features/education/domain/entities/routine_template.dart';
import 'package:lifeos/features/education/presentation/screens/routine_template_editor_screen.dart';

// Provider for active routine template
final activeRoutineTemplateProvider =
    FutureProvider<WeeklyRoutineTemplate?>((ref) async {
  final repo = ref.watch(routineTemplateRepositoryProvider);
  return repo.getActiveTemplate();
});

class WeeklyScheduleCard extends ConsumerWidget {
  const WeeklyScheduleCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templateAsync = ref.watch(activeRoutineTemplateProvider);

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
                const Row(
                  children: [
                    Icon(Icons.calendar_view_week, color: Color(0xFF5A6B8E)),
                    SizedBox(width: 8),
                    Text("Weekly Schedule",
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) =>
                                const RoutineTemplateEditorScreen()));
                  },
                  child: const Text("Manage"),
                ),
              ],
            ),
            const SizedBox(height: 12),
            templateAsync.when(
              loading: () => const Center(
                  child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator())),
              error: (e, s) => Text("Error: $e"),
              data: (template) {
                if (template == null) {
                  return _buildEmptyState();
                }
                return _buildTodaySchedule(template);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF8A887F),
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: const Color(0xFF8A887F), style: BorderStyle.solid),
      ),
      child: const Column(
        children: [
          Icon(Icons.edit_calendar, color: Color(0xFF8A887F), size: 32),
          SizedBox(height: 8),
          Text("No routine template set.",
              style: TextStyle(fontWeight: FontWeight.w600)),
          Text("Create a weekly schedule to auto-generate plans.",
              style: TextStyle(fontSize: 12, color: Color(0xFF8A887F))),
        ],
      ),
    );
  }

  Widget _buildTodaySchedule(WeeklyRoutineTemplate template) {
    // Show blocks for Today (or just a summary of the week?)
    // "Weekly Schedule" implies standard week view.
    // Dashboard usually shows "Today's Routine" or a mini week view.
    // Let's show "Today's Blocks" + "Week at a glance" dots?
    // User asked for "Weekly Schedule Card".
    // "Show tomorrow's blocks + small week overview (compact)" per requirements.

    final now = DateTime.now();
    final todayWeekday = now.weekday;
    final todayBlocks = template.blocksForDay(todayWeekday);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (todayBlocks.isEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 12.0),
            child: Text("No routine blocks for today.",
                style:
                    TextStyle(color: Color(0xFF8A887F), fontStyle: FontStyle.italic)),
          )
        else
          ...todayBlocks.map((b) => ListTile(
                visualDensity: VisualDensity.compact,
                leading: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5A6B8E),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(b.startTime,
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF5A6B8E))),
                ),
                title: Text(b.title, style: const TextStyle(fontSize: 14)),
                subtitle: Text(b.blockType.toString().split('.').last,
                    style: const TextStyle(fontSize: 10)),
                trailing: const Icon(Icons.arrow_forward_ios,
                    size: 12, color: Color(0xFF8A887F)),
              )),

        const Divider(),
        // Mini Week Dots
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(7, (index) {
            final day = index + 1;
            final hasBlocks = template.blocksForDay(day).isNotEmpty;
            final isToday = day == todayWeekday;
            final dayName = ['M', 'T', 'W', 'T', 'F', 'S', 'S'][index];

            return Column(
              children: [
                Text(dayName,
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight:
                            isToday ? FontWeight.bold : FontWeight.normal,
                        color: isToday ? const Color(0xFF5A6B8E) : const Color(0xFF8A887F))),
                const SizedBox(height: 4),
                CircleAvatar(
                  radius: 4,
                  backgroundColor: hasBlocks
                      ? (isToday ? const Color(0xFF5A6B8E) : const Color(0xFF5A6B8E))
                      : const Color(0xFF8A887F),
                )
              ],
            );
          }),
        ),
      ],
    );
  }
}

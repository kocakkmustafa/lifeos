import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/features/education/providers/education_provider.dart';
import 'package:lifeos/features/education/models/education_models.dart';
import 'package:lifeos/features/education/widgets/common/expandable_dashboard_widget.dart';

class WeeklyScheduleWidget extends ConsumerWidget {
  const WeeklyScheduleWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(educationProvider);
    final schedule = state.schedule;

    // Filter for today
    final todayWeekday = DateTime.now().weekday;
    final todaysClasses = schedule
        .where((item) => item.dayOfWeek == todayWeekday)
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    return ExpandableDashboardWidget(
      title: 'Weekly Schedule',
      icon: Icons.calendar_month,
      color: Colors.purpleAccent,
      collapsedChild: todaysClasses.isEmpty
          ? const Text("No classes scheduled for today.",
              style: TextStyle(color: Colors.white70))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Today's Classes",
                    style: TextStyle(color: Colors.white54, fontSize: 12)),
                const SizedBox(height: 8),
                ...todaysClasses
                    .map((item) => _ScheduleItem(item: item, isCompact: true)),
              ],
            ),
      expandedChild: Column(
        children: [
          // Weekly Calendar View (Mock)
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white12),
            ),
            child: const Center(
                child: Text("Full Weekly Timetable Grid Placeholder",
                    style: TextStyle(color: Colors.white54))),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.edit_calendar, color: Colors.white),
            label: const Text('Manage Schedule',
                style: TextStyle(color: Colors.white)),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScheduleItem extends StatelessWidget {
  final PlannedScheduleItem item;
  final bool isCompact;

  const _ScheduleItem({required this.item, required this.isCompact});

  @override
  Widget build(BuildContext context) {
    // Need to resolve course title from ID ideally, but for now using ID or mock
    // In a real app, we'd look up the course in the provider using courseId
    final timeFormat = DateFormat('HH:mm');

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.purple.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.purple.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Text(
            '${timeFormat.format(item.startTime)} - ${timeFormat.format(item.endTime)}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.purpleAccent,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              'Course ID: ${item.courseId.substring(0, 4)}...', // Placeholder
              style: const TextStyle(
                  fontWeight: FontWeight.w500, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}

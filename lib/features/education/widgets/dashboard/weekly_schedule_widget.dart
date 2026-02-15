import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../providers/education_provider.dart';
import '../../models/education_models.dart';
import '../common/expandable_dashboard_widget.dart';

class WeeklyScheduleWidget extends ConsumerWidget {
  const WeeklyScheduleWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(educationProvider);
    final schedule = state.schedule;
    
    // Filter for today
    final todayWeekday = DateTime.now().weekday;
    final todaysClasses = schedule.where((item) => item.dayOfWeek == todayWeekday).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));

    return ExpandableDashboardWidget(
      title: 'Weekly Schedule',
      icon: Icons.calendar_month,
      color: Colors.purpleAccent,
      collapsedChild: todaysClasses.isEmpty
          ? const Text("No classes scheduled for today.")
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Today's Classes", style: TextStyle(color: Colors.grey, fontSize: 12)),
                const SizedBox(height: 8),
                ...todaysClasses.map((item) => _ScheduleItem(item: item, isCompact: true)),
              ],
            ),
      expandedChild: Column(
        children: [
          // Weekly Calendar View (Mock)
          Container(
            height: 200,
            color: Colors.grey.shade50,
            child: const Center(child: Text("Full Weekly Timetable Grid Placeholder")),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.edit_calendar),
            label: const Text('Manage Schedule'),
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
        color: Colors.purple.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.purple.shade100),
      ),
      child: Row(
        children: [
          Text(
            '${timeFormat.format(item.startTime)} - ${timeFormat.format(item.endTime)}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.purple.shade900,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              'Course ID: ${item.courseId.substring(0, 4)}...', // Placeholder
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

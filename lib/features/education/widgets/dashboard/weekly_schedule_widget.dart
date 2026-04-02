import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/features/education/providers/education_provider.dart';
import 'package:lifeos/features/education/models/education_models.dart';
import 'package:lifeos/features/education/widgets/common/expandable_dashboard_widget.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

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
      color: GlassTheme.lifeColor,
      collapsedChild: todaysClasses.isEmpty
          ? const Text("No classes scheduled for today.",
              style: TextStyle(color: GlassTheme.textSecondary))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Today's Classes",
                    style: TextStyle(
                        color: GlassTheme.textTertiary, fontSize: 12)),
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
            decoration: GlassTheme.cardDecoration(radius: 12),
            child: const Center(
                child: Text("Full Weekly Timetable Grid Placeholder",
                    style: TextStyle(color: GlassTheme.textTertiary))),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.edit_calendar,
                color: GlassTheme.textPrimary),
            label: const Text('Manage Schedule',
                style: TextStyle(color: GlassTheme.textPrimary)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: GlassTheme.cardBorder),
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
    final timeFormat = DateFormat('HH:mm');

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: GlassTheme.educationColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: GlassTheme.educationColor.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Text(
            '${timeFormat.format(item.startTime)} - ${timeFormat.format(item.endTime)}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: GlassTheme.educationColor,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              'Course ID: ${item.courseId.substring(0, 4)}...',
              style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: GlassTheme.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

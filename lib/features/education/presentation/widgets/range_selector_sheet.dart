import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';

class RangeSelectorSheet extends ConsumerWidget {
  const RangeSelectorSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rangeState = ref.watch(educationRangeProvider);
    final notifier = ref.read(educationRangeProvider.notifier);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            "Select Range",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SegmentedButton<TimeRangeType>(
            segments: const [
              ButtonSegment(
                value: TimeRangeType.week,
                label: Text("Week"),
                icon: Icon(Icons.calendar_view_week),
              ),
              ButtonSegment(
                value: TimeRangeType.month,
                label: Text("Month"),
                icon: Icon(Icons.calendar_view_month),
              ),
              ButtonSegment(
                value: TimeRangeType.year,
                label: Text("Year"),
                icon: Icon(Icons.calendar_today),
              ),
            ],
            selected: {rangeState.type},
            onSelectionChanged: (Set<TimeRangeType> newSelection) {
              notifier.setRangeType(newSelection.first);
            },
          ),
          const SizedBox(height: 24),
          _buildDatePicker(context, rangeState, notifier),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildDatePicker(
    BuildContext context,
    PlatformDateRange state,
    EducationRangeNotifier notifier,
  ) {

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: () => notifier.previous(),
          icon: const Icon(Icons.chevron_left),
          tooltip: 'Önceki',
        ),
        GestureDetector(
          onTap: () async {
            final picked = await showDatePicker(
              context: context,
              initialDate: state.anchor,
              firstDate: DateTime(2020),
              lastDate: DateTime(2030),
            );
            if (picked != null) {
              notifier.setAnchor(picked);
            }
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_month, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  _rangeLabel(state),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
        IconButton(
          onPressed: () => notifier.next(),
          icon: const Icon(Icons.chevron_right),
          tooltip: 'Sonraki',
        ),
      ],
    );
  }

  String _rangeLabel(PlatformDateRange state) {
    final start = state.start;
    final end = state.end;
    if (state.type == TimeRangeType.week) {
      // "Feb 10 - Feb 16"
      return "${DateFormat('MMM d').format(start)} - ${DateFormat('MMM d').format(end)}";
    } else if (state.type == TimeRangeType.month) {
      // "February 2025"
      return DateFormat('MMMM yyyy').format(start);
    } else {
      // "2025"
      return DateFormat('yyyy').format(start);
    }
  }
}

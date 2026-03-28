// ignore_for_file: dead_code
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';
import 'package:lifeos/features/education/presentation/sheets/add_edit_tracker_sheet.dart';
import 'package:lifeos/features/education/presentation/screens/tracker_detail_screen.dart';

class TrackersListCard extends ConsumerWidget {
  const TrackersListCard({super.key});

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
                const Text(
                  "Trackers",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      useRootNavigator: true,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (_) => const AddEditTrackerSheet(),
                    );
                  },
                  icon: const Icon(Icons.add),
                  label: const Text("Add"),
                ),
              ],
            ),
            const SizedBox(height: 8),
            metricsAsync.when(
              loading: () => const Center(
                  child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator())),
              error: (e, s) => Text("Failed to load trackers: $e"),
              data: (metrics) {
                if (metrics.trackersWithStats.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text("No active trackers. Add one to get started!"),
                  );
                }
                return Column(
                  children: metrics.trackersWithStats
                      .map((t) => _TrackerRow(tracker: t))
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

class _TrackerRow extends StatelessWidget {
  final EducationTracker tracker;
  const _TrackerRow({required this.tracker});

  @override
  Widget build(BuildContext context) {
    // Determine which stats to show based on what's populated.
    // Assuming keys: progressWeeklyMinutes, completionRateWeekly for now as generic containers
    // set by AnalyticsService based on Range.

    // NOTE: analytics service sets *weekly* fields for Week range, *monthly* for Month.
    // We should check which fields are non-zero or just check generic concept.
    // Actually, AnalyticsService populated specific fields.
    // Let's check which one to read.
    // Simpler: AnalyticsService should ideally populate a transient view model.
    // But since we modified the Entity, let's just use "completionRateWeekly" as the primary display
    // if we are in Week mode?
    // Actually, the UI doesn't know the mode here easily without watching range.
    // Let's just assume Entity has a helper or we check all 3.
    // For now, I'll display 'completionRateWeekly' as a fallback or assume
    // the Service put the correct value into 'completionRateWeekly' even if it's month/year?
    // The service code:
    // if week -> fill weekly.
    // if month -> fill monthly.

    double completion = tracker.completionRateWeekly;
    int behind = tracker.behindByMinutes; // this was set in all cases

    if (tracker.completionRateMonthly > 0 ||
        tracker.completionRateWeekly == 0) {
      // Heuristic: take max? No.
      // Check if monthly is set?
      if (tracker.completionRateMonthly > 0) {
        completion = tracker.completionRateMonthly;
      }
      if (tracker.completionRateYearly > 0) {
        completion = tracker.completionRateYearly;
      }
    }

    final isBehind = behind > 15; // buffer
    final isAhead = completion > 1.0; // ahead if over 100% of target

    return InkWell(
      onTap: () {
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => TrackerDetailScreen(trackerId: tracker.id)));
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            _buildIcon(tracker.type),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(tracker.title,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text("${(completion * 100).toInt()}%"),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: completion.clamp(0.0, 1.0),
                    backgroundColor: Colors.grey.shade200,
                    color: _colorForTag(tracker.colorTag),
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(3),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (isBehind)
                        Text("Behind ${behind}m",
                            style: const TextStyle(
                                color: Colors.red, fontSize: 11))
                      else if (isAhead)
                        const Text("Ahead",
                            style: TextStyle(color: Colors.green, fontSize: 11))
                      else
                        const Text("On Track",
                            style: TextStyle(color: Colors.grey, fontSize: 11)),

                      const Spacer(),
                      // Health Score Badge (Premium)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.amber.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text("Health: ${tracker.healthScore}",
                            style: const TextStyle(
                                fontSize: 10, color: Colors.deepOrange)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildIcon(EducationTrackerType type) {
    IconData icon;
    switch (type) {
      case EducationTrackerType.university_course:
        icon = Icons.school;
        break;
      case EducationTrackerType.online_course:
        icon = Icons.computer;
        break;
      case EducationTrackerType.exam_prep:
        icon = Icons.assignment_late;
        break;
      case EducationTrackerType.reading:
        icon = Icons.menu_book;
        break;
      case EducationTrackerType.project_learning:
        icon = Icons.build;
        break;
    }
    return CircleAvatar(
      backgroundColor: Colors.indigo.shade50,
      child: Icon(icon, color: Colors.indigo, size: 20),
    );
  }

  Color _colorForTag(TrackerColorTag? tag) {
    switch (tag) {
      case TrackerColorTag.blue:
        return Colors.blue;
      case TrackerColorTag.green:
        return Colors.green;
      case TrackerColorTag.orange:
        return Colors.orange;
      case TrackerColorTag.purple:
        return Colors.purple;
      case TrackerColorTag.red:
        return Colors.red;
      case TrackerColorTag.teal:
        return Colors.teal;
      default:
        return Colors.indigo;
    }
  }
}

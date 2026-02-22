import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/services/analytics_service.dart';
import '../providers/education_providers.dart';
import '../sheets/add_task_sheet.dart';
import 'range_selector_sheet.dart';

class HeroSummaryCard extends ConsumerWidget {
  const HeroSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // We compute metrics on the fly or watch a provider that computes them.
    // Ideally we have a FutureProvider for metrics to handle loading state.
    // Let's create a quick future provider using the service.
    
    final metricsAsync = ref.watch(educationMetricsProvider);
    final range = ref.watch(educationRangeProvider);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: Colors.indigo.shade900, // Dark premium look
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: metricsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator(color: Colors.white)),
          error: (err, _) => Text("Error: $err", style: const TextStyle(color: Colors.white)),
          data: (metrics) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       Text(
                         metrics.totalHoursFormatted,
                         style: const TextStyle(
                           fontSize: 32, 
                           fontWeight: FontWeight.bold, 
                           color: Colors.white
                         ),
                       ),
                       Text(
                         _subtitle(range.type), 
                         style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
                       ),
                     ],
                   ),
                   _buildRangeSelectorButton(context),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildMetricPill(
                    "${(metrics.goalCompletionRate * 100).toInt()}% Goal", 
                    Icons.flag,
                    Colors.blueAccent,
                  ),
                  _buildMetricPill(
                    "${metrics.tasksCompletedInRange}/${metrics.tasksDueInRange} Tasks", 
                    Icons.check_circle_outline, 
                    Colors.greenAccent,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                   Icon(Icons.trending_up, color: _momentumColor(metrics.momentumLabel), size: 16),
                   const SizedBox(width: 4),
                   Text(
                     metrics.momentumLabel, 
                     style: TextStyle(color: _momentumColor(metrics.momentumLabel), fontWeight: FontWeight.bold),
                   ),
                   const Spacer(),
                   ElevatedButton.icon(
                     onPressed: () {
                       showModalBottomSheet(
                         context: context,
                         useRootNavigator: true,
                         builder: (_) => const AddTaskSheet(),
                         isScrollControlled: true,
                         backgroundColor: Colors.transparent,
                       );
                     },
                     icon: const Icon(Icons.edit_calendar, size: 16),
                     label: const Text("Plan"),
                     style: ElevatedButton.styleFrom(
                       backgroundColor: Colors.white,
                       foregroundColor: Colors.indigo.shade900,
                       textStyle: const TextStyle(fontWeight: FontWeight.bold),
                       visualDensity: VisualDensity.compact,
                     ),
                   ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Color _momentumColor(String label) {
    if (label == "On Track") return Colors.greenAccent;
    if (label == "Steady") return Colors.amberAccent;
    return Colors.redAccent;
  }

  String _subtitle(TimeRangeType type) {
    switch (type) {
      case TimeRangeType.week: return "This Week";
      case TimeRangeType.month: return "This Month";
      case TimeRangeType.year: return "This Year";
    }
  }

  Widget _buildRangeSelectorButton(BuildContext context) {
    return IconButton(
      onPressed: () {
        showModalBottomSheet(
          context: context, 
          useRootNavigator: true,
          builder: (_) => const RangeSelectorSheet(),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
        );
      }, 
      icon: const Icon(Icons.calendar_today, color: Colors.white),
      tooltip: "Change Range",
    );
  }

  Widget _buildMetricPill(String text, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

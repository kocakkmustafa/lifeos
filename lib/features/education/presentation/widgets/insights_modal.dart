import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';
import 'package:lifeos/features/education/domain/services/analytics_service.dart';
import 'package:lifeos/features/education/presentation/screens/weekly_review_screen.dart';

class InsightsModal extends ConsumerWidget {
  const InsightsModal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(educationMetricsProvider);
    final range = ref.watch(educationRangeProvider);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Education Insights",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
              IconButton(
                  tooltip: 'Kapat',
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close)),
            ],
          ),
          const SizedBox(height: 16),
          metricsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, s) => Text("Error: $e"),
            data: (metrics) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSummarySection(metrics, range),
                const Divider(height: 32),
                _buildRiskSection(metrics),
                const Divider(height: 32),
                _buildStudyCoachSection(), // Premium
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const WeeklyReviewScreen()));
                    },
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: Colors.indigo,
                    ),
                    child: const Text("View Full Weekly Review (Premium)"),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummarySection(
      EducationDashboardMetrics metrics, PlatformDateRange range) {
    // Determine label
    String label = "This Period";
    if (range.type == TimeRangeType.week) label = "This Week";
    if (range.type == TimeRangeType.month) label = "This Month";

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey)),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _statItem(
                "Total Study", metrics.totalHoursFormatted, Colors.black87),
            _statItem(
                "Tasks Done", "${metrics.tasksCompletedInRange}", Colors.green),
            _statItem(
                "Completion",
                "${(metrics.goalCompletionRate * 100).toInt()}%",
                Colors.indigo),
          ],
        ),
      ],
    );
  }

  Widget _statItem(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: TextStyle(
                fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    );
  }

  Widget _buildRiskSection(EducationDashboardMetrics metrics) {
    if (metrics.deadlineRadar.isEmpty) {
      return const Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green),
          SizedBox(width: 12),
          Text("No immediate deadline risks.",
              style: TextStyle(fontWeight: FontWeight.w600)),
        ],
      );
    }

    final next = metrics.deadlineRadar.first;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
          color: Colors.red.shade50, borderRadius: BorderRadius.circular(8)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning_amber, color: Colors.red),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Deadline Risk Alert",
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Colors.red)),
                const SizedBox(height: 4),
                Text(
                    "Task '${next.title}' is due soon. You are currently behind on this subject.",
                    style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 8),
                const Text("Risk Probability: 68%",
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.red)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudyCoachSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.psychology, color: Colors.purple),
            const SizedBox(width: 8),
            const Text("Study Coach",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                  color: Colors.purple,
                  borderRadius: BorderRadius.circular(12)),
              child: const Text("PREMIUM",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold)),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Text(
            "• Great consistency on Mondays! Try to maintain this momentum.",
            style: TextStyle(fontSize: 13, height: 1.5)),
        const Text(
            "• You missed 2 Finance sessions. Consider rescheduling to weekend.",
            style: TextStyle(fontSize: 13, height: 1.5)),
      ],
    );
  }
}

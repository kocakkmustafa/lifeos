import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/providers/education_dashboard_providers.dart';
import '../../domain/services/deep_work_service.dart';
import '../../domain/services/learning_roi_service.dart';

class OptimizationDashboard extends ConsumerWidget {
  const OptimizationDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roiAsync = ref.watch(learningROIProvider);
    final deepWorkAsync = ref.watch(deepWorkMetricsProvider);

    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _buildDeepWorkCard(deepWorkAsync)),
            const SizedBox(width: 12),
            Expanded(child: _buildROICard(roiAsync)),
          ],
        ),
      ],
    );
  }

  Widget _buildDeepWorkCard(AsyncValue<DeepWorkMetrics> asyncValue) {
    return Container(
      height: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A35),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: asyncValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => const Center(child: Icon(Icons.error, color: Colors.red)),
        data: (metrics) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.psychology, color: Colors.purpleAccent, size: 18),
                  SizedBox(width: 8),
                  Text("Deep Work", style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
                ],
              ),
              const Spacer(),
              Text(
                "${(metrics.deepWorkPercentage * 100).toStringAsFixed(0)}%",
                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900),
              ),
              Text(
                "${(metrics.totalDeepWorkMinutes / 60).toStringAsFixed(1)} hrs high focus",
                style: const TextStyle(color: Colors.grey, fontSize: 11),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildROICard(AsyncValue<List<LearningROI>> asyncValue) {
    return Container(
      height: 140,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A35),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: asyncValue.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => const Center(child: Icon(Icons.error, color: Colors.red)),
        data: (list) {
          final top = list.isNotEmpty ? list.first : null;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.trending_up, color: Colors.greenAccent, size: 18),
                  SizedBox(width: 8),
                  Text("Top ROI", style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold)),
                ],
              ),
              const Spacer(),
              if (top != null) ...[
                Text(
                  top.trackerName,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  "${top.pointsPerHour.toStringAsFixed(1)} pts/hr",
                  style: const TextStyle(color: Colors.greenAccent, fontSize: 12),
                ),
              ] else ...[
                const Text("No data", style: TextStyle(color: Colors.grey)),
              ]
            ],
          );
        },
      ),
    );
  }
}

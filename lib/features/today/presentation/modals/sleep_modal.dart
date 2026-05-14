import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/today/domain/aggregators/daily_aggregator.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_bottom_sheet.dart';

class SleepModal extends ConsumerWidget {
  const SleepModal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dailySummaryProvider);

    return GlassBottomSheet(
      child: summaryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) =>
            Text("Error: $err", style: const TextStyle(color: Color(0xFFA84A3A))),
        data: (summary) {
          final health = summary.health;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              const Text("Sleep Analysis",
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                health.sleepTargetMet
                    ? "Target Met (${health.sleepDuration.effective(0.0)}h)"
                    : "Below Target (${health.sleepDuration.effective(0.0)}h)",
                style: TextStyle(
                    color: health.sleepTargetMet
                        ? const Color(0xFF5A6B8E)
                        : const Color(0xFFC86B3C),
                    fontSize: 13),
              ),
              const SizedBox(height: 24),

              // Duration Input
              const Text("Duration (Hours)",
                  style: TextStyle(
                      color: Color(0xFF5C5A53),
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
              Row(
                children: [
                  Text("${health.sleepDuration.effective(0.0)}",
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  Expanded(
                    child: Slider(
                      value:
                          health.sleepDuration.effective(0.0).clamp(0.0, 12.0),
                      min: 0,
                      max: 12,
                      divisions: 24, // 30 min increments
                      activeColor: const Color(0xFF5A6B8E),
                      onChanged: (val) {
                        ref
                            .read(dailySummaryProvider.notifier)
                            .updateSleep(val, health.sleepQualityScore);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Quality Input
              const Text("Quality Score",
                  style: TextStyle(
                      color: Color(0xFF5C5A53),
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
              Row(
                children: [
                  Text("${health.sleepQualityScore}",
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold)),
                  Expanded(
                    child: Slider(
                      value: health.sleepQualityScore.toDouble(),
                      min: 0,
                      max: 100,
                      activeColor: const Color(0xFF8E6BA0),
                      onChanged: (val) {
                        ref.read(dailySummaryProvider.notifier).updateSleep(
                            health.sleepDuration.effective(0.0), val.toInt());
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Sleep Stages (Mock Visualization)
              const Text("Sleep Stages",
                  style: TextStyle(
                      color: Color(0xFF5C5A53),
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Container(
                height: 20,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: Colors.white10,
                ),
                child: Row(
                  children: [
                    Expanded(
                        flex: 20,
                        child: Container(
                            color: const Color(0xFF5A6B8E)
                                .withValues(alpha: 0.5))), // Deep
                    Expanded(
                        flex: 25,
                        child: Container(
                            color: const Color(0xFF8E6BA0)
                                .withValues(alpha: 0.5))), // REM
                    Expanded(
                        flex: 55,
                        child: Container(
                            color: const Color(0xFF5A6B8E)
                                .withValues(alpha: 0.2))), // Light
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Deep (20%)",
                      style:
                          TextStyle(color: Color(0xFF5A6B8E), fontSize: 11)),
                  Text("REM (25%)",
                      style:
                          TextStyle(color: Color(0xFF8E6BA0), fontSize: 11)),
                  Text("Light (55%)",
                      style: TextStyle(color: Color(0xFF5A6B8E), fontSize: 11)),
                ],
              ),

              const SizedBox(height: 24),
              // AI Insight
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF5A6B8E).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: const Color(0xFF5A6B8E).withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.auto_awesome,
                        color: Color(0xFF5A6B8E), size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        health.sleepDuration.effective(0.0) < 7
                            ? "Increase deep sleep by avoiding screens 60min before bed."
                            : "Optimal sleep duration achieved. Maintain consistency.",
                        style: const TextStyle(
                            color: Color(0xFF5A6B8E), fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Done",
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }
}

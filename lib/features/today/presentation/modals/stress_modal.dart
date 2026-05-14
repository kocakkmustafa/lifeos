import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/today/domain/aggregators/daily_aggregator.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_bottom_sheet.dart';

class StressModal extends ConsumerWidget {
  const StressModal({super.key});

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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Scientific Stress Index",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold)),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getScoreColor(health.stress.score)
                          .withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: _getScoreColor(health.stress.score)),
                    ),
                    child: Text("${health.stress.score}/100",
                        style: TextStyle(
                            color: _getScoreColor(health.stress.score),
                            fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Breakdown based on calculation logic in aggregator
              _buildStressFactor(
                  "Baseline Load", 20, "Constant metabolic load"),
              _buildStressFactor(
                  "Sleep Debt",
                  ((8.0 - health.sleepDuration.effective(0.0)).clamp(0, 8) /
                          8 *
                          40)
                      .toInt(),
                  health.sleepDuration.effective(0.0) < 7
                      ? "High impact from low duration"
                      : "Minimal impact"),
              _buildStressFactor(
                  "Dietary Deficit",
                  health.caloriesConsumed.effective(0) <
                          (health.caloriesGoal * 0.8)
                      ? 20
                      : 0,
                  health.caloriesConsumed.effective(0) <
                          (health.caloriesGoal * 0.8)
                      ? "High deficit increases cortisol"
                      : "Adequate fueling"),
              _buildStressFactor(
                  "Hydration Stress",
                  health.waterIntakeMl.effective(0) < (health.waterGoalMl * 0.5)
                      ? 20
                      : 0,
                  "Dehydration marker"),

              const SizedBox(height: 24),
              const Divider(color: Colors.white10),
              const SizedBox(height: 16),

              const Text("Recovery Recommendations",
                  style: TextStyle(
                      color: Color(0xFF5C5A53),
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              if (health.stress.score > 50)
                _buildRecommendation(Icons.self_improvement, "Mindfulness",
                    "10 min breathing session recommended to lower cortisol.")
              else
                _buildRecommendation(Icons.check_circle, "Optimal State",
                    "Your stress load is balanced. Good for high cognitive work."),

              if (health.waterIntakeMl.effective(0) < health.waterGoalMl)
                _buildRecommendation(Icons.water_drop, "Hydrate",
                    "Drink 500ml water to reduce physiological stress."),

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

  Widget _buildStressFactor(String label, int impact, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold)),
              Text(description,
                  style: const TextStyle(color: Color(0xFF8A887F), fontSize: 11)),
            ],
          ),
          Text("+$impact",
              style: TextStyle(
                  color: impact > 0 ? const Color(0xFFA84A3A) : Colors.white24,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildRecommendation(IconData icon, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF6B8E5A), size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: Color(0xFF6B8E5A),
                        fontWeight: FontWeight.bold,
                        fontSize: 13)),
                Text(desc,
                    style:
                        const TextStyle(color: Color(0xFF5C5A53), fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(int score) {
    if (score < 40) return const Color(0xFF6B8E5A);
    if (score < 70) return const Color(0xFFC86B3C);
    return const Color(0xFFA84A3A);
  }
}

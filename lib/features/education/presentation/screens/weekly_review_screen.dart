import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';

class WeeklyReviewScreen extends ConsumerWidget {
  const WeeklyReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(educationMetricsProvider);

    return Scaffold(
      backgroundColor: Color(0xFF8A887F),
      appBar: AppBar(
        title: const Text("Weekly Review"),
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF1F1E1B),
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              // Export PDF stub
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Exporting Report...")));
            },
            icon: const Icon(Icons.share),
          ),
        ],
      ),
      body: metricsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, s) => Center(child: Text("Error: $e")),
        data: (metrics) {
          // Calculate Mock "Grade"
          final score = (metrics.goalCompletionRate * 100).toInt();
          String grade = 'F';
          Color gradeColor = Color(0xFFA84A3A);
          if (score >= 90) {
            grade = 'A';
            gradeColor = Color(0xFF6B8E5A);
          } else if (score >= 80) {
            grade = 'B';
            gradeColor = Color(0xFF5A6B8E);
          } else if (score >= 70) {
            grade = 'C';
            gradeColor = Color(0xFFC86B3C);
          } else if (score >= 60) {
            grade = 'D';
            gradeColor = Color(0xFFB88A3E);
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Grade Card
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Text("WEEKLY PERFORMANCE",
                            style: TextStyle(
                                letterSpacing: 1.5,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF8A887F))),
                        const SizedBox(height: 16),
                        Container(
                          width: 100,
                          height: 100,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: gradeColor, width: 8),
                          ),
                          child: Text(grade,
                              style: TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: gradeColor)),
                        ),
                        const SizedBox(height: 16),
                        Text("${metrics.totalHoursFormatted} of Study",
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text("You completed $score% of your goals this week.",
                            style: const TextStyle(color: Color(0xFF8A887F))),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Subject Breakdown
                const Text("Subject Breakdown",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                ...metrics.trackersWithStats.map((t) {
                  // Use computed stats
                  final progress = t.progressWeeklyMinutes;
                  final target = t.goal.weeklyTargetMinutes;
                  final ratio = target > 0 ? progress / target : 0.0;

                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(t.title,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                              value: ratio.clamp(0.0, 1.0),
                              minHeight: 6,
                              borderRadius: BorderRadius.circular(3)),
                          const SizedBox(height: 4),
                          Text("${progress}m / ${target}m"),
                        ],
                      ),
                      trailing: ratio >= 1.0
                          ? const Icon(Icons.star, color: Color(0xFFB88A3E))
                          : ratio < 0.5
                              ? const Icon(Icons.warning_amber,
                                  color: Color(0xFFA84A3A))
                              : null,
                    ),
                  );
                }),

                const SizedBox(height: 24),
                // AI Coach / Next Week Focus
                Card(
                  color: Color(0xFF5A6B8E),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.auto_awesome, color: Colors.white),
                            SizedBox(width: 8),
                            Text("Next Week's Focus",
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16)),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          "Based on your performance, you should prioritize 'Math' and 'Physics' to improve your grade. Your consistency on 'History' is excellent!",
                          style: TextStyle(color: Color(0xFF5C5A53), height: 1.5),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () {
                            // Auto-adjust goals stub
                          },
                          style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: Color(0xFF5A6B8E)),
                          child: const Text("Auto-Adjust Goals"),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

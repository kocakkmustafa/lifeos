import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/features/today/domain/aggregators/daily_aggregator.dart';
import 'package:lifeos/features/today/presentation/widgets/glass_bottom_sheet.dart';

class FitnessModal extends ConsumerWidget {
  const FitnessModal({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dailySummaryProvider);

    return GlassBottomSheet(
      child: summaryAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) =>
            Text("Error: $err", style: const TextStyle(color: Colors.red)),
        data: (summary) {
          final health = summary.health;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(health.fitnessProgramName,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                          "${(health.fitnessProgress * 100).toInt()}% Completed",
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 13)),
                    ],
                  ),
                  _buildRing(health.fitnessProgress),
                ],
              ),
              const SizedBox(height: 24),

              // Exercises List
              Expanded(
                // If list is long, allow scroll inside modal constraints
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  itemCount: health.exercises.length,
                  separatorBuilder: (_, __) =>
                      const Divider(color: Colors.white10),
                  itemBuilder: (context, index) {
                    final exercise = health.exercises[index];
                    return CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(exercise.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w500)),
                      subtitle: Text(exercise.setsReps,
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 12)),
                      value: exercise.isCompleted,
                      activeColor: Colors.orangeAccent,
                      checkColor: Colors.black,
                      onChanged: (_) {
                        ref
                            .read(dailySummaryProvider.notifier)
                            .toggleExercise(exercise.name);
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),
              // Cardio Section
              const Text("Cardio Session",
                  style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(health.cardioProgramName,
                      style: const TextStyle(color: Colors.white)),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove, color: Colors.white54),
                        tooltip: '5 dakika azalt',
                        onPressed: () => ref
                            .read(dailySummaryProvider.notifier)
                            .updateCardio((health.cardioDurationMinutes - 5)
                                .clamp(0, 120)),
                      ),
                      Text(
                          "${health.cardioDurationMinutes}m / ${health.cardioTargetMinutes}m",
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                      IconButton(
                        icon: const Icon(Icons.add, color: Colors.greenAccent),
                        tooltip: '5 dakika ekle',
                        onPressed: () => ref
                            .read(dailySummaryProvider.notifier)
                            .updateCardio((health.cardioDurationMinutes + 5)
                                .clamp(0, 120)),
                      ),
                    ],
                  )
                ],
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
              // Safety padding for safe area logic in bottom sheets usually handled by showModalBottomSheet but extra padding doesn't hurt.
              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRing(double progress) {
    return SizedBox(
      height: 48,
      width: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress,
            backgroundColor: Colors.white10,
            color: Colors.orangeAccent,
            strokeWidth: 4,
          ),
          if (progress == 1.0)
            const Icon(Icons.check, color: Colors.orangeAccent, size: 20)
          else
            Text("${(progress * 100).toInt()}",
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

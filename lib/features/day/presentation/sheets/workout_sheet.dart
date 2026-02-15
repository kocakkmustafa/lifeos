import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../application/providers.dart';
import '../../domain/sources.dart';

class WorkoutSheet extends ConsumerWidget {
  final String dayId;
  const WorkoutSheet({super.key, required this.dayId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshotAsync = ref.watch(dayControllerProvider);
    final workoutData = snapshotAsync.value?.health.workout.effective['value'];
    final isCompleted = workoutData != null && (workoutData == true || (workoutData is Map && workoutData['completed'] == true));
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
            const Text("Workout Status", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            GestureDetector(
                onTap: () {
                    final newVal = !isCompleted;
                     ref.read(dayControllerProvider.notifier).logWorkout({'completed': newVal}, source: ValueSource.manual);
                     Navigator.pop(context);
                },
                child: Container(
                    padding: const EdgeInsets.all(32),
                     decoration: BoxDecoration(
                        color: isCompleted ? Colors.orange : Colors.grey.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                        border: Border.all(color: isCompleted ? Colors.orangeAccent : Colors.grey, width: 4),
                    ),
                    child: Icon(
                        isCompleted ? Icons.check : Icons.fitness_center,
                        size: 48,
                        color: Colors.white,
                    ),
                ),
            ),
            const SizedBox(height: 16),
            Text(isCompleted ? "Completed" : "Tap to Complete", style: const TextStyle(color: Colors.white70, fontSize: 16)),
            const SizedBox(height: 24),
        ],
      ),
    );
  }
}

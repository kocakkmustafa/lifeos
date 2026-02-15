import 'package:flutter/material.dart';

import '../../domain/snapshot_models.dart';
import 'glass_container.dart';
import 'metric_tile.dart';
import '../sheets/water_sheet.dart';
import '../sheets/sleep_sheet.dart';
import '../sheets/workout_sheet.dart';
import '../sheets/diet_sheet.dart';
import '../sheets/cardio_sheet.dart';
import '../sheets/stress_sheet.dart';
import '../sheets/meds_sheet.dart';

class HealthCard extends StatelessWidget {
  final HealthSnapshot snapshot;
  final String dayId;

  const HealthCard({super.key, required this.snapshot, required this.dayId});

  @override
  Widget build(BuildContext context) {
    // Extract effective values
    final water = snapshot.water.effective['ml'] ?? 0;
    final sleep = snapshot.sleep.effective['duration'];
    final workoutData = snapshot.workout.effective['value']; // Assuming it stores the map or value
    // If workout stores "completed: true" directly or generic payload
    // Let's assume it stores whatever was in payload.
    // DayController.logWorkout sends {'value': workoutData}. 
    // So snapshot.workout.effective['value'] should be the workoutData Map.

    final calories = snapshot.diet.effective['calories'] ?? 0;
    
    // Format workout status
    String workoutStatus = "Rest";
    if (workoutData != null) {
       if (workoutData is Map && workoutData['completed'] == true) workoutStatus = "Done";
       // Handle simple boolean if needed
    }

    return GlassContainer(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Health",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                // Score or Status
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.withValues(alpha: 0.5)),
                  ),
                  child: const Text(
                    "On Track", // Dynamic later
                    style: TextStyle(color: Colors.green, fontSize: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            
            // Grid of metrics
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                MetricTile(
                  icon: Icons.local_drink,
                  label: "Water",
                  value: "$water ml",
                  color: Colors.blue,
                  onTap: () {
                     showModalBottomSheet(
                         context: context,
                         backgroundColor: Colors.transparent,
                         isScrollControlled: true,
                         builder: (context) => WaterSheet(dayId: dayId),
                     );
                  },
                ),
                MetricTile(
                    icon: Icons.bed,
                    label: "Sleep",
                    value: sleep != null ? "$sleep h" : "--",
                    color: Colors.deepPurple,
                    onTap: () {
                        showModalBottomSheet(
                         context: context,
                         backgroundColor: Colors.transparent,
                         isScrollControlled: true,
                         builder: (context) => SleepSheet(dayId: dayId),
                     );
                    },
                ),
                 MetricTile(
                    icon: Icons.fitness_center,
                    label: "Workout",
                    value: workoutStatus,
                    color: Colors.orange,
                    onTap: () {
                        showModalBottomSheet(
                         context: context,
                         backgroundColor: Colors.transparent,
                         isScrollControlled: true,
                         builder: (context) => WorkoutSheet(dayId: dayId),
                     );
                    },
                ),
                MetricTile(
                    icon: Icons.local_fire_department,
                    label: "Calories",
                    value: "$calories",
                    color: Colors.redAccent,
                    onTap: () {
                        showModalBottomSheet(
                         context: context,
                         backgroundColor: Colors.transparent,
                         isScrollControlled: true,
                         builder: (context) => DietSheet(dayId: dayId),
                     );
                    },
                ),
                MetricTile(
                    icon: Icons.directions_run,
                    label: "Cardio",
                    value: "${snapshot.cardio.effective['duration'] ?? 0}m",
                    color: Colors.pink,
                    onTap: () {
                        showModalBottomSheet(
                         context: context,
                         backgroundColor: Colors.transparent,
                         isScrollControlled: true,
                         builder: (context) => CardioSheet(dayId: dayId),
                     );
                    },
                ),
                MetricTile(
                    icon: Icons.psychology,
                    label: "Stress",
                    value: "${snapshot.stress.effective['score'] ?? 5}",
                    color: Colors.red,
                    onTap: () {
                        showModalBottomSheet(
                         context: context,
                         backgroundColor: Colors.transparent,
                         isScrollControlled: true,
                         builder: (context) => StressSheet(dayId: dayId),
                     );
                    },
                ),

                MetricTile(
                    icon: Icons.medical_services,
                    label: "Meds",
                    value: (snapshot.meds.effective['taken'] == true) ? "Taken" : "Pending",
                    color: Colors.teal,
                    onTap: () {
                        showModalBottomSheet(
                         context: context,
                         backgroundColor: Colors.transparent,
                         isScrollControlled: true,
                         builder: (context) => MedsSheet(dayId: dayId),
                     );
                    },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}



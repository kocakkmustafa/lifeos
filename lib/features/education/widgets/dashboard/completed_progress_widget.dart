import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lifeos/features/education/models/education_models.dart';

class CompletedProgressWidget extends StatelessWidget {
  final EducationDailySnapshot? snapshot;

  const CompletedProgressWidget({super.key, this.snapshot});

  @override
  Widget build(BuildContext context) {
    // This would typically pull from a history provider or list of snapshots
    // For now, using a placeholder or the current snapshot's stats if applicable

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1D24).withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Keep it up!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStat('Total Hours',
                        snapshot?.totalStudyTimeHours.toStringAsFixed(1) ?? "0.0"),
                    _buildStat(
                        'Tasks Done', '${snapshot?.tasksCompleted ?? 0}'),
                    _buildStat('Streak', '5 Days'), // Mock
                  ],
                ),
                const SizedBox(height: 16),
                const Center(
                  child: TextButton(
                    onPressed: null, // Open full history
                    child: Text('View Full History'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.indigoAccent,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }
}

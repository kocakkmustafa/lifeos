import 'package:flutter/material.dart';
import '../../models/education_models.dart';

class CompletedProgressWidget extends StatelessWidget {
  final EducationDailySnapshot? snapshot;

  const CompletedProgressWidget({super.key, this.snapshot});

  @override
  Widget build(BuildContext context) {
    // This would typically pull from a history provider or list of snapshots
    // For now, using a placeholder or the current snapshot's stats if applicable
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Keep it up!',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStat('Total Hours', '${snapshot?.totalStudyTimeHours.toStringAsFixed(1) ?? "0.0"}'),
              _buildStat('Tasks Done', '${snapshot?.tasksCompleted ?? 0}'),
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
            color: Colors.indigo,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}

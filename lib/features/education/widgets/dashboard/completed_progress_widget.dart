import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lifeos/features/education/models/education_models.dart';
import 'package:lifeos/shared/theme/glass_theme.dart';

class CompletedProgressWidget extends StatelessWidget {
  final EducationDailySnapshot? snapshot;

  const CompletedProgressWidget({super.key, this.snapshot});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: GlassTheme.cardDecoration(radius: 20),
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
                    color: GlassTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStat('Total Hours',
                        snapshot?.totalStudyTimeHours.toStringAsFixed(1) ??
                            "0.0"),
                    _buildStat(
                        'Tasks Done', '${snapshot?.tasksCompleted ?? 0}'),
                    _buildStat('Streak', '5 Days'),
                  ],
                ),
                const SizedBox(height: 16),
                Center(
                  child: TextButton(
                    onPressed: null, // Open full history
                    child: const Text('View Full History',
                        style: TextStyle(color: GlassTheme.educationColor)),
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
            color: GlassTheme.educationColor,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: GlassTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}

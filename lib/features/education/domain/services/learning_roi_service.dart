import 'package:lifeos/features/education/domain/entities/education_log.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';

class LearningROI {
  final String trackerId;
  final String trackerName;
  final double pointsPerHour; // The core metric
  final int totalMinutes;
  final int totalPoints;

  LearningROI({
    required this.trackerId,
    required this.trackerName,
    required this.pointsPerHour,
    required this.totalMinutes,
    required this.totalPoints,
  });
}

class LearningROIService {
  /// Calculate ROI for each tracker based on logs.
  /// ROI = (Skill Points / Hours Spent)
  /// Skill Points are derived from the same logic as SkillScoringService (simplified here for now).
  List<LearningROI> calculateROI(
      List<EducationTracker> trackers, List<EducationLog> logs) {
    final roiList = <LearningROI>[];

    for (var tracker in trackers) {
      final trackerLogs = logs.where((l) => l.trackerId == tracker.id).toList();
      if (trackerLogs.isEmpty) continue;

      int totalMinutes = 0;
      double totalPoints = 0;

      for (var log in trackerLogs) {
        totalMinutes += log.minutesStudied;

        // Simplified point logic for ROI calculation
        // Base: 1 point per hour
        // Multipliers: Focus (High=1.5x), Output (High=1.5x)
        double logPoints = (log.minutesStudied / 60.0);

        if (log.focusLevel == 'high') logPoints *= 1.5;
        if (log.focusLevel == 'medium') logPoints *= 1.2;

        // Output multiplier (if output is substantial)
        // assuming we had an output field, for now we don't have deeply structured output data in simple log
        // so we stick to focus.

        totalPoints += logPoints;
      }

      if (totalMinutes > 0) {
        final hours = totalMinutes / 60.0;
        final pointsPerHour = totalPoints / hours;

        roiList.add(LearningROI(
          trackerId: tracker.id,
          trackerName: tracker.title,
          pointsPerHour: pointsPerHour,
          totalMinutes: totalMinutes,
          totalPoints: totalPoints.round(),
        ));
      }
    }

    // Sort by highest ROI
    roiList.sort((a, b) => b.pointsPerHour.compareTo(a.pointsPerHour));
    return roiList;
  }
}

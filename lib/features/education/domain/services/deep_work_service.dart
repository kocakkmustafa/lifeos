import 'package:lifeos/features/education/domain/entities/education_log.dart';

class DeepWorkMetrics {
  final int totalDeepWorkMinutes;
  final double deepWorkPercentage; // Deep / Total
  final int longestStreakMinutes;
  final double averageFocusScore; // 1-10 scale if mapped

  DeepWorkMetrics({
    required this.totalDeepWorkMinutes,
    required this.deepWorkPercentage,
    required this.longestStreakMinutes,
    required this.averageFocusScore,
  });
}

class DeepWorkService {
  DeepWorkMetrics analyze(List<EducationLog> logs) {
    if (logs.isEmpty) {
      return DeepWorkMetrics(
        totalDeepWorkMinutes: 0,
        deepWorkPercentage: 0,
        longestStreakMinutes: 0,
        averageFocusScore: 0,
      );
    }

    int deepMinutes = 0;
    int totalMinutes = 0;
    int maxStreak = 0;

    // Simplistic streak calculation: contiguous logs?
    // For now, let's just count high-focus logs as contributing to "streak"
    // if they are on the same day. (Simplification)

    for (var log in logs) {
      totalMinutes += log.minutesStudied;
      if (log.focusLevel == 'high') {
        deepMinutes += log.minutesStudied;
      }
    }

    return DeepWorkMetrics(
      totalDeepWorkMinutes: deepMinutes,
      deepWorkPercentage: totalMinutes == 0 ? 0 : deepMinutes / totalMinutes,
      longestStreakMinutes:
          maxStreak, // implementation pending improved log timestamps
      averageFocusScore: 0, // pending
    );
  }
}

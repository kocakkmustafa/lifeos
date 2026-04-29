import 'package:lifeos/features/education/domain/entities/skill_metric.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';

class SkillScoringService {
  /// Calculate skill scores based on tracked activity.
  /// This is a simplified version. Real version would use complex weighting.
  static List<SkillMetric> calculateScores({
    required List<EducationTracker> trackers,
    required List<SkillMetric> currentSkills,
  }) {
    // Map existing skills for quick lookup
    final skillMap = {for (var s in currentSkills) s.skillName: s};

    // Default skills if not present
    final defaults = [
      'Technical Depth',
      'Problem Solving',
      'System Thinking',
      'Consistency',
      'Focus Discipline',
    ];

    for (var name in defaults) {
      if (!skillMap.containsKey(name)) {
        skillMap[name] =
            SkillMetric(skillName: name, lastUpdated: DateTime.now());
      }
    }

    // --- Scoring Logic ---

    // 1. Consistency & Focus based on tracker stats
    double consistencyPoints = 0;
    double focusPoints = 0;
    double technicalPoints = 0;

    for (var t in trackers) {
      // Consistency: completion rate
      consistencyPoints += t.completionRateWeekly * 10;

      // Focus: if average session > 45m (mock logic for now, using goal as proxy)
      if (t.goal.minimumDailyMinutesForStreak > 40) {
        focusPoints += 5;
      }

      // Technical: types
      if (t.type == EducationTrackerType.university_course ||
          t.type == EducationTrackerType.project_learning) {
        // simplified: use weeklyMinutesSpent if available, else 0
        technicalPoints += (t.progressWeeklyMinutes / 60) * 2;
      }
    }

    // Update specific skills
    skillMap['Consistency'] =
        _updateSkill(skillMap['Consistency']!, consistencyPoints);
    skillMap['Focus Discipline'] =
        _updateSkill(skillMap['Focus Discipline']!, focusPoints);
    skillMap['Technical Depth'] =
        _updateSkill(skillMap['Technical Depth']!, technicalPoints);

    // Problem Solving: based on hard-difficulty task completions
    double problemSolvingPoints = 0;
    for (var t in trackers) {
      if (t.type == EducationTrackerType.exam_prep ||
          t.type == EducationTrackerType.project_learning) {
        problemSolvingPoints += t.completionRateWeekly * 8;
      }
    }
    skillMap['Problem Solving'] =
        _updateSkill(skillMap['Problem Solving']!, problemSolvingPoints);

    // System Thinking: based on breadth across multiple tracker types
    final uniqueTypes = trackers.map((t) => t.type).toSet();
    double systemThinkingPoints = uniqueTypes.length * 4.0;
    // Bonus for cross-domain consistency
    if (uniqueTypes.length >= 3 && consistencyPoints > 15) {
      systemThinkingPoints += 10;
    }
    skillMap['System Thinking'] =
        _updateSkill(skillMap['System Thinking']!, systemThinkingPoints);

    return skillMap.values.toList();
  }

  static SkillMetric _updateSkill(SkillMetric current, double pointsToAdd) {
    // Cap score at 100
    double newScore = (current.score + pointsToAdd).clamp(0.0, 100.0);

    String direction = 'stable';
    if (newScore > current.score) direction = 'up';
    if (newScore < current.score) direction = 'down';

    return current.copyWith(
      score: newScore,
      trendDirection: direction,
      lastUpdated: DateTime.now(),
    );
  }
}

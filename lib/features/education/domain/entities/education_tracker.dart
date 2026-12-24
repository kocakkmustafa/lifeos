// The values are saved by their name (see education_tracker_model.dart); a
// renamed value would be written under the new name and read back as unknown.
// ignore_for_file: constant_identifier_names
/// Education tracker type (context).
enum EducationTrackerType {
  university_course,
  online_course,
  exam_prep,
  reading,
  project_learning,
}

/// Priority for trackers and tasks.
enum EducationPriority {
  low,
  medium,
  high,
}

/// Simple color tag for UI.
enum TrackerColorTag {
  blue,
  green,
  orange,
  purple,
  red,
  teal,
}

/// Goal configuration for a tracker (weekly/monthly/yearly targets).
class TrackerGoal {
  final int weeklyTargetMinutes;
  final int monthlyTargetMinutes;
  final int yearlyTargetMinutes;
  final DateTime? deadlineDate;
  final int minimumDailyMinutesForStreak;

  const TrackerGoal({
    this.weeklyTargetMinutes = 0,
    this.monthlyTargetMinutes = 0,
    this.yearlyTargetMinutes = 0,
    this.deadlineDate,
    this.minimumDailyMinutesForStreak = 30,
  });

  TrackerGoal copyWith({
    int? weeklyTargetMinutes,
    int? monthlyTargetMinutes,
    int? yearlyTargetMinutes,
    DateTime? deadlineDate,
    int? minimumDailyMinutesForStreak,
  }) {
    return TrackerGoal(
      weeklyTargetMinutes: weeklyTargetMinutes ?? this.weeklyTargetMinutes,
      monthlyTargetMinutes: monthlyTargetMinutes ?? this.monthlyTargetMinutes,
      yearlyTargetMinutes: yearlyTargetMinutes ?? this.yearlyTargetMinutes,
      deadlineDate: deadlineDate ?? this.deadlineDate,
      minimumDailyMinutesForStreak:
          minimumDailyMinutesForStreak ?? this.minimumDailyMinutesForStreak,
    );
  }
}

/// Metadata for a tracker (provider, notes, link, dates).
class TrackerMetadata {
  final String? provider;
  final String? notes;
  final String? link;
  final DateTime startDate;
  final DateTime? endDate;

  const TrackerMetadata({
    this.provider,
    this.notes,
    this.link,
    required this.startDate,
    this.endDate,
  });

  TrackerMetadata copyWith({
    String? provider,
    String? notes,
    String? link,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return TrackerMetadata(
      provider: provider ?? this.provider,
      notes: notes ?? this.notes,
      link: link ?? this.link,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
    );
  }
}

/// Education tracker entity (course / exam / reading / project).
/// Computed fields (progress*, completionRate*, behindByMinutes) are filled by analytics.
class EducationTracker {
  final String id;
  final String title;
  final EducationTrackerType type;
  final bool isActive;
  final EducationPriority priority;
  final TrackerColorTag? colorTag;
  final TrackerGoal goal;
  final String? scheduleTemplateId;
  final TrackerMetadata metadata;
  final DateTime? archivedAt;

  /// Filled by analytics (not stored).
  final int progressWeeklyMinutes;
  final int progressMonthlyMinutes;
  final int progressYearlyMinutes;
  final double completionRateWeekly;
  final double completionRateMonthly;
  final double completionRateYearly;
  final int behindByMinutes;
  final int healthScore; // 0-100

  const EducationTracker({
    required this.id,
    required this.title,
    required this.type,
    this.isActive = true,
    this.priority = EducationPriority.medium,
    this.colorTag,
    required this.goal,
    this.scheduleTemplateId,
    required this.metadata,
    this.archivedAt,
    this.progressWeeklyMinutes = 0,
    this.progressMonthlyMinutes = 0,
    this.progressYearlyMinutes = 0,
    this.completionRateWeekly = 0,
    this.completionRateMonthly = 0,
    this.completionRateYearly = 0,
    this.behindByMinutes = 0,
    this.healthScore = 0,
  });

  EducationTracker withComputed({
    int? progressWeeklyMinutes,
    int? progressMonthlyMinutes,
    int? progressYearlyMinutes,
    double? completionRateWeekly,
    double? completionRateMonthly,
    double? completionRateYearly,
    int? behindByMinutes,
    int? healthScore,
  }) {
    return EducationTracker(
      id: id,
      title: title,
      type: type,
      isActive: isActive,
      priority: priority,
      colorTag: colorTag,
      goal: goal,
      scheduleTemplateId: scheduleTemplateId,
      metadata: metadata,
      archivedAt: archivedAt,
      progressWeeklyMinutes:
          progressWeeklyMinutes ?? this.progressWeeklyMinutes,
      progressMonthlyMinutes:
          progressMonthlyMinutes ?? this.progressMonthlyMinutes,
      progressYearlyMinutes:
          progressYearlyMinutes ?? this.progressYearlyMinutes,
      completionRateWeekly: completionRateWeekly ?? this.completionRateWeekly,
      completionRateMonthly:
          completionRateMonthly ?? this.completionRateMonthly,
      completionRateYearly: completionRateYearly ?? this.completionRateYearly,
      behindByMinutes: behindByMinutes ?? this.behindByMinutes,
      healthScore: healthScore ?? this.healthScore,
    );
  }

  EducationTracker copyWith({
    String? title,
    EducationTrackerType? type,
    bool? isActive,
    EducationPriority? priority,
    TrackerColorTag? colorTag,
    TrackerGoal? goal,
    String? scheduleTemplateId,
    TrackerMetadata? metadata,
    DateTime? archivedAt,
  }) {
    return EducationTracker(
      id: id,
      title: title ?? this.title,
      type: type ?? this.type,
      isActive: isActive ?? this.isActive,
      priority: priority ?? this.priority,
      colorTag: colorTag ?? this.colorTag,
      goal: goal ?? this.goal,
      scheduleTemplateId: scheduleTemplateId ?? this.scheduleTemplateId,
      metadata: metadata ?? this.metadata,
      archivedAt: archivedAt ?? this.archivedAt,
      progressWeeklyMinutes: progressWeeklyMinutes,
      progressMonthlyMinutes: progressMonthlyMinutes,
      progressYearlyMinutes: progressYearlyMinutes,
      completionRateWeekly: completionRateWeekly,
      completionRateMonthly: completionRateMonthly,
      completionRateYearly: completionRateYearly,
      behindByMinutes: behindByMinutes,
      healthScore: healthScore,
    );
  }
}

import 'package:uuid/uuid.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';

const _uuid = Uuid();

extension _TrackerTypeX on EducationTrackerType {
  static EducationTrackerType fromString(String? v) {
    switch (v) {
      case 'university_course':
        return EducationTrackerType.university_course;
      case 'online_course':
        return EducationTrackerType.online_course;
      case 'exam_prep':
        return EducationTrackerType.exam_prep;
      case 'reading':
        return EducationTrackerType.reading;
      case 'project_learning':
        return EducationTrackerType.project_learning;
      default:
        return EducationTrackerType.online_course;
    }
  }

  String get value => name;
}

extension _PriorityX on EducationPriority {
  static EducationPriority fromString(String? v) {
    switch (v) {
      case 'high':
        return EducationPriority.high;
      case 'low':
        return EducationPriority.low;
      default:
        return EducationPriority.medium;
    }
  }

  String get value => name;
}

extension _ColorTagX on TrackerColorTag {
  static TrackerColorTag? fromString(String? v) {
    if (v == null) return null;
    switch (v) {
      case 'blue':
        return TrackerColorTag.blue;
      case 'green':
        return TrackerColorTag.green;
      case 'orange':
        return TrackerColorTag.orange;
      case 'purple':
        return TrackerColorTag.purple;
      case 'red':
        return TrackerColorTag.red;
      case 'teal':
        return TrackerColorTag.teal;
      default:
        return null;
    }
  }

  String get value => name;
}

Map<String, dynamic> _goalToJson(TrackerGoal g) => {
      'weeklyTargetMinutes': g.weeklyTargetMinutes,
      'monthlyTargetMinutes': g.monthlyTargetMinutes,
      'yearlyTargetMinutes': g.yearlyTargetMinutes,
      'deadlineDate': g.deadlineDate?.toIso8601String(),
      'minimumDailyMinutesForStreak': g.minimumDailyMinutesForStreak,
    };

TrackerGoal _goalFromJson(Map<String, dynamic>? j) {
  if (j == null) return const TrackerGoal();
  return TrackerGoal(
    weeklyTargetMinutes: j['weeklyTargetMinutes'] as int? ?? 0,
    monthlyTargetMinutes: j['monthlyTargetMinutes'] as int? ?? 0,
    yearlyTargetMinutes: j['yearlyTargetMinutes'] as int? ?? 0,
    deadlineDate: j['deadlineDate'] != null
        ? DateTime.parse(j['deadlineDate'] as String)
        : null,
    minimumDailyMinutesForStreak:
        j['minimumDailyMinutesForStreak'] as int? ?? 30,
  );
}

Map<String, dynamic> _metaToJson(TrackerMetadata m) => {
      'provider': m.provider,
      'notes': m.notes,
      'link': m.link,
      'startDate': m.startDate.toIso8601String(),
      'endDate': m.endDate?.toIso8601String(),
    };

TrackerMetadata _metaFromJson(Map<String, dynamic>? j) {
  if (j == null) return TrackerMetadata(startDate: DateTime.now());
  return TrackerMetadata(
    provider: j['provider'] as String?,
    notes: j['notes'] as String?,
    link: j['link'] as String?,
    startDate: DateTime.parse(j['startDate'] as String),
    endDate:
        j['endDate'] != null ? DateTime.parse(j['endDate'] as String) : null,
  );
}

/// Persistable tracker (no computed fields).
EducationTracker trackerFromJson(Map<String, dynamic> json) {
  return EducationTracker(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    type: _TrackerTypeX.fromString(json['type'] as String?),
    isActive: json['isActive'] as bool? ?? true,
    priority: _PriorityX.fromString(json['priority'] as String?),
    colorTag: _ColorTagX.fromString(json['colorTag'] as String?),
    goal: _goalFromJson(json['goal'] as Map<String, dynamic>?),
    scheduleTemplateId: json['scheduleTemplateId'] as String?,
    metadata: _metaFromJson(json['metadata'] as Map<String, dynamic>?),
    archivedAt: json['archivedAt'] != null
        ? DateTime.parse(json['archivedAt'] as String)
        : null,
  );
}

Map<String, dynamic> trackerToJson(EducationTracker t) => {
      'id': t.id,
      'title': t.title,
      'type': t.type.value,
      'isActive': t.isActive,
      'priority': t.priority.value,
      'colorTag': t.colorTag?.value,
      'goal': _goalToJson(t.goal),
      'scheduleTemplateId': t.scheduleTemplateId,
      'metadata': _metaToJson(t.metadata),
      'archivedAt': t.archivedAt?.toIso8601String(),
    };

EducationTracker createTracker({
  String? id,
  required String title,
  required EducationTrackerType type,
  bool isActive = true,
  EducationPriority priority = EducationPriority.medium,
  TrackerColorTag? colorTag,
  TrackerGoal? goal,
  String? scheduleTemplateId,
  TrackerMetadata? metadata,
  DateTime? archivedAt,
}) {
  return EducationTracker(
    id: id ?? _uuid.v4(),
    title: title,
    type: type,
    isActive: isActive,
    priority: priority,
    colorTag: colorTag,
    goal: goal ?? const TrackerGoal(),
    scheduleTemplateId: scheduleTemplateId,
    metadata: metadata ?? TrackerMetadata(startDate: DateTime.now()),
    archivedAt: archivedAt,
  );
}

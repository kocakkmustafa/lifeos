/// Focus mode for plan generation (stored on plan).
enum PlanFocusMode {
  balanced,
  deadlineFirst,
  goalFirst,
}

/// Status of a plan item.
enum PlanItemStatus {
  planned,
  done,
  skipped,
}

/// Single item in a day plan (tracker + optional task + planned minutes).
class PlanItem {
  final String id;
  final String trackerId;
  final String? taskId;
  final String title;
  final int plannedMinutes;
  final DateTime? timeBlockStart;
  final DateTime? timeBlockEnd;
  final PlanItemStatus status;

  const PlanItem({
    required this.id,
    required this.trackerId,
    this.taskId,
    required this.title,
    required this.plannedMinutes,
    this.timeBlockStart,
    this.timeBlockEnd,
    this.status = PlanItemStatus.planned,
  });

  PlanItem copyWith({
    String? id,
    String? title,
    int? plannedMinutes,
    DateTime? timeBlockStart,
    DateTime? timeBlockEnd,
    PlanItemStatus? status,
  }) {
    return PlanItem(
      id: id ?? this.id,
      trackerId: trackerId,
      taskId: taskId,
      title: title ?? this.title,
      plannedMinutes: plannedMinutes ?? this.plannedMinutes,
      timeBlockStart: timeBlockStart ?? this.timeBlockStart,
      timeBlockEnd: timeBlockEnd ?? this.timeBlockEnd,
      status: status ?? this.status,
    );
  }
}

/// Plan for a specific date (e.g. tomorrow).
class EducationPlan {
  final String id;
  final DateTime date; // yyyy-mm-dd local
  final List<PlanItem> items;
  final PlanFocusMode? focusMode;
  final int? timeBudgetMinutes;

  const EducationPlan({
    required this.id,
    required this.date,
    this.items = const [],
    this.focusMode,
    this.timeBudgetMinutes,
  });

  int get totalPlannedMinutes =>
      items.fold(0, (sum, i) => sum + i.plannedMinutes);

  EducationPlan copyWith({
    List<PlanItem>? items,
    PlanFocusMode? focusMode,
    int? timeBudgetMinutes,
  }) {
    return EducationPlan(
      id: id,
      date: date,
      items: items ?? this.items,
      focusMode: focusMode ?? this.focusMode,
      timeBudgetMinutes: timeBudgetMinutes ?? this.timeBudgetMinutes,
    );
  }
}

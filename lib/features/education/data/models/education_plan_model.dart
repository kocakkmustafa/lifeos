import 'package:uuid/uuid.dart';
import 'package:lifeos/features/education/domain/entities/education_plan.dart';

const _uuid = Uuid();

String _itemStatusStr(PlanItemStatus s) => s.name;
PlanItemStatus _itemStatusFrom(String? v) {
  switch (v) {
    case 'done':
      return PlanItemStatus.done;
    case 'skipped':
      return PlanItemStatus.skipped;
    default:
      return PlanItemStatus.planned;
  }
}

PlanFocusMode _focusModeFrom(String? v) {
  switch (v) {
    case 'deadlineFirst':
      return PlanFocusMode.deadlineFirst;
    case 'goalFirst':
      return PlanFocusMode.goalFirst;
    default:
      return PlanFocusMode.balanced;
  }
}

String _focusModeStr(PlanFocusMode m) => m.name;

PlanItem planItemFromJson(Map<String, dynamic> json) {
  return PlanItem(
    id: json['id'] as String? ?? _uuid.v4(),
    trackerId: json['trackerId'] as String? ?? '',
    taskId: json['taskId'] as String?,
    title: json['title'] as String? ?? '',
    plannedMinutes: json['plannedMinutes'] as int? ?? 0,
    timeBlockStart: json['timeBlockStart'] != null
        ? DateTime.tryParse(json['timeBlockStart'] as String)
        : null,
    timeBlockEnd: json['timeBlockEnd'] != null
        ? DateTime.tryParse(json['timeBlockEnd'] as String)
        : null,
    status: _itemStatusFrom(json['status'] as String?),
  );
}

Map<String, dynamic> planItemToJson(PlanItem i) => {
      'id': i.id,
      'trackerId': i.trackerId,
      'taskId': i.taskId,
      'title': i.title,
      'plannedMinutes': i.plannedMinutes,
      'timeBlockStart': i.timeBlockStart?.toIso8601String(),
      'timeBlockEnd': i.timeBlockEnd?.toIso8601String(),
      'status': _itemStatusStr(i.status),
    };

EducationPlan planFromJson(Map<String, dynamic> json) {
  final items = (json['items'] as List<dynamic>?)
          ?.map((e) => planItemFromJson(Map<String, dynamic>.from(e as Map)))
          .toList() ??
      [];
  return EducationPlan(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    items: items,
    focusMode: json['focusMode'] != null
        ? _focusModeFrom(json['focusMode'] as String?)
        : null,
    timeBudgetMinutes: json['timeBudgetMinutes'] as int?,
  );
}

Map<String, dynamic> planToJson(EducationPlan p) => {
      'id': p.id,
      'date':
          '${p.date.year}-${p.date.month.toString().padLeft(2, '0')}-${p.date.day.toString().padLeft(2, '0')}',
      'items': p.items.map(planItemToJson).toList(),
      if (p.focusMode != null) 'focusMode': _focusModeStr(p.focusMode!),
      if (p.timeBudgetMinutes != null) 'timeBudgetMinutes': p.timeBudgetMinutes,
    };

EducationPlan createPlan({
  String? id,
  required DateTime date,
  List<PlanItem>? items,
  PlanFocusMode? focusMode,
  int? timeBudgetMinutes,
}) {
  return EducationPlan(
    id: id ?? _uuid.v4(),
    date: DateTime(date.year, date.month, date.day),
    items: items ?? const [],
    focusMode: focusMode,
    timeBudgetMinutes: timeBudgetMinutes,
  );
}

import 'package:uuid/uuid.dart';
import 'package:lifeos/features/education/domain/entities/routine_template.dart';

const _uuid = Uuid();

String _blockTypeStr(RoutineBlockType t) =>
    t == RoutineBlockType.class_ ? 'class' : t.name;
RoutineBlockType _blockTypeFrom(String? v) {
  switch (v) {
    case 'class':
      return RoutineBlockType.class_;
    case 'review':
      return RoutineBlockType.review;
    default:
      return RoutineBlockType.study;
  }
}

RoutineBlock routineBlockFromJson(Map<String, dynamic> json) {
  return RoutineBlock(
    trackerId: json['trackerId'] as String? ?? '',
    title: json['title'] as String? ?? '',
    startTime: json['startTime'] as String? ?? '09:00',
    endTime: json['endTime'] as String? ?? '10:00',
    blockType: _blockTypeFrom(json['blockType'] as String?),
  );
}

Map<String, dynamic> routineBlockToJson(RoutineBlock b) => {
      'trackerId': b.trackerId,
      'title': b.title,
      'startTime': b.startTime,
      'endTime': b.endTime,
      'blockType': _blockTypeStr(b.blockType),
    };

WeeklyRoutineTemplate templateFromJson(Map<String, dynamic> json) {
  final daysRaw = (json['days'] as Map? ?? const {}).cast<String, dynamic>();
  final days = <int, List<RoutineBlock>>{};
  for (final e in daysRaw.entries) {
    final weekday = int.tryParse(e.key);
    if (weekday == null || weekday < 1 || weekday > 7) continue;
    final list = (e.value as List<dynamic>?)
            ?.map((x) =>
                routineBlockFromJson(Map<String, dynamic>.from(x as Map)))
            .toList() ??
        [];
    days[weekday] = list;
  }
  return WeeklyRoutineTemplate(
    id: json['id'] as String,
    name: json['name'] as String? ?? '',
    days: days,
  );
}

Map<String, dynamic> templateToJson(WeeklyRoutineTemplate t) {
  final days = <String, dynamic>{};
  for (final e in t.days.entries) {
    days['${e.key}'] = e.value.map(routineBlockToJson).toList();
  }
  return {
    'id': t.id,
    'name': t.name,
    'days': days,
  };
}

WeeklyRoutineTemplate createTemplate(
    {String? id, required String name, Map<int, List<RoutineBlock>>? days}) {
  return WeeklyRoutineTemplate(
    id: id ?? _uuid.v4(),
    name: name,
    days: days ?? const {},
  );
}

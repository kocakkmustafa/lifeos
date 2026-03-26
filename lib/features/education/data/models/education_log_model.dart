import 'package:uuid/uuid.dart';
import 'package:lifeos/features/education/domain/entities/education_log.dart';

const _uuid = Uuid();

EducationLog logFromJson(Map<String, dynamic> json) {
  return EducationLog(
    id: json['id'] as String,
    date: DateTime.parse(json['date'] as String),
    trackerId: json['trackerId'] as String? ?? '',
    minutesStudied: json['minutesStudied'] as int? ?? 0,
    tasksCompletedCount: json['tasksCompletedCount'] as int? ?? 0,
    focusLevel: json['focusLevel'] as String? ?? 'medium',
    notes: json['notes'] as String?,
  );
}

Map<String, dynamic> logToJson(EducationLog l) => {
      'id': l.id,
      'date':
          '${l.date.year}-${l.date.month.toString().padLeft(2, '0')}-${l.date.day.toString().padLeft(2, '0')}',
      'trackerId': l.trackerId,
      'minutesStudied': l.minutesStudied,
      'tasksCompletedCount': l.tasksCompletedCount,
      'focusLevel': l.focusLevel,
      'notes': l.notes,
    };

EducationLog createLog({
  String? id,
  required DateTime date,
  required String trackerId,
  int minutesStudied = 0,
  int tasksCompletedCount = 0,
  String focusLevel = 'medium',
  String? notes,
}) {
  return EducationLog(
    id: id ?? _uuid.v4(),
    date: DateTime(date.year, date.month, date.day),
    trackerId: trackerId,
    minutesStudied: minutesStudied,
    tasksCompletedCount: tasksCompletedCount,
    focusLevel: focusLevel,
    notes: notes,
  );
}

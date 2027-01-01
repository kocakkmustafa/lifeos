/// L2-103: the person's answer to "postpone today's plans?" on a day they
/// marked as a sick day. Only the last day asked is kept, in the personal
/// meta of the owner (encrypted box `app_meta_personal`).
library;

import 'package:lifeos/core/storage/personal_meta_box.dart';

/// Personal meta key. Value: `{'day': 'yyyy-MM-dd', 'answered': bool,
/// 'done': [ids put off]}`.
const String sickDayAnswerKey = 'sick_day_answer';

class SickDayAnswer {
  const SickDayAnswer({
    required this.day,
    this.answered = false,
    this.done = const {},
  });

  /// What is stored for [day]; another day's answer never counts.
  factory SickDayAnswer.fromStored(Object? raw, String day) {
    if (raw is! Map || raw['day'] != day) return SickDayAnswer(day: day);
    final done = raw['done'];
    return SickDayAnswer(
      day: day,
      answered: raw['answered'] == true,
      done: {
        if (done is List)
          for (final id in done)
            if (id is String) id,
      },
    );
  }

  final String day;

  /// The question was answered: it is not put again that day.
  final bool answered;

  /// The plans already put off that day: never put off twice.
  final Set<String> done;

  Map<String, Object> toStored() => {
    'day': day,
    'answered': answered,
    'done': done.toList(),
  };
}

abstract final class SickDayStore {
  static SickDayAnswer read(String day, {String? scope}) =>
      SickDayAnswer.fromStored(
        PersonalMetaBox.read(scope: scope)[sickDayAnswerKey],
        day,
      );

  /// Throws and writes nothing while the encrypted box cannot be written.
  static Future<void> write(SickDayAnswer answer, {String? scope}) =>
      PersonalMetaBox.write({
        sickDayAnswerKey: answer.toStored(),
      }, scope: scope);
}

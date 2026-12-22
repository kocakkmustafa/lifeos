// Child of test/domain/registry/capture_meaning_test.dart: started with TZ set
// to the zone given as argument. Prints, per sentence of that zone, the record
// it becomes (null: the day is open, the chat asks). The expected records are
// never read here.
import 'dart:convert';
import 'dart:io';

import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/migration/legacy_value_converters.dart';
import 'package:lifeos/domain/registry/local_day.dart';
import 'package:lifeos/domain/registry/money.dart';

/// The kind of each capture. No screen writes these records yet; whoever
/// connects one has to be run against the same sentences.
(String, Map<String, Object?>) _content(CapturedEntry e) {
  final amount = e.amount;
  if (e.type == CaptureType.unknown || amount == null) {
    return ('capture_input', {'rawText': e.raw, 'channel': 'text'});
  }
  (String, Map<String, Object?>) money(String direction) {
    if (!captureCurrencyMatches(e, 'TRY')) {
      throw StateError('not TRY: ${e.raw}');
    }
    final Money m =
        (convertLegacyMoney(amount, currency: 'TRY') as ConversionOk<Money>)
            .value;
    return ('movement', {...m.toJson(), 'direction': direction});
  }

  (String, Map<String, Object?>) value(String metric, String unit) => (
    'measurement',
    {
      'metric': metric,
      'unit': unit,
      'value': amount == amount.truncateToDouble() ? amount.toInt() : amount,
    },
  );

  return switch (e.type) {
    CaptureType.expense => money('out'),
    CaptureType.income => money('in'),
    CaptureType.water => value('water_ml', 'ml'),
    CaptureType.sleep => value('sleep_hours', 'h'),
    CaptureType.caffeine => value('caffeine_count', 'count'),
    CaptureType.workout => value('workout_minutes', 'min'),
    CaptureType.steps => value('steps', 'count'),
    CaptureType.mood => value('mood_score', 'score5'),
    CaptureType.unknown => throw StateError('handled above'),
  };
}

String? _record(String said, DateTime now) {
  final e = parseQuickCapture(said, languageCode: 'tr').single;
  final day = captureDayOf(
    said,
    now: now,
    languageCode: 'tr',
    sleep: e.type == CaptureType.sleep,
  );
  if (day.open) return null;
  final date = day.date ?? now;
  // The first minute of the local day, with the offset in force THEN: not the
  // offset of today, and not 00:00 where the clock skips it. convertLegacyTime
  // does not know that last case (Cairo, 2026-04-24): it is one hour off there.
  final start = DateTime(date.year, date.month, date.day);
  final offset = start.timeZoneOffset.inMinutes;
  final (kind, payload) = _content(e);
  return jsonEncode({
    'id': '11111111-1111-4111-8111-111111111111',
    'ownerRef': 'guest',
    'kind': kind,
    'kindVersion': 1,
    'occurredAt': start.millisecondsSinceEpoch,
    'recordedAt': now.millisecondsSinceEpoch,
    'localDay': LocalDay(date.year, date.month, date.day).toString(),
    'utcOffsetMinutes': offset,
    'source': 'userStated',
    'revision': 1,
    'deletedAt': null,
    'visible': true,
    'group': null,
    'payload': payload,
  });
}

void main(List<String> args) {
  final doc =
      jsonDecode(
            File(
              'test/fixtures/registry/capture_meaning.json',
            ).readAsStringSync(),
          )
          as Map<String, Object?>;
  stdout.writeln(
    jsonEncode({
      for (final key in ['said', 'asked'])
        for (final row in (doc[key]! as List).cast<Map<String, Object?>>())
          if (row['zone'] == args.single)
            row['name']! as String: _record(
              row['said']! as String,
              DateTime.parse(row['now']! as String),
            ),
    }),
  );
}

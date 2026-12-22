// L2-036 — a captured sentence keeps its day and value as a record of the
// shared schema. The Rust core judges the same records (`registry/tests.rs`).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/migration/legacy_value_converters.dart';
import 'package:lifeos/domain/registry/local_day.dart';
import 'package:lifeos/domain/registry/money.dart';
import 'package:lifeos/domain/registry/record_decision.dart';

/// The kind of each capture. No screen writes these records yet; whoever
/// connects one has to reach the same records.
(String, Map<String, Object?>) _content(CapturedEntry e) {
  final amount = e.amount;
  if (e.type == CaptureType.unknown || amount == null) {
    return ('capture_input', {'rawText': e.raw, 'channel': 'text'});
  }
  (String, Map<String, Object?>) money(String direction) {
    final Money m = (convertLegacyMoney(
      amount,
      currency: 'TRY',
    ) as ConversionOk<Money>).value;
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

void main() {
  setUpAll(initializeDateFormatting);

  final doc = jsonDecode(
    File('test/fixtures/registry/capture_meaning.json').readAsStringSync(),
  ) as Map<String, Object?>;
  List<Map<String, Object?>> list(String key) =>
      (doc[key]! as List).cast<Map<String, Object?>>();
  final nowMs = doc['nowMs']! as int;

  test('number of examples is fixed, names are unique', () {
    expect(list('said'), hasLength(41));
    expect(list('wrong'), hasLength(8));
    expect(
      [...list('said'), ...list('wrong')].map((r) => r['name']).toSet(),
      hasLength(49),
    );
  });

  for (final row in list('said')) {
    test('said: ${row['name']}', () {
      final said = row['said']! as String;
      final text = row['record']! as String;
      final want = jsonDecode(text) as Map<String, Object?>;
      final now = DateTime.parse(row['now']! as String);

      final e = parseQuickCapture(said, languageCode: 'tr').single;
      final day = captureDayOf(
        said,
        now: now,
        languageCode: 'tr',
        sleep: e.type == CaptureType.sleep,
      );
      expect(day.open, isFalse);
      final date = day.date ?? now;
      final time = convertLegacyTime(
        date: LocalDay(date.year, date.month, date.day).toString(),
        createdAt: DateTime.parse('${row['now']}Z')
            .subtract(Duration(minutes: row['nowOffsetMinutes']! as int)),
        // The offset at the start of the day meant, not the one of today.
        utcOffsetMinutes: want['utcOffsetMinutes']! as int,
        nowMs: nowMs,
      );
      final t = (time as ConversionOk<LegacyTime>).value;
      final (kind, payload) = _content(e);
      expect(
        jsonEncode({
          ...want,
          'kind': kind,
          'occurredAt': t.occurredAt,
          'recordedAt': t.recordedAt,
          'localDay': t.localDay,
          'payload': payload,
        }),
        text,
      );

      final got = decideRecord(text, nowMs: nowMs);
      expect(got.access, RecordAccess.editable);
      expect(got.violations, isEmpty);
    });
  }

  for (final row in list('wrong')) {
    test('wrong: ${row['name']}', () {
      final got = decideRecord(row['record']! as String, nowMs: nowMs);
      expect(got.access, RecordAccess.rejected);
      expect(got.violations.map((v) => v.name).toList(), row['violations']);
    });
  }
}

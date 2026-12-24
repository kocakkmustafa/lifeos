import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/mood_calendar_window.dart';

// Run in a fresh process with real zone rules, not fake fixed UTC timestamps.
void main() {
  final zone = Platform.environment['TZ']!;
  final berlin = zone == 'Europe/Berlin';
  final changing = berlin || zone == 'America/New_York';
  final fixedHours = switch (zone) {
    'UTC' => 0,
    'Etc/GMT-3' => 3,
    'Etc/GMT+5' => -5,
    _ => null,
  };

  for (final spring in [true, false]) {
    test(
      'calendar slots preserve ${spring ? "spring" : "fall"} transition',
      () {
        final end = spring
            ? (berlin ? DateTime(2026, 3, 30) : DateTime(2026, 3, 9))
            : (berlin ? DateTime(2026, 10, 26) : DateTime(2026, 11, 2));
        final previous = DateTime(end.year, end.month, end.day - 1);
        final window = moodTrendCalendarWindow(end);
        String key(DateTime day) => '${day.year}-${day.month}-${day.day}';
        expect(window, hasLength(7));
        expect(window.map(key).toSet(), hasLength(7));
        expect(window.last, end);
        expect(window[5], previous);
        expect(window.every((day) => !day.isUtc && day.hour == 0), isTrue);
        for (var i = 0; i < 7; i++) {
          final expected = DateTime(end.year, end.month, end.day - 6 + i);
          expect(window[i], expected);
          expect(window[i].weekday, expected.weekday);
          if (i > 0) expect(window[i].isAfter(window[i - 1]), isTrue);
        }
        // Synthetic prior-day observation occupies slot 5, regardless of the
        // UTC date of that instant. These are the keys consumed by the real UI.
        final moods = {key(previous): 2, key(end): 5};
        expect(window.map((day) => moods[key(day)] ?? 0), [
          0,
          0,
          0,
          0,
          0,
          2,
          5,
        ]);
        if (changing) {
          final before = berlin ? 1 : -5;
          final after = berlin ? 2 : -4;
          expect(
            window.first.timeZoneOffset,
            Duration(hours: spring ? before : after),
          );
          expect(end.timeZoneOffset, Duration(hours: spring ? after : before));
          expect(end.difference(previous).inHours, spring ? 23 : 25);
          if (spring) {
            // This demonstrates the existing algorithm's conditional loss of
            // the prior calendar day, not just agreement with a new helper.
            expect(
              key(end.subtract(const Duration(days: 1))),
              isNot(key(previous)),
            );
          }
        } else {
          expect(
            fixedHours,
            isNotNull,
            reason: 'Unexpected fixture zone $zone',
          );
          expect(
            window.every(
              (day) => day.timeZoneOffset == Duration(hours: fixedHours!),
            ),
            isTrue,
          );
          expect(end.difference(previous).inHours, 24);
        }
      },
    );
  }
}

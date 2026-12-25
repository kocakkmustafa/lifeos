// L2-090: the day the text was written is passed in; the wall clock is only
// the default.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/routing/message_router.dart';

void main() {
  const text = "3 Kasım'da market 50 lira";

  test('a segment is read against the day given, not the wall clock', () {
    final same = parseCaptureSegment(
      text,
      languageCode: 'tr',
      now: DateTime(2026, 11, 3, 12),
    );
    final other = parseCaptureSegment(
      text,
      languageCode: 'tr',
      now: DateTime(2026, 11, 20, 12),
    );
    expect(same.confident, isTrue);
    expect(other.confident, isFalse, reason: 'another day than today');
  });

  test('parseQuickCapture hands the day on to every segment', () {
    final a = parseQuickCapture(
      text,
      languageCode: 'tr',
      now: DateTime(2026, 11, 3, 12),
    );
    expect(a, hasLength(1));
    expect(a.single.amount, 50);
  });

  test('the default is the wall clock: no day given reads like today', () {
    final today = DateTime.now();
    final a = parseCaptureSegment('dün 50 lira kahve', languageCode: 'tr');
    final b = parseCaptureSegment(
      'dün 50 lira kahve',
      languageCode: 'tr',
      now: today,
    );
    expect(a.type, b.type);
    expect(a.confident, b.confident);
  });

  test('routing takes the day too and keeps its answer', () {
    for (final t in [
      "3 Kasım'da doktor randevum var",
      'yarın doktor randevum var',
      'kahve almadım, 50 lira',
    ]) {
      final given = routeMessage(
        t,
        appLanguage: 'tr',
        now: DateTime(2026, 11, 3, 12),
      );
      final plain = routeMessage(t, appLanguage: 'tr');
      expect(
        [for (final p in given.parts) p.route],
        [for (final p in plain.parts) p.route],
        reason: t,
      );
    }
  });
}

// L2-090: the day the text was written is passed in; the wall clock is only
// the default.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/capture_candidate_days.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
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

  test('parseQuickCapture takes the day and reads the same entry', () {
    final q = parseQuickCapture(
      text,
      languageCode: 'tr',
      now: DateTime(2026, 11, 3, 12),
    ).single;
    expect(q.type, CaptureType.expense);
    expect(q.amount, 50);
  });

  test('the default is the wall clock: today named reads as today', () {
    const months = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', //
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
    ];
    final d = DateTime.now();
    final todayText = "${d.day} ${months[d.month - 1]}'da market 50 lira";
    final byDefault = parseCaptureSegment(todayText, languageCode: 'tr');
    final other = parseCaptureSegment(
      todayText,
      languageCode: 'tr',
      now: d.subtract(const Duration(days: 40)),
    );
    expect(byDefault.confident, isTrue);
    expect(other.confident, isFalse);
  });

  test('the amount check reads the day given too', () {
    final cands = parseCaptureCandidates(
      text,
      now: DateTime(2026, 11, 3, 12),
      dayFirst: true,
      languageCode: 'tr',
    );
    expect(cands, isNotEmpty);
    final c = cands.first;
    expect(
      captureAmountSure(c, languageCode: 'tr', now: DateTime(2026, 11, 3, 12)),
      isTrue,
    );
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

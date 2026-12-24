// v2 L4.5 — yansıma/vade zaman kuralları (saf) sözleşmesi.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/compute/finance_reflection.dart';

void main() {
  group('weeklyReflectionFireTime', () {
    test('hafta içi → bu Pazar 20:00', () {
      final at = weeklyReflectionFireTime(now: DateTime(2026, 7, 15, 10));
      expect(at, DateTime(2026, 7, 19, 20)); // 2026-07-19 Pazar
    });

    test('Pazar 20:00 öncesi → aynı gün 20:00', () {
      final at = weeklyReflectionFireTime(now: DateTime(2026, 7, 19, 9));
      expect(at, DateTime(2026, 7, 19, 20));
    });

    test('Pazar 20:00 ve sonrası → BİR SONRAKİ Pazar (geçmişe kurulmaz)', () {
      final at = weeklyReflectionFireTime(now: DateTime(2026, 7, 19, 20));
      expect(at, DateTime(2026, 7, 26, 20));
    });
  });

  group('financeDueFireTime', () {
    test('gelecek vade → vade sabahı 09:00', () {
      final at = financeDueFireTime(
        now: DateTime(2026, 7, 19, 12),
        dueDate: DateTime(2026, 7, 25),
      );
      expect(at, DateTime(2026, 7, 25, 9));
    });

    test('geçmiş/bugün-geçmiş vade → ertesi sabah 09:00', () {
      final at = financeDueFireTime(
        now: DateTime(2026, 7, 19, 12),
        dueDate: DateTime(2026, 7, 19),
      );
      expect(at, DateTime(2026, 7, 20, 9));
    });
  });

  group('weekStartOf / weekKeyOf', () {
    test('hafta Pazartesi başlar; Pazar aynı haftanın anahtarını verir', () {
      expect(weekStartOf(DateTime(2026, 7, 19, 23)), DateTime(2026, 7, 13));
      expect(weekKeyOf(DateTime(2026, 7, 13)), '2026-07-13');
      expect(weekKeyOf(DateTime(2026, 7, 19)), '2026-07-13');
      expect(weekKeyOf(DateTime(2026, 7, 20)), '2026-07-20');
    });
  });
}

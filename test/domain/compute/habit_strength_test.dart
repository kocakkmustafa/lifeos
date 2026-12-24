// v2 L2.1 — habit strength davranış sözleşmesi.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/compute/habit_strength.dart';

String _k(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

void main() {
  final today = DateTime(2026, 7, 18);

  Set<String> daysAgo(Iterable<int> ns) => {
    for (final n in ns) _k(today.subtract(Duration(days: n))),
  };

  double strength(
    Set<String> done, {
    String freq = 'daily',
    String json = '[]',
  }) => computeHabitStrength(
    completedDayKeys: done,
    today: today,
    frequencyType: freq,
    specificDaysJson: json,
  );

  test('tam pencere → 100', () {
    expect(strength(daysAgo(List.generate(28, (i) => i))), closeTo(100, 0.01));
  });

  test('hiç tamamlama → 0', () {
    expect(strength(<String>{}), 0);
  });

  test('bugün bekliyorken dünden geriye tam → yine 100 (pending cezasız)', () {
    expect(
      strength(daysAgo(List.generate(28, (i) => i + 1))),
      closeTo(100, 0.01),
    );
  });

  test('tek kaçırma azaltır ama sıfırlamaz', () {
    // Dün kaçmış (pencere bugünden başlar çünkü bugün tamam).
    final s = strength(daysAgo([0, ...List.generate(27, (i) => i + 2)]));
    expect(s, lessThan(100));
    expect(s, greaterThan(80)); // sıfırlanmadı, hafif azaldı
  });

  test('recency: yakın günler eski günlerden ağır basar', () {
    final recent = strength(daysAgo(List.generate(7, (i) => i))); // son 7 tam
    final old = strength(daysAgo(List.generate(7, (i) => i + 21))); // eski 7
    expect(recent, greaterThan(old * 2));
  });

  test('haftalık rutinde program-dışı günler hesaba girmez', () {
    // Pzt/Çar/Cum programı; 4 haftalık tüm programlı günler tamam.
    final done = <String>{};
    // 80 takvim günü ≈ 34 programlı gün — 28'lik pencereyi tamamen doldurur.
    for (var i = 0; i < 80; i++) {
      final d = today.subtract(Duration(days: i));
      if ([1, 3, 5].contains(d.weekday)) done.add(_k(d));
    }
    expect(
      strength(done, freq: 'weekly_specific_days', json: '[1,3,5]'),
      closeTo(100, 0.01),
    );
  });
}

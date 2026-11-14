// LIFE-P2-01 — deterministik olası net aralığı (ortalama ± 1 sd) sözleşmesi.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/features/finance/domain/services/cashflow_scenario_engine.dart';

final _now = DateTime(2026, 11, 14, 15, 30);
final _today = DateTime.utc(2026, 11, 14);

CashflowScenarioEngine _eng() => CashflowScenarioEngine(FixedClock(_now));

/// [daysAgo] = bugünden kaç gün önce (1 = dün).
ScenarioSpendSample _s(int daysAgo, double amount, {String cur = 'TRY'}) =>
    ScenarioSpendSample(
      date: _today.subtract(Duration(days: daysAgo)),
      amount: amount,
      currency: cur,
    );

List<ScenarioSpendSample> _days(
  Iterable<int> daysAgo,
  double amount, {
  String cur = 'TRY',
}) => [for (final d in daysAgo) _s(d, amount, cur: cur)];

CurrencyProjection _p(
  List<ScenarioSpendSample> h, {
  int horizon = 30,
  List<ScenarioRecurringItem> items = const [],
  String cur = 'TRY',
}) => _eng()
    .project(items: items, history: h, horizonDays: horizon)
    .forCurrency(cur)!;

void main() {
  test('düz harcama (her gün aynı): aralık daralır, low=base=high', () {
    final p = _p(_days(List.generate(90, (i) => i + 1), 10));
    expect(p.rangeInsufficientData, isFalse);
    expect(p.rangeDataDays, 90);
    expect(p.netRange!.base, -300);
    expect(p.netRange!.low, -300);
    expect(p.netRange!.high, -300);
  });

  test('oynak harcama: ortalama ± sd formülü ile eşleşir', () {
    // 45 gün x 20 (gün aşırı), 45 gün 0 → μ=10, σ=√(9000/89)
    final p = _p(_days(List.generate(45, (i) => 2 * i + 1), 20));
    final sd = math.sqrt(9000 / 89);
    final spread = sd * math.sqrt(30);
    final r = p.netRange!;
    expect(r.base, -300);
    expect(r.low, closeTo(-(300 + spread), 0.01));
    expect(r.high, closeTo(-(300 - spread), 0.01));
    expect(r.low, lessThan(r.base));
    expect(r.high, greaterThan(r.base));
  });

  test('tek gün veri: yetersiz, aralık yok', () {
    final p = _p([_s(3, 500)]);
    expect(p.rangeDataDays, 1);
    expect(p.rangeInsufficientData, isTrue);
    expect(p.netRange, isNull);
    // nokta tahmini bozulmaz
    expect(p.variableSpend, closeTo(500 / 90 * 30, 0.01));
  });

  test('eşik: 13 gün yetersiz, 14 gün yeterli', () {
    expect(_p(_days(List.generate(13, (i) => i + 1), 10)).netRange, isNull);
    expect(_p(_days(List.generate(14, (i) => i + 1), 10)).netRange, isNotNull);
    expect(CashflowScenarioEngine.minRangeDataDays, 14);
  });

  test('sıfır harcama: yalnız abonelik, aralık yok, hata yok', () {
    final p = _p(
      const [],
      items: [
        ScenarioRecurringItem(
          id: 'a',
          amount: 100,
          currency: 'TRY',
          period: 'monthly',
          nextChargeDate: DateTime.utc(2026, 11, 20),
        ),
      ],
    );
    expect(p.rangeDataDays, 0);
    expect(p.netRange, isNull);
    expect(p.netFlow, -100);
  });

  test('aykırı gün aralığı genişletir; alt harcama 0a kırpılır', () {
    final base = _days(List.generate(30, (i) => i + 1), 10);
    final withOutlier = [...base.skip(1), _s(1, 1000)];
    final w0 = _p(base).netRange!;
    final w1 = _p(withOutlier).netRange!;
    expect(w1.high - w1.low, greaterThan(w0.high - w0.low));

    // 13 x 1 + 1 x 1000: σ·√30 > toplam → alt harcama 0, high = tekrarlayan net
    final heavy = [..._days(List.generate(13, (i) => i + 2), 1), _s(1, 1000)];
    final r = _p(heavy).netRange!;
    expect(r.high, 0);
    expect(r.low, lessThan(r.base));
  });

  test('30 vs 90 gün: genişlik √(90/30) oranında ölçeklenir', () {
    final h = _days(List.generate(45, (i) => 2 * i + 1), 20);
    final r30 = _p(h).netRange!;
    final r90 = _p(h, horizon: 90).netRange!;
    final w30 = r30.high - r30.low;
    final w90 = r90.high - r90.low;
    expect(w90 / w30, closeTo(math.sqrt(3), 0.01));
    expect(r90.base, -900);
  });

  test('aynı girdi iki kez: aynı çıktı', () {
    final h = _days(List.generate(40, (i) => i + 1), 7.5);
    final a = _p(h).netRange!;
    final b = _p(h).netRange!;
    expect((a.low, a.base, a.high), (b.low, b.base, b.high));
  });

  test('para birimi ayrı: yeterli veri olan blok aralık alır', () {
    final h = [
      ..._days(List.generate(20, (i) => i + 1), 10, cur: 'USD'),
      ..._days([1, 2, 3], 10, cur: 'TRY'),
    ];
    final s = _eng().project(items: const [], history: h);
    expect(s.forCurrency('USD')!.netRange, isNotNull);
    expect(s.forCurrency('TRY')!.netRange, isNull);
    expect(s.forCurrency('TRY')!.rangeDataDays, 3);
  });

  test('gelir ve abonelik sabit: aralık base etrafında, gelir/gider kayar', () {
    final items = [
      ScenarioRecurringItem(
        id: 'i',
        amount: 1000,
        currency: 'TRY',
        period: 'monthly',
        nextChargeDate: DateTime.utc(2026, 11, 20),
        isIncome: true,
      ),
      ScenarioRecurringItem(
        id: 's',
        amount: 100,
        currency: 'TRY',
        period: 'monthly',
        nextChargeDate: DateTime.utc(2026, 11, 21),
      ),
    ];
    final h = _days(List.generate(45, (i) => 2 * i + 1), 20);
    final r = _p(h, items: items).netRange!;
    expect(r.base, 600);
    expect(r.high - r.base, closeTo(r.base - r.low, 0.02));
  });

  test('pencere dışı/bugün kayıtları veri günü sayılmaz', () {
    final h = [
      ..._days(List.generate(13, (i) => i + 1), 10),
      _s(0, 10), // bugün
      _s(91, 10), // pencere dışı
    ];
    final p = _p(h);
    expect(p.rangeDataDays, 13);
    expect(p.netRange, isNull);
  });
}

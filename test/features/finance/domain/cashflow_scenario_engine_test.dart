// LIFE-P1-03 — deterministik 30/90 gün senaryo motoru sözleşmesi.
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/features/finance/domain/services/cashflow_scenario_engine.dart';

CashflowScenarioEngine _eng(DateTime now) =>
    CashflowScenarioEngine(FixedClock(now));

ScenarioRecurringItem _item(
  String period,
  DateTime? next, {
  double amount = 100,
  String cur = 'TRY',
  bool income = false,
  int? interval,
  String id = 'a',
}) => ScenarioRecurringItem(
  id: id,
  amount: amount,
  currency: cur,
  period: period,
  nextChargeDate: next,
  isIncome: income,
  intervalDays: interval,
);

void main() {
  final today = DateTime(2026, 11, 14, 15, 30);

  test('boş veri: para birimi yok, hata yok', () {
    final r = _eng(today).project(items: const []);
    expect(r.currencies, isEmpty);
    expect(r.skippedIds, isEmpty);
    expect(r.startDate, DateTime.utc(2026, 11, 14));
  });

  test('tek aylık abonelik 30 günde bir kez', () {
    final r = _eng(
      today,
    ).project(items: [_item('monthly', DateTime(2026, 11, 20))]);
    final p = r.forCurrency('TRY')!;
    expect(p.subscriptionLoad, 100);
    expect(p.days[6].recurringOut, 100);
    expect(p.days.length, 30);
  });

  test('haftalık: 30 günde 5 tahsilat (bugün dahil)', () {
    final r = _eng(
      today,
    ).project(items: [_item('weekly', DateTime(2026, 11, 14))]);
    expect(r.forCurrency('TRY')!.subscriptionLoad, 500);
  });

  test('yıllık: 90 günde bir kez, 30 günde sıfır', () {
    final it = _item('yearly', DateTime(2027, 1, 10), amount: 1200);
    expect(
      _eng(today).project(items: [it]).forCurrency('TRY')?.subscriptionLoad,
      0,
    );
    expect(
      _eng(today)
          .project(items: [it], horizonDays: 90)
          .forCurrency('TRY')!
          .subscriptionLoad,
      1200,
    );
  });

  test('30 vs 90 gün: aylık 3 tahsilat', () {
    final it = _item('monthly', DateTime(2026, 11, 15));
    final r30 = _eng(today).project(items: [it]);
    final r90 = _eng(today).project(items: [it], horizonDays: 90);
    expect(r30.forCurrency('TRY')!.subscriptionLoad, 100);
    expect(r90.forCurrency('TRY')!.subscriptionLoad, 300);
    expect(r90.forCurrency('TRY')!.weeks.length, 13);
  });

  test('ay sonu sıkıştırma ve çapa güne dönüş (31 -> 28 -> 31)', () {
    final now = DateTime(2027, 1, 31);
    final r = _eng(now).project(
      items: [_item('monthly', DateTime(2027, 1, 31))],
      horizonDays: 80,
    );
    final days = r.forCurrency('TRY')!.days;
    final hits = [
      for (final d in days)
        if (d.recurringOut > 0) d.date,
    ];
    expect(hits, [
      DateTime.utc(2027, 1, 31),
      DateTime.utc(2027, 2, 28),
      DateTime.utc(2027, 3, 31),
    ]);
  });

  test('artık yıl: 29 Şubat 2028 çapası', () {
    final now = DateTime(2028, 1, 29);
    final r = _eng(now).project(
      items: [_item('monthly', DateTime(2028, 1, 29))],
      horizonDays: 40,
    );
    final hits = [
      for (final d in r.forCurrency('TRY')!.days)
        if (d.recurringOut > 0) d.date,
    ];
    expect(hits, [DateTime.utc(2028, 1, 29), DateTime.utc(2028, 2, 29)]);
  });

  test('yıllık 29 Şubat: artık olmayan yılda 28 Şubat', () {
    final now = DateTime(2028, 2, 1);
    final r = _eng(now).project(
      items: [_item('yearly', DateTime(2028, 2, 29))],
      horizonDays: 400,
    );
    final hits = [
      for (final d in r.forCurrency('TRY')!.days)
        if (d.recurringOut > 0) d.date,
    ];
    expect(hits, [DateTime.utc(2028, 2, 29), DateTime.utc(2029, 2, 28)]);
  });

  test('vadesi geçmiş kayıt ileri sarılır, geçmiş tahsilat üretilmez', () {
    final r = _eng(
      today,
    ).project(items: [_item('monthly', DateTime(2026, 8, 5))]);
    final p = r.forCurrency('TRY')!;
    expect(p.subscriptionLoad, 100);
    expect(p.days[21].date, DateTime.utc(2026, 12, 5));
    expect(p.days[21].recurringOut, 100);
  });

  test('karışık para birimi ayrı toplanır, sıralı çıkar', () {
    final r = _eng(today).project(
      items: [
        _item('monthly', DateTime(2026, 11, 15), cur: 'USD', id: 'u'),
        _item('monthly', DateTime(2026, 11, 15), cur: 'TRY', id: 't'),
      ],
    );
    expect(r.currencies.map((c) => c.currency), ['TRY', 'USD']);
    expect(r.forCurrency('USD')!.subscriptionLoad, 100);
    expect(r.forCurrency('TRY')!.subscriptionLoad, 100);
  });

  test('geçmiş harcama ortalaması ileri taşınır; pencere dışı sayılmaz', () {
    final r = _eng(today).project(
      items: const [],
      history: [
        ScenarioSpendSample(
          date: DateTime(2026, 11, 1),
          amount: 900,
          currency: 'TRY',
        ),
        ScenarioSpendSample(
          date: DateTime(2026, 1, 1), // pencere dışı
          amount: 5000,
          currency: 'TRY',
        ),
        ScenarioSpendSample(
          date: DateTime(2026, 11, 14), // bugün: dahil değil
          amount: 777,
          currency: 'TRY',
        ),
      ],
    );
    final p = r.forCurrency('TRY')!;
    expect(p.variableSpend, 300); // 900/90*30
    expect(p.days.first.variableOut, 10);
    expect(p.netFlow, -300);
  });

  test('gelir ve gider net akışta ayrışır', () {
    final r = _eng(today).project(
      items: [
        _item('monthly', DateTime(2026, 11, 20), amount: 5000, income: true),
        _item('monthly', DateTime(2026, 11, 21), amount: 300, id: 'b'),
      ],
    );
    final p = r.forCurrency('TRY')!;
    expect(p.recurringIncome, 5000);
    expect(p.subscriptionLoad, 300);
    expect(p.netFlow, 4700);
  });

  test('nextChargeDate null: atlanır ve raporlanır', () {
    final r = _eng(today).project(items: [_item('monthly', null, id: 'x')]);
    expect(r.skippedIds, ['x']);
    expect(r.currencies, isEmpty);
  });

  test('aynı girdi iki kez aynı çıktı', () {
    final items = [
      _item('weekly', DateTime(2026, 11, 16), amount: 33.33),
      _item('custom', DateTime(2026, 11, 18), interval: 10, id: 'c'),
    ];
    final a = _eng(today).project(items: items, horizonDays: 90);
    final b = _eng(today).project(items: items, horizonDays: 90);
    final pa = a.forCurrency('TRY')!;
    final pb = b.forCurrency('TRY')!;
    expect(pa.subscriptionLoad, pb.subscriptionLoad);
    expect(
      [for (final d in pa.days) d.recurringOut],
      [for (final d in pb.days) d.recurringOut],
    );
  });

  test('saat enjeksiyonu: farklı saat farklı pencere', () {
    final it = _item('monthly', DateTime(2026, 12, 1));
    final early = _eng(DateTime(2026, 11, 14)).project(items: [it]);
    final late = _eng(DateTime(2026, 12, 2)).project(items: [it]);
    expect(early.forCurrency('TRY')!.subscriptionLoad, 100);
    // Vade geçmiş -> 1 Ocak, pencere [2 Ara, 1 Oca) dışında.
    expect(late.forCurrency('TRY')!.subscriptionLoad, 0);
    expect(early.startDate, isNot(late.startDate));
    // Bugün 1 Aralık: tahsilat bugün (indeks 0)
    final onDay = _eng(DateTime(2026, 12, 1, 23, 59)).project(items: [it]);
    expect(onDay.forCurrency('TRY')!.days.first.recurringOut, 100);
  });

  test('geçersiz girdi ArgumentError', () {
    expect(
      () => _eng(today).project(items: const [], horizonDays: 0),
      throwsArgumentError,
    );
    expect(
      () => _eng(
        today,
      ).project(items: [_item('monthly', DateTime(2026, 11, 20), amount: -1)]),
      throwsArgumentError,
    );
    expect(
      () =>
          _eng(today).project(items: [_item('hourly', DateTime(2026, 11, 20))]),
      throwsArgumentError,
    );
    expect(
      () =>
          _eng(today).project(items: [_item('custom', DateTime(2026, 11, 20))]),
      throwsArgumentError,
    );
  });
}

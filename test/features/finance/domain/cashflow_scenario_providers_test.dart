// LIFE-P1-03b — SubscriptionView/DailyFinanceEntry -> senaryo motoru girdisi
// eşlemesi ve 30/90 gün provider'ları.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/finance/providers/cashflow_scenario_providers.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

class _FakeRepo extends FinanceRepository {
  _FakeRepo(this.entries);
  final List<DailyFinanceEntry> entries;
  int calls = 0;

  @override
  Future<void> ensureBoxOpen() async {}

  @override
  List<DailyFinanceEntry> listEntriesByDate(DateTime date) {
    calls++;
    return entries
        .where(
          (e) =>
              e.date.year == date.year &&
              e.date.month == date.month &&
              e.date.day == date.day,
        )
        .toList();
  }
}

SubscriptionView _sub(
  String id, {
  double amount = 100,
  String period = 'monthly',
  String currency = 'TRY',
  String? next = '2026-06-10',
  String txType = 'expense',
  String title = 'Sub',
  String category = 'cat',
}) => SubscriptionView(
  id: id,
  title: title,
  amount: amount,
  period: period,
  category: category,
  currency: currency,
  nextChargeDate: next,
  txType: txType,
);

DailyFinanceEntry _entry(
  DateTime date,
  double amount, {
  String type = 'expense',
  String? note,
  String? category,
}) => DailyFinanceEntry(
  id: 'e-${date.toIso8601String()}-$amount-$type',
  date: date,
  type: type,
  amount: amount,
  note: note,
  category: category,
);

final _now = DateTime(2026, 6, 1, 15, 30);

ProviderContainer _container({
  List<SubscriptionView> subs = const [],
  List<DailyFinanceEntry> entries = const [],
  String currency = 'TRY',
  DateTime? now,
  _FakeRepo? repo,
}) {
  final r = repo ?? _FakeRepo(entries);
  final c = ProviderContainer(
    overrides: [
      clockProvider.overrideWithValue(FixedClock(now ?? _now)),
      financeRepoProvider.overrideWithValue(r),
      subscriptionsProvider.overrideWith((ref) async => subs),
      currencyCodeProvider.overrideWith((ref) async => currency),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  group('mapSubscriptionsToScenarioItems', () {
    test('tek abonelik: periyot, tutar, para birimi, tarih eşlenir', () {
      final m = mapSubscriptionsToScenarioItems([
        _sub('a', amount: 49.9, period: 'weekly', currency: 'USD'),
      ]);
      expect(m.skippedIds, isEmpty);
      final i = m.items.single;
      expect(i.id, 'a');
      expect(i.amount, 49.9);
      expect(i.currency, 'USD');
      expect(i.period, 'weekly');
      expect(i.isIncome, isFalse);
      expect(i.nextChargeDate, DateTime.utc(2026, 6, 10));
    });

    test('income txType gelir; eksik tarih motora null geçer', () {
      final m = mapSubscriptionsToScenarioItems([
        _sub('s', txType: 'income', next: null),
      ]);
      expect(m.items.single.isIncome, isTrue);
      expect(m.items.single.nextChargeDate, isNull);
    });

    test('bilinmeyen/custom periyot, bozuk tarih, geçersiz tutar atlanır', () {
      final m = mapSubscriptionsToScenarioItems([
        _sub('x', period: 'fortnightly'),
        _sub('c', period: 'custom'),
        _sub('d', next: 'yarın'),
        _sub('n', amount: -1),
        _sub('f', amount: double.nan),
        _sub('ok'),
      ]);
      expect(m.skippedIds, ['x', 'c', 'd', 'n', 'f']);
      expect(m.items.map((e) => e.id), ['ok']);
    });
  });

  group('mapEntriesToSpendSamples', () {
    final today = DateTime(2026, 6, 1);

    test('yalnız expense; gelir/birikim/yatırım dışlanır', () {
      final s = mapEntriesToSpendSamples(
        [
          _entry(DateTime(2026, 5, 30), 10),
          _entry(DateTime(2026, 5, 30), 500, type: 'income'),
          _entry(DateTime(2026, 5, 30), 20, type: 'savings'),
          _entry(DateTime(2026, 5, 30), 30, type: 'investment_allocation'),
        ],
        currency: 'TRY',
        today: today,
      );
      expect(s.map((e) => e.amount), [10]);
      expect(s.single.currency, 'TRY');
    });

    test('tekrarlayan abonelik onay kaydı dışlanır, diğer gider kalır', () {
      final s = mapEntriesToSpendSamples(
        [
          _entry(DateTime(2026, 5, 20), 100, note: 'Netflix', category: 'cat'),
          _entry(DateTime(2026, 5, 21), 100, note: 'Market', category: 'cat'),
          _entry(DateTime(2026, 5, 22), 55, note: 'Netflix', category: 'cat'),
        ],
        currency: 'TRY',
        today: today,
        recurring: [_sub('n', title: 'netflix', amount: 100)],
      );
      expect(s.map((e) => e.amount), [100, 55]);
    });

    test('pencere dışı (bugün, gelecek, 90 gün öncesi) atlanır', () {
      final s = mapEntriesToSpendSamples(
        [
          _entry(DateTime(2026, 6, 1), 1),
          _entry(DateTime(2026, 6, 2), 2),
          _entry(DateTime(2026, 5, 31), 3),
          _entry(DateTime(2026, 3, 3), 4),
          _entry(DateTime(2026, 3, 1), 5),
        ],
        currency: 'TRY',
        today: today,
      );
      expect(s.map((e) => e.amount), [3, 4]);
    });
  });

  group('provider', () {
    test('boş veri: senaryo boş, 30 ve 90 gün ufku', () async {
      final c = _container();
      final r30 = await c.read(cashflowScenario30Provider.future);
      final r90 = await c.read(cashflowScenario90Provider.future);
      expect(r30.scenario.horizonDays, 30);
      expect(r90.scenario.horizonDays, 90);
      expect(r30.scenario.currencies, isEmpty);
      expect(r30.allSkippedIds, isEmpty);
    });

    test('tek abonelik + geçmiş harcama (aylık, 30 gün)', () async {
      final c = _container(
        subs: [_sub('a', next: '2026-06-10')],
        entries: [_entry(DateTime(2026, 5, 31), 90)],
      );
      final p = (await c.read(
        cashflowScenario30Provider.future,
      )).scenario.forCurrency('TRY')!;
      expect(p.subscriptionLoad, 100);
      expect(p.variableSpend, 30); // 90 / 90 gün * 30
    });

    test(
      'karışık para birimi ayrı projeksiyon; harcama profil birimine',
      () async {
        final c = _container(
          subs: [
            _sub('a', currency: 'TRY'),
            _sub('b', currency: 'USD', amount: 5),
          ],
          entries: [_entry(DateTime(2026, 5, 31), 90)],
        );
        final s = (await c.read(cashflowScenario30Provider.future)).scenario;
        expect(s.currencies.map((e) => e.currency), ['TRY', 'USD']);
        expect(s.forCurrency('USD')!.subscriptionLoad, 5);
        expect(s.forCurrency('USD')!.variableSpend, 0);
        expect(s.forCurrency('TRY')!.variableSpend, 30);
      },
    );

    test('tekrarlayan gider onay kaydı değişken harcamaya girmez', () async {
      final c = _container(
        subs: [_sub('a', title: 'Spor', amount: 90, category: 'cat')],
        entries: [
          _entry(DateTime(2026, 5, 31), 90, note: 'Spor', category: 'cat'),
        ],
      );
      final p = (await c.read(
        cashflowScenario30Provider.future,
      )).scenario.forCurrency('TRY')!;
      expect(p.variableSpend, 0);
    });

    test(
      'atlananlar: eşlenemeyen + motor skippedIds ayrı ayrı raporlanır',
      () async {
        final c = _container(
          subs: [
            _sub('bad', period: 'custom'),
            _sub('nodate', next: null),
          ],
        );
        final r = await c.read(cashflowScenario30Provider.future);
        expect(r.unmappedIds, ['bad']);
        expect(r.scenario.skippedIds, ['nodate']);
        expect(r.allSkippedIds, ['bad', 'nodate']);
      },
    );

    test(
      'saat enjeksiyonu: başlangıç ve pencere clockProvider ile kayar',
      () async {
        final subs = [_sub('a', next: '2026-06-10')];
        final early = _container(subs: subs, now: DateTime(2026, 6, 1));
        final late = _container(subs: subs, now: DateTime(2026, 6, 11));
        final e = (await early.read(
          cashflowScenario30Provider.future,
        )).scenario;
        final l = (await late.read(cashflowScenario30Provider.future)).scenario;
        expect(e.startDate, DateTime.utc(2026, 6, 1));
        expect(l.startDate, DateTime.utc(2026, 6, 11));
        expect(e.forCurrency('TRY')!.subscriptionLoad, 100);
        // 6/10 vadesi geçmiş -> bir sonraki 7/10 (6/11..7/10 penceresinde)
        expect(l.forCurrency('TRY')!.subscriptionLoad, 100);
      },
    );

    test('aynı girdi -> aynı çıktı; depo 90 gün taranır', () async {
      final repo = _FakeRepo([_entry(DateTime(2026, 5, 31), 45)]);
      final subs = [_sub('a')];
      final a = await _container(
        subs: subs,
        repo: repo,
      ).read(cashflowScenario90Provider.future);
      final b = await _container(
        subs: subs,
        repo: repo,
      ).read(cashflowScenario90Provider.future);
      final pa = a.scenario.forCurrency('TRY')!;
      final pb = b.scenario.forCurrency('TRY')!;
      expect(pa.netFlow, pb.netFlow);
      expect(pa.subscriptionLoad, pb.subscriptionLoad);
      expect(pa.days.length, 90);
      expect(repo.calls, kCashflowHistoryDays * 2);
    });
  });
}

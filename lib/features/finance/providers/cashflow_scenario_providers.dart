import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';

import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/finance/domain/services/cashflow_scenario_engine.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

/// LIFE-P1-03b — mevcut finans kayıtlarını [CashflowScenarioEngine] girdisine
/// eşleyen katman + 30/90 gün provider'ları. UI, kalıcılık, şema YOK.

/// Geçmiş değişken harcama penceresi (gün) — motorun varsayılanıyla aynı.
const int kCashflowHistoryDays = 90;

/// Abonelik eşlemesinin sonucu: motora giden kalemler + eşlenemeyen kimlikler.
class ScenarioItemMapping {
  const ScenarioItemMapping({required this.items, required this.skippedIds});

  final List<ScenarioRecurringItem> items;

  /// Eşlenemeyen (bilinmeyen/`custom` periyot, geçersiz tutar, ayrıştırılamayan
  /// tarih) kayıtların kimlikleri. `nextChargeDate == null` olanlar motora
  /// geçer; onları motor kendi `skippedIds`'ine yazar.
  final List<String> skippedIds;
}

/// `SubscriptionView` → motor girdisi. Saf fonksiyon; giriş sırası korunur.
///
/// - `txType == 'income'` → gelir; diğer her şey gider.
/// - `custom` periyot atlanır (görünümde `intervalDays` yok).
/// - Tarih `YYYY-MM-DD` (saat kısmı varsa yalnız tarih alınır).
ScenarioItemMapping mapSubscriptionsToScenarioItems(
  Iterable<SubscriptionView> subs,
) {
  final items = <ScenarioRecurringItem>[];
  final skipped = <String>[];
  for (final s in subs) {
    if (!CashflowScenarioEngine.supportedPeriods.contains(s.period) ||
        s.period == 'custom' ||
        !s.amount.isFinite ||
        s.amount < 0 ||
        s.currency.trim().isEmpty) {
      skipped.add(s.id);
      continue;
    }
    DateTime? next;
    final raw = s.nextChargeDate;
    if (raw != null && raw.trim().isNotEmpty) {
      final parsed = DateTime.tryParse(raw.trim());
      if (parsed == null) {
        skipped.add(s.id);
        continue;
      }
      next = DateTime.utc(parsed.year, parsed.month, parsed.day);
    }
    items.add(
      ScenarioRecurringItem(
        id: s.id,
        amount: s.amount,
        currency: s.currency,
        period: s.period,
        nextChargeDate: next,
        isIncome: s.txType == 'income',
      ),
    );
  }
  return ScenarioItemMapping(items: items, skippedIds: skipped);
}

/// `DailyFinanceEntry` → değişken harcama örnekleri.
///
/// Yalnız `type == expense` (gelir, birikim ve yatırım ayrımı alan
/// semantiğinden: `FinanceEntryType`). Girdilerin para birimi yoktur →
/// [currency] (profil para birimi) kullanılır. Tekrarlayan gider onayı
/// (`RecurringService.confirm`) `note = abonelik başlığı`, aynı tutar ve
/// kategoriyle kayıt yazar; bu kayıtlar [recurring] ile eşleşirse
/// dışlanır (çifte sayım yok). `[today-historyDays, today)` dışı atlanır.
List<ScenarioSpendSample> mapEntriesToSpendSamples(
  Iterable<DailyFinanceEntry> entries, {
  required String currency,
  required DateTime today,
  Iterable<SubscriptionView> recurring = const [],
  int historyDays = kCashflowHistoryDays,
}) {
  final day = DateTime.utc(today.year, today.month, today.day);
  final start = day.subtract(Duration(days: historyDays));
  final keys = <String>{
    for (final s in recurring)
      if (s.txType != 'income') _recurringKey(s.title, s.amount, s.category),
  };
  final out = <ScenarioSpendSample>[];
  for (final e in entries) {
    if (e.type != FinanceEntryType.expense) continue;
    if (!e.amount.isFinite || e.amount < 0) continue;
    final d = DateTime.utc(e.date.year, e.date.month, e.date.day);
    if (d.isBefore(start) || !d.isBefore(day)) continue;
    final note = e.note;
    if (note != null &&
        keys.contains(_recurringKey(note, e.amount, e.category ?? ''))) {
      continue;
    }
    out.add(ScenarioSpendSample(date: d, amount: e.amount, currency: currency));
  }
  return out;
}

String _recurringKey(String title, double amount, String category) =>
    '${title.trim().toLowerCase()}|${amount.toStringAsFixed(2)}|$category';

/// Senaryo + eşleme sırasında atlanan kimlikler (UI için tek paket).
class CashflowScenarioResult {
  const CashflowScenarioResult({
    required this.scenario,
    required this.unmappedIds,
  });

  final CashflowScenario scenario;

  /// Eşlenemeyen abonelik kimlikleri; motorun `scenario.skippedIds`'inden ayrı.
  final List<String> unmappedIds;

  /// Her iki atlama kümesi (sıralı, tekrarsız).
  List<String> get allSkippedIds =>
      {...unmappedIds, ...scenario.skippedIds}.toList();
}

/// Geçmiş 90 günün (bugün hariç) kayıtları. Depo: `financeRepoProvider`;
/// testte depo ya da bu provider override edilir.
final cashflowHistoryEntriesProvider =
    FutureProvider.autoDispose<List<DailyFinanceEntry>>((ref) async {
      ref.watch(appDayProvider);
      final repo = ref.watch(financeRepoProvider);
      final now = ref.watch(clockProvider).now();
      final today = DateTime(now.year, now.month, now.day);
      await repo.ensureBoxOpen();
      final out = <DailyFinanceEntry>[];
      for (var i = 1; i <= kCashflowHistoryDays; i++) {
        out.addAll(
          repo.listEntriesByDate(
            DateTime(today.year, today.month, today.day - i),
          ),
        );
      }
      return out;
    });

Future<CashflowScenarioResult> _build(Ref ref, int horizon) async {
  final all = await ref.watch(subscriptionsProvider.future);
  // An amount that waits for a choice, without a common one, is told like
  // one the projection cannot place.
  final subs = [
    for (final s in all)
      if (s.counted) s,
  ];
  final entries = await ref.watch(cashflowHistoryEntriesProvider.future);
  final currency = await ref.watch(currencyCodeProvider.future);
  final clock = ref.watch(clockProvider);
  final mapping = mapSubscriptionsToScenarioItems(subs);
  final history = mapEntriesToSpendSamples(
    entries,
    currency: currency,
    today: clock.now(),
    recurring: subs,
  );
  final scenario = CashflowScenarioEngine(clock).project(
    items: mapping.items,
    history: history,
    horizonDays: horizon,
    historyWindowDays: kCashflowHistoryDays,
  );
  return CashflowScenarioResult(
    scenario: scenario,
    unmappedIds: [
      ...mapping.skippedIds,
      for (final s in all)
        if (!s.counted) s.id,
    ],
  );
}

final cashflowScenario30Provider =
    FutureProvider.autoDispose<CashflowScenarioResult>(
      (ref) => _build(ref, 30),
    );

final cashflowScenario90Provider =
    FutureProvider.autoDispose<CashflowScenarioResult>(
      (ref) => _build(ref, 90),
    );

/// Nakit akışı girişinin görünürlüğü; varsayılan derleme bayrağından gelir,
/// testte geçersiz kılınır.
final cashflowForecastEnabledProvider = Provider<bool>(
  (_) => kCashflowForecast,
);

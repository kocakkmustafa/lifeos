import 'dart:math' as math;

import 'package:lifeos/domain/core/clock.dart';

/// LIFE-P1-03 — deterministik 30/90 gün nakit akışı senaryo motoru.
///
/// Saf Dart: kalıcılık, ağ, rastgelelik YOK. Saat yalnız enjekte edilen
/// [Clock]'tan okunur; aynı girdi + aynı saat → aynı çıktı. Takvim
/// hesabı UTC "tarih-only" ile yapılır (cihaz saat dilimi / DST etkisiz).
///
/// Para birimleri ASLA toplanmaz: sonuç para birimi başına ayrı gelir.
///
/// Varsayımlar (dar yorum):
/// - Pencere [bugün, bugün + horizon) — bugün dahil.
/// - Vadesi geçmiş `nextChargeDate` ilk gelecek/bugün vadesine sarılır
///   (sessiz çoklu geçmiş tahsilat üretilmez).
/// - `nextChargeDate == null` olan kayıt projeksiyona girmez, [skippedIds]'e yazılır.
/// - Değişken harcama = geçmiş [historyWindowDays] günün günlük ortalaması;
///   çağıran yalnız tekrarlayan olmayan giderleri vermelidir (çifte sayım yok).
/// - LIFE-P2-01 aralık: değişken harcama için NET aralığı (`low/base/high`)
///   üretilir. Yöntem: "ortalama ± 1 standart sapma". Günlük harcama toplamları
///   (harcamasız günler 0 sayılır) `historyWindowDays` pencerelerinde örnek
///   ortalaması μ ve örnek standart sapması σ ile özetlenir; N günlük toplam
///   için aralık `N·μ ± σ·√N` (günler bağımsız varsayımı), alt sınır 0'a
///   kırpılır. Abonelik ve gelir sabit kabul edilir. Rastgelelik/Monte Carlo yok.
///   Harcama kaydı olan farklı gün sayısı [minRangeDataDays]'den azsa aralık
///   üretilmez (`rangeInsufficientData == true`, `netRange == null`).
/// - Aylık/üç aylık/yıllık adım, ilk vadenin gününe çapalıdır; kısa ayda
///   ay sonuna sıkıştırılır, sonraki uygun ayda çapa güne döner.
class CashflowScenarioEngine {
  const CashflowScenarioEngine(this._clock);

  final Clock _clock;

  /// Aralık için gereken en az "harcama kaydı olan gün" sayısı.
  static const int minRangeDataDays = 14;

  static const Set<String> supportedPeriods = {
    'daily',
    'weekly',
    'biweekly',
    'monthly',
    'quarterly',
    'yearly',
    'custom',
  };

  CashflowScenario project({
    required List<ScenarioRecurringItem> items,
    List<ScenarioSpendSample> history = const [],
    int horizonDays = 30,
    int historyWindowDays = 90,
  }) {
    if (horizonDays <= 0) {
      throw ArgumentError.value(horizonDays, 'horizonDays', 'must be > 0');
    }
    if (historyWindowDays <= 0) {
      throw ArgumentError.value(
        historyWindowDays,
        'historyWindowDays',
        'must be > 0',
      );
    }
    final now = _clock.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final end = today.add(Duration(days: horizonDays));
    final histStart = today.subtract(Duration(days: historyWindowDays));

    final currencies = <String>{};
    final skipped = <String>[];
    // currency -> dayIndex -> [out, in]
    final outByCur = <String, List<double>>{};
    final inByCur = <String, List<double>>{};
    final variableByCur = <String, double>{};
    // currency -> gün (UTC epoch günü) -> o günün harcama toplamı
    final dailyByCur = <String, Map<int, double>>{};

    List<double> bucket(Map<String, List<double>> m, String c) =>
        m.putIfAbsent(c, () => List<double>.filled(horizonDays, 0));

    for (final it in items) {
      _validateItem(it);
      if (it.nextChargeDate == null) {
        skipped.add(it.id);
        continue;
      }
      currencies.add(it.currency);
      final target = it.isIncome
          ? bucket(inByCur, it.currency)
          : bucket(outByCur, it.currency);
      final first = DateTime.utc(
        it.nextChargeDate!.year,
        it.nextChargeDate!.month,
        it.nextChargeDate!.day,
      );
      var k = 0;
      var due = _occurrence(first, it, k);
      while (due.isBefore(today)) {
        k++;
        due = _occurrence(first, it, k);
      }
      while (due.isBefore(end)) {
        target[due.difference(today).inDays] += it.amount;
        k++;
        due = _occurrence(first, it, k);
      }
    }

    for (final s in history) {
      if (!s.amount.isFinite || s.amount < 0) {
        throw ArgumentError.value(s.amount, 'amount', 'invalid spend sample');
      }
      final d = DateTime.utc(s.date.year, s.date.month, s.date.day);
      if (d.isBefore(histStart) || !d.isBefore(today)) continue;
      currencies.add(s.currency);
      variableByCur[s.currency] = (variableByCur[s.currency] ?? 0) + s.amount;
      final dayKey = d.difference(histStart).inDays;
      final perDay = dailyByCur.putIfAbsent(s.currency, () => <int, double>{});
      perDay[dayKey] = (perDay[dayKey] ?? 0) + s.amount;
    }

    final sorted = currencies.toList()..sort();
    final result = <CurrencyProjection>[];
    for (final c in sorted) {
      final out = outByCur[c] ?? List<double>.filled(horizonDays, 0);
      final inc = inByCur[c] ?? List<double>.filled(horizonDays, 0);
      final dailyVar = (variableByCur[c] ?? 0) / historyWindowDays;
      final days = <ProjectedDay>[];
      for (var i = 0; i < horizonDays; i++) {
        days.add(
          ProjectedDay(
            date: today.add(Duration(days: i)),
            recurringOut: _r(out[i]),
            recurringIn: _r(inc[i]),
            variableOut: _r(dailyVar),
          ),
        );
      }
      final weeks = <ProjectedWeek>[];
      for (var s = 0; s < horizonDays; s += 7) {
        final slice = days.sublist(
          s,
          s + 7 > horizonDays ? horizonDays : s + 7,
        );
        weeks.add(
          ProjectedWeek(
            startDate: slice.first.date,
            days: slice.length,
            recurringOut: _r(_sum(slice.map((d) => d.recurringOut))),
            recurringIn: _r(_sum(slice.map((d) => d.recurringIn))),
            variableOut: _r(_sum(slice.map((d) => d.variableOut))),
          ),
        );
      }
      final perDay = dailyByCur[c] ?? const <int, double>{};
      final dataDays = perDay.length;
      final recurringNet = _sum(inc) - _sum(out);
      final variableTotal = dailyVar * horizonDays;
      NetRange? range;
      if (dataDays >= minRangeDataDays) {
        final n = historyWindowDays;
        final mean = (variableByCur[c] ?? 0) / n;
        var sq = 0.0;
        for (final v in perDay.values) {
          sq += (v - mean) * (v - mean);
        }
        // Harcamasız (n - dataDays) gün 0 değerinde: her biri mean² katar.
        sq += (n - dataDays) * mean * mean;
        final sd = n > 1 ? math.sqrt(sq / (n - 1)) : 0.0;
        final spread = sd * math.sqrt(horizonDays);
        final lowSpend = math.max(0.0, variableTotal - spread);
        final highSpend = variableTotal + spread;
        range = NetRange(
          low: _r(recurringNet - highSpend),
          base: _r(recurringNet - variableTotal),
          high: _r(recurringNet - lowSpend),
        );
      }
      result.add(
        CurrencyProjection(
          currency: c,
          rangeDataDays: dataDays,
          netRange: range,
          days: List.unmodifiable(days),
          weeks: List.unmodifiable(weeks),
          subscriptionLoad: _r(_sum(out)),
          recurringIncome: _r(_sum(inc)),
          variableSpend: _r(dailyVar * horizonDays),
        ),
      );
    }
    return CashflowScenario(
      startDate: today,
      horizonDays: horizonDays,
      currencies: List.unmodifiable(result),
      skippedIds: List.unmodifiable(skipped),
    );
  }

  void _validateItem(ScenarioRecurringItem it) {
    if (!it.amount.isFinite || it.amount < 0) {
      throw ArgumentError.value(it.amount, 'amount', 'invalid item amount');
    }
    if (!supportedPeriods.contains(it.period)) {
      throw ArgumentError.value(it.period, 'period', 'unsupported period');
    }
    if (it.period == 'custom' && (it.intervalDays ?? 0) <= 0) {
      throw ArgumentError.value(
        it.intervalDays,
        'intervalDays',
        'custom needs > 0',
      );
    }
  }

  DateTime _occurrence(DateTime first, ScenarioRecurringItem it, int k) {
    switch (it.period) {
      case 'daily':
        return first.add(Duration(days: k));
      case 'weekly':
        return first.add(Duration(days: 7 * k));
      case 'biweekly':
        return first.add(Duration(days: 14 * k));
      case 'custom':
        return first.add(Duration(days: it.intervalDays! * k));
      case 'monthly':
        return _addMonths(first, k);
      case 'quarterly':
        return _addMonths(first, 3 * k);
      default: // yearly
        return _addMonths(first, 12 * k);
    }
  }

  static DateTime _addMonths(DateTime anchor, int months) {
    final total = anchor.year * 12 + (anchor.month - 1) + months;
    final y = total ~/ 12;
    final m = total % 12 + 1;
    final maxDay = DateTime.utc(y, m + 1, 0).day;
    return DateTime.utc(y, m, anchor.day > maxDay ? maxDay : anchor.day);
  }

  static double _sum(Iterable<double> xs) {
    var t = 0.0;
    for (final x in xs) {
      t += x;
    }
    return t;
  }

  static double _r(double v) => (v * 100).roundToDouble() / 100;
}

/// Tekrarlayan kayıt girdisi (abonelik/fatura/kira/maaş). Domain'e özgü;
/// provider/UI tiplerine bağlı değildir.
class ScenarioRecurringItem {
  const ScenarioRecurringItem({
    required this.id,
    required this.amount,
    required this.currency,
    required this.period,
    required this.nextChargeDate,
    this.isIncome = false,
    this.intervalDays,
  });

  final String id;
  final double amount;
  final String currency;
  final String period;
  final DateTime? nextChargeDate;
  final bool isIncome;
  final int? intervalDays;
}

/// Geçmiş (tekrarlayan olmayan) harcama örneği.
class ScenarioSpendSample {
  const ScenarioSpendSample({
    required this.date,
    required this.amount,
    required this.currency,
  });

  final DateTime date;
  final double amount;
  final String currency;
}

class ProjectedDay {
  const ProjectedDay({
    required this.date,
    required this.recurringOut,
    required this.recurringIn,
    required this.variableOut,
  });

  final DateTime date;
  final double recurringOut;
  final double recurringIn;
  final double variableOut;

  double get net => recurringIn - recurringOut - variableOut;
}

class ProjectedWeek {
  const ProjectedWeek({
    required this.startDate,
    required this.days,
    required this.recurringOut,
    required this.recurringIn,
    required this.variableOut,
  });

  final DateTime startDate;
  final int days;
  final double recurringOut;
  final double recurringIn;
  final double variableOut;

  double get net => recurringIn - recurringOut - variableOut;
}

class CurrencyProjection {
  const CurrencyProjection({
    required this.currency,
    required this.days,
    required this.weeks,
    required this.subscriptionLoad,
    required this.recurringIncome,
    required this.variableSpend,
    this.rangeDataDays = 0,
    this.netRange,
  });

  final String currency;

  /// Harcama kaydı olan farklı gün sayısı (aralık yeterlilik ölçüsü).
  final int rangeDataDays;

  /// LIFE-P2-01 — olası net aralığı; yeterli veri yoksa `null`.
  final NetRange? netRange;

  /// Aralık için veri yetersiz mi (harcama günü < `minRangeDataDays`).
  bool get rangeInsufficientData => netRange == null;
  final List<ProjectedDay> days;
  final List<ProjectedWeek> weeks;

  /// Pencere içindeki tekrarlayan GİDER toplamı.
  final double subscriptionLoad;
  final double recurringIncome;
  final double variableSpend;

  double get netFlow =>
      (((recurringIncome - subscriptionLoad - variableSpend) * 100)
          .roundToDouble()) /
      100;
}

/// Net nakit akışı için olası aralık (`low <= base <= high`). Tahmindir.
class NetRange {
  const NetRange({required this.low, required this.base, required this.high});

  final double low;
  final double base;
  final double high;
}

class CashflowScenario {
  const CashflowScenario({
    required this.startDate,
    required this.horizonDays,
    required this.currencies,
    required this.skippedIds,
  });

  final DateTime startDate;
  final int horizonDays;
  final List<CurrencyProjection> currencies;
  final List<String> skippedIds;

  CurrencyProjection? forCurrency(String c) {
    for (final p in currencies) {
      if (p.currency == c) return p;
    }
    return null;
  }
}

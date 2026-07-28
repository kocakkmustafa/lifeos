import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/summary_providers.dart';
import 'package:lifeos/domain/summary/entities/monthly_summary.dart';

/// v2 L-070 — `/monthly` ekranının özet motoru bağlantısı.
///
/// `MonthlySummaries` tablosu YAZILIYOR ama lib içinde **okuyucusu yoktu**:
/// `/monthly` yalnız kategori takipçisi takvimini (`categoryEntriesProvider`)
/// gösteriyordu. Yani paywall'da Plus/Pro'ya PARALI satılan "Aylık özet"
/// satırının arkasındaki hesap hattı kimsenin görmediği bir tabloya
/// yazıyordu. Bu provider o boşluğu kapatır.
///
/// Haftalık ekranla aynı kendini-onaran desen: satır yoksa o AYIN haftaları
/// talep anında hesaplatılır (aylık kol haftalık yazımın ardından koşar),
/// sonra tekrar okunur.

/// ⚠️ AY ATAMASI HAFTA BAŞLANGICINA GÖRE (adversarial tur, 2026-07-28).
/// `SummaryRepository.getWeeklySummariesForMonth` `weekStartDate LIKE 'YYYY-MM-%'`
/// kullanıyor; yani 31 Ağustos'ta başlayan hafta 1-6 Eylül'ü taşır ve
/// AĞUSTOS'a sayılır, 1-2 Ağustos (Cmt/Paz) ise Temmuz'a. Toplamlar bu
/// yüzden takvim ayıyla birebir örtüşmez. Motorun mevcut davranışı bu;
/// L-070 onu ilk kez kullanıcıya gösterdiği için ekran başlığı da bunu
/// SÖYLÜYOR ("Bu ay başlayan haftalar") — sessizce ay adı kullanmıyoruz.
/// Gün-bazlı takvim ayı toplamı ayrı bir iş: DEFTER L-078.
///
/// Ayın içindeki tüm Pazartesi'ler. Gün aritmetiği `DateTime(y, m, d + 7)` —
/// `Duration(days: 7)` DST sınırında gün kaydırıyor.
List<DateTime> mondaysOfMonth(int year, int month) {
  final first = DateTime(year, month, 1);
  final firstMonday = DateTime(year, month, 1 + (8 - first.weekday) % 7);
  final out = <DateTime>[];
  // Ayın ilk gününü içeren hafta da bu aya girdiği için bir hafta geriden
  // başlanır; aksi hâlde ayın ilk günleri hiçbir haftaya düşmezdi.
  var d = DateTime(firstMonday.year, firstMonday.month, firstMonday.day - 7);
  while (d.month == month || d.isBefore(first)) {
    out.add(d);
    d = DateTime(d.year, d.month, d.day + 7);
    if (d.year > year || (d.year == year && d.month > month)) break;
  }
  return out;
}

final monthlySummaryProvider = FutureProvider.autoDispose
    .family<MonthlySummary?, String>((ref, month) async {
  final repo = ref.watch(summaryRepositoryProvider);
  final orchestrator = ref.watch(summaryOrchestratorProvider);

  final parts = month.split('-');
  final year = int.tryParse(parts.first);
  final m = parts.length > 1 ? int.tryParse(parts[1]) : null;
  if (year == null || m == null) return null;

  // Haftaları tazele — aylık kol haftalık yazımın ardından koşar.
  await orchestrator.recomputeForDates(mondaysOfMonth(year, m).toSet());
  return repo.getMonthlySummary(month);
});

/// Sıfırlarla dolu bir kart "veri yok"tan farklı bir şey iddia etmemeli.
bool monthlySummaryHasData(MonthlySummary? s) {
  if (s == null) return false;
  num v(String key) => s.metrics[key] as num? ?? 0;
  return v('health_water_sum') > 0 ||
      v('health_sleep_avg') > 0 ||
      v('health_active_sum') > 0 ||
      v('study_minutes_sum') > 0 ||
      v('routines_completed') > 0 ||
      v('habits_completed') > 0;
}

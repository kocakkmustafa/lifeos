import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/summary_providers.dart';
import 'package:lifeos/domain/summary/entities/monthly_summary.dart';
import 'package:lifeos/domain/summary/services/weekly_summary_calculator.dart';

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

/// v2 L-078 (2026-07-29): AY ATAMASI ARTIK GÜN-BAZLI. Orkestratörün
/// `recomputeMonth`'u takvim ayının ham loglarını [1..son gün] aralığıyla
/// sorgular — 31 Ağustos'ta başlayan haftanın Eylül günleri artık Eylül'e
/// sayılır. Eski hafta-bazlı satırlar hash uyuşmadığı için ilk görüntülemede
/// gün-bazlı içerikle kendiliğinden üzerine yazılır. Ekran başlığı da
/// "Bu ay başlayan haftalar"dan gerçek "Ay özeti"ne döndü.
///
/// Ayın içindeki tüm Pazartesi'ler (haftalık satırların kendini-onarımı
/// için). Gün aritmetiği `DateTime(y, m, d + 7)` — `Duration(days: 7)` DST
/// sınırında gün kaydırıyor.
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

      // Haftalık satırları tazele (/weekly de bu aydan beslenir), sonra aylık
      // özeti GÜN-BAZLI yeniden hesapla — haftalar değişmemiş olsa bile eski
      // hafta-bazlı aylık satır hash uyuşmazlığıyla güncellenir (L-078).
      await orchestrator.recomputeForDates(mondaysOfMonth(year, m).toSet());
      await orchestrator.recomputeMonth(month);
      return repo.getMonthlySummary(month);
    });

/// Sıfırlarla dolu bir kart "veri yok"tan farklı bir şey iddia etmemeli.
///
/// L-078: aylık metrik anahtarları artık haftalıkla ORTAK
/// (`WeeklySummaryCalculator.k*`) — eski hafta-toplama yolunun
/// `health_active_sum` anahtarı yerine `health_active_minutes` okunur.
bool monthlySummaryHasData(MonthlySummary? s) {
  if (s == null) return false;
  num v(String key) => s.metrics[key] as num? ?? 0;
  return v(WeeklySummaryCalculator.kWaterSum) > 0 ||
      v(WeeklySummaryCalculator.kSleepAvg) > 0 ||
      v(WeeklySummaryCalculator.kActiveMinutes) > 0 ||
      v(WeeklySummaryCalculator.kStudyMinutes) > 0 ||
      v(WeeklySummaryCalculator.kRoutinesCompleted) > 0 ||
      v(WeeklySummaryCalculator.kHabitsCompleted) > 0;
}

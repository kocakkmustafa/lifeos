import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/account_scope_provider.dart';
import 'package:lifeos/app/di/summary_providers.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/summary/entities/weekly_summary.dart';
import 'package:lifeos/domain/summary/services/weekly_summary_calculator.dart';

/// `/weekly` — haftalık özet ekranının veri katmanı (v2 L-044).
///
/// Ekran bundan ÖNCE 0 provider'lı 60 satırdı: üç bölüm de koşulsuz
/// `EmptyState` gösteriyor ama metinleri *"…takip ettikçe burada belirir"*
/// diyordu. Motorun kendisi (`SummaryOrchestrator` + `WeeklySummaryCalculator`)
/// zaten yazılmıştı — ama üretimde HİÇ koşmuyordu: onu tetikleyen
/// `summaryEventListenerProvider`'ın lib içinde tek bir izleyicisi yoktu,
/// dolayısıyla Riverpod dinleyiciyi hiç kurmuyordu (L-042 deseni: yazılmış
/// ama 0 çağıranlı motor).

// ─── Hafta imleci ───────────────────────────────────────────────────────────

DateTime mondayOf(DateTime d) =>
    DateTime(d.year, d.month, d.day - (d.weekday - 1));

/// Görüntülenen haftanın Pazartesi'si.
///
/// Gün aritmetiği `DateTime(y, m, d ± 7)` ile yapılır — `Duration(days: 7)`
/// DST sınırında saat kaydırıp günü bir öne/arkaya atabiliyor (defterdeki
/// "DST gün yürüyüşü" tuzağı).
class WeekCursor extends Notifier<DateTime> {
  final _week = ChosenDay();

  DateTime get _current => mondayOf(ref.read(appDayProvider));

  @override
  DateTime build() => _week.resolve(mondayOf(ref.watch(appDayProvider)));

  void _show(DateTime monday) {
    _week.choose(monday, current: _current);
    state = monday;
  }

  void prev() => _show(DateTime(state.year, state.month, state.day - 7));

  /// İleri gitmek yalnız içinde bulunulan haftaya KADAR mümkün — gelecek
  /// haftanın özeti diye bir şey yok.
  void next() {
    final candidate = DateTime(state.year, state.month, state.day + 7);
    if (candidate.isAfter(_current)) return;
    _show(candidate);
  }
}

final weekCursorProvider = NotifierProvider<WeekCursor, DateTime>(
  WeekCursor.new,
);

/// İmleç bu haftada mı (ileri oku pasifleştirmek için).
final weekCursorAtCurrentProvider = Provider<bool>((ref) {
  final cursor = ref.watch(weekCursorProvider);
  return !cursor.isBefore(mondayOf(ref.watch(appDayProvider)));
});

// ─── Haftalık özet ──────────────────────────────────────────────────────────

/// Verilen haftanın (Pazartesi, `YYYY-MM-DD`) özeti.
///
/// Satır yoksa O HAFTA İÇİN talep anında hesaplatılır. Motor olay hattıyla
/// besleniyor; ama hat bugüne kadar hiç koşmadığı için mevcut kullanıcıların
/// GEÇMİŞ haftalarında satır yok. Açılışta topyekûn geri-doldurma yerine
/// görüntülenen hafta hesaplanır — sınırlı iş (haftada 5 sorgu), açılışa
/// maliyet bindirmez ve gezinildikçe kendini onarır.
///
/// Hiç ham kaydı olmayan hafta için satır AÇILMAZ (orkestratördeki koruma) —
/// dönen `null`/sıfır-sayım ekranda dürüst boş durum olur.
final weeklySummaryProvider = FutureProvider.autoDispose
    .family<WeeklySummary?, String>((ref, weekStart) async {
      final repo = ref.watch(summaryRepositoryProvider);
      // `ref` await'ten SONRA kullanılmamalı: autoDispose provider bekleme
      // sırasında atılırsa (hızlı hafta gezinme / geri tuşu) hata fırlar ve
      // ekran veri VARKEN "veri yok" çizerdi. İkisini de önden çöz.
      final orchestrator = ref.watch(summaryOrchestratorProvider);

      // HER görüntülemede yeniden hesapla.
      //
      // Adversarial tur (2026-07-27) bunu yakaladı: önceki sürüm satır varsa
      // olduğu gibi dönüyordu. Satırı tazeleyecek BAŞKA hiçbir yol da yok
      // (bkz. DEFTER L-056: olay veri yolu write-repo'lara hiç bağlanmamış).
      // Sonuç: Pazartesi `/weekly` açan kullanıcı "6,5 sa" görüyor, hafta
      // boyunca log giriyor, Cuma yine "6,5 sa" görüyordu — KALICI BAYAT SAYI.
      // L-044'ün içeriğe duyarlı hash'i tam da bunun için yazılmıştı ama
      // hiç çağrılmadığı için işe yaramıyordu.
      //
      // Maliyet sınırlı: 5 sorgu + hash karşılaştırması. Hash aynıysa
      // orkestratör YAZMAZ (`sourceVersionHash` kapısı), yani gereksiz yazma
      // olmaz — hesabın kendisi zaten haftaya sınırlı.
      await orchestrator.recomputeForDates({DateTime.parse(weekStart)});
      return repo.getWeeklySummary(weekStart);
    });

/// Özette gösterilecek GERÇEK veri var mı — sıfırlarla dolu bir kart
/// "veri yok"tan farklı bir şey iddia etmemeli.
bool weeklySummaryHasData(WeeklySummary? s) {
  if (s == null) return false;
  int count(String key) => (s.metrics[key] as num? ?? 0).toInt();
  return count(WeeklySummaryCalculator.kHealthLogCount) > 0 ||
      count(WeeklySummaryCalculator.kStudyLogCount) > 0 ||
      count(WeeklySummaryCalculator.kRoutineLogCount) > 0 ||
      count(WeeklySummaryCalculator.kLifeEntryCount) > 0 ||
      count(WeeklySummaryCalculator.kAlignmentDayCount) > 0 ||
      count(WeeklySummaryCalculator.kHabitsCompleted) > 0;
}

// ─── AI haftalık içgörüsü ───────────────────────────────────────────────────

/// `SmartMemoryService` bulut AI açıkken haftalık içgörü ÜRETİP Hive'a
/// yazıyordu — ama uygulamada onu GÖSTEREN hiçbir ekran yoktu
/// (`readWeeklyInsights()`: 0 okuyucu). Bu provider o kaydı görünür kılar.
///
/// Testlerde override edilebilsin diye kaynak ayrı bir provider'da.
final weeklyInsightsSourceProvider = FutureProvider<List<Map<String, dynamic>>>(
  (ref) async {
    ref.watch(accountScopeProvider);
    return HiveService.readWeeklyInsights();
  },
);

/// İçgörüler 7 GÜNLÜK NOT bloğuna göre tarihlenir — takvim haftasıyla hizalı
/// DEĞİLDİR. Bu yüzden yalnız görüntülenen haftayla ÖRTÜŞEN kayıt döner ve
/// ekranda kendi tarih aralığıyla etiketlenir; aksi hâlde "bu haftanın
/// refleksiyonu" diye başka bir aralığın metni gösterilirdi.
final weeklyInsightProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>?, String>((ref, weekStart) async {
      final all = await ref.watch(weeklyInsightsSourceProvider.future);
      if (all.isEmpty) return null;

      final start = DateTime.parse(weekStart);
      final end = DateTime(start.year, start.month, start.day + 6);

      Map<String, dynamic>? best;
      DateTime? bestEnd;
      for (final insight in all) {
        final s = DateTime.tryParse('${insight['startDate']}');
        final e = DateTime.tryParse('${insight['endDate']}');
        if (s == null || e == null) continue;
        // Kapalı aralık kesişimi.
        if (e.isBefore(start) || s.isAfter(end)) continue;
        if (bestEnd == null || e.isAfter(bestEnd)) {
          best = insight;
          bestEnd = e;
        }
      }
      return best;
    });

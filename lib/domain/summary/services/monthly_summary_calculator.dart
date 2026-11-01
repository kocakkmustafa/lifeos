import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/summary/entities/monthly_summary.dart';
import 'package:lifeos/domain/summary/services/weekly_summary_calculator.dart';

/// Aylık özetin SAF hesap katmanı — L-078'den (2026-07-29) beri GÜN-BAZLI:
/// `f(takvim ayının ham logları) => MonthlySummary`.
///
/// Eski yol haftalık özetlerin toplamıydı ve hafta BAŞLANGICINA göre
/// atanıyordu (`weekStartDate LIKE 'YYYY-MM-%'`): 31 Ağustos'ta başlayan
/// hafta 1-6 Eylül günlerini Ağustos'a taşıyor, 1-2 Ağustos (Cmt/Paz)
/// Temmuz'a sayılıyordu — başlık dürüstçe "BU AY BAŞLAYAN HAFTALAR" demek
/// zorunda kalmıştı. Ham loglar zaten günlük çözünürlükte olduğu için ay
/// sınırı artık günle çizilir; orkestratör logları takvim ayı aralığıyla
/// sorgular ve buraya verir.
///
/// Metrik gövdesi haftalıkla ORTAK (`WeeklySummaryCalculator.computeMetrics`)
/// — ayrı bir kopya tutmak, L-044'te avlanan "iki paralel hesaplayıcı"
/// hatasını geri getirirdi. Metrik anahtarları da haftalıkla aynı; `/monthly`
/// ekranı ve `monthlySummaryHasData` bu anahtarları okur.
class MonthlySummaryCalculator {
  /// [month] biçimi kesin `YYYY-MM`. Log listeleri ham Drift satırlarıdır
  /// (katman kuralı gereği ördek-tipli), çağıran tarafından takvim ayı
  /// aralığına [1..son gün] filtrelenmiş olmalıdır.
  static MonthlySummary computeFromRawLogs({
    required String month,
    required List<dynamic> healthLogs,
    required List<dynamic> studyLogs,
    required List<dynamic> routineLogs,
    required List<dynamic> dailyEntries,
    required Clock clock,
    List<dynamic> alignmentDays = const [],
    List<dynamic> habitLogs = const [],
  }) {
    return MonthlySummary(
      id: month,
      month: month,
      metrics: WeeklySummaryCalculator.computeMetrics(
        healthLogs: healthLogs,
        studyLogs: studyLogs,
        routineLogs: routineLogs,
        dailyEntries: dailyEntries,
        alignmentDays: alignmentDays,
        habitLogs: habitLogs,
      ),
      // Alan adı tarihsel ("week hash") ama içerik artık ham-log hash'i —
      // haftalıkla aynı içerik-duyarlı fonksiyon. Bir logun DEĞERİ değişince
      // hash değişir ve orkestratör yazmayı atlamaz (L-044 dersi).
      sourceWeekHash: WeeklySummaryCalculator.contentHash(
        healthLogs: healthLogs,
        studyLogs: studyLogs,
        routineLogs: routineLogs,
        dailyEntries: dailyEntries,
        alignmentDays: alignmentDays,
        habitLogs: habitLogs,
      ),
      createdAt: clock.now(),
      updatedAt: clock.now(),
    );
  }
}

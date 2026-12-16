/// LIFE-118c: ekrandaki akıllı sorunun GİRDİSİ (saf hesap).
///
/// LIFE-118b'nin [buildSmartQuestion] adımına ne verileceğini belirler:
/// - Alanı bilinmeyen ölçüm sorulmaz.
/// - Sağlık ve finans, kullanıcının hafıza/içgörü kategori anahtarı
///   ([MemorySensitive]) kapalıyken sorulmaz. Süzme seriler KURULMADAN önce
///   yapılır: kapalı kategorinin değerleri bu hesaba hiç girmez. Ölçüm
///   alanlarından hiçbiri "ilişkiler"e eşlenmez; o kategori bu yüzden burada
///   ayrıca bir ölçüm sınıfı değildir.
/// - Süzme [periodSummaryAreaVisible] ile aynı kapalı `switch`tir
///   (`sensitiveOfDomain` bilinmeyeni geçirdiği için kullanılmaz).
/// Yazım yok, AI yok, ağ yok; günlük döküm yok.
library;

import 'package:lifeos/domain/insights/daily_observation.dart';
import 'package:lifeos/domain/insights/smart_question.dart';
import 'package:lifeos/domain/insights/smart_question_builder.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/period_summary.dart';

/// Soru üretimine girebilecek ölçüm anahtarları.
Set<String> askableMetricKeys({
  required Iterable<String> kinds,
  required Map<String, LifeDomain> domains,
  required Set<String> enabledSensitive,
}) => {
  for (final k in kinds)
    if (periodSummaryAreaVisible(domains[k], enabledSensitive)) k,
};

String _dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// [today]'in yerel gününde biten ardışık [days] günlük seri, eskiden yeniye.
/// Kaydı olmayan gün [DailyObservation.notMentioned]. [byDay] anahtarı yerel
/// `YYYY-MM-DD`dır; "olmadı" günü 0 olarak gelir (E18, aynı kural).
List<DailyObservation> dailySeriesEndingToday(
  Map<String, double> byDay,
  DateTime today, {
  required int days,
}) => [
  for (var i = days - 1; i >= 0; i--)
    switch (byDay[_dayKey(DateTime(today.year, today.month, today.day - i))]) {
      final double v => DailyObservation.value(v),
      null => const DailyObservation.notMentioned(),
    },
];

/// Ekranda gösterilecek tek soru; yoksa null.
///
/// [byKindDay] içgörü görünümündeki tür → gün → değer eşlemesidir. Yalnız
/// [askableMetricKeys] içindeki türlerin serisi kurulur.
SmartQuestion? computeScreenSmartQuestion({
  required Map<String, Map<String, double>> byKindDay,
  required Map<String, LifeDomain> domains,
  required Set<String> enabledSensitive,
  required Iterable<AskedQuestion> asked,
  required DateTime today,
  SmartQuestionParams params = const SmartQuestionParams(),
}) {
  final askable = askableMetricKeys(
    kinds: byKindDay.keys,
    domains: domains,
    enabledSensitive: enabledSensitive,
  );
  if (askable.isEmpty) return null;
  final days = params.baselineWindow + 1;
  final metrics = {
    for (final k in askable)
      k: dailySeriesEndingToday(byKindDay[k]!, today, days: days),
  };
  return buildSmartQuestion(
    metrics: metrics,
    today: today,
    asked: asked,
    askableMetrics: askable,
    params: params,
  );
}

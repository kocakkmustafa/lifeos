/// LIFE-118c: ekrandaki akıllı sorunun GİRDİSİ (saf hesap).
///
/// LIFE-118b'nin [buildSmartQuestion] adımına ne verileceğini belirler; kapalı
/// varsayılan, TÜR bazında:
/// - Bir tür ancak TÜM hücrelerinin alanı gösterilebilirse sorulur. Tek bir
///   hücre bilinmeyen alandaysa ya da kapalı hassas kategorideyse (sağlık,
///   finans; hafıza/içgörü anahtarı [MemorySensitive]) bütün tür dışarıdadır.
///   Türün alanı "son hücrenin alanı" değildir: rutin tamamlamaları türü addan,
///   alanı modülden alır ve aynı türe `life` yazabilir.
/// - Rutinden gelen türler (kullanıcı ya da şablon adıyla) sağlık gibi ele
///   alınır: yalnız sağlık anahtarı açıkken sorulur.
/// - Yerelleştirilmiş ya da kayıtta saklanan etiketi olmayan tür sorulmaz
///   (ham anahtar ekrana çıkmasın).
/// Süzme seriler KURULMADAN önce yapılır: dışarıdaki türün değerleri bu
/// hesaba hiç girmez. "İlişkiler" anahtarı hiçbir ölçüm alanına eşlenmez.
/// Süzme [periodSummaryAreaVisible] ile aynı kapalı `switch`tir. Yazım yok,
/// AI yok, ağ yok, günlük yok.
library;

import 'package:lifeos/domain/insights/daily_observation.dart';
import 'package:lifeos/domain/insights/smart_question.dart';
import 'package:lifeos/domain/insights/smart_question_builder.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/memory_derivation.dart'
    show MemorySensitive;
import 'package:lifeos/features/brain/domain/period_summary.dart';

/// Soru üretimine girebilecek ölçüm anahtarları.
Set<String> askableMetricKeys({
  required Iterable<String> kinds,
  required Map<String, Set<LifeDomain>> kindAreas,
  required Set<String> routineKinds,
  required bool Function(String kind) hasLabel,
  required Set<String> enabledSensitive,
}) => {
  for (final k in kinds)
    if (_admitted(
      kindAreas[k],
      routineKinds.contains(k),
      hasLabel(k),
      enabledSensitive,
    ))
      k,
};

bool _admitted(
  Set<LifeDomain>? areas,
  bool fromRoutine,
  bool labelled,
  Set<String> enabled,
) {
  if (!labelled || areas == null || areas.isEmpty) return false;
  for (final a in areas) {
    if (!periodSummaryAreaVisible(a, enabled)) return false;
  }
  if (fromRoutine && !enabled.contains(MemorySensitive.health)) return false;
  return true;
}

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
  required Map<String, Set<LifeDomain>> kindAreas,
  required Set<String> routineKinds,
  required bool Function(String kind) hasLabel,
  required Set<String> enabledSensitive,
  required Iterable<AskedQuestion> asked,
  required DateTime today,
  SmartQuestionParams params = const SmartQuestionParams(),
}) {
  final askable = askableMetricKeys(
    kinds: byKindDay.keys,
    kindAreas: kindAreas,
    routineKinds: routineKinds,
    hasLabel: hasLabel,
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

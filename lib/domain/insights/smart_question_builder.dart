import 'package:lifeos/domain/insights/daily_observation.dart';
import 'package:lifeos/domain/insights/smart_question.dart';

/// LIFE-118b (E19 akıllı soru, dilim 2): tespitten soru NESNESİ.
///
/// Hangi soru, hangi ölçüm hakkında, hangi sayılarla, hangi gün için: tek
/// kararlı değer. Metin (ARB), kayıt yazımı, bildirim, AI, şema YOK.
///
/// Soru türü mevcut [SmartQuestionKind]'dir; ikinci bir tür enum'u yok.
/// Eşitlikte `double` alanlar `-0.0` ile `0.0`'ı aynı sayar (olmadı günü 0
/// verir); alanlar hep sonludur ([detectShift] sonlu olmayanı atar), NaN
/// beklenmez.
sealed class SmartQuestion {
  const SmartQuestion({required this.metricKey, required this.day});

  final String metricKey;

  /// Sorunun ait olduğu yerel takvim günü: UTC işaretli gece yarısı
  /// (`DateTime.utc(y, m, d)`, 118a kuralı). YALNIZ `year`/`month`/`day`
  /// okunur; `toLocal()` ÇAĞRILMAZ (UTC'nin batısında önceki tarihi verir).
  final DateTime day;

  SmartQuestionKind get kind;

  /// Tekrar sınırı kaydı için; burada hiçbir şey saklanmaz.
  AskedQuestion asked(DateTime at) => AskedQuestion(metricKey, kind, at);
}

/// Olağandışı kayma sorusu.
final class ShiftQuestion extends SmartQuestion {
  const ShiftQuestion({
    required super.metricKey,
    required super.day,
    required this.direction,
    required this.value,
    required this.baselineMedian,
    required this.baselineDays,
    required this.score,
  });

  final ShiftDirection direction;

  /// Değerlendirilen günün gözlenen değeri.
  final double value;

  /// Tabanın median'ı.
  final double baselineMedian;

  /// Tabanda kullanılan gözlenen gün sayısı.
  final int baselineDays;

  /// |değiştirilmiş z|.
  final double score;

  @override
  SmartQuestionKind get kind => SmartQuestionKind.shift;

  @override
  bool operator ==(Object other) =>
      other is ShiftQuestion &&
      other.metricKey == metricKey &&
      other.day == day &&
      other.direction == direction &&
      _num(other.value) == _num(value) &&
      _num(other.baselineMedian) == _num(baselineMedian) &&
      other.baselineDays == baselineDays &&
      _num(other.score) == _num(score);

  @override
  int get hashCode => Object.hash(
    ShiftQuestion,
    metricKey,
    day,
    direction,
    _num(value),
    _num(baselineMedian),
    baselineDays,
    _num(score),
  );
}

/// Düzenli kaydedilen ölçümde bugün boşluk sorusu.
final class GapQuestion extends SmartQuestion {
  const GapQuestion({
    required super.metricKey,
    required super.day,
    required this.observedDays,
    required this.windowDays,
  });

  /// Penceredeki gözlenen gün.
  final int observedDays;

  /// Bakılan pencere uzunluğu.
  final int windowDays;

  @override
  SmartQuestionKind get kind => SmartQuestionKind.gap;

  @override
  bool operator ==(Object other) =>
      other is GapQuestion &&
      other.metricKey == metricKey &&
      other.day == day &&
      other.observedDays == observedDays &&
      other.windowDays == windowDays;

  @override
  int get hashCode =>
      Object.hash(GapQuestion, metricKey, day, observedDays, windowDays);
}

/// `-0.0` ile `0.0` aynı sayılır.
double _num(double x) => x == 0 ? 0.0 : x;

/// Günün tek sorusunu nesne olarak üretir; yoksa null.
///
/// [today] değerlendirilen andır; her serinin SON öğesi o gündür (118a
/// sözleşmesi, seri tarih taşımadığı için sınanamaz). [SmartQuestion.day]
/// [today]'in yerel takvim gününden gelir.
///
/// [askableMetrics] İZİN listesidir (zorunlu, varsayılan yok): yalnız
/// anahtarı buradaki ölçümler [selectSmartQuestion]'a ulaşır. Sınıflanmamış
/// ölçüm listede yoktur; adım şekil gereği kapalı-varsayılandır. Süzme seçimden
/// ÖNCE yapılır: engelli ölçüm ne soru olur ne günün tek hakkını harcar.
/// Hangi ölçümün sorulabilir olduğu çağıranın politikasıdır.
///
/// Günde bir soru ve 7 gün sınırı [selectSmartQuestion]'dadır; [today],
/// [asked] ve [params] olduğu gibi geçer.
SmartQuestion? buildSmartQuestion({
  required Map<String, List<DailyObservation>> metrics,
  required DateTime today,
  required Iterable<AskedQuestion> asked,
  required Set<String> askableMetrics,
  SmartQuestionParams params = const SmartQuestionParams(),
}) {
  final allowed = {
    for (final e in metrics.entries)
      if (askableMetrics.contains(e.key)) e.key: e.value,
  };
  final c = selectSmartQuestion(
    metrics: allowed,
    today: today,
    asked: asked,
    params: params,
  );
  if (c == null) return null;
  final day = localCalendarDay(today);
  switch (c.kind) {
    case SmartQuestionKind.shift:
      return ShiftQuestion(
        metricKey: c.metricKey,
        day: day,
        direction: c.direction!,
        value: c.value!,
        baselineMedian: c.baselineMedian!,
        baselineDays: c.baselineDays!,
        score: c.score,
      );
    case SmartQuestionKind.gap:
      return GapQuestion(
        metricKey: c.metricKey,
        day: day,
        observedDays: c.observedDays!,
        windowDays: c.windowDays!,
      );
  }
}

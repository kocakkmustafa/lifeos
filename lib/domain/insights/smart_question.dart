import 'package:lifeos/domain/insights/daily_observation.dart';

/// LIFE-118a (E19 akıllı soru, dilim 1): yalnız TESPİT.
///
/// Bir ölçümde olağandışı kayma ([SmartQuestionKind.shift]) ya da düzenli
/// kaydedilen ölçümde bugün boşluk ([SmartQuestionKind.gap]) görülünce tek
/// soru adayı üretir; tekrar sınırı ve günde en çok bir soru [selectSmartQuestion]
/// içindedir. Saf hesap: metin, kayıt yazımı, bildirim, AI YOK (sonraki dilimler).
///
/// Girdi: ölçüm başına ardışık takvim günleri, eskiden yeniye; SON öğe
/// değerlendirilen gündür. Eksik günler çağıran tarafından
/// [DailyObservation.notMentioned] ile doldurulur (E18: bahsedilmedi hesaba
/// girmez, "olmadı" 0 girer).
enum SmartQuestionKind { shift, gap }

enum ShiftDirection { up, down }

/// Teknik varsayılanlar; hepsi değiştirilebilir.
class SmartQuestionParams {
  const SmartQuestionParams({
    this.baselineWindow = 28,
    this.minBaselineDays = 14,
    this.shiftThreshold = 3.5,
    this.gapWindow = 14,
    this.gapMinObserved = 12,
    this.cooldownDays = 7,
  });

  /// Kayma tabanı: değerlendirilen günden önceki en çok bu kadar gün.
  final int baselineWindow;

  /// Tabanda gereken en az gözlenen gün.
  final int minBaselineDays;

  /// |değiştirilmiş z| eşiği (Iglewicz–Hoaglin 3.5).
  final double shiftThreshold;

  /// Boşluk için bakılan önceki gün sayısı.
  final int gapWindow;

  /// Boşluk için bu pencerede gereken en az gözlenen gün.
  final int gapMinObserved;

  /// Aynı ölçüm + tür bu kadar takvim günü içinde yeniden sorulmaz.
  final int cooldownDays;
}

class SmartQuestionCandidate {
  const SmartQuestionCandidate({
    required this.metricKey,
    required this.kind,
    required this.score,
    this.direction,
    this.value,
    this.baselineMedian,
    this.baselineDays,
    this.observedDays,
    this.windowDays,
  });

  final String metricKey;
  final SmartQuestionKind kind;

  /// Kayma: |değiştirilmiş z|. Boşluk: pencerede gözlenen gün oranı.
  final double score;

  /// Yalnız kaymada dolu.
  final ShiftDirection? direction;

  /// Yalnız kaymada dolu: değerlendirilen günün gözlenen değeri.
  final double? value;

  /// Yalnız kaymada dolu: tabanın median'ı.
  final double? baselineMedian;

  /// Yalnız kaymada dolu: tabanda gerçekten kullanılan gözlenen gün sayısı
  /// (pencere uzunluğu değil).
  final int? baselineDays;

  /// Yalnız boşlukta dolu: penceredeki gözlenen gün.
  final int? observedDays;

  /// Yalnız boşlukta dolu: bakılan pencere ([SmartQuestionParams.gapWindow]).
  final int? windowDays;
}

/// Daha önce sorulmuş soru (tekrar sınırı için).
class AskedQuestion {
  const AskedQuestion(this.metricKey, this.kind, this.askedAt);

  final String metricKey;
  final SmartQuestionKind kind;
  final DateTime askedAt;
}

const double _madScale = 0.6745;

double _median(List<double> sorted) {
  final n = sorted.length;
  final mid = n ~/ 2;
  return n.isOdd ? sorted[mid] : (sorted[mid - 1] + sorted[mid]) / 2;
}

/// Olağandışı kayma: değerlendirilen gün gözlenmiş olmalı; taban önceki
/// [SmartQuestionParams.baselineWindow] gündeki gözlenen değerler (en az
/// [SmartQuestionParams.minBaselineDays]). Sonlu olmayan değer (NaN, sonsuz)
/// gözlenmemiş sayılır.
///
/// MAD 0 ise (tabanın yarısından çoğu aynı değer: ikili, sıfır ağırlıklı ya
/// da neredeyse sabit ölçüm) soru YOK: sağlam ölçek yok ve ortalama mutlak
/// sapma yedeği bu ölçümlerde her farklı günü "olağandışı" sayar (temkinli
/// taraf: az soru).
SmartQuestionCandidate? detectShift(
  String metricKey,
  List<DailyObservation> days, {
  SmartQuestionParams params = const SmartQuestionParams(),
}) {
  if (days.isEmpty) return null;
  final x = days.last.observed;
  if (x == null || !x.isFinite) return null;
  final start = days.length - 1 - params.baselineWindow;
  final baseline = <double>[
    for (var i = start < 0 ? 0 : start; i < days.length - 1; i++)
      if (days[i].observed case final b? when b.isFinite) b,
  ];
  if (baseline.isEmpty || baseline.length < params.minBaselineDays) {
    return null;
  }
  baseline.sort();
  final med = _median(baseline);
  final deviations = [for (final b in baseline) (b - med).abs()]..sort();
  final mad = _median(deviations);
  if (!(mad > 0)) return null;
  final z = _madScale * (x - med) / mad;
  if (!(z.abs() >= params.shiftThreshold)) return null;
  return SmartQuestionCandidate(
    metricKey: metricKey,
    kind: SmartQuestionKind.shift,
    score: z.abs(),
    direction: z > 0 ? ShiftDirection.up : ShiftDirection.down,
    value: x,
    baselineMedian: med,
    baselineDays: baseline.length,
  );
}

/// Boşluk: değerlendirilen gün bahsedilmedi ve önceki
/// [SmartQuestionParams.gapWindow] günün en az
/// [SmartQuestionParams.gapMinObserved] gününde kayıt var ("olmadı" dahil).
SmartQuestionCandidate? detectGap(
  String metricKey,
  List<DailyObservation> days, {
  SmartQuestionParams params = const SmartQuestionParams(),
}) {
  if (params.gapWindow <= 0 || days.length < params.gapWindow + 1) return null;
  if (days.last.observed != null) return null;
  var observed = 0;
  for (var i = days.length - 1 - params.gapWindow; i < days.length - 1; i++) {
    if (days[i].observed != null) observed++;
  }
  if (observed < params.gapMinObserved) return null;
  return SmartQuestionCandidate(
    metricKey: metricKey,
    kind: SmartQuestionKind.gap,
    score: observed / params.gapWindow,
    observedDays: observed,
    windowDays: params.gapWindow,
  );
}

/// Yerel takvim günü (UTC saklanmış an önce yerele çevrilir); fark UTC
/// tarihlerle alınır, yaz saati geçişi gün sayısını bozmaz.
DateTime localCalendarDay(DateTime t) {
  final l = t.toLocal();
  return DateTime.utc(l.year, l.month, l.day);
}

int _daysBetween(DateTime earlier, DateTime later) =>
    localCalendarDay(later).difference(localCalendarDay(earlier)).inDays;

/// Günün tek sorusu: bugün (yerel takvim günü) zaten soru sorulduysa null.
/// Aynı ölçüm + tür [SmartQuestionParams.cooldownDays] takvim günü içinde
/// sorulduysa aday atlanır. [today]'den sonraki güne tarihli kayıtlar (saat
/// sapması) yok sayılır: ileri alınmış saat soruları süresiz kilitlemesin.
/// Sıra: kayma boşluktan önce, sonra büyük skor, sonra ölçüm anahtarı.
SmartQuestionCandidate? selectSmartQuestion({
  required Map<String, List<DailyObservation>> metrics,
  required DateTime today,
  required Iterable<AskedQuestion> asked,
  SmartQuestionParams params = const SmartQuestionParams(),
}) {
  final askedList = [
    for (final a in asked)
      if (_daysBetween(a.askedAt, today) >= 0) a,
  ];
  if (askedList.any((a) => _daysBetween(a.askedAt, today) == 0)) return null;

  bool coolingDown(SmartQuestionCandidate c) => askedList.any(
    (a) =>
        a.metricKey == c.metricKey &&
        a.kind == c.kind &&
        _daysBetween(a.askedAt, today) < params.cooldownDays,
  );

  final candidates = <SmartQuestionCandidate>[
    for (final e in metrics.entries) ...[
      ?detectShift(e.key, e.value, params: params),
      ?detectGap(e.key, e.value, params: params),
    ],
  ].where((c) => !coolingDown(c)).toList();
  if (candidates.isEmpty) return null;

  candidates.sort((a, b) {
    if (a.kind != b.kind) return a.kind == SmartQuestionKind.shift ? -1 : 1;
    final byScore = b.score.compareTo(a.score);
    if (byScore != 0) return byScore;
    return a.metricKey.compareTo(b.metricKey);
  });
  return candidates.first;
}

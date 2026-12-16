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
  });

  final String metricKey;
  final SmartQuestionKind kind;

  /// Kayma: |değiştirilmiş z|. Boşluk: pencerede gözlenen gün oranı.
  final double score;

  /// Yalnız kaymada dolu.
  final ShiftDirection? direction;
}

/// Daha önce sorulmuş soru (tekrar sınırı için).
class AskedQuestion {
  const AskedQuestion(this.metricKey, this.kind, this.askedAt);

  final String metricKey;
  final SmartQuestionKind kind;
  final DateTime askedAt;
}

const double _madScale = 0.6745;
const double _meanAdScale = 1.253314;

double _median(List<double> sorted) {
  final n = sorted.length;
  final mid = n ~/ 2;
  return n.isOdd ? sorted[mid] : (sorted[mid - 1] + sorted[mid]) / 2;
}

/// Olağandışı kayma: değerlendirilen gün gözlenmiş olmalı; taban önceki
/// [SmartQuestionParams.baselineWindow] gündeki gözlenen değerler (en az
/// [SmartQuestionParams.minBaselineDays]). MAD 0 ise ortalama mutlak sapma
/// yedeği; o da 0 ise (sabit taban) soru yok.
SmartQuestionCandidate? detectShift(
  String metricKey,
  List<DailyObservation> days, {
  SmartQuestionParams params = const SmartQuestionParams(),
}) {
  if (days.isEmpty) return null;
  final x = days.last.observed;
  if (x == null) return null;
  final start = days.length - 1 - params.baselineWindow;
  final baseline = <double>[
    for (var i = start < 0 ? 0 : start; i < days.length - 1; i++)
      if (days[i].observed != null) days[i].observed!,
  ];
  if (baseline.length < params.minBaselineDays) return null;
  baseline.sort();
  final med = _median(baseline);
  final deviations = [for (final b in baseline) (b - med).abs()]..sort();
  final mad = _median(deviations);
  final double z;
  if (mad > 0) {
    z = _madScale * (x - med) / mad;
  } else {
    final meanAd =
        deviations.fold<double>(0, (s, d) => s + d) / deviations.length;
    if (meanAd <= 0) return null;
    z = (x - med) / (_meanAdScale * meanAd);
  }
  if (z.abs() < params.shiftThreshold) return null;
  return SmartQuestionCandidate(
    metricKey: metricKey,
    kind: SmartQuestionKind.shift,
    score: z.abs(),
    direction: z > 0 ? ShiftDirection.up : ShiftDirection.down,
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
  if (days.length < params.gapWindow + 1) return null;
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
  );
}

DateTime _calendarDay(DateTime t) => DateTime.utc(t.year, t.month, t.day);

int _daysBetween(DateTime earlier, DateTime later) =>
    _calendarDay(later).difference(_calendarDay(earlier)).inDays;

/// Günün tek sorusu: bugün zaten soru sorulduysa null. Aynı ölçüm + tür
/// [SmartQuestionParams.cooldownDays] takvim günü içinde sorulduysa aday
/// atlanır. Sıra: kayma boşluktan önce, sonra büyük skor, sonra ölçüm anahtarı.
SmartQuestionCandidate? selectSmartQuestion({
  required Map<String, List<DailyObservation>> metrics,
  required DateTime today,
  required Iterable<AskedQuestion> asked,
  SmartQuestionParams params = const SmartQuestionParams(),
}) {
  final askedList = asked.toList(growable: false);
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

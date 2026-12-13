/// Gün başına üç durum (E18): bahsedilmedi ≠ olmadı.
///
/// - [DailyObservation.notMentioned]: o gün kayıt yok → hesaplardan DIŞLANIR.
/// - [DailyObservation.didNotHappen]: açık "olmadı" beyanı (ölçümde
///   `absent: true`) → hesaba 0 olarak GİRER.
///
/// `absent: true` = kullanıcı yapılmadığını açıkça söyledi ("olmadı"); kayıt
/// hiç yoksa "bahsedilmedi" (notMentioned).
/// - [DailyObservation.value]: sayısal ölçüm.
sealed class DailyObservation {
  const DailyObservation();

  const factory DailyObservation.notMentioned() = NotMentionedDay;
  const factory DailyObservation.didNotHappen() = DidNotHappenDay;
  const factory DailyObservation.value(double x) = ValueDay;

  /// Ölçüm yükünden durum: sayı → value, `absent: true` → didNotHappen,
  /// ikisi de yoksa notMentioned.
  factory DailyObservation.fromData(Map<String, Object?> data) {
    final v = data['value'];
    if (v is num) return ValueDay(v.toDouble());
    if (data['absent'] == true) return const DidNotHappenDay();
    return const NotMentionedDay();
  }

  /// Hesaba giren değer; notMentioned için null (dışlanır).
  double? get observed => switch (this) {
    NotMentionedDay() => null,
    DidNotHappenDay() => 0,
    ValueDay(:final x) => x,
  };
}

final class NotMentionedDay extends DailyObservation {
  const NotMentionedDay();
}

final class DidNotHappenDay extends DailyObservation {
  const DidNotHappenDay();
}

final class ValueDay extends DailyObservation {
  const ValueDay(this.x);
  final double x;
}

/// Gün anahtarı → gözlem. notMentioned günler hesaba girmez; didNotHappen 0 girer.
Map<String, double> observedSeries(Map<String, DailyObservation> days) => {
  for (final e in days.entries)
    if (e.value.observed != null) e.key: e.value.observed!,
};

/// Ortalama + kapsam. [mean] hiç gözlenen gün yoksa null ("veri yok"; 0 DEĞİL).
class ObservationSummary {
  const ObservationSummary({
    required this.mean,
    required this.observedDays,
    required this.totalDays,
  });

  final double? mean;

  /// Gözlenen gün (value + didNotHappen).
  final int observedDays;

  /// Verilen tüm gün (notMentioned dahil).
  final int totalDays;
}

ObservationSummary summarizeObservations(Iterable<DailyObservation> days) {
  var total = 0;
  var n = 0;
  var sum = 0.0;
  for (final d in days) {
    total++;
    final o = d.observed;
    if (o == null) continue;
    n++;
    sum += o;
  }
  return ObservationSummary(
    mean: n == 0 ? null : sum / n,
    observedDays: n,
    totalDays: total,
  );
}

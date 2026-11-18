/// LIFE-UI-04 — Uyku ayrıntısı özeti: saf Dart, ekran yalnız sonucu okur.
class SleepSummary {
  /// Verisi olan geceler (eskiden yeniye).
  final List<DateTime> nights;

  /// Kayıtlı gecelerin ortalaması (dakika); gece yoksa 0.
  final double averageMinutes;
  final DateTime? best;
  final DateTime? shortest;
  final DateTime? last;

  const SleepSummary({
    required this.nights,
    required this.averageMinutes,
    this.best,
    this.shortest,
    this.last,
  });

  /// [days] eskiden yeniye gün listesi, [tstByDay] gün → toplam uyku dakikası.
  factory SleepSummary.compute(
    List<DateTime> days,
    Map<DateTime, double> tstByDay,
  ) {
    final nights = [
      for (final d in days)
        if (tstByDay.containsKey(d)) d,
    ];
    var sum = 0.0;
    DateTime? best;
    DateTime? shortest;
    for (final d in nights) {
      final v = tstByDay[d]!;
      sum += v;
      if (best == null || v > tstByDay[best]!) best = d;
      if (shortest == null || v < tstByDay[shortest]!) shortest = d;
    }
    return SleepSummary(
      nights: nights,
      averageMinutes: nights.isEmpty ? 0 : sum / nights.length,
      best: best,
      shortest: shortest,
      last: nights.isEmpty ? null : nights.last,
    );
  }
}

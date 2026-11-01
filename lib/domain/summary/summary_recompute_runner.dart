/// Domain contract for triggering summary recomputation.
/// Implementations live in application/data and may use DB.
abstract class SummaryRecomputeRunner {
  Future<void> recomputeForDates(Set<DateTime> dates);

  /// v2 L-078: aylık özet takvim ayının ham loglarından, gün-bazlı
  /// hesaplanır. [month] biçimi `YYYY-MM`.
  Future<void> recomputeMonth(String month);
}

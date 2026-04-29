/// Domain contract for triggering summary recomputation.
/// Implementations live in application/data and may use DB.
abstract class SummaryRecomputeRunner {
  Future<void> recomputeForDates(Set<DateTime> dates);
}

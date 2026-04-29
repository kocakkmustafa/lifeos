import 'package:lifeos/domain/summary/summary_recompute_runner.dart';

/// Aggregates and debounces rapid trigger events for summary recomputation.
/// Useful when a user rapidly toggles routines or spam-saves logs.
class SummaryEventAggregator {
  final SummaryRecomputeRunner _runner;
  
  // Storing only dates ensures idempotency per day.
  final Set<DateTime> _pendingDates = {};
  
  SummaryEventAggregator(this._runner);

  /// Enqueue a date to be recomputed.
  void enqueue(DateTime date) {
    // Strip time portion to ensure uniqueness per day
    final dayOnly = DateTime(date.year, date.month, date.day);
    _pendingDates.add(dayOnly);
  }

  void flush() {
    if (_pendingDates.isEmpty) return;

    // Snapshot the dates to process and clear the queue immediately
    // so new events can be enqueued while processing.
    final datesToProcess = Set<DateTime>.from(_pendingDates);
    _pendingDates.clear();

    _runner.recomputeForDates(datesToProcess);
  }

  /// Clears any pending dates.
  void dispose() {
    _pendingDates.clear();
  }
}

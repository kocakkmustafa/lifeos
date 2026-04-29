import 'dart:async';
import 'package:lifeos/domain/summary/services/summary_event_aggregator.dart';

/// Application layer service that owns the Timer for debouncing.
/// It wraps the pure domain SummaryEventAggregator.
class SummaryEventFlushScheduler {
  final SummaryEventAggregator _aggregator;
  Timer? _debounceTimer;

  SummaryEventFlushScheduler(this._aggregator);

  /// Enqueue a date and reset the flush timer.
  void enqueue(DateTime date) {
    _aggregator.enqueue(date);
    
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), _aggregator.flush);
  }

  void dispose() {
    _debounceTimer?.cancel();
    _aggregator.dispose();
  }
}

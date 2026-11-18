import 'dart:async';
import 'package:rxdart/rxdart.dart';
import 'package:lifeos/domain/summary/summary_recompute_runner.dart';
import 'package:lifeos/domain/today/entities/domain_event_bus.dart';

/// Listens to DomainEventBus, batches LogChangedEvents, and triggers recomputation.
/// Lives in application layer because it uses rxdart (Timer/Side-effects).
class SummaryEventListener {
  final DomainEventBus _bus;
  final SummaryRecomputeRunner _runner;
  StreamSubscription? _subscription;

  SummaryEventListener(this._bus, this._runner);

  void listen() {
    _subscription?.cancel();

    _subscription = _bus.events
        .whereType<LogChangedEvent>()
        .bufferTime(const Duration(milliseconds: 500))
        .where((batch) => batch.isNotEmpty)
        .listen((events) async {
          // Extract unique dates from the batch
          final uniqueDates = events.map((e) => DateTime.parse(e.date)).toSet();
          await _runner.recomputeForDates(uniqueDates);
        });
  }

  void dispose() {
    _subscription?.cancel();
  }
}

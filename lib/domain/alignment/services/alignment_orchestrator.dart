import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';

import 'package:lifeos/domain/alignment/repositories/alignment_repository.dart';
import 'package:lifeos/domain/alignment/services/alignment_calculator.dart';
import 'package:lifeos/domain/today/entities/domain_event_bus.dart';
import 'package:lifeos/domain/core/clock.dart';

class AlignmentUpdatedEvent extends DomainEvent {
  final String date;

  @override
  final DateTime occurredAt;

  AlignmentUpdatedEvent(this.date, {required Clock clock})
    : occurredAt = clock.now();

  @override
  String toString() => 'AlignmentUpdatedEvent(date: $date)';
}

class AlignmentOrchestrator {
  final DomainEventBus _eventBus;
  final AlignmentRepository _repository;
  final AlignmentCalculator _calculator;
  final Clock _clock;
  late final StreamSubscription _sub;
  final Set<String> _processingDates = {};

  AlignmentOrchestrator(
    this._eventBus,
    this._repository,
    this._calculator,
    this._clock,
  ) {
    _init();
  }

  void _init() {
    _sub = _eventBus.events
        .where((e) => e is LogChangedEvent)
        .cast<LogChangedEvent>()
        .where((e) => _affectsAlignment(e))
        .bufferTime(
          const Duration(seconds: 2),
        ) // Debounce rapid checkbox clicks
        .listen(_onBatchReceived);
  }

  bool _affectsAlignment(LogChangedEvent e) {
    // Only care about entries impacting the day score
    if (e.module == 'routines' ||
        e.entityType == 'routineLog' ||
        e.entityType == 'selfRating') {
      return true;
    }
    return false;
  }

  Future<void> _onBatchReceived(List<LogChangedEvent> events) async {
    if (events.isEmpty) return;

    // 1. Deduplicate and filter by current processing set
    final affectedDates = events
        .map((e) => e.date)
        .where((d) => !_processingDates.contains(d))
        .toSet();

    if (affectedDates.isEmpty) return;

    _processingDates.addAll(affectedDates);

    try {
      for (final date in affectedDates) {
        try {
          // 2. Fetch Read-only Snapshot
          final snapshotInput = await _repository.fetchDaySnapshot(date);

          // 3. Pure Calculation
          final computedDay = _calculator.compute(snapshotInput);

          // 4. Upsert Deterministically
          await _repository.upsertAlignmentDay(date, computedDay);

          // 5. Emit downstream event
          _eventBus.broadcast(AlignmentUpdatedEvent(date, clock: _clock));
        } catch (e, stack) {
          debugPrint(
            '[AlignmentOrchestrator] Failed to recompute day $date: $e\n$stack',
          );
        }
      }
    } finally {
      _processingDates.removeAll(affectedDates);
    }
  }

  void dispose() {
    _sub.cancel();
  }
}

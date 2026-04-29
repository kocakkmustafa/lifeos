/// Domain events emitted when logs change.
///
/// AŞAMA 8 will listen to these to recompute summaries.
/// For now, this is the interface definition only.
library;


import 'package:lifeos/domain/core/clock.dart';

abstract class DomainEvent {
  DateTime get occurredAt;
}

enum ChangeType { created, updated, deleted }

/// Emitted when a log entry is created, updated, or deleted.
class LogChangedEvent extends DomainEvent {
  final String date; // YYYY-MM-DD
  final String module; // 'health', 'finance', 'education', 'life'
  final String entityType; // 'workout', 'meal', 'transaction', etc.
  final ChangeType change;

  @override
  final DateTime occurredAt;

  LogChangedEvent({
    required this.date,
    required this.module,
    required this.entityType,
    required this.change,
    Clock clock = const SystemClock(),
  }) : occurredAt = clock.now();

  @override
  String toString() => 'LogChangedEvent($change $module/$entityType on $date)';
}

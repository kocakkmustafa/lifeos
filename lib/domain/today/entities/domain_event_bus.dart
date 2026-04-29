import 'dart:async';
import 'package:lifeos/domain/today/entities/domain_event.dart';

export 'domain_event.dart';

/// A global event bus for domain events within LifeOS.
class DomainEventBus {
  final _events = StreamController<DomainEvent>.broadcast();

  /// Emits a domain event to all listeners.
  void broadcast(DomainEvent event) {
    _events.add(event);
  }

  /// Stream of all domain events. Use `.whereType<T>()` to filter.
  Stream<DomainEvent> get events => _events.stream;

  void dispose() {
    _events.close();
  }
}



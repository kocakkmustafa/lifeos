import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/domain/today/entities/domain_event_bus.dart';

final domainEventBusProvider = Provider<DomainEventBus>((ref) {
  final bus = DomainEventBus();
  ref.onDispose(() => bus.dispose());
  return bus;
});

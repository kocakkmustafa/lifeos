import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/event_bridge/event_bridge_config.dart';
import 'package:lifeos/core/event_bridge/event_reason.dart';
import 'package:lifeos/core/event_bridge/permitted_event.dart';
import 'package:lifeos/core/event_bridge/permitted_event_validator.dart';
import 'package:lifeos/domain/core/clock.dart';

enum EventBridgeStatus { disabled, accepted, rejected }

class EventBridgeResult {
  const EventBridgeResult._(this.status, this.event, this.reason);
  static const disabled = EventBridgeResult._(
    EventBridgeStatus.disabled,
    null,
    null,
  );
  const EventBridgeResult.accepted(PermittedEvent this.event)
    : status = EventBridgeStatus.accepted,
      reason = null;
  const EventBridgeResult.rejected(EventReason this.reason)
    : status = EventBridgeStatus.rejected,
      event = null;

  final EventBridgeStatus status;
  final PermittedEvent? event;
  final EventReason? reason;

  @override
  String toString() =>
      'EventBridgeResult(${status.name}'
      '${reason == null ? '' : ', ${reason!.code}'})';
}

/// Köprünün TEK giriş noktası. Bayrak kapalıyken (varsayılan) her çağrı no-op'tur:
/// ham girdi okunmaz, doğrulanmaz, saklanmaz.
class EventBridgeService {
  EventBridgeService({
    this.enabled = kEventBridgeEnabled,
    Clock clock = const SystemClock(),
    EventBridgeConfig config = const EventBridgeConfig(),
  }) : _validator = PermittedEventValidator(clock: clock, config: config);

  final bool enabled;
  final PermittedEventValidator _validator;

  Future<EventBridgeResult> receive(Object? raw) async {
    if (!enabled) return EventBridgeResult.disabled;
    final v = _validator.validate(raw);
    final event = v.event;
    return event != null
        ? EventBridgeResult.accepted(event)
        : EventBridgeResult.rejected(v.reason!);
  }
}

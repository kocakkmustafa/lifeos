import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/event_bridge/event_bridge_service.dart';

/// Bayrak (`ENABLE_EVENT_BRIDGE`) kapalıyken servis no-op'tur.
final eventBridgeServiceProvider = Provider<EventBridgeService>(
  (ref) => EventBridgeService(),
);

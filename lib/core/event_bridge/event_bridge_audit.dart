import 'package:lifeos/core/event_bridge/event_bridge_service.dart';

/// Köprü denetim kaydı: YALNIZ durum, `reason_code`, `event_id` (doğrulama
/// geçtiyse) ve `user_subject_id`'nin ilk 6 hex'i. Payload, `consent_id`, süre
/// değeri ve ham girdi asla yazılmaz.
class EventBridgeAuditEntry {
  const EventBridgeAuditEntry({
    required this.status,
    required this.at,
    this.reasonCode,
    this.eventId,
    this.subjectShort,
  });

  final EventBridgeStatus status;
  final DateTime at;
  final String? reasonCode;
  final String? eventId;
  final String? subjectShort;

  @override
  String toString() =>
      'audit(${status.name} reason=$reasonCode event=$eventId '
      'subject=$subjectShort)';
}

/// Denetim alıcısı arayüzü. Üretimde konsol, telemetri ya da hata raporlamaya
/// bağlanmaz; yalnız cihaz içi (bellek) kalır.
abstract class EventBridgeAuditSink {
  void record(EventBridgeAuditEntry entry);
}

class InMemoryAuditSink implements EventBridgeAuditSink {
  final List<EventBridgeAuditEntry> entries = [];

  @override
  void record(EventBridgeAuditEntry entry) => entries.add(entry);
}

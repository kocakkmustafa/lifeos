import 'package:lifeos/core/event_bridge/event_consent.dart';

/// Rıza deposu arayüzü. Üretim kalıcılığı (şifreli yerel depo) ayrı bilet;
/// şimdilik bellek içi implementasyon (`InMemoryEventStores`).
abstract class ConsentStore {
  EventConsent? find(String consentId);
  void put(EventConsent consent);

  /// Rızayı siler ve mezar taşı yazar. Rıza yoksa `false`.
  bool revoke(String consentId, DateTime revokedAt);
  ConsentTombstone? tombstone(String consentId);
}

/// Kabul edilmiş olayların deposu.
abstract class DeliveredEventStore {
  void add(StoredEvent event);
  bool hasSeen({required String eventId, required String idempotencyKey});
  List<StoredEvent> forConsent(String consentId);
  int count();
  List<StoredEvent> all();

  /// `deleteAt <= now` olan kayıtları siler, sayıyı döner (saklama temizliği).
  int purgeExpired(DateTime now);

  /// `purge_delivered`: consent'e ait tüm kabul edilmiş olayları siler, sayıyı döner.
  int purgeDelivered(String consentId);
}

class InMemoryConsentStore implements ConsentStore {
  final Map<String, EventConsent> _consents = {};
  final Map<String, ConsentTombstone> _tombstones = {};

  @override
  EventConsent? find(String consentId) => _consents[consentId];

  @override
  void put(EventConsent consent) => _consents[consent.consentId] = consent;

  @override
  bool revoke(String consentId, DateTime revokedAt) {
    if (_consents.remove(consentId) == null) return false;
    _tombstones[consentId] = ConsentTombstone(
      consentId: consentId,
      revokedAt: revokedAt,
    );
    return true;
  }

  @override
  ConsentTombstone? tombstone(String consentId) => _tombstones[consentId];
}

class InMemoryDeliveredEventStore implements DeliveredEventStore {
  final List<StoredEvent> _events = [];

  @override
  void add(StoredEvent event) => _events.add(event);

  @override
  bool hasSeen({required String eventId, required String idempotencyKey}) =>
      _events.any(
        (e) => e.eventId == eventId || e.idempotencyKey == idempotencyKey,
      );

  @override
  List<StoredEvent> forConsent(String consentId) =>
      _events.where((e) => e.consentId == consentId).toList(growable: false);

  @override
  int count() => _events.length;

  @override
  List<StoredEvent> all() => List.unmodifiable(_events);

  @override
  int purgeExpired(DateTime now) {
    final before = _events.length;
    _events.removeWhere((e) => !e.deleteAt.isAfter(now));
    return before - _events.length;
  }

  @override
  int purgeDelivered(String consentId) {
    final before = _events.length;
    _events.removeWhere((e) => e.consentId == consentId);
    return before - _events.length;
  }
}

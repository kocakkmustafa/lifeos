import 'package:lifeos/core/event_bridge/permitted_event.dart';

const int kConsentVersion = 1;

/// Alıcı tarafında saklanan rıza: (origin, target, purpose) çiftine ve amaca
/// bağlıdır; başka üründeki rıza geçerli sayılmaz. AI gateway rızasından
/// (`ai-text-v2`) ayrı depoda tutulur.
class EventConsent {
  const EventConsent({
    required this.consentId,
    required this.userSubjectId,
    required this.scope,
    required this.grantedAt,
    required this.expiresAt,
    this.version = kConsentVersion,
  });

  final String consentId;
  final String userSubjectId;
  final Set<String> scope;
  final DateTime grantedAt;
  final DateTime expiresAt;
  final int version;

  String get origin => kOriginOstinato;
  String get target => kTargetLifeos;
  String get purpose => kPurposeDailyActivitySummary;

  bool isExpiredAt(DateTime now) => !now.isBefore(expiresAt);

  @override
  String toString() => 'EventConsent(redacted)';
}

/// Revocation mezar taşı: yalnız `consent_id` + `revoked_at` (kullanıcı kimliği yok).
class ConsentTombstone {
  const ConsentTombstone({required this.consentId, required this.revokedAt});

  final String consentId;
  final DateTime revokedAt;
}

/// Kabul edilmiş, minimize edilmiş olay kaydı (yalnız consent kapsamındaki alanlar).
class StoredEvent {
  const StoredEvent({
    required this.eventId,
    required this.idempotencyKey,
    required this.consentId,
    required this.userSubjectId,
    required this.receivedAt,
    required this.deleteAt,
    required this.durationSeconds,
    this.instrumentCategory,
  });

  final String eventId;
  final String idempotencyKey;
  final String consentId;
  final String userSubjectId;
  final DateTime receivedAt;

  /// Alıcıda saklama sonu (`received_at + eventRetention`, varsayılan 30 gün).
  final DateTime deleteAt;
  final int durationSeconds;
  final InstrumentCategory? instrumentCategory;

  @override
  String toString() => 'StoredEvent(redacted)';
}

class RevocationResult {
  const RevocationResult({required this.revoked, required this.purgedCount});
  static const none = RevocationResult(revoked: false, purgedCount: 0);

  final bool revoked;
  final int purgedCount;
}

import 'dart:math';

import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/event_bridge/event_bridge_audit.dart';
import 'package:lifeos/core/event_bridge/event_bridge_config.dart';
import 'package:lifeos/core/event_bridge/event_consent.dart';
import 'package:lifeos/core/event_bridge/event_reason.dart';
import 'package:lifeos/core/event_bridge/event_stores.dart';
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
/// ham girdi okunmaz, doğrulanmaz, saklanmaz; rıza verilmez/geri alınmaz.
///
/// Alıcı kapısı sırası: şema (doğrulayıcı) -> rıza (var mı, geri alındı mı,
/// süresi, özne, scope) -> replay -> minimize kayıt. Rıza her olayda depodan
/// okunur (önbellek yok), böylece `revoke` yeni olayı hemen durdurur.
class EventBridgeService {
  EventBridgeService({
    this.enabled = kEventBridgeEnabled,
    Clock clock = const SystemClock(),
    EventBridgeConfig config = const EventBridgeConfig(),
    ConsentStore? consents,
    DeliveredEventStore? delivered,
    String Function()? consentIdGenerator,
    EventBridgeAuditSink? audit,
  }) : _audit = audit ?? InMemoryAuditSink(),
       _clock = clock,
       _config = config,
       _consents = consents ?? InMemoryConsentStore(),
       _delivered = delivered ?? InMemoryDeliveredEventStore(),
       _newConsentId = consentIdGenerator ?? _randomConsentId,
       _validator = PermittedEventValidator(clock: clock, config: config);

  final bool enabled;
  final Clock _clock;
  final EventBridgeConfig _config;
  final ConsentStore _consents;
  final DeliveredEventStore _delivered;
  final String Function() _newConsentId;
  final EventBridgeAuditSink _audit;
  final PermittedEventValidator _validator;

  static String _randomConsentId() {
    final r = Random.secure();
    final hex = List.generate(
      16,
      (_) => r.nextInt(16).toRadixString(16),
    ).join();
    return 'cns_$hex';
  }

  /// Rıza verir; her çağrı YENİ `consent_id` üretir (yeniden verme = yeni kimlik).
  /// Bayrak kapalıysa `null`.
  EventConsent? grantConsent({
    required String userSubjectId,
    Set<String> scope = const {kScopeDuration},
  }) {
    if (!enabled) return null;
    final now = _clock.now().toUtc();
    final consent = EventConsent(
      consentId: _newConsentId(),
      userSubjectId: userSubjectId,
      scope: Set.unmodifiable(scope),
      grantedAt: now,
      expiresAt: now.add(_config.consentValidity),
    );
    _consents.put(consent);
    return consent;
  }

  /// Rızayı geri alır: yeni olay durur, kabul edilmişler `purge_delivered` ile
  /// silinir, mezar taşı (`consent_id` + `revoked_at`) kalır.
  RevocationResult revokeConsent(String consentId) {
    if (!enabled) return RevocationResult.none;
    final revoked = _consents.revoke(consentId, _clock.now().toUtc());
    if (!revoked) return RevocationResult.none;
    return RevocationResult(
      revoked: true,
      purgedCount: _delivered.purgeDelivered(consentId),
    );
  }

  /// Kabul edilen olaylar (yalnız cihazda; saklama süresi dolmuşlar dahil
  /// temizlenene dek). Bayrak kapalıysa boş.
  List<StoredEvent> loggedEvents({String? consentId}) {
    if (!enabled) return const [];
    return consentId == null
        ? _delivered.all()
        : _delivered.forConsent(consentId);
  }

  /// Saklama temizliği: `delete_at` geçmiş kayıtları siler, sayıyı döner.
  int purgeExpiredEvents() {
    if (!enabled) return 0;
    return _delivered.purgeExpired(_clock.now().toUtc());
  }

  Future<EventBridgeResult> receive(Object? raw) async {
    if (!enabled) return EventBridgeResult.disabled;
    final v = _validator.validate(raw);
    final event = v.event;
    final result = event == null
        ? EventBridgeResult.rejected(v.reason!)
        : _gate(event);
    _audit.record(
      EventBridgeAuditEntry(
        status: result.status,
        at: _clock.now().toUtc(),
        reasonCode: result.reason?.code,
        eventId: event?.eventId,
        subjectShort: event?.userSubjectId.substring(0, 6),
      ),
    );
    return result;
  }

  EventBridgeResult _gate(PermittedEvent event) {
    final consent = _consents.find(event.consentId);
    if (consent == null) {
      return EventBridgeResult.rejected(
        _consents.tombstone(event.consentId) != null
            ? EventReason.consentRevoked
            : EventReason.noConsent,
      );
    }
    final now = _clock.now().toUtc();
    if (consent.isExpiredAt(now)) {
      return const EventBridgeResult.rejected(EventReason.consentExpired);
    }
    if (consent.userSubjectId != event.userSubjectId) {
      return const EventBridgeResult.rejected(
        EventReason.consentSubjectMismatch,
      );
    }
    if (!consent.scope.containsAll(event.scope) ||
        (event.instrumentCategory != null &&
            !consent.scope.contains(kScopeInstrumentCategory))) {
      return const EventBridgeResult.rejected(EventReason.scopeExceeded);
    }
    if (_delivered.hasSeen(
      eventId: event.eventId,
      idempotencyKey: event.idempotencyKey,
    )) {
      return const EventBridgeResult.rejected(EventReason.replay);
    }
    _delivered.add(
      StoredEvent(
        eventId: event.eventId,
        idempotencyKey: event.idempotencyKey,
        consentId: event.consentId,
        userSubjectId: event.userSubjectId,
        receivedAt: now,
        deleteAt: now.add(_config.eventRetention),
        durationSeconds: event.durationSeconds,
        instrumentCategory: event.instrumentCategory,
      ),
    );
    return EventBridgeResult.accepted(event);
  }
}

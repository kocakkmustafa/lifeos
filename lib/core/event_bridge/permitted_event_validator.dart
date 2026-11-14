import 'dart:convert';

import 'package:lifeos/core/event_bridge/event_bridge_config.dart';
import 'package:lifeos/core/event_bridge/event_reason.dart';
import 'package:lifeos/core/event_bridge/permitted_event.dart';
import 'package:lifeos/domain/core/clock.dart';

/// Doğrulama sonucu: ya olay ya ret nedeni. Girdi değeri asla taşınmaz.
class EventValidation {
  const EventValidation.ok(PermittedEvent this.event) : reason = null;
  const EventValidation.rejected(EventReason this.reason) : event = null;

  final PermittedEvent? event;
  final EventReason? reason;
  bool get isValid => event != null;

  @override
  String toString() =>
      isValid ? 'EventValidation(ok)' : 'EventValidation(${reason!.code})';
}

/// Saf doğrulayıcı: boyut -> sürüm -> şema -> scope içi alan -> TTL -> saat.
/// Ağ, depolama ve log yok.
class PermittedEventValidator {
  const PermittedEventValidator({
    this.clock = const SystemClock(),
    this.config = const EventBridgeConfig(),
  });

  final Clock clock;
  final EventBridgeConfig config;

  static const _rootKeys = {
    'event_id',
    'version',
    'origin_app',
    'target_app',
    'kind',
    'user_subject_id',
    'consent_id',
    'purpose',
    'scope',
    'issued_at',
    'expires_at',
    'payload',
    'idempotency_key',
  };
  static const _payloadKeys = {'duration_seconds', 'instrument_category'};
  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$',
  );
  static final _subject = RegExp(r'^[0-9a-f]{32}$');
  static final _consent = RegExp(r'^cns_[0-9a-f]{16}$');
  static const _scopes = {kScopeDuration, kScopeInstrumentCategory};

  /// Ham JSON metni ya da çözülmüş `Map` kabul eder.
  EventValidation validate(Object? raw) {
    final Object? decoded;
    if (raw is String) {
      if (utf8.encode(raw).length > config.maxEventBytes) {
        return const EventValidation.rejected(EventReason.tooLarge);
      }
      try {
        decoded = jsonDecode(raw);
      } on FormatException {
        return _bad();
      }
    } else if (raw is Map) {
      try {
        if (utf8.encode(jsonEncode(raw)).length > config.maxEventBytes) {
          return const EventValidation.rejected(EventReason.tooLarge);
        }
      } on Object {
        return _bad();
      }
      decoded = raw;
    } else {
      return _bad();
    }
    if (decoded is! Map) return _bad();
    return _validateMap(decoded);
  }

  EventValidation _bad() =>
      const EventValidation.rejected(EventReason.schemaInvalid);

  EventValidation _validateMap(Map<dynamic, dynamic> m) {
    if (m.containsKey('version') && m['version'] != kPermittedEventVersion) {
      return const EventValidation.rejected(EventReason.unknownVersion);
    }
    if (m.keys.any((k) => k is! String || !_rootKeys.contains(k)) ||
        !_rootKeys.every(m.containsKey)) {
      return _bad();
    }
    if (m['origin_app'] != kOriginOstinato ||
        m['target_app'] != kTargetLifeos ||
        m['kind'] != kKindPracticeCompleted ||
        m['purpose'] != kPurposeDailyActivitySummary) {
      return _bad();
    }
    final eventId = m['event_id'];
    final idem = m['idempotency_key'];
    final subject = m['user_subject_id'];
    final consent = m['consent_id'];
    if (eventId is! String || !_uuid.hasMatch(eventId)) return _bad();
    if (idem is! String || !_uuid.hasMatch(idem)) return _bad();
    if (subject is! String || !_subject.hasMatch(subject)) return _bad();
    if (consent is! String || !_consent.hasMatch(consent)) return _bad();

    final rawScope = m['scope'];
    if (rawScope is! List ||
        rawScope.isEmpty ||
        rawScope.any((s) => s is! String || !_scopes.contains(s))) {
      return _bad();
    }
    final scope = rawScope.cast<String>().toSet().toList();

    final issued = _utc(m['issued_at']);
    final expires = _utc(m['expires_at']);
    if (issued == null || expires == null) return _bad();

    final payload = m['payload'];
    if (payload is! Map ||
        payload.keys.any((k) => k is! String || !_payloadKeys.contains(k)) ||
        !payload.containsKey('duration_seconds')) {
      return _bad();
    }
    final dur = payload['duration_seconds'];
    if (dur is! int || dur < kMinDurationSeconds || dur > kMaxDurationSeconds) {
      return _bad();
    }
    InstrumentCategory? category;
    if (payload.containsKey('instrument_category')) {
      category = InstrumentCategory.tryParse(payload['instrument_category']);
      if (category == null) return _bad();
      if (!scope.contains(kScopeInstrumentCategory)) {
        return const EventValidation.rejected(EventReason.scopeExceeded);
      }
    }

    final ttl = expires.difference(issued);
    if (ttl <= Duration.zero || ttl > config.eventTtl) {
      return const EventValidation.rejected(EventReason.ttlInvalid);
    }
    final now = clock.now().toUtc();
    if (now.isAfter(expires)) {
      return const EventValidation.rejected(EventReason.eventExpired);
    }
    if (issued.isAfter(now.add(config.clockSkewTolerance))) {
      return const EventValidation.rejected(EventReason.clockSkew);
    }
    return EventValidation.ok(
      PermittedEvent(
        eventId: eventId,
        userSubjectId: subject,
        consentId: consent,
        scope: List.unmodifiable(scope),
        issuedAt: issued,
        expiresAt: expires,
        durationSeconds: dur,
        instrumentCategory: category,
        idempotencyKey: idem,
      ),
    );
  }

  /// ISO-8601, zorunlu UTC (`Z`).
  static DateTime? _utc(Object? v) {
    if (v is! String || !v.endsWith('Z')) return null;
    final d = DateTime.tryParse(v);
    return (d != null && d.isUtc) ? d : null;
  }
}

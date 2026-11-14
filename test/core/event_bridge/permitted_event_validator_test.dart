import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/event_bridge/event_bridge_service.dart';
import 'package:lifeos/core/event_bridge/event_reason.dart';
import 'package:lifeos/core/event_bridge/permitted_event.dart';
import 'package:lifeos/core/event_bridge/permitted_event_validator.dart';

import 'event_fixtures.dart';

void main() {
  final validator = PermittedEventValidator(clock: kFixtureClock);

  EventReason? reasonOf(Object? raw) => validator.validate(raw).reason;

  test('geçerli olay kabul edilir ve alanlar eşlenir', () {
    final v = validator.validate(validEvent());
    expect(v.isValid, isTrue);
    expect(v.event!.durationSeconds, 1500);
    expect(v.event!.instrumentCategory, isNull);
    expect(v.event!.issuedAt.isUtc, isTrue);
  });

  test('JSON metni de kabul edilir; bozuk JSON SCHEMA_INVALID', () {
    expect(validator.validate(jsonEncode(validEvent())).isValid, isTrue);
    expect(reasonOf('{bozuk'), EventReason.schemaInvalid);
    expect(reasonOf(42), EventReason.schemaInvalid);
    expect(reasonOf('[1,2]'), EventReason.schemaInvalid);
  });

  test('scope içindeki instrument_category kabul edilir', () {
    final v = validator.validate(
      validEvent(
        scope: [kScopeDuration, kScopeInstrumentCategory],
        payload: {'duration_seconds': 60, 'instrument_category': 'keys'},
      ),
    );
    expect(v.event!.instrumentCategory, InstrumentCategory.keys);
  });

  test('T03: scope dışı instrument_category SCOPE_EXCEEDED', () {
    final r = reasonOf(
      validEvent(
        payload: {'duration_seconds': 60, 'instrument_category': 'keys'},
      ),
    );
    expect(r, EventReason.scopeExceeded);
  });

  test('T07: yasak/bilinmeyen payload alanları SCHEMA_INVALID', () {
    for (final f in ['audio_b64', 'heart_rate', 'mood', 'email']) {
      final r = reasonOf(
        validEvent(payload: {'duration_seconds': 60, f: kCanary}),
      );
      expect(r, EventReason.schemaInvalid, reason: f);
    }
  });

  test('bilinmeyen kök alan ve eksik zorunlu alan reddedilir', () {
    expect(
      reasonOf({...validEvent(), 'email': 'a@example.invalid'}),
      EventReason.schemaInvalid,
    );
    final missing = validEvent()..remove('consent_id');
    expect(reasonOf(missing), EventReason.schemaInvalid);
  });

  test('sürüm kontrolü: bilinmeyen sürüm UNKNOWN_VERSION', () {
    expect(
      reasonOf({...validEvent(), 'version': 2}),
      EventReason.unknownVersion,
    );
    expect(
      reasonOf({...validEvent(), 'version': '1'}),
      EventReason.unknownVersion,
    );
  });

  test('boyut sınırı: büyük metin ve büyük Map EVENT_TOO_LARGE', () {
    final big = validEvent()..['extra'] = 'x' * 3000;
    expect(reasonOf(jsonEncode(big)), EventReason.tooLarge);
    expect(reasonOf(big), EventReason.tooLarge);
  });

  test('tür/değer sınırları: süre 0, 14401, double, string reddedilir', () {
    for (final d in [0, 14401, -5, 12.5, '60', null]) {
      expect(
        reasonOf(validEvent(payload: {'duration_seconds': d})),
        EventReason.schemaInvalid,
        reason: '$d',
      );
    }
    expect(
      validator
          .validate(validEvent(payload: {'duration_seconds': 14400}))
          .isValid,
      isTrue,
    );
  });

  test('sabit alanlar: yanlış origin/target/kind/purpose reddedilir', () {
    for (final e in [
      {'origin_app': 'lifeos'},
      {'target_app': 'braavolabs'},
      {'kind': 'mood.logged'},
      {'purpose': 'marketing'},
    ]) {
      expect(reasonOf({...validEvent(), ...e}), EventReason.schemaInvalid);
    }
  });

  test('kimlik biçimleri: uuid, consent_id, user_subject_id', () {
    expect(
      reasonOf(validEvent(eventId: 'not-a-uuid')),
      EventReason.schemaInvalid,
    );
    expect(
      reasonOf(validEvent(consentId: 'cns_XYZ')),
      EventReason.schemaInvalid,
    );
    expect(reasonOf(validEvent(subject: 'abc')), EventReason.schemaInvalid);
  });

  test('TTL: 15 dk üstü ve ters aralık EVENT_TTL_INVALID', () {
    expect(
      reasonOf(validEvent(expiresAt: '2026-11-08T10:15:01Z')),
      EventReason.ttlInvalid,
    );
    expect(
      validator.validate(validEvent(expiresAt: '2026-11-08T10:15:00Z')).isValid,
      isTrue,
    );
    expect(
      reasonOf(validEvent(expiresAt: '2026-11-08T09:59:00Z')),
      EventReason.ttlInvalid,
    );
  });

  test('T13: süresi geçmiş EVENT_EXPIRED, gelecekteki CLOCK_SKEW', () {
    expect(
      reasonOf(
        validEvent(
          issuedAt: '2026-11-08T09:40:00Z',
          expiresAt: '2026-11-08T09:50:00Z',
        ),
      ),
      EventReason.eventExpired,
    );
    expect(
      reasonOf(
        validEvent(
          issuedAt: '2026-11-08T10:05:00Z',
          expiresAt: '2026-11-08T10:10:00Z',
        ),
      ),
      EventReason.clockSkew,
    );
  });

  test('zaman damgası UTC (Z) değilse reddedilir', () {
    expect(
      reasonOf(
        validEvent(
          issuedAt: '2026-11-08T13:00:00+03:00',
          expiresAt: '2026-11-08T13:10:00+03:00',
        ),
      ),
      EventReason.schemaInvalid,
    );
  });

  test('ret ve sonuç metinleri değer sızdırmaz', () {
    final v = validator.validate(
      validEvent(payload: {'duration_seconds': 60, 'mood': kCanary}),
    );
    expect('$v ${v.reason!.code}'.contains(kCanary), isFalse);
    final ok = validator.validate(validEvent());
    expect(ok.event.toString(), 'PermittedEvent(redacted)');
  });

  group('EventBridgeService bayrağı', () {
    test('varsayılan bayrak KAPALI', () {
      expect(kEventBridgeEnabled, isFalse);
      expect(EventBridgeService().enabled, isFalse);
    });

    test('kapalıyken tüm çağrılar no-op (geçerli ve geçersiz girdi)', () async {
      final s = EventBridgeService(enabled: false, clock: kFixtureClock);
      for (final raw in [validEvent(), 'çöp', null]) {
        final r = await s.receive(raw);
        expect(r.status, EventBridgeStatus.disabled);
        expect(r.event, isNull);
        expect(r.reason, isNull);
      }
    });

    test('açıkken doğrular', () async {
      final s = EventBridgeService(enabled: true, clock: kFixtureClock);
      // Rıza kapısı b'de: rızasız geçerli olay artık reddedilir.
      expect((await s.receive(validEvent())).reason, EventReason.noConsent);
      final bad = await s.receive({...validEvent(), 'version': 9});
      expect(bad.status, EventBridgeStatus.rejected);
      expect(bad.reason, EventReason.unknownVersion);
    });
  });
}

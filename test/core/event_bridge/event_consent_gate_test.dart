import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/event_bridge/event_bridge_service.dart';
import 'package:lifeos/core/event_bridge/event_reason.dart';
import 'package:lifeos/core/event_bridge/event_stores.dart';
import 'package:lifeos/core/event_bridge/permitted_event.dart';

import 'event_fixtures.dart';

const _subject = '0123456789abcdef0123456789abcdef';

void main() {
  late TestClock clock;
  late InMemoryConsentStore consents;
  late InMemoryDeliveredEventStore delivered;
  late int idSeq;
  late EventBridgeService service;

  setUp(() {
    clock = TestClock(kFixtureNow);
    consents = InMemoryConsentStore();
    delivered = InMemoryDeliveredEventStore();
    idSeq = 0;
    service = EventBridgeService(
      enabled: true,
      clock: clock,
      consents: consents,
      delivered: delivered,
      consentIdGenerator: () =>
          'cns_${(idSeq++).toRadixString(16).padLeft(16, '0')}',
    );
  });

  Map<String, Object?> event({
    required String consentId,
    String eventId = '11111111-1111-4111-8111-111111111111',
    String idem = '22222222-2222-4222-8222-222222222222',
    String subject = _subject,
    List<String> scope = const [kScopeDuration],
    Map<String, Object?>? payload,
  }) => eventAt(
    clock.now(),
    eventId: eventId,
    idempotencyKey: idem,
    consentId: consentId,
    subject: subject,
    scope: scope,
    payload: payload,
  );

  test('T01: rıza yok -> NO_CONSENT, sıfır kayıt', () async {
    final r = await service.receive(event(consentId: 'cns_0123456789abcdef'));
    expect(r.reason, EventReason.noConsent);
    expect(delivered.count(), 0);
  });

  test('rıza var -> kabul ve minimize kayıt', () async {
    final c = service.grantConsent(userSubjectId: _subject)!;
    final r = await service.receive(event(consentId: c.consentId));
    expect(r.status, EventBridgeStatus.accepted);
    final stored = delivered.forConsent(c.consentId).single;
    expect(stored.durationSeconds, 1500);
    expect(stored.instrumentCategory, isNull);
  });

  test('grant: 90 gün süre ve her seferinde yeni consent_id', () {
    final a = service.grantConsent(userSubjectId: _subject)!;
    final b = service.grantConsent(userSubjectId: _subject)!;
    expect(a.consentId, isNot(b.consentId));
    expect(a.expiresAt.difference(a.grantedAt), const Duration(days: 90));
  });

  test('T09/T10: revoke -> yeni olay ret, purge sayısı, tombstone', () async {
    final c = service.grantConsent(userSubjectId: _subject)!;
    await service.receive(event(consentId: c.consentId));
    await service.receive(
      event(
        consentId: c.consentId,
        eventId: '33333333-3333-4333-8333-333333333333',
        idem: '44444444-4444-4444-8444-444444444444',
      ),
    );
    expect(delivered.count(), 2);

    final rev = service.revokeConsent(c.consentId);
    expect(rev.revoked, isTrue);
    expect(rev.purgedCount, 2);
    expect(delivered.count(), 0);

    final t = consents.tombstone(c.consentId)!;
    expect(t.revokedAt, kFixtureNow);
    expect(consents.find(c.consentId), isNull);

    final r = await service.receive(
      event(
        consentId: c.consentId,
        eventId: '55555555-5555-4555-8555-555555555555',
        idem: '66666666-6666-4666-8666-666666666666',
      ),
    );
    expect(r.reason, EventReason.consentRevoked);
    expect(delivered.count(), 0);
  });

  test('revoke yalnız ilgili rızanın kayıtlarını siler', () async {
    final a = service.grantConsent(userSubjectId: _subject)!;
    final b = service.grantConsent(
      userSubjectId: 'ffffffffffffffffffffffffffffffff',
    )!;
    await service.receive(event(consentId: a.consentId));
    await service.receive(
      event(
        consentId: b.consentId,
        subject: 'ffffffffffffffffffffffffffffffff',
        eventId: '33333333-3333-4333-8333-333333333333',
        idem: '44444444-4444-4444-8444-444444444444',
      ),
    );
    expect(service.revokeConsent(a.consentId).purgedCount, 1);
    expect(delivered.forConsent(b.consentId), hasLength(1));
  });

  test('bilinmeyen/çift revoke no-op', () {
    expect(service.revokeConsent('cns_deadbeefdeadbeef').revoked, isFalse);
    final c = service.grantConsent(userSubjectId: _subject)!;
    expect(service.revokeConsent(c.consentId).revoked, isTrue);
    expect(service.revokeConsent(c.consentId).revoked, isFalse);
  });

  test('tombstone kullanıcı kimliği taşımaz', () {
    final c = service.grantConsent(userSubjectId: _subject)!;
    service.revokeConsent(c.consentId);
    final t = consents.tombstone(c.consentId)!;
    expect(t.toString().contains(_subject), isFalse);
    expect(t.consentId, c.consentId);
  });

  test(
    'TTL: rıza süresi aşımı -> CONSENT_EXPIRED (Clock enjeksiyonu)',
    () async {
      final c = service.grantConsent(userSubjectId: _subject)!;
      clock.advance(const Duration(days: 89));
      expect(
        (await service.receive(event(consentId: c.consentId))).status,
        EventBridgeStatus.accepted,
      );
      clock.advance(const Duration(days: 1));
      final r = await service.receive(
        event(
          consentId: c.consentId,
          eventId: '33333333-3333-4333-8333-333333333333',
          idem: '44444444-4444-4444-8444-444444444444',
        ),
      );
      expect(r.reason, EventReason.consentExpired);
    },
  );

  test(
    'T05: başka kullanıcının özne kimliği -> CONSENT_SUBJECT_MISMATCH',
    () async {
      final c = service.grantConsent(userSubjectId: _subject)!;
      final r = await service.receive(
        event(
          consentId: c.consentId,
          subject: 'ffffffffffffffffffffffffffffffff',
        ),
      );
      expect(r.reason, EventReason.consentSubjectMismatch);
      expect(delivered.count(), 0);
    },
  );

  test(
    'T03: consent yalnız duration; olay scope ve kategori ister -> ret',
    () async {
      final c = service.grantConsent(userSubjectId: _subject)!;
      final r = await service.receive(
        event(
          consentId: c.consentId,
          scope: const [kScopeDuration, kScopeInstrumentCategory],
          payload: {'duration_seconds': 60, 'instrument_category': 'keys'},
        ),
      );
      expect(r.reason, EventReason.scopeExceeded);
      expect(delivered.count(), 0);
    },
  );

  test('tam scope rızasında kategori saklanır', () async {
    final c = service.grantConsent(
      userSubjectId: _subject,
      scope: {kScopeDuration, kScopeInstrumentCategory},
    )!;
    await service.receive(
      event(
        consentId: c.consentId,
        scope: const [kScopeDuration, kScopeInstrumentCategory],
        payload: {'duration_seconds': 60, 'instrument_category': 'keys'},
      ),
    );
    expect(
      delivered.forConsent(c.consentId).single.instrumentCategory,
      InstrumentCategory.keys,
    );
  });

  test(
    'T12: aynı event_id veya idempotency_key -> REPLAY, tek kayıt',
    () async {
      final c = service.grantConsent(userSubjectId: _subject)!;
      await service.receive(event(consentId: c.consentId));
      final same = await service.receive(event(consentId: c.consentId));
      expect(same.reason, EventReason.replay);
      final sameIdem = await service.receive(
        event(
          consentId: c.consentId,
          eventId: '33333333-3333-4333-8333-333333333333',
        ),
      );
      expect(sameIdem.reason, EventReason.replay);
      expect(delivered.count(), 1);
    },
  );

  test(
    'T15: yeniden verme -> eski consent_id ret, yeni kabul, tombstone kalır',
    () async {
      final old = service.grantConsent(userSubjectId: _subject)!;
      service.revokeConsent(old.consentId);
      final fresh = service.grantConsent(userSubjectId: _subject)!;
      expect(
        (await service.receive(event(consentId: old.consentId))).reason,
        EventReason.consentRevoked,
      );
      expect(
        (await service.receive(event(consentId: fresh.consentId))).status,
        EventBridgeStatus.accepted,
      );
      expect(consents.tombstone(old.consentId), isNotNull);
    },
  );

  test('bayrak kapalı: grant/revoke/receive no-op, depo boş', () async {
    final off = EventBridgeService(
      enabled: false,
      clock: clock,
      consents: consents,
      delivered: delivered,
    );
    expect(off.grantConsent(userSubjectId: _subject), isNull);
    expect(off.revokeConsent('cns_0123456789abcdef').revoked, isFalse);
    final r = await off.receive(event(consentId: 'cns_0123456789abcdef'));
    expect(r.status, EventBridgeStatus.disabled);
    expect(delivered.count(), 0);
  });
}

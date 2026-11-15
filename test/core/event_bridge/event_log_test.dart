import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/event_bridge/event_bridge_audit.dart';
import 'package:lifeos/core/event_bridge/event_bridge_service.dart';
import 'package:lifeos/core/event_bridge/event_reason.dart';
import 'package:lifeos/core/event_bridge/event_stores.dart';
import 'package:lifeos/core/event_bridge/permitted_event.dart';

import 'event_bridge_fixture.dart';
import 'event_fixtures.dart';

const _subject = '0123456789abcdef0123456789abcdef';

void main() {
  late TestClock clock;
  late InMemoryDeliveredEventStore delivered;
  late InMemoryAuditSink audit;
  late int idSeq;
  late EventBridgeService service;

  EventBridgeService build({bool enabled = true}) {
    idSeq = 0;
    return EventBridgeService(
      enabled: enabled,
      clock: clock,
      delivered: delivered,
      audit: audit,
      consentIdGenerator: () => consentIdFor(idSeq++),
    );
  }

  setUp(() {
    clock = TestClock(kFixtureNow);
    delivered = InMemoryDeliveredEventStore();
    audit = InMemoryAuditSink();
    service = build();
  });

  Map<String, Object?> ev(
    String consentId, {
    String eventId = '11111111-1111-4111-8111-111111111111',
    String idem = '22222222-2222-4222-8222-222222222222',
    Map<String, Object?>? payload,
  }) => eventAt(
    clock.now(),
    consentId: consentId,
    eventId: eventId,
    idempotencyKey: idem,
    payload: payload,
  );

  test('günlük: ekleme ve okuma (delete_at = +30 gün)', () async {
    final c = service.grantConsent(userSubjectId: _subject)!;
    await service.receive(ev(c.consentId));
    final log = service.loggedEvents();
    expect(log, hasLength(1));
    expect(log.single.durationSeconds, 1500);
    expect(
      log.single.deleteAt.difference(log.single.receivedAt),
      const Duration(days: 30),
    );
    expect(service.loggedEvents(consentId: c.consentId), hasLength(1));
    expect(service.loggedEvents(consentId: 'cns_0000000000000099'), isEmpty);
  });

  test('30 gün saklama temizliği: 29. gün kalır, 30. gün silinir', () async {
    final c = service.grantConsent(userSubjectId: _subject)!;
    await service.receive(ev(c.consentId));
    clock.advance(const Duration(days: 29));
    expect(service.purgeExpiredEvents(), 0);
    expect(service.loggedEvents(), hasLength(1));
    clock.advance(const Duration(days: 1));
    expect(service.purgeExpiredEvents(), 1);
    expect(service.loggedEvents(), isEmpty);
  });

  test('temizlik yalnız süresi dolanı siler', () async {
    final c = service.grantConsent(userSubjectId: _subject)!;
    await service.receive(ev(c.consentId));
    clock.advance(const Duration(days: 20));
    await service.receive(
      ev(
        c.consentId,
        eventId: '33333333-3333-4333-8333-333333333333',
        idem: '44444444-4444-4444-8444-444444444444',
      ),
    );
    clock.advance(const Duration(days: 11));
    expect(service.purgeExpiredEvents(), 1);
    expect(service.loggedEvents(), hasLength(1));
  });

  test('bayrak kapalı: günlük boş, temizlik 0, denetim kaydı yok', () async {
    final off = build(enabled: false);
    expect(off.loggedEvents(), isEmpty);
    expect(off.purgeExpiredEvents(), 0);
    await off.receive(ev('cns_0000000000000000'));
    expect(audit.entries, isEmpty);
  });

  test('denetim kaydı: yalnız durum, reason, event_id, özne 6 hex', () async {
    final c = service.grantConsent(userSubjectId: _subject)!;
    await service.receive(ev(c.consentId));
    await service.receive(
      ev(
        'cns_ffffffffffffffff',
        eventId: '33333333-3333-4333-8333-333333333333',
        idem: '44444444-4444-4444-8444-444444444444',
      ),
    );
    final ok = audit.entries[0];
    expect(ok.status, EventBridgeStatus.accepted);
    expect(ok.eventId, '11111111-1111-4111-8111-111111111111');
    expect(ok.subjectShort, '012345');
    final rej = audit.entries[1];
    expect(rej.reasonCode, 'NO_CONSENT');
    final text = audit.entries.join('\n');
    expect(text.contains(_subject), isFalse);
    expect(text.contains('1500'), isFalse);
    expect(text.contains(c.consentId), isFalse);
  });

  test(
    'T14 sızıntı: kanarya hiçbir çıktıda görünmez (print/debugPrint/audit/sonuç)',
    () async {
      final c = service.grantConsent(userSubjectId: _subject)!;
      final printed = <String>[];
      final oldDebug = debugPrint;
      debugPrint = (String? m, {int? wrapWidth}) => printed.add(m ?? '');
      final results = <String>[];
      try {
        await runZoned(
          () async {
            for (final raw in <Object?>[
              ev(
                c.consentId,
                payload: {'duration_seconds': 60, 'mood': kCanary},
              ),
              {...ev(c.consentId), 'email': '$kCanary@example.invalid'},
              ev(
                c.consentId,
                payload: {'duration_seconds': 60, 'audio_b64': kCanary},
              ),
              '{"x":"$kCanary"',
              {...ev(c.consentId), 'version': kCanary},
              {...ev(c.consentId), 'note': kCanary * 200},
            ]) {
              final r = await service.receive(raw);
              results.add('$r ${r.reason?.code} ${r.event}');
            }
          },
          zoneSpecification: ZoneSpecification(
            print: (self, parent, zone, line) => printed.add(line),
          ),
        );
      } finally {
        debugPrint = oldDebug;
      }
      expect(results.every((r) => !r.contains(kCanary)), isTrue);
      expect(printed, isEmpty);
      expect(audit.entries.join('\n').contains(kCanary), isFalse);
      expect(audit.entries, hasLength(6));
      expect(audit.entries.every((e) => e.eventId == null), isTrue);
      expect(delivered.count(), 0);
    },
  );

  test('kaynak incelemesi: köprü kodunda ağ/log/telemetri kullanımı yok', () {
    final forbidden = RegExp(
      r"dart:io|dart:developer|package:http|package:dio|sentry|supabase|firebase|\bprint\(|debugPrint|log\(|HttpClient|Socket",
      caseSensitive: false,
    );
    final files = Directory('lib/core/event_bridge')
        .listSync()
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();
    expect(files, isNotEmpty);
    for (final f in files) {
      final hit = forbidden.firstMatch(f.readAsStringSync());
      expect(hit, isNull, reason: '${f.path}: ${hit?.group(0)}');
    }
  });

  group('CORE-P1-02 fikstür (seed=20261108)', () {
    Future<(List<String>, String)> run() async {
      clock = TestClock(kFixtureNow);
      delivered = InMemoryDeliveredEventStore();
      audit = InMemoryAuditSink();
      service = build();
      grantSyntheticConsents(service);
      final lines = <String>[];
      for (final e in buildSyntheticEvents(clock.now())) {
        final r = await service.receive(e.json);
        lines.add('${e.user}:${r.status.name}:${r.reason?.code}');
      }
      final digest = sha256.convert(utf8.encode(lines.join('|'))).toString();
      return (lines, digest);
    }

    test('T16: 100 olay; opt-in 12x5=60 kabul, 8x5=40 NO_CONSENT', () async {
      final (lines, _) = await run();
      expect(lines, hasLength(100));
      expect(lines.where((l) => l.contains(':accepted:')), hasLength(60));
      expect(lines.where((l) => l.endsWith('NO_CONSENT')), hasLength(40));
      expect(delivered.count(), 60);
    });

    test(
      'T16: opt-in olmayan kullanıcının depoda izi yok; yalnız şema alanları',
      () async {
        await run();
        final optOut = [for (var u = kOptIn; u < kUsers; u++) synthSubject(u)];
        for (final e in delivered.all()) {
          expect(optOut.contains(e.userSubjectId), isFalse);
        }
        final dur = delivered.all().where(
          (e) => e.userSubjectId == synthSubject(11),
        );
        expect(dur.every((e) => e.instrumentCategory == null), isTrue);
        final full = delivered.all().where(
          (e) => e.userSubjectId == synthSubject(0),
        );
        expect(
          full.every((e) => e.instrumentCategory == InstrumentCategory.keys),
          isTrue,
        );
      },
    );

    test('T16: aynı seed iki koşuda aynı sonuç özeti', () async {
      final (_, d1) = await run();
      final (_, d2) = await run();
      expect(d1, d2);
    });

    test(
      'T03 eşdeğeri: yalnız duration rızalı kullanıcı kategori gönderirse ret',
      () async {
        grantSyntheticConsents(service);
        final r = await service.receive(
          eventAt(
            clock.now(),
            consentId: consentIdFor(11),
            subject: synthSubject(11),
            scope: const [kScopeDuration, kScopeInstrumentCategory],
            payload: {'duration_seconds': 90, 'instrument_category': 'keys'},
          ),
        );
        expect(r.reason, EventReason.scopeExceeded);
      },
    );

    test('fikstür JSON-uyumlu ve PII/kanarya içermez', () {
      final all = buildSyntheticEvents(
        kFixtureNow,
      ).map((e) => jsonEncode(e.json)).join();
      expect(all.contains(kCanary), isFalse);
      expect(
        RegExp(r'@|\+\d{10,}|\b\d{1,3}(\.\d{1,3}){3}\b').hasMatch(all),
        isFalse,
      );
    });
  });
}

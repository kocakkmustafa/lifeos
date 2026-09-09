// LIFEOS-P0-01 — `beforeSend` tek güvenlik katmanı olarak kullanılmaz.
//
// `configureSentryPrivacyGates` (lib/core/services/sentry_privacy_gate.dart)
// `main.dart`'ın boot'ta gerçekte çalıştırdığı AYNI fonksiyon — bu test onun
// bir kopyasını değil kendisini sınar. `SentryFlutter.init`i uçtan uca
// çalıştırmıyoruz: sentry_flutter'ın native entegrasyon kaydı (macOS/Android/
// iOS bridge'leri) `@internal`/`src`-altı test yardımcıları gerektiriyor ve
// asıl sınamak istediğimiz — consent kapısının DART tarafındaki mantığı —
// bunlardan bağımsız. `SentryFlutterOptions`'ı doğrudan kurup fonksiyonu
// uyguluyor, sonuçtaki `beforeSend`/`enableAutoSessionTracking` alanlarını
// gerçek girdilerle çağırıyoruz.
@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
// SDK 9.22.0's protocol transaction requires this internal tracer. The fixture
// never initializes Sentry, finishes its root span, or installs a transport.
// sentry is pinned transitively by sentry_flutter in pubspec.lock.
// ignore: implementation_imports, depend_on_referenced_packages
import 'package:sentry/src/noop_hub.dart';
// ignore: implementation_imports, depend_on_referenced_packages
import 'package:sentry/src/sentry_tracer.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'package:lifeos/core/services/sentry_privacy_gate.dart';
import 'package:lifeos/core/storage/hive_service.dart';

Future<SentryTransaction> _transaction({bool sampled = true}) async {
  // ignore: invalid_use_of_internal_member
  final tracer = SentryTracer(
    SentryTransactionContext(
      'synthetic screen load',
      'ui.load',
      description: 'screen rendering',
      traceId: SentryId.fromId('11111111111111111111111111111111'),
      spanId: SpanId.fromId('2222222222222222'),
      parentSpanId: SpanId.fromId('3333333333333333'),
      samplingDecision: SentryTracesSamplingDecision(sampled),
      origin: 'manual.test',
    ),
    NoOpHub(),
    startTimestamp: DateTime.utc(2026, 1, 1),
  );
  tracer.setData('diagnostic', 'seeded-root-secret');
  tracer.status = const SpanStatus.ok();
  final child = tracer.startChild(
    'ui.layout',
    startTimestamp: DateTime.utc(2026, 1, 1, 0, 0, 1),
  );
  await child.finish(endTimestamp: DateTime.utc(2026, 1, 1, 0, 0, 2));
  final transaction = SentryTransaction(
    tracer,
    eventId: SentryId.fromId('44444444444444444444444444444444'),
    timestamp: DateTime.utc(2026, 1, 1, 0, 0, 3),
    user: SentryUser(id: 'seeded-user', email: 'seeded@example.invalid'),
    request: SentryRequest(
      url:
          'https://seeded-user:seeded-pass@provider.invalid:8443/path'
          '?token=seeded-query#seeded-fragment',
      method: 'POST',
      queryString: 'token=seeded-query',
      fragment: 'seeded-fragment',
      cookies: 'seeded-cookie',
      headers: const {'authorization': 'seeded-header'},
      data: const {'diagnostic': 'seeded-body'},
      env: const {'diagnostic': 'seeded-env'},
    ),
    measurements: {'frames': SentryMeasurement('frames', 12)},
  );
  transaction.contexts['custom'] = {'diagnostic': 'seeded-context'};
  transaction.fingerprint = ['seeded-fingerprint'];
  transaction.contexts.trace!.replayId = SentryId.fromId(
    '55555555555555555555555555555555',
  );
  return transaction;
}

void main() {
  group('LIFEOS-P0-01 — Sentry gizlilik kapıları', () {
    late Directory tempDir;
    late SentryFlutterOptions options;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('lifeos_sentry_gate_');
      await HiveService.initForTesting(tempDir.path);
      options = SentryFlutterOptions(
        dsn: 'https://public@fake.sentry.example/1',
      );
      configureSentryPrivacyGates(options);
    });

    tearDown(() async {
      await Hive.deleteFromDisk();
      await tempDir.delete(recursive: true);
    });

    test(
      'enableAutoSessionTracking kalıcı kapalı — consent durumundan bağımsız',
      () {
        // `beforeSend`/`beforeSendTransaction` yalnız error/transaction
        // event'lerini filtreler; init/foreground session envelope'u bu
        // hook'lardan hiç geçmez. Onu kapatan TEK mekanizma budur — Hive
        // bu noktada henüz açık olmayabileceği için consent okunarak
        // koşullu bırakılamaz (bkz. sentry_privacy_gate.dart yorum).
        expect(options.enableAutoSessionTracking, isFalse);
        expect(options.sendDefaultPii, isFalse);
      },
    );

    test('consent=false: beforeSend gerçek hatayı düşürür (null döner)', () {
      expect(HiveService.readCrashReportingEnabled(), isFalse);

      // ignore: deprecated_member_use
      final event = SentryEvent(
        throwable: Exception('senaryo: onay öncesi hata'),
        user: SentryUser(id: 'should-not-leak'),
      );

      expect(
        options.beforeSend!(event, Hint()),
        isNull,
        reason: 'consent false iken hiçbir event ağa çıkmamalı',
      );
    });

    test(
      'consent=true: beforeSend hatayı geçirir ve user alanını temizler',
      () async {
        await HiveService.writeCrashReportingEnabled(true);
        expect(HiveService.readCrashReportingEnabled(), isTrue);

        final event = SentryEvent(
          throwable: Exception('senaryo: onay sonrası hata'),
          user: SentryUser(id: 'should-not-leak', email: 'leak@example.com'),
        );

        final result = options.beforeSend!(event, Hint());
        expect(
          result,
          isNotNull,
          reason: 'consent true iken gerçek hata geçmeli',
        );
        expect(
          (result as SentryEvent).user,
          isNull,
          reason: 'beforeSend event.user\'ı temizlemeli — PII sızmamalı',
        );
      },
    );

    test(
      'BYOK-RED-13 provider credentials are structurally redacted',
      () async {
        await HiveService.writeCrashReportingEnabled(true);
        final event = SentryEvent(
          request: SentryRequest(
            url: 'https://provider.invalid/path?token=seeded-secret#private',
            headers: const {
              'authorization': 'Bearer seeded-secret',
              'x-cg-demo-api-key': 'seeded-secret',
              'x-finnhub-token': 'seeded-secret',
            },
            data: const {'benign': 'seeded-secret'},
          ),
          // ignore: deprecated_member_use
          extra: const {'operation': 'seeded-secret'},
        );

        final sanitized = options.beforeSend!(event, Hint()) as SentryEvent?;

        expect(sanitized, isNotNull);
        expect(sanitized!.request!.url, 'https://provider.invalid/path');
        expect(sanitized.request!.headers, isEmpty);
        expect(sanitized.request!.data, isNull);
        // ignore: deprecated_member_use
        expect(sanitized.extra, isNull);
        expect(sanitized.toJson().toString(), isNot(contains('seeded-secret')));
      },
    );

    test(
      'beforeSendTransaction defaults to dropping populated events',
      () async {
        expect(HiveService.readCrashReportingEnabled(), isFalse);
        expect(
          await options.beforeSendTransaction!(await _transaction(), Hint()),
          isNull,
        );
      },
    );

    for (final sampled in [true, false]) {
      test(
        'transaction envelope is redacted; trace survives (sampled=$sampled)',
        () async {
          await HiveService.writeCrashReportingEnabled(true);
          final transaction = await _transaction(sampled: sampled);
          final before = transaction.toJson();
          final traceBefore = transaction.contexts.trace!;
          expect(
            traceBefore.data,
            containsPair('diagnostic', 'seeded-root-secret'),
          );
          expect(transaction.spans, hasLength(1));
          expect(transaction.spans.single.finished, isTrue);
          final result = await options.beforeSendTransaction!(
            transaction,
            Hint(),
          );

          expect(result, same(transaction));
          expect(result!.user, isNull);
          expect(result.request!.toJson(), {
            'url': 'https://provider.invalid:8443/path',
            'method': 'POST',
          });
          // ignore: deprecated_member_use
          expect(result.extra, isNull);
          expect(result.fingerprint, isNull);
          expect(result.contexts.toJson().keys, ['trace']);
          final traceAfter = result.contexts.trace!;
          expect(traceAfter, isNot(same(traceBefore)));
          expect(traceAfter.data, isNull);
          expect(traceAfter.sampled, sampled);
          expect(result.sampled, sampled);
          final expectedTrace = Map<String, dynamic>.from(traceBefore.toJson())
            ..remove('data');
          expect(traceAfter.toJson(), expectedTrace);
          final after = result.toJson();
          for (final key in [
            'event_id',
            'type',
            'transaction',
            'timestamp',
            'start_timestamp',
            'spans',
            'measurements',
            'transaction_info',
          ]) {
            expect(after[key], before[key], reason: '$key must survive');
          }
          expect(after.toString(), isNot(contains('seeded-')));
          expect(after.toString(), isNot(contains('seeded@example.invalid')));
          // Clearing the envelope must not mutate the shared source trace data.
          expect(
            traceBefore.data,
            containsPair('diagnostic', 'seeded-root-secret'),
          );
        },
      );
    }

    test(
      'trace unknown fields cannot reintroduce redacted envelope keys',
      () async {
        await HiveService.writeCrashReportingEnabled(true);
        final transaction = await _transaction();
        transaction.contexts.trace = SentryTraceContext.fromJson({
          'trace_id': '11111111111111111111111111111111',
          'span_id': '2222222222222222',
          'op': 'ui.load',
          'user': {'email': 'seeded@example.invalid'},
          'extra': {'diagnostic': 'seeded-unknown'},
        });
        final result = await options.beforeSendTransaction!(
          transaction,
          Hint(),
        );
        expect(
          result!.contexts.trace!.toJson().keys,
          unorderedEquals(['trace_id', 'span_id', 'op']),
        );
        expect(result.toJson().toString(), isNot(contains('seeded')));
      },
    );

    test('consent revocation applies without recreating callbacks', () async {
      await HiveService.writeCrashReportingEnabled(true);
      expect(
        await options.beforeSendTransaction!(await _transaction(), Hint()),
        isNotNull,
      );
      await HiveService.writeCrashReportingEnabled(false);
      expect(
        await options.beforeSendTransaction!(await _transaction(), Hint()),
        isNull,
      );
      expect(await options.beforeSend!(SentryEvent(), Hint()), isNull);
    });

    for (final (url, expected) in <(String?, String?)>[
      (null, null),
      ('https://[invalid', null),
      (
        'https://provider.invalid:999999999999999999999999999999/path'
            '?token=seeded-query',
        null,
      ),
      ('/relative?token=seeded-query#seeded-fragment', '/relative'),
    ]) {
      test('both callbacks safely sanitize request URL $url', () async {
        await HiveService.writeCrashReportingEnabled(true);
        final transaction = await _transaction();
        transaction.request = SentryRequest(url: url, method: 'GET');
        final event = SentryEvent(
          request: SentryRequest(url: url, method: 'GET'),
          contexts: Contexts()..['custom'] = {'value': 'seeded-context'},
          fingerprint: ['seeded-fingerprint'],
        );
        for (final result in [
          await options.beforeSend!(event, Hint()),
          await options.beforeSendTransaction!(transaction, Hint()),
        ]) {
          expect(result, isNotNull);
          expect(result!.request!.url, expected);
          expect(result.request!.method, 'GET');
          expect(result.toJson().toString(), isNot(contains('seeded')));
        }
      });
    }

    test(
      'a transaction with an absent trace is still safely sanitized',
      () async {
        await HiveService.writeCrashReportingEnabled(true);
        final transaction = await _transaction();
        transaction.contexts = Contexts();
        final result = await options.beforeSendTransaction!(
          transaction,
          Hint(),
        );
        expect(result, same(transaction));
        expect(result!.sampled, isFalse);
        expect(result.contexts.trace, isNull);
        expect(result.toJson().toString(), isNot(contains('seeded')));
      },
    );
  });
}

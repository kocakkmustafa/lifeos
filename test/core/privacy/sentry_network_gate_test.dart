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
// SDK 10.x's protocol transaction requires this internal tracer. The fixture
// never initializes Sentry, finishes its root span, or installs a transport.
// sentry is pinned transitively by sentry_flutter in pubspec.lock.
// ignore: depend_on_referenced_packages
import 'package:sentry/src/noop_hub.dart';
// Same pinned package as the line above.
// ignore: depend_on_referenced_packages
import 'package:sentry/src/telemetry/span/transaction/sentry_tracer.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/services/sentry_privacy_gate.dart';
import 'package:lifeos/domain/consent/consent.dart';
import '../../helpers/consent_fixtures.dart';
import 'package:lifeos/core/storage/hive_service.dart';

Future<SentryTransaction> _transaction({bool sampled = true}) async {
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

/// Çökme raporu AÇIK = yerel bayrak + R3 rızası kaydı (LIFE-155).
Future<void> _enableWithConsent() async {
  expect(
    await const SecureSettingsConsentStore().write(
      consentFixture(granted: {ConsentPurpose.crashReport}),
    ),
    isTrue,
  );
  await HiveService.writeCrashReportingEnabled(true);
}

void main() {
  group('LIFEOS-P0-01 — Sentry gizlilik kapıları', () {
    late Directory tempDir;
    late SentryFlutterOptions options;

    setUp(() async {
      useConsentOwner();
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

    test('private automatic print/native collection is disabled at boot', () {
      expect(options.enablePrintBreadcrumbs, isFalse);
      expect(options.enableAutoNativeBreadcrumbs, isFalse);
      expect(options.enableAppLifecycleBreadcrumbs, isTrue);
      expect(options.beforeBreadcrumb, isNotNull);
    });

    test(
      'scope breadcrumb ingestion is consent gated and strips private text',
      () async {
        expect(options.beforeBreadcrumb, isNotNull);
        final scope = Scope(options);
        final lifecycle = Breadcrumb(
          category: 'app.lifecycle',
          type: 'navigation',
          data: {'state': 'resumed'},
          message: 'seeded-private',
        );
        await scope.addBreadcrumb(lifecycle);
        expect(scope.breadcrumbs, isEmpty);
        await _enableWithConsent();
        await scope.addBreadcrumb(
          Breadcrumb.console(message: 'seeded-journal'),
        );
        await scope.addBreadcrumb(lifecycle);
        expect(scope.breadcrumbs, hasLength(1));
        expect(scope.breadcrumbs.single.message, isNull);
        expect(scope.breadcrumbs.single.data, {'state': 'resumed'});
        await HiveService.writeCrashReportingEnabled(false);
        await scope.addBreadcrumb(lifecycle);
        expect(scope.breadcrumbs, hasLength(1));
      },
    );

    for (final kind in ['error', 'transaction']) {
      test(
        '$kind filters direct breadcrumbs without mutating source objects',
        () async {
          await _enableWithConsent();
          final safeTime = DateTime.utc(2026, 9, 13);
          final lifecycle = Breadcrumb.fromJson({
            'timestamp': safeTime.toIso8601String(),
            'category': 'app.lifecycle',
            'type': 'navigation',
            'level': 'warning',
            'message': 'seeded-free-text',
            'data': {'state': 'paused', 'innocent': 'seeded-nested'},
            'innocent_unknown': {'value': 'seeded-unknown'},
          });
          final sourceJson = lifecycle.toJson();
          final event = kind == 'transaction'
              ? await _transaction()
              : SentryEvent();
          event.breadcrumbs = [
            for (final category in [
              'console',
              'http',
              'navigation',
              'ui.click',
              'custom',
            ])
              Breadcrumb(
                category: category,
                type: 'debug',
                message: 'seeded-message',
                data: {'value': 'seeded-private'},
              ),
            lifecycle,
          ];
          final result = kind == 'transaction'
              ? await options.beforeSendTransaction!(
                  event as SentryTransaction,
                  Hint(),
                )
              : await options.beforeSend!(event, Hint());
          expect(result, same(event));
          expect(result!.breadcrumbs, hasLength(1));
          final crumb = result.breadcrumbs!.single;
          expect(crumb, isNot(same(lifecycle)));
          expect(crumb.toJson(), {
            'timestamp': sourceJson['timestamp'],
            'category': 'app.lifecycle',
            'type': 'navigation',
            'level': 'info',
            'data': {'state': 'paused'},
          });
          expect(result.toJson().toString(), isNot(contains('seeded-')));
          expect(lifecycle.toJson(), sourceJson);
        },
      );
    }

    test(
      'breadcrumb allowlist accepts only exact finite lifecycle states',
      () async {
        await _enableWithConsent();
        expect(options.beforeBreadcrumb, isNotNull);
        expect(options.beforeBreadcrumb!(null, Hint()), isNull);
        expect(
          options.beforeBreadcrumb!(
            Breadcrumb(category: 'app.lifecycle', type: 'navigation'),
            Hint(),
          ),
          isNull,
        );
        for (final state in [
          'resumed',
          'inactive',
          'paused',
          'detached',
          'hidden',
        ]) {
          final result = options.beforeBreadcrumb!(
            Breadcrumb(
              category: 'app.lifecycle',
              type: 'navigation',
              data: {'state': state, 'text': 'seeded-secret'},
            ),
            Hint(),
          );
          expect(result!.data, {'state': state});
        }
        for (final state in <Object?>[
          null,
          1,
          true,
          ['paused'],
          {'state': 'paused'},
          'Paused',
          'paused seeded-private',
          'AppLifecycleState.paused',
        ]) {
          expect(
            options.beforeBreadcrumb!(
              Breadcrumb(
                category: 'app.lifecycle',
                type: 'navigation',
                data: {'state': state},
              ),
              Hint(),
            ),
            isNull,
          );
        }
        expect(
          options.beforeBreadcrumb!(
            Breadcrumb(
              category: 'app.lifecycle',
              type: 'seeded-private',
              data: {'state': 'paused'},
            ),
            Hint(),
          ),
          isNull,
        );
      },
    );

    test(
      'lazy cast errors cannot restore raw breadcrumbs through SDK fallback',
      () async {
        await _enableWithConsent();
        final malformed = Breadcrumb(
          category: 'app.lifecycle',
          type: 'navigation',
          message: 'seeded-private-message',
          data: <String, Object>{'state': 123}.cast<String, String>(),
        );
        final scope = Scope(options);
        await scope.addBreadcrumb(malformed);
        expect(scope.breadcrumbs, isEmpty);
        for (final event in [SentryEvent(), await _transaction()]) {
          event.breadcrumbs = [malformed];
          final result = event is SentryTransaction
              ? await options.beforeSendTransaction!(event, Hint())
              : await options.beforeSend!(event, Hint());
          expect(result, same(event));
          expect(result!.breadcrumbs, isEmpty);
          expect(result.toJson().toString(), isNot(contains('seeded-')));
        }
      },
    );

    test(
      'unavailable or malformed consent cannot leak through breadcrumb callback errors',
      () async {
        expect(options.beforeBreadcrumb, isNotNull);
        final crumb = Breadcrumb(
          category: 'app.lifecycle',
          type: 'navigation',
          data: {'state': 'resumed'},
        );
        await HiveService.writeAppMeta({'crashReportingEnabled': 'true'});
        expect(options.beforeBreadcrumb!(crumb, Hint()), isNull);
        await Hive.close();
        expect(options.beforeBreadcrumb!(crumb, Hint()), isNull);
        expect(
          await options.beforeSend!(SentryEvent(breadcrumbs: [crumb]), Hint()),
          isNull,
        );
      },
    );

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
        // Streaming spans (sentry 10 default) would bypass beforeSendTransaction.
        expect(options.traceLifecycle, SentryTraceLifecycle.static);
      },
    );

    test('consent=false: beforeSend gerçek hatayı düşürür (null döner)', () {
      expect(HiveService.readCrashReportingEnabled(), isFalse);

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
        await _enableWithConsent();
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
        await _enableWithConsent();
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
          // The gate must still clear the deprecated field the SDK sends.
          // ignore: deprecated_member_use
          extra: const {'operation': 'seeded-secret'},
        );

        final sanitized = options.beforeSend!(event, Hint()) as SentryEvent?;

        expect(sanitized, isNotNull);
        expect(sanitized!.request!.url, 'https://provider.invalid/path');
        expect(sanitized.request!.headers, isEmpty);
        expect(sanitized.request!.data, isNull);
        // The deprecated field is still sent by the SDK, so it is checked.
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
          await _enableWithConsent();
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
          // The deprecated field is still sent by the SDK, so it is checked.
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
        await _enableWithConsent();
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
      await _enableWithConsent();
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
        await _enableWithConsent();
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
        await _enableWithConsent();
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

    // L2-148: an error text is written by whoever threw it and can quote what
    // the user typed. Type, place and stack are enough to find the fault.
    test('no text of an error leaves with an error event', () async {
      await _enableWithConsent();
      final frame = SentryStackFrame(
        absPath: 'package:lifeos/a.dart',
        function: 'save',
        lineNo: 7,
        contextLine: 'seeded-source',
        preContext: const ['seeded-before'],
        postContext: const ['seeded-after'],
        vars: const {'title': 'seeded-variable'},
        instructionAddr: '0x10',
        imageAddr: '0x20',
        symbolAddr: '0x30',
      );
      SentryStackTrace stack() => SentryStackTrace(
        frames: [frame],
        // The gate keeps these SDK-internal fields of a stack; the fixture sets them.
        // ignore: invalid_use_of_internal_member
        baseAddr: '0x40',
        // Same SDK-internal field set as the line above.
        // ignore: invalid_use_of_internal_member
        buildId: 'build-id',
      );
      SentryException failure(String type) => SentryException(
        type: type,
        value: 'Invalid value: "seeded-journal"',
        module: 'dart.core',
        threadId: 1,
        throwable: const FormatException('seeded-throwable'),
        unknown: const {'raw': 'seeded-unknown'},
        stackTrace: stack(),
        mechanism: Mechanism(
          type: 'runZonedGuarded',
          handled: false,
          description: 'seeded-description',
          helpLink: 'https://help.invalid/?q=seeded-link',
          source: 'seeded-source-name',
          meta: const {'code': 'seeded-meta'},
          data: const {'path': 'seeded-data'},
          exceptionId: 1,
          parentId: 0,
        ),
      );
      final event = SentryEvent(
        message: SentryMessage(
          'seeded-message',
          template: 'seeded-template %s',
          params: const ['seeded-param'],
        ),
        exceptions: [failure('FormatException'), failure('StateError')],
        threads: [
          SentryThread(
            id: 2,
            name: 'seeded-thread',
            crashed: true,
            stacktrace: SentryStackTrace(frames: [frame]),
          ),
        ],
        tags: const {'screen': 'seeded-tag'},
        transaction: '/record/seeded-id',
        culprit: 'seeded-culprit',
        logger: 'seeded-logger',
        serverName: 'seeded-host',
        release: 'app@2.0.0',
        debugMeta: DebugMeta(
          images: [DebugImage(type: 'elf', debugId: 'id')],
        ),
      );
      final result = await options.beforeSend!(event, Hint());
      final json = result!.toJson();
      expect(json.toString(), isNot(contains('seeded')));
      // What the fault is found with is still there.
      expect(json['release'], 'app@2.0.0');
      final values = (json['exception'] as Map)['values'] as List;
      expect(values.map((e) => (e as Map)['type']), [
        'FormatException',
        'StateError',
      ]);
      final first = values.first as Map;
      expect(first.keys, isNot(contains('value')));
      expect(first['module'], 'dart.core');
      expect(first['mechanism'], {
        'type': 'runZonedGuarded',
        'handled': false,
        'exception_id': 1,
        'parent_id': 0,
      });
      final kept = ((first['stacktrace'] as Map)['frames'] as List).single;
      expect(kept, containsPair('function', 'save'));
      expect(kept, containsPair('lineno', 7));
      // A release build has shortened names: these lead back to the code.
      expect(kept, containsPair('instruction_addr', '0x10'));
      expect(kept, containsPair('image_addr', '0x20'));
      expect(kept, containsPair('symbol_addr', '0x30'));
      expect(((json['debug_meta'] as Map)['images'] as List), hasLength(1));
      final built = result.exceptions!.first.stackTrace!;
      // Reads the SDK-internal stack fields the gate must keep.
      // ignore: invalid_use_of_internal_member
      expect((built.baseAddr, built.buildId), ('0x40', 'build-id'));
      final thread = ((json['threads'] as Map)['values'] as List).single;
      expect(thread, containsPair('crashed', true));
    });

    // The same text in a crash that the platform's own handler writes never
    // passes beforeSend, so that handler stays off until it has a filter too.
    test('the platform crash handler that cannot be filtered is off', () {
      expect(options.enableNativeCrashHandling, isFalse);
    });
  });
}

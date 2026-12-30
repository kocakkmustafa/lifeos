// Rule 2026-10-23: native crash/hang capture follows the in-app
// crash-reporting switch. Sentry (and so every native handler) is installed
// only on consent ON and closed on OFF. Synthetic DSN; no network.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/crash_reporting_runtime.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

void main() {
  late List<SentryFlutterOptions> inits;
  late int closes;

  setUp(() {
    CrashReportingRuntime.debugReset();
    inits = [];
    closes = 0;
    CrashReportingRuntime.debugInit = (configure) async {
      final options = SentryFlutterOptions(
        dsn: 'https://public@sentry.invalid/1',
      );
      await configure(options);
      inits.add(options);
    };
    CrashReportingRuntime.debugClose = () async => closes++;
    CrashReportingRuntime.configure(
      dsn: 'https://public@sentry.invalid/1',
      environment: 'test',
    );
  });

  tearDown(CrashReportingRuntime.debugReset);

  test('consent OFF at boot installs nothing (no native handlers)', () async {
    await CrashReportingRuntime.apply(false);
    expect(inits, isEmpty);
    expect(CrashReportingRuntime.isRunning, isFalse);
  });

  test('consent ON starts once with the privacy gates applied', () async {
    await CrashReportingRuntime.apply(true);
    await CrashReportingRuntime.apply(true);
    expect(inits, hasLength(1));
    final options = inits.single;
    expect(options.dsn, 'https://public@sentry.invalid/1');
    expect(options.environment, 'test');
    expect(options.sendDefaultPii, isFalse);
    expect(options.enableAutoSessionTracking, isFalse);
    expect(options.beforeSend, isNotNull);
    expect(CrashReportingRuntime.isRunning, isTrue);
  });

  test('turning the switch OFF closes Sentry; ON restarts it', () async {
    await CrashReportingRuntime.apply(true);
    await CrashReportingRuntime.apply(false);
    expect(closes, 1);
    expect(CrashReportingRuntime.isRunning, isFalse);
    await CrashReportingRuntime.apply(true);
    expect(inits, hasLength(2));
    expect(CrashReportingRuntime.isRunning, isTrue);
  });

  test('rapid toggles are serialized and end in the last state', () async {
    final done = [
      CrashReportingRuntime.apply(true),
      CrashReportingRuntime.apply(false),
      CrashReportingRuntime.apply(true),
      CrashReportingRuntime.apply(false),
    ];
    await Future.wait(done);
    expect(inits, hasLength(2));
    expect(closes, 2);
    expect(CrashReportingRuntime.isRunning, isFalse);
  });

  test('a build without a DSN never starts, whatever the consent', () async {
    CrashReportingRuntime.configure(dsn: '', environment: 'test');
    await CrashReportingRuntime.apply(true);
    expect(inits, isEmpty);
    expect(CrashReportingRuntime.isRunning, isFalse);
  });

  group("Android's own handler follows the switch (L2-198)", () {
    late List<String> steps;

    void answer(Object? Function(bool on) reply) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(CrashReportingRuntime.platformReports, (
            call,
          ) async {
            expect(call.method, 'set');
            final on = (call.arguments as Map)['on'] as bool;
            steps.add('handler $on');
            return reply(on);
          });
    }

    setUp(() {
      TestWidgetsFlutterBinding.ensureInitialized();
      steps = [];
      CrashReportingRuntime.debugHasPlatformReports = true;
      final start = CrashReportingRuntime.debugInit!;
      CrashReportingRuntime.debugInit = (configure) async {
        await start(configure);
        steps.add('start');
      };
      CrashReportingRuntime.debugClose = () async => steps.add('close');
      answer((on) => on);
    });

    tearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            CrashReportingRuntime.platformReports,
            null,
          ),
    );

    test('it is asked for after the start, never by the SDK itself', () async {
      await CrashReportingRuntime.apply(true);
      await CrashReportingRuntime.apply(true);
      expect(steps, ['start', 'handler true']);
      expect(inits.single.enableNativeCrashHandling, isFalse);
    });

    test('OFF reaches it before Sentry is closed', () async {
      await CrashReportingRuntime.apply(true);
      await CrashReportingRuntime.apply(false);
      expect(steps, ['start', 'handler true', 'handler false', 'close']);
    });

    test('OFF reaches it also when nothing was started here', () async {
      await CrashReportingRuntime.apply(false);
      expect(steps, ['handler false']);
      expect(inits, isEmpty);
    });

    test('a failing answer stops neither the start nor the close', () async {
      answer((_) => throw PlatformException(code: 'invented'));
      await CrashReportingRuntime.apply(true);
      expect(CrashReportingRuntime.isRunning, isTrue);
      await CrashReportingRuntime.apply(false);
      expect(CrashReportingRuntime.isRunning, isFalse);
      expect(steps.last, 'close');
    });

    test('a platform without it is not asked', () async {
      CrashReportingRuntime.debugHasPlatformReports = false;
      await CrashReportingRuntime.apply(true);
      await CrashReportingRuntime.apply(false);
      expect(steps, ['start', 'close']);
    });

    test('a build without a DSN never asks for it', () async {
      CrashReportingRuntime.configure(dsn: '', environment: 'test');
      await CrashReportingRuntime.apply(true);
      expect(steps, isEmpty);
    });
  });

  test('main no longer starts Sentry before consent is read', () {
    // Source guard: the old boot path wrapped the whole app in
    // SentryFlutter.init, which installed native handlers before consent.
    final main = File('lib/main.dart').readAsStringSync();
    expect(main, isNot(contains('SentryFlutter.init')));
    expect(main, contains('CrashReportingRuntime.configure'));
    // Açılış adımları `BootPreparation.run`da (LIFE-226); BootScreen onu çağırır.
    final boot = File(
      'lib/features/system/recovery/boot_preparation.dart',
    ).readAsStringSync();
    expect(
      boot,
      contains('CrashReportingRuntime.apply(crashReportingAllowed())'),
    );
    expect(
      File('lib/features/system/recovery/boot_screen.dart').readAsStringSync(),
      contains('BootPreparation.run('),
      reason: 'BootScreen açılış adımlarını BootPreparation üzerinden koşmalı',
    );
  });
}

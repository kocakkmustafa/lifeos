// Screen test of the crash reports on the iPhone simulator. It is not run by
// `flutter test`: integration_test/ios_crash_trial.py builds the app with this
// file as its entry point and with an invented address, starts it once per
// step and reads what the app left in its folder. What the script and this file
// tell each other is as in device_trial_test.dart, and one file more:
//   trial_crash   written here: "the app ends now, on purpose"
// The app's own main() runs. All data is invented and nothing can be sent.
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/services/crash_reporting_runtime.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/main.dart' as app;
import 'package:lifeos/shared/design/life_kit.dart';

import 'helpers/ios_crash.dart';
import 'helpers/pump_app.dart' show pumpFor;

/// Crash reports are allowed per account. There is no server, so the account
/// is set here, before the app starts.
const String _account = 'trial-account';

/// The script looks for this name.
class InventedDartError implements Exception {
  InventedDartError(this.text);

  final String text;

  @override
  String toString() => text;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('crash report trial', (tester) async {
    final documents = await getApplicationDocumentsDirectory();
    final phase = (await File(
      '${documents.path}/trial_phase',
    ).readAsString()).trim();
    final result = File('${documents.path}/trial_result');
    try {
      ConsentLocal.ownerId = () => _account;
      await _startApp(tester);
      final consent = _consent(
        ProviderScope.containerOf(tester.element(find.byType(LifeDock))),
      );
      switch (phase) {
        // Allowed, as the switch in the privacy settings does it.
        case 'allowed-crash':
          await consent.grant(ConsentPurpose.crashReport, source: 'trial');
          expect(CrashReportingRuntime.isRunning, isTrue);
          await _crash(tester, documents);
        // The next start: the app itself turns reporting on again.
        case 'allowed-after':
          expect(CrashReportingRuntime.isRunning, isTrue);
          await pumpFor(tester, const Duration(seconds: 8));
          await Sentry.captureException(
            InventedDartError('seeded-dart-text'),
            stackTrace: StackTrace.current,
          );
          await pumpFor(tester, const Duration(seconds: 4));
        // Never asked.
        case 'never-crash':
          expect(CrashReportingRuntime.isRunning, isFalse);
          await _crash(tester, documents);
        // Allowed, then taken back.
        case 'withdrawn-crash':
          await consent.grant(ConsentPurpose.crashReport, source: 'trial');
          expect(CrashReportingRuntime.isRunning, isTrue);
          await pumpFor(tester, const Duration(seconds: 2));
          await consent.withdraw(ConsentPurpose.crashReport, source: 'trial');
          expect(CrashReportingRuntime.isRunning, isFalse);
          await _crash(tester, documents);
        case 'off-after':
          expect(CrashReportingRuntime.isRunning, isFalse);
          await pumpFor(tester, const Duration(seconds: 8));
        default:
          fail('unknown phase $phase');
      }
      await result.writeAsString('PASS', flush: true);
    } catch (error) {
      await result.writeAsString('FAIL: $error', flush: true);
      rethrow;
    }
  });
}

/// The app's own consent service, for the account of this test.
ConsentService _consent(ProviderContainer container) => ConsentService(
  store: container.read(consentStoreProvider),
  remote: const DisabledConsentRemote(),
  effects: container.read(consentEffectsProvider),
  accountId: () => _account,
  onSnapshot: (_) {},
);

Future<void> _crash(WidgetTester tester, Directory documents) async {
  // The SDK treats a crash in the first two seconds after its start apart.
  await pumpFor(tester, const Duration(seconds: 4));
  await File('${documents.path}/trial_crash').writeAsString('now', flush: true);
  raiseUncaughtException(name: 'InventedCrash', reason: 'seeded-crash-text');
  await pumpFor(tester, const Duration(seconds: 20));
  fail('the app goes on after an uncaught exception');
}

/// Starts the app as a person does, then passes the first-run gates.
Future<void> _startApp(WidgetTester tester) async {
  // main() installs its own error handlers; the test needs its own back.
  final onFlutterError = FlutterError.onError;
  final onPlatformError = PlatformDispatcher.instance.onError;
  await app.main();
  FlutterError.onError = onFlutterError;
  PlatformDispatcher.instance.onError = onPlatformError;

  var opened = false;
  DatabaseBootManager.opened.then((_) => opened = true);
  await _until(tester, 'database open', () => opened);
  await pumpFor(tester, const Duration(seconds: 3));
  await HiveService.writeAgeDeclaration('adult');
  await HiveService.writeMedicalDisclaimerAccepted(true);
  await HiveService.writeOnboardingCompleted(true);
  router.go('/home');
  router.refresh();
  await _until(
    tester,
    'home screen',
    () => find.byType(LifeDock).evaluate().isNotEmpty,
  );
}

Future<void> _until(
  WidgetTester tester,
  String what,
  bool Function() done,
) async {
  for (var i = 0; i < 300; i++) {
    if (done()) return;
    await pumpFor(tester, const Duration(milliseconds: 200));
  }
  fail('not reached within 60 seconds: $what');
}

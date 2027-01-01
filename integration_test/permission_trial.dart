// The permission trial (`.github/workflows/permission-trial.yml`): the app
// itself asks the system, and integration_test/permission/host.py answers the
// system's own window with "allow" or "don't allow". One start per case on a
// fresh install. Not run by `flutter test`.
//
// What a simulator or emulator cannot show stays for a real phone: what the
// microphone hears, a real camera picture, real health data.
import 'dart:io';
import 'dart:ui';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/widgets/health_connect_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/main.dart' as app;
import 'package:lifeos/shared/design/life_kit.dart';

import 'permission/support.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('permission trial', (tester) async {
    final host = PermissionHost(
      tester,
      await getApplicationDocumentsDirectory(),
    );
    await host.run((name, allow) async {
      await _startApp(host);
      switch (name) {
        case 'voice':
          await _chatVoice(host, allow);
        case 'speech':
          // iPhone only: the microphone is allowed, speech is not.
          await _chatVoice(host, false, words: 'allow,deny');
        case 'record':
          await _zReportRecord(host, allow);
        case 'receipt':
          await _receiptCamera(host, allow);
        case 'photo':
          await _zReportPhoto(host, allow);
        case 'notices':
          await _notices(host, allow);
        case 'health':
          await _health(host, allow);
        case 'voiceagain':
          await _chatVoiceAgain(host);
        case 'healthblocked':
          await _healthWithoutConsent(host);
        default:
          fail('unknown case $name');
      }
    });
  }, timeout: const Timeout(Duration(minutes: 6)));
}

Future<void> _startApp(PermissionHost host) async {
  // main() installs its own error handlers; the test needs its own back.
  final onFlutterError = FlutterError.onError;
  final onPlatformError = PlatformDispatcher.instance.onError;
  await app.main();
  FlutterError.onError = onFlutterError;
  PlatformDispatcher.instance.onError = onPlatformError;

  var opened = false;
  DatabaseBootManager.opened.then((_) => opened = true);
  await host.until('database open', () => opened);
  await host.pumpFor(const Duration(seconds: 3));
  await HiveService.writeAgeDeclaration('adult');
  await HiveService.writeMedicalDisclaimerAccepted(true);
  await HiveService.writeOnboardingCompleted(true);
  router.go('/home');
  router.refresh();
  await host.until('home screen', () => _there(find.byType(LifeDock)));
}

bool _there(Finder finder) => finder.evaluate().isNotEmpty;

AppLocalizations _l10n(PermissionHost host) => AppLocalizations.of(
  host.tester.element(find.byType(Scaffold).last),
)!;

Future<void> _open(PermissionHost host, String route, Finder ready) async {
  router.go(route);
  await host.until('$route open', () => _there(ready));
  await host.pumpFor(const Duration(seconds: 2));
}

Future<void> _tap(PermissionHost host, Finder finder) async {
  await host.until('$finder shown', () => _there(finder));
  await host.tester.ensureVisible(finder.first);
  await host.pumpFor(const Duration(milliseconds: 500));
  await host.tester.tap(finder.first);
  await host.pumpFor(const Duration(milliseconds: 300));
}

/// The microphone button of the chat.
Future<void> _chatVoice(
  PermissionHost host,
  bool allow, {
  String? words,
}) async {
  const voice = ValueKey('chat-voice');
  await _open(host, '/chat', find.byKey(voice));
  final l10n = _l10n(host);
  bool refused() => host.said(l10n.todayCaptureVoiceUnavailable);
  bool listening() {
    final finder = find.byKey(voice);
    return _there(finder) &&
        host.tester.widget<IconButton>(finder).tooltip == l10n.chatVoiceStop;
  }

  Permission.microphone.status.then((m) => debugPrint('RESULT mic before=$m'));
  await host.answerWindows(
    allow: allow,
    words: words,
    trigger: () => _tap(host, find.byKey(voice)),
    what: allow
        ? 'listening, or the app says voice is not available'
        : 'the app says voice is not available',
    // Allowed: a device without speech recognition says so.
    done: () => refused() || (allow && listening()),
  );
  expect((await Permission.microphone.status).isGranted, allow || words != null);
  debugPrint('RESULT listening=${listening()} refused=${refused()}');
  if (listening()) await _tap(host, find.byKey(voice));
  await host.pumpFor(const Duration(seconds: 2));
  // Typing still works.
  await host.tester.enterText(find.byType(TextField).last, 'typed instead');
  await host.pumpFor();
  expect(find.text('typed instead'), findsOneWidget);
}

/// The record button of the evening report.
Future<void> _zReportRecord(PermissionHost host, bool allow) async {
  final mic = find.byIcon(Icons.mic_none_rounded);
  await _open(host, '/brain/z-report', mic);
  final l10n = _l10n(host);
  await host.answerWindows(
    allow: allow,
    trigger: () => _tap(host, mic),
    what: allow ? 'recording' : 'the app says the microphone was refused',
    done: () => allow
        ? _there(find.byIcon(Icons.stop_rounded))
        : _there(find.text(l10n.brainZReportMicDenied)),
  );
  expect((await Permission.microphone.status).isGranted, allow);
  if (allow) {
    expect(find.text(l10n.brainZReportMicDenied), findsNothing);
    await host.picture('record-running');
    await _tap(host, find.byIcon(Icons.stop_rounded));
    await host.until('recording stopped', () => _there(mic));
  } else {
    expect(find.text(l10n.brainZReportMicOpenSettings), findsOneWidget);
  }
}

/// Receipt scan from the chat. Android asks for the camera; after "allow" the
/// system's camera opens and the host goes back.
Future<void> _receiptCamera(PermissionHost host, bool allow) async {
  const plus = ValueKey('chat-plus');
  await _open(host, '/chat', find.byKey(plus));
  final l10n = _l10n(host);
  bool idle() {
    final finder = find.byKey(plus);
    return _there(finder) &&
        host.tester.widget<IconButton>(finder).onPressed != null &&
        !_there(find.text(l10n.receiptScanContinue));
  }

  await _tap(host, find.byKey(plus));
  await _tap(host, find.byIcon(Icons.receipt_long_outlined));
  await host.answerWindows(
    allow: allow,
    trigger: () => _tap(host, find.text(l10n.receiptScanContinue)),
    what: 'the chat is usable again',
    done: idle,
  );
  expect((await Permission.camera.status).isGranted, allow);
  await host.tester.enterText(find.byType(TextField).last, 'typed instead');
  await host.pumpFor();
  expect(find.text('typed instead'), findsOneWidget);
}

/// "Take photo" of the evening report.
Future<void> _zReportPhoto(PermissionHost host, bool allow) async {
  final take = find.byIcon(Icons.photo_camera_outlined);
  await _open(host, '/brain/z-report', find.byIcon(Icons.mic_none_rounded));
  await host.answerWindows(
    allow: allow,
    trigger: () => _tap(host, take),
    what: 'the report page is back',
    done: () => _there(take),
  );
  expect((await Permission.camera.status).isGranted, allow);
}

/// The notifications switch of the settings: off, then on.
Future<void> _notices(PermissionHost host, bool allow) async {
  const notices = ValueKey('notices-switch');
  await _open(host, '/settings', find.byType(Scrollable));
  await host.tester.scrollUntilVisible(
    find.byKey(notices),
    300,
    scrollable: find.byType(Scrollable).last,
    maxScrolls: 30,
  );
  final l10n = _l10n(host);
  bool on() =>
      host.tester.widget<SwitchListTile>(find.byKey(notices)).value == true;
  await host.until('switch ready', on);
  await _tap(host, find.byKey(notices));
  await host.until('switched off', () => !on());
  await host.answerWindows(
    allow: allow,
    trigger: () => _tap(host, find.byKey(notices)),
    what: allow ? 'switched on' : 'the app says the phone does not allow it',
    done: () => allow
        ? on()
        : host.said(l10n.settingsNoticesBlocked),
  );
  expect(await AwesomeNotifications().isNotificationAllowed(), allow);
  // The switch keeps the person's wish; after a refusal the notice says why
  // nothing will come.
  await host.pumpFor(const Duration(seconds: 2));
  debugPrint('RESULT switch on=${on()}');
  expect(on(), isTrue);
  if (allow) expect(host.said(l10n.settingsNoticesBlocked), isFalse);
}

/// "Connect" of the health card on the start page.
Future<void> _health(PermissionHost host, bool allow) async {
  final container = ProviderScope.containerOf(
    host.tester.element(find.byType(LifeDock)),
  );
  await container
      .read(consentServiceProvider)
      .grant(ConsentPurpose.health, source: 'settings');
  await host.pumpFor(const Duration(seconds: 2));
  debugPrint(
    'RESULT health consent: '
    '${container.read(consentSnapshotProvider).isGranted(ConsentPurpose.health, accountId: container.read(consentAccountIdProvider))}',
  );
  final card = find.byType(HealthConnectCard);
  final connect = find.descendant(of: card, matching: find.byType(FilledButton));
  await host.until('health card', () => _there(connect));
  final l10n = _l10n(host);
  await host.answerWindows(
    allow: allow,
    trigger: () => _tap(host, connect),
    what: 'the connection has ended one way or the other',
    done: () {
      final state = container.read(healthSyncProvider);
      return !state.syncInProgress && (state.connected || state.error != null);
    },
  );
  final state = container.read(healthSyncProvider);
  debugPrint('RESULT connected=${state.connected} error=${state.error}');
  expect(state.failure, isNull);
  if (allow) {
    expect(state.connected, isTrue);
  } else if (Platform.isAndroid) {
    expect(state.connected, isFalse);
    expect(find.text(l10n.healthConnectDenied), findsOneWidget);
  }
  // iPhone: Apple does not say whether reading was refused.
}

/// "Connect" without LifeOS's own health consent, as a guest: no system window
/// can help, so the card names the sign-in and not the phone's settings.
Future<void> _healthWithoutConsent(PermissionHost host) async {
  final card = find.byType(HealthConnectCard);
  final connect = find.descendant(of: card, matching: find.byType(FilledButton));
  await host.until('health card', () => _there(connect));
  final l10n = _l10n(host);
  await _tap(host, connect);
  await host.until(
    'the card says to sign in',
    () => _there(find.text(l10n.healthNeedsSignIn)),
    limit: const Duration(seconds: 20),
  );
  expect(find.text(l10n.healthConnectDenied), findsNothing);
}

/// Android asks a second time: refused first, then allowed on the next tap.
Future<void> _chatVoiceAgain(PermissionHost host) async {
  const voice = ValueKey('chat-voice');
  await _open(host, '/chat', find.byKey(voice));
  final l10n = _l10n(host);
  bool refused() => host.said(l10n.todayCaptureVoiceUnavailable);
  bool listening() {
    final finder = find.byKey(voice);
    return _there(finder) &&
        host.tester.widget<IconButton>(finder).tooltip == l10n.chatVoiceStop;
  }

  await host.answerWindows(
    allow: true,
    words: 'deny,allow',
    trigger: () async {
      await _tap(host, find.byKey(voice));
      await host.until('the first refusal is said', refused);
      expect((await Permission.microphone.status).isGranted, isFalse);
      await host.pumpFor(const Duration(seconds: 6));
      host.forgetNotices();
      await _tap(host, find.byKey(voice));
    },
    what: 'after allowing: listening, or the app says voice is not available',
    done: () => refused() || listening(),
  );
  expect((await Permission.microphone.status).isGranted, isTrue);
  debugPrint('RESULT listening=${listening()} refused=${refused()}');
}

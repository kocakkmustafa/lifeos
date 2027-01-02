// Screen test for the iPhone simulator. It is not run by `flutter test`:
// integration_test/ios_mail_link_trial.py builds the app with this file as its
// entry point, starts it several times and opens the mail links on the
// simulator. The server is a local stack; all accounts are invented. Besides
// the files of device_trial_test.dart:
//   trial_accounts  written by the script: the two addresses, one per line
//   trial_open      written here: "open this link now"; the script deletes it
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/main.dart' as app;
import 'package:lifeos/shared/design/life_kit.dart';

import 'helpers/pump_app.dart' show pumpFor;

const _switch = Key('auth_link_switch');
const _cancel = Key('auth_link_cancel');
const _continue = Key('auth_link_continue');
const _home = Key('auth_link_home');
const _body = Key('auth_link_body');
const _resetAccount = Key('reset_password_account');

late Directory _documents;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('mail links', (tester) async {
    _documents = await getApplicationDocumentsDirectory();
    Future<String> read(String name) =>
        File('${_documents.path}/$name').readAsString();
    final phase = (await read('trial_phase')).trim();
    final [a, b] = (await read('trial_accounts')).trim().split('\n');
    final result = File('${_documents.path}/trial_result');
    try {
      await _startApp(tester);
      switch (phase) {
        case 'gates':
          await _atHome(tester);
        // The app was started by the link itself, nobody signed in.
        case 'confirm':
          await _says(tester, a, _continue);
          expect(_signedIn(), a);
          await _picture(tester, 'confirmed');
        case 'switch':
          await _atHome(tester);
          expect(_signedIn(), a);
          await _open(tester, 'confirm-b');
          await _says(tester, a, _cancel);
          await _picture(tester, 'question');
          await tester.tap(find.byKey(_cancel));
          await _atHome(tester);
          expect(_signedIn(), a, reason: 'Cancel must keep the account');
          await _open(tester, 'confirm-b');
          await _says(tester, a, _switch);
          await tester.tap(find.byKey(_switch));
          await _says(tester, b, _continue);
          expect(_signedIn(), b);
          await _picture(tester, 'switched');
        case 'reset':
          await _atHome(tester);
          expect(_signedIn(), b);
          await _open(tester, 'reset-a');
          await _says(tester, b, _switch);
          await tester.tap(find.byKey(_switch));
          await _until(tester, 'password form', () => _present(_resetAccount));
          expect(tester.widget<Text>(find.byKey(_resetAccount)).data, a);
          expect(_signedIn(), a);
          await _picture(tester, 'form');
          await tester.enterText(
            find.byKey(const Key('reset_password_field')),
            'Sample-pass-2',
          );
          await pumpFor(tester);
          await tester.tap(find.byKey(const Key('reset_password_submit')));
          await _until(
            tester,
            'password saved',
            () => !_present(const Key('reset_password_field')),
          );
        // A used link starts the app again: refused, the account stays.
        case 'used':
          await _says(tester, a, _switch);
          await tester.tap(find.byKey(_switch));
          await _until(tester, 'refusal', () => _present(_home));
          expect(_present(_continue), isFalse);
          expect(_signedIn(), a, reason: 'a used link signs nobody in');
          await _picture(tester, 'refused');
        default:
          fail('unknown phase $phase');
      }
      // Let the session reach the disk before the app is closed.
      await pumpFor(tester, const Duration(seconds: 3));
      await result.writeAsString('PASS', flush: true);
    } catch (error) {
      await _picture(tester, 'failed-$phase');
      await result.writeAsString('FAIL: $error', flush: true);
      rethrow;
    }
  });
}

/// Starts the app as a person does.
Future<void> _startApp(WidgetTester tester) async {
  // main() installs its own error handlers. They stay until the start is over,
  // as for a person; then the test takes its own back.
  final onFlutterError = FlutterError.onError;
  final onPlatformError = PlatformDispatcher.instance.onError;
  await app.main();

  var opened = false;
  DatabaseBootManager.opened.then((_) => opened = true);
  await _until(tester, 'database open', () => opened);
  await pumpFor(tester, const Duration(seconds: 3));
  FlutterError.onError = onFlutterError;
  PlatformDispatcher.instance.onError = onPlatformError;
}

String? _signedIn() => Supabase.instance.client.auth.currentUser?.email;

bool _present(Key key) => find.byKey(key).evaluate().isNotEmpty;

/// Passes the first-run gates of whoever is signed in (each account has its
/// own) and waits for the home screen.
Future<void> _atHome(WidgetTester tester) async {
  await pumpFor(tester);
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

/// Waits for the link screen with [button] and checks the address it names.
Future<void> _says(WidgetTester tester, String email, Key button) async {
  await _until(tester, 'link screen with $button', () => _present(button));
  await pumpFor(tester);
  expect(tester.widget<Text>(find.byKey(_body)).data, contains(email));
}

/// Asks the host to open a link while the app runs.
Future<void> _open(WidgetTester tester, String name) async {
  final request = File('${_documents.path}/trial_open');
  await request.writeAsString(name, flush: true);
  await _until(tester, 'link $name opened', () => !request.existsSync());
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

/// Asks the host for a picture of the whole screen, status bar included.
Future<void> _picture(WidgetTester tester, String name) async {
  final request = File('${_documents.path}/trial_shot');
  await request.writeAsString(name, flush: true);
  await _until(tester, 'picture $name', () => !request.existsSync());
}

// Screen test for two iPhone simulators at the same time. It is not run by
// `flutter test`: integration_test/ios_two_phones_trial.py builds the app with
// this file as its entry point and starts it on both. The server is a local
// stack; the account and the records are invented. Besides the files of
// device_trial_test.dart:
//   trial_facts        written by the script: account, records, recovery code
//   trial_say_<name>   written here: what this phone shows
//   trial_tell_<name>  written by the script: what the person decided
import 'dart:convert';
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/crypto/human_code.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/encrypted_sync_flags.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/main.dart' as app;
import 'package:lifeos/shared/design/life_kit.dart';

import 'helpers/pump_app.dart' show pumpFor;

const _code = ValueKey('pairing-code');
final _l = lookupAppLocalizations(const Locale('en'));

late Directory _documents;
late Map<String, dynamic> _facts;

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('two phones', (tester) async {
    _documents = await getApplicationDocumentsDirectory();
    Future<String> read(String name) =>
        File('${_documents.path}/$name').readAsString();
    final phase = (await read('trial_phase')).trim();
    _facts = jsonDecode(await read('trial_facts')) as Map<String, dynamic>;
    final first = _facts['first'] as String;
    final second = _facts['second'] as String;
    final result = File('${_documents.path}/trial_result');
    try {
      await _startApp(tester);
      await _signedInAtHome(tester);
      switch (phase) {
        // The first phone: a record, the first key and its recovery code.
        case 'first':
          await _switchOn(tester);
          await TrackerWriter.createTracker(title: first);
          await _openKeys(tester);
          await _shows(tester, _l.syncKeysNoCode);
          await _tap(tester, _l.syncKeysNewCode);
          const shown = ValueKey('recovery-code');
          await _until(tester, 'recovery code', () => _present(shown));
          final code = tester.widget<Text>(find.byKey(shown)).data!;
          await _tap(tester, _l.rk1WroteDown);
          await _type(tester, const ValueKey('recovery-code-typed'), code);
          await _tap(tester, _l.rk1Check);
          await _shows(tester, _l.syncKeysReady);
          await _picture(tester, 'ready');
          await _synced(tester, [first]);
          await _say('recovery', code.replaceAll(' ', '-'));
          await _sayRoot();
        // The second phone asks. After the first no it still has nothing.
        case 'pair':
          await _switchOn(tester);
          await _openKeys(tester);
          await _shows(tester, _l.syncNeedsPairing);
          await _tap(tester, _l.syncKeysPairThis);
          await _sayCode(tester, '1');
          await _picture(tester, 'code');
          await _told(tester, 'refused');
          // Time for several questions to the server: nothing comes.
          await pumpFor(tester, const Duration(seconds: 8));
          expect(find.text(_l.syncKeysPaired), findsNothing);
          expect(await _root(), isNull, reason: 'no key before the yes');
          expect(_titles(), isNot(contains(first)));
          await _tap(tester, _l.syncKeysStartAgain);
          await _until(tester, 'a new request', () => !_present(_code));
          await _say('again', 'yes');
          await _sayCode(tester, '2');
          await _shows(tester, _l.syncKeysPaired);
          await _picture(tester, 'paired');
          await TrackerWriter.createTracker(title: second);
          await _synced(tester, [first, second]);
          await _sayRoot();
        // The first phone answers: once "the codes differ", then yes.
        case 'approve':
          await _openKeys(tester);
          await _tap(tester, _l.syncKeysAddPhone);
          await _answer(tester);
          await _sayCode(tester, '1');
          await _picture(tester, 'question');
          _namesPhoneThenCode();
          expect(await _told(tester, 'answer-1'), 'differ');
          await _tap(tester, _l.syncKeysNotSame);
          await _shows(tester, _l.pairingRefusedNotConfirmed);
          await _say('refused', 'yes');
          await _told(tester, 'again');
          await _answer(tester);
          await _sayCode(tester, '2');
          expect(await _told(tester, 'answer-2'), 'same');
          await _tap(tester, _l.syncKeysSameCode);
          await _shows(tester, _l.syncKeysAdded);
          await _picture(tester, 'added');
        case 'receive':
          await _synced(tester, [first, second]);
        // A new phone and the code: a wrong one opens nothing.
        case 'recover':
          await _switchOn(tester);
          await _openKeys(tester);
          await _shows(tester, _l.syncNeedsPairing);
          await _tap(tester, _l.syncKeysEnterCode);
          await _enterCode(
            tester,
            HumanCode.encode(
              HumanCodeKind.recovery,
              List.filled(HumanCode.byteLength, 7),
            ),
          );
          await _shows(tester, _l.syncKeysCodeNoMatch);
          await _picture(tester, 'wrong-code');
          expect(await _root(), isNull, reason: 'a wrong code gives no key');
          await _enterCode(tester, _facts['recovery'] as String);
          await _shows(tester, _l.syncKeysOpened);
          await _picture(tester, 'opened');
          await _synced(tester, [first, second]);
          await _sayRoot();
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

/// Signs in when nobody is, passes the first-run gates of the account and
/// waits for the home screen.
Future<void> _signedInAtHome(WidgetTester tester) async {
  final auth = Supabase.instance.client.auth;
  if (auth.currentUser == null) {
    await auth.signInWithPassword(
      email: _facts['email'] as String,
      password: _facts['password'] as String,
    );
  }
  await _until(
    tester,
    'account open',
    () => ScopeService.currentUserId() == auth.currentUser?.id,
  );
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

/// The encrypted sync is off until somebody switches it on.
Future<void> _switchOn(WidgetTester tester) async {
  expect(EncryptedSyncFlags.isEnabled, isFalse);
  expect(SyncService.isEnabled, isFalse);
  await EncryptedSyncFlags.setEnabled(true);
  await SyncService.setEnabled(true);
}

/// Settings, then the row of the keys.
Future<void> _openKeys(WidgetTester tester) async {
  router.go('/settings');
  await pumpFor(tester);
  final row = find.text(_l.syncKeysRowTitle);
  if (row.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      row,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await _tap(tester, _l.syncKeysRowTitle);
}

/// Chooses the phone that asks, looking again until it does.
Future<void> _answer(WidgetTester tester) async {
  final asking = find.byWidgetPredicate(
    (widget) => switch (widget.key) {
      ValueKey(value: final String key) => key.startsWith('pairing-asking-'),
      _ => false,
    },
  );
  await _until(tester, 'a phone that asks', () {
    final again = find.text(_l.syncKeysLookAgain);
    if (asking.evaluate().isEmpty && again.evaluate().isNotEmpty) {
      tester.widget<OutlinedButton>(find.byType(OutlinedButton)).onPressed!();
    }
    return asking.evaluate().isNotEmpty;
  });
  await tester.tap(asking.first);
}

/// The question names the phone that asks first, then the code to compare.
void _namesPhoneThenCode() {
  final code = _shownCode();
  final words = find
      .textContaining(code)
      .evaluate()
      .map((element) => (element.widget as Text).data!);
  final phone = RegExp('(iPhone|Android|device)-[A-Za-z0-9]+');
  expect(
    words.any(
      (text) =>
          text.contains(phone) && text.indexOf(phone) < text.indexOf(code),
    ),
    isTrue,
    reason: 'the phone that asks, then the code: $words',
  );
}

/// Types as a person does, with a tap first: a field loses the keyboard while
/// a code is checked. The code itself never goes into a message.
Future<void> _type(WidgetTester tester, Key key, String text) async {
  final field = find.byKey(key);
  await tester.ensureVisible(field);
  await tester.tap(field);
  await pumpFor(tester);
  await tester.enterText(field, text);
  await pumpFor(tester);
  expect(tester.widget<TextField>(field).controller!.text == text, isTrue);
}

Future<void> _enterCode(WidgetTester tester, String code) async {
  await _type(tester, const ValueKey('sync-keys-code-field'), code);
  await _tap(tester, _l.syncKeysOpen);
}

/// Runs the sync as "sync now" does until the records are here and nothing
/// waits.
Future<void> _synced(WidgetTester tester, List<String> titles) async {
  for (var i = 0; i < 20; i++) {
    await SyncService.syncNow(manual: true);
    await pumpFor(tester);
    if (HiveService.readScopedMeta()['syncStatus'] == 'success' &&
        titles.every(_titles().contains)) {
      return;
    }
  }
  final meta = HiveService.readScopedMeta();
  fail('not synced: ${meta['syncStatus']} ${meta['lastSyncError']}');
}

Set<String> _titles() => {
  for (final tracker in HiveService.readTrackers()) '${tracker['title']}',
};

/// The key this phone holds for the account, or null.
Future<String?> _root() async {
  final user = Supabase.instance.client.auth.currentUser!.id;
  final version = await SyncKeyService.readActiveVersion(user);
  if (version == null) return null;
  final key = await SyncKeyService.getKeyForVersion(user, version);
  return [
    for (final byte in await key.extractBytes())
      byte.toRadixString(16).padLeft(2, '0'),
  ].join();
}

Future<void> _sayRoot() async => _say('root', (await _root())!);

/// Says the pairing code this phone shows.
Future<void> _sayCode(WidgetTester tester, String turn) async {
  await _until(tester, 'pairing code $turn', () => _present(_code));
  await _say('code-$turn', _shownCode());
}

String _shownCode() {
  final shown = find.descendant(
    of: find.byKey(_code),
    matching: find.byType(Text),
  );
  return (shown.evaluate().single.widget as Text).data!;
}

Future<void> _say(String name, String text) async {
  final part = File('${_documents.path}/trial_part_$name');
  await part.writeAsString(text, flush: true);
  await part.rename('${_documents.path}/trial_say_$name');
}

Future<String> _told(WidgetTester tester, String name) async {
  final file = File('${_documents.path}/trial_tell_$name');
  await _until(tester, 'word of the person: $name', file.existsSync);
  final text = await file.readAsString();
  await file.delete();
  return text;
}

bool _present(Key key) => find.byKey(key).evaluate().isNotEmpty;

Future<void> _shows(WidgetTester tester, String text) => _until(
  tester,
  'the words "$text"',
  () => find.textContaining(text).evaluate().isNotEmpty,
);

Future<void> _tap(WidgetTester tester, String text) async {
  final target = find.text(text);
  await _until(tester, '"$text"', () => target.evaluate().isNotEmpty);
  await tester.ensureVisible(target.last);
  await pumpFor(tester, const Duration(milliseconds: 500));
  await tester.tap(target.last);
  await pumpFor(tester);
}

/// Long enough for the other phone to come this far as well.
Future<void> _until(
  WidgetTester tester,
  String what,
  bool Function() done,
) async {
  final end = DateTime.now().add(const Duration(seconds: 240));
  while (DateTime.now().isBefore(end)) {
    if (done()) return;
    await pumpFor(tester, const Duration(milliseconds: 200));
  }
  fail('not reached in time: $what');
}

/// Asks the host for a picture of the whole screen, status bar included.
Future<void> _picture(WidgetTester tester, String name) async {
  final request = File('${_documents.path}/trial_shot');
  await request.writeAsString(name, flush: true);
  await _until(tester, 'picture $name', () => !request.existsSync());
}

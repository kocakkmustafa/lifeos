// Screen test for the Android emulator (L2-141): deleting one account and
// starting again. It is not run by `flutter test`:
// integration_test/android_account_deletion_trial.py builds the app with this
// file as its entry point, starts it once per phase and stands between the app
// and a local stack, so that the server's answer can be withheld.
//   trial_phase   written by the script: what this start has to do
//   trial_result  written here: "PASS" or "FAIL: ..."
// Pictures, and what the server does next, are asked for at the address of
// the server itself (`/trial/...`, answered by the script, never by the
// stack). The app's own main() runs; all accounts and records are invented.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/config/supabase_config.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/chat/chat_strings.dart';
import 'package:lifeos/features/finance/finance_transactions_screen.dart';
import 'package:lifeos/features/finance/finance_a_parts.dart' show FinRow;
import 'package:lifeos/features/settings/settings_screen.dart';
import 'package:lifeos/features/today/presentation/screens/mood_list_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/main.dart' as app;
import 'package:lifeos/shared/design/life_kit.dart';

import 'helpers/pump_app.dart' show pumpFor;

/// Somebody who uses this phone, with one mood note and one expense.
enum _Person {
  guest(null, 'A quiet walk by the sea', 'coffee', 4),
  first('trial-first@example.com', 'A long letter from home', 'bread', 5),
  leaving('trial-leaving@example.com', 'A new song on the piano', 'lunch', 6);

  const _Person(this.email, this.note, this.bought, this.price);

  final String? email;
  final String note;
  final String bought;
  final int price;
}

const _password = 'Sample-pass-1';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('account deletion', (tester) async {
    final documents = await getApplicationDocumentsDirectory();
    final phase = (await File(
      '${documents.path}/trial_phase',
    ).readAsString()).trim();
    final result = File('${documents.path}/trial_result');
    final trial = _Trial(tester);
    try {
      await trial.startApp();
      switch (phase) {
        case 'records':
          await trial.threePeopleWrite();
        case 'unclear':
          await trial.deletionWithoutAnswer('2-unclear');
        case 'silent':
          await trial.startWithoutAnswer();
        case 'exists':
          await trial.startWithAccountStillThere();
        case 'lost':
          await trial.deletionWithoutAnswer('5-lost-answer');
        case 'gone':
          await trial.startWithAccountGone();
        default:
          fail('unknown phase $phase');
      }
      // Let the session reach the disk before the app is closed.
      await pumpFor(tester, const Duration(seconds: 2));
      await result.writeAsString('PASS', flush: true);
    } catch (error, stack) {
      // Said first: the picture itself can fail.
      final where = '$stack'
          .split('\n')
          .where((line) => line.contains('account_deletion_android'))
          .join('\n');
      final report = 'FAIL: $error\n$where';
      debugPrint(report);
      try {
        await trial.picture('failed-$phase');
      } catch (noPicture) {
        debugPrint('no picture of the failure: ${noPicture.runtimeType}');
      }
      await result.writeAsString(report, flush: true);
      rethrow;
    }
  });
}

class _Trial {
  _Trial(this.tester);

  final WidgetTester tester;

  /// Starts the app as a person does.
  Future<void> startApp() async {
    // main() installs its own error handlers. They stay until the start is
    // over, as for a person; then the test takes its own back.
    final onFlutterError = FlutterError.onError;
    final onPlatformError = PlatformDispatcher.instance.onError;
    await app.main();

    try {
      var opened = false;
      unawaited(DatabaseBootManager.opened.then((_) => opened = true));
      await until('database open', () => opened);
      await pumpFor(tester, const Duration(seconds: 3));
    } finally {
      FlutterError.onError = onFlutterError;
      PlatformDispatcher.instance.onError = onPlatformError;
    }
    await atHome();
  }

  /// Passes the first-run gates of whoever uses the app now (each account
  /// has its own).
  Future<void> atHome() async {
    await HiveService.writeAgeDeclaration('adult');
    await HiveService.writeMedicalDisclaimerAccepted(true);
    await HiveService.writeOnboardingCompleted(true);
    router.go('/home');
    router.refresh();
    await until('home screen', () => _there(find.byType(LifeDock)));
  }

  // ── Phases, each a start of its own ─────────────────────────────────

  /// The first account of a phone takes over what the guest had, so the guest
  /// writes only after it: these records stay the guest's own.
  Future<void> threePeopleWrite() async {
    await signIn(_Person.first);
    await write(_Person.first);
    await signOut();
    await write(_Person.guest);
    await signIn(_Person.leaving);
    await write(_Person.leaving);
    await expectOnly(_Person.leaving, '1-before');
  }

  /// The person asks for the deletion and the server gives no clear answer:
  /// a message says so, and nothing leaves the phone.
  Future<void> deletionWithoutAnswer(String name) async {
    expect(_signedIn(), _Person.leaving.email);
    await _askForDeletion(name);
    expect(_signedIn(), _Person.leaving.email);
    await expectOnly(_Person.leaving, '$name-kept');
  }

  /// A new start while there is still no answer erases nothing either.
  Future<void> startWithoutAnswer() async {
    await until('the app asked the server again', _asked);
    await pumpFor(tester, const Duration(seconds: 3));
    expect(_signedIn(), _Person.leaving.email);
    await expectOnly(_Person.leaving, '3-start-without-answer');
  }

  /// The server answers that the account is still there: it was not deleted,
  /// so everything stays. The sign-in is made anew for the next request.
  Future<void> startWithAccountStillThere() async {
    await until('the app asked the server again', _asked);
    await pumpFor(tester, const Duration(seconds: 3));
    expect(_signedIn(), _Person.leaving.email);
    await expectOnly(_Person.leaving, '4-account-still-there');
    await signOut();
    await expectOnly(_Person.guest, '4-guest');
    await signIn(_Person.leaving);
  }

  /// The server answers that the account is gone: its records leave the
  /// phone, those of the guest and of the other account stay.
  Future<void> startWithAccountGone() async {
    await until('the account is signed out', () => _signedIn() == null);
    await pumpFor(tester, const Duration(seconds: 3));
    await atHome();
    await expectOnly(_Person.guest, '6-guest-kept');
    await signIn(_Person.first);
    await expectOnly(_Person.first, '6-other-account-kept');
  }

  // ── What a person does ──────────────────────────────────────────────

  Future<void> signIn(_Person person) async {
    unawaited(router.push('/auth'));
    await _type(find.byKey(const Key('auth_email')), person.email!);
    await _type(find.byKey(const Key('auth_password')), _password);
    await _tap(find.byKey(const Key('auth_submit')));
    await until(
      'signed in as ${person.email}',
      () => _signedIn() == person.email,
      seen: () => 'signed in: ${_signedIn()}',
    );
    await pumpFor(tester, const Duration(seconds: 2));
    await atHome();
  }

  Future<void> signOut() async {
    await _openSettings();
    await _tap(find.text(_words(SettingsScreen).settingsRowSignOutTitle));
    await _tap(find.byKey(const Key('settingsSignOutConfirm')));
    await until('signed out', () => _signedIn() == null);
    await pumpFor(tester, const Duration(seconds: 2));
    await atHome();
  }

  /// One mood with a note (Mood tracking) and one expense (the chat).
  Future<void> write(_Person person) async {
    unawaited(router.push('/today/mood'));
    await _tap(find.byKey(const ValueKey('mood-form-mood-3')));
    await _type(find.byKey(const ValueKey('mood-form-journal')), person.note);
    await _tap(find.byKey(const ValueKey('mood-form-save')));
    await pumpFor(tester, const Duration(seconds: 2));
    router.go('/home');
    await pumpFor(tester);

    unawaited(router.push('/chat'));
    final input = find.byKey(const ValueKey('chat-input'));
    await _type(input, '${person.bought} ${person.price} dollars');
    await _tap(find.byKey(const ValueKey('chat-send')));
    await _tap(find.text(ChatStrings.of(tester.element(input)).approve));
    await until(
      'the expense is saved',
      () => _there(find.byKey(const ValueKey('chat-card-undo'))),
    );
    router.go('/home');
    await pumpFor(tester);
  }

  Future<void> _askForDeletion(String name) async {
    await _openSettings();
    final words = _words(SettingsScreen);
    await _tap(find.text(words.settingsRowDeleteAccountTitle));
    final dialog = find.byType(AlertDialog);
    await _type(
      find.descendant(of: dialog, matching: find.byType(TextField)),
      words.settingsDeleteConfirmWord,
    );
    await _tap(
      find.descendant(
        of: dialog,
        matching: find.widgetWithText(
          ElevatedButton,
          words.settingsDeleteAccountButton,
        ),
      ),
    );
    await until(
      'the message "could not be confirmed" is on the screen',
      () =>
          _there(find.text(words.settingsDeleteUnconfirmedSnack).hitTestable()),
    );
    // Nothing says the opposite.
    expect(find.text(words.settingsAccountDeletedSnack), findsNothing);
    expect(find.byKey(const Key('accountDeletionNotDone')), findsNothing);
    await picture('$name-message');
    router.go('/home');
    await pumpFor(tester);
  }

  // ── Looking ─────────────────────────────────────────────────────────

  /// The list of moods and the list of movements hold what [person] wrote
  /// and nothing of anybody else.
  Future<void> expectOnly(_Person person, String name) async {
    unawaited(router.push('/today/mood'));
    await _tap(find.byKey(const ValueKey('mood-list-open')));
    await until(
      'the list of moods is open',
      () => _there(find.byType(MoodListScreen)),
    );
    await _expectOneRow<LifeRow>(
      find.byType(MoodListScreen),
      (row) => row.subtitle,
      person.note,
    );
    await picture('$name-mood');
    Navigator.of(tester.element(find.byType(MoodListScreen))).pop();
    await pumpFor(tester);
    router.go('/home');
    await pumpFor(tester);

    unawaited(router.push('/finance/transactions'));
    await until(
      'the list of movements is open',
      () => _there(find.byType(FinanceTransactionsScreen)),
    );
    await _expectOneRow<FinRow>(
      find.byType(FinanceTransactionsScreen),
      (row) => '${row.subtitle} ${row.value}',
      person.bought,
    );
    await picture('$name-money');
    router.go('/home');
    await pumpFor(tester);
  }

  Future<void> _expectOneRow<T extends Widget>(
    Finder screen,
    String? Function(T) text,
    String wanted,
  ) async {
    final rows = find.descendant(of: screen, matching: find.byType(T));
    List<String?> shown() => [
      for (final row in tester.widgetList<T>(rows)) text(row),
    ];
    await until(
      'one row with "$wanted"',
      () => shown().length == 1 && (shown().single ?? '').contains(wanted),
      seen: () => 'shown: ${shown()}',
    );
  }

  String? _signedIn() => Supabase.instance.client.auth.currentUser?.email;

  // ── The script behind the server's address ──────────────────────────

  Future<String> _ask(String path) async {
    final client = HttpClient();
    try {
      final request = await client.getUrl(
        Uri.parse('${SupabaseConfig.url}/trial/$path'),
      );
      final answer = await request.close();
      expect(answer.statusCode, 200, reason: '/trial/$path');
      return await utf8.decodeStream(answer);
    } finally {
      client.close();
    }
  }

  /// Has this start of the app asked the server about the account?
  Future<bool> _asked() async => int.parse(await _ask('asked')) > 0;

  /// A picture of the whole screen, taken at once: a message goes by itself.
  Future<void> picture(String name) => _ask('picture/$name');

  /// The first words on the screen, for whoever has only the log.
  List<String> _texts() => [
    for (final text in tester.widgetList<Text>(find.byType(Text).hitTestable()))
      ?text.data,
  ].take(20).toList();

  // ── Hands ───────────────────────────────────────────────────────────

  Future<void> _openSettings() async {
    unawaited(router.push('/settings'));
    await until('Settings', () => _there(find.byType(SettingsScreen)));
    await pumpFor(tester);
  }

  Future<void> _type(Finder field, String words) async {
    await _find(field);
    await tester.ensureVisible(field);
    await tester.tap(field);
    await pumpFor(tester, const Duration(milliseconds: 500));
    await tester.enterText(field, words);
    await pumpFor(tester, const Duration(milliseconds: 500));
    FocusManager.instance.primaryFocus?.unfocus();
    await pumpFor(tester);
  }

  Future<void> _tap(Finder finder) async {
    await _find(finder);
    // A screen that is still sliding in, or a closing keyboard, would take
    // the tap: wait until the thing itself is hit. The screen may also move
    // it while it settles, so it is brought into view again on every look,
    // as a person's eyes would follow it. 150 looks of 400 ms: 60 seconds.
    for (var i = 0; i < 150; i++) {
      if (_there(finder)) {
        await tester.ensureVisible(finder.first);
      } else {
        _scrollOn();
      }
      await pumpFor(tester, const Duration(milliseconds: 400));
      if (_there(finder) && _there(finder.first.hitTestable())) {
        await tester.tap(finder.first);
        await pumpFor(tester);
        return;
      }
    }
    var why = '';
    try {
      why = _whyNotHit(finder);
    } catch (error) {
      why = 'no detail: ${error.runtimeType}';
    }
    fail(
      'not reached within 60 seconds: ${finder.toString(describeSelf: true)} can be tapped\n$why',
    );
  }

  /// One step through the list on top, from its end back to its start: a
  /// long list drops what was scrolled far out of view.
  void _scrollOn() {
    final list = find.byType(ListView);
    if (!_there(list)) return;
    final position = tester
        .state<ScrollableState>(
          find
              .descendant(of: list.last, matching: find.byType(Scrollable))
              .first,
        )
        .position;
    position.jumpTo(
      position.pixels >= position.maxScrollExtent
          ? 0
          : math.min(position.pixels + 200, position.maxScrollExtent),
    );
  }

  /// What is on the screen where the tap would go, for the job's log. Asked
  /// only after a failure; the data on the screen is invented.
  String _whyNotHit(Finder finder) {
    final view = tester.view;
    final ratio = view.devicePixelRatio;
    final lines = <String>[
      'route ${router.routerDelegate.currentConfiguration.uri}',
      'screen ${view.physicalSize / ratio}, keyboard '
          '${view.viewInsets.bottom / ratio}',
      'matches ${finder.evaluate().length}, barriers '
          '${find.byType(ModalBarrier).evaluate().length}, dialogs '
          '${find.byType(Dialog).evaluate().length}',
    ];
    if (_there(finder)) {
      final box = tester.renderObject<RenderBox>(finder.first);
      final rect = box.localToGlobal(Offset.zero) & box.size;
      lines.add('target $rect');
      final hit = HitTestResult();
      tester.binding.hitTestInView(hit, rect.center, view.viewId);
      for (final entry in hit.path.take(6)) {
        final target = entry.target;
        final made = target is RenderObject ? '${target.debugCreator}' : '';
        final cut = made.length > 300 ? made.substring(0, 300) : made;
        lines.add('hit ${target.runtimeType} $cut');
      }
    }
    lines.add('texts ${_texts()}');
    return lines.join('\n');
  }

  /// Waits for [finder]; a long list builds its lower part only when scrolled.
  Future<void> _find(Finder finder) async {
    for (var i = 0; i < 50 && !_there(finder); i++) {
      await pumpFor(tester, const Duration(milliseconds: 200));
    }
    if (_there(finder)) return;
    final missing = 'not on the screen: ${finder.toString(describeSelf: true)}';
    final list = find.byType(ListView);
    if (!_there(list)) fail('$missing; there is: ${_texts()}');
    try {
      await tester.scrollUntilVisible(
        finder,
        200,
        scrollable: find
            .descendant(of: list.last, matching: find.byType(Scrollable))
            .first,
        maxScrolls: 30,
      );
    } on StateError {
      fail('$missing; there is: ${_texts()}');
    }
  }

  AppLocalizations _words(Type screen) =>
      AppLocalizations.of(tester.element(find.byType(screen).first))!;

  bool _there(Finder finder) => finder.evaluate().isNotEmpty;

  /// Waits until [done]. [seen] adds to the failure line; it is asked only
  /// then, and a fault in it never takes the place of the failure.
  Future<void> until(
    String what,
    FutureOr<bool> Function() done, {
    String Function()? seen,
  }) async {
    for (var i = 0; i < 300; i++) {
      if (await done()) return;
      await pumpFor(tester, const Duration(milliseconds: 200));
    }
    var more = '';
    try {
      if (seen != null) more = ' (${seen()})';
      more += '; on the screen: ${_texts()}';
    } catch (error) {
      more += ' (no detail: ${error.runtimeType})';
    }
    fail('not reached within 60 seconds: $what$more');
  }
}

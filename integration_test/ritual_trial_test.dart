// Screen test of the morning and evening ritual (L2-102) for the iPhone
// simulator. Not run by `flutter test`: integration_test/ios_ritual_trial.py
// builds the app with this file as its entry point, starts it once per step
// and reads what it writes into Documents (trial_phase, trial_shot,
// trial_result, as in device_trial_test.dart).
// The ritual is switched on in this test run only. The host sets the time
// zone, so the app's own clock stands in the morning or in the evening.
// The steps on an account need a build with E2E=true: its sign-in is the
// app's own stand-in and reaches no server. All data is invented.
import 'dart:io';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/ritual/ritual_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/main.dart' as app;
import 'package:lifeos/shared/design/life_kit.dart';

import 'helpers/pump_app.dart' show pumpFor;

const _card = ValueKey('ritual-today-card');
const _cardOff = ValueKey('ritual-card-off');
const _switchRow = ValueKey('ritual-settings-switch');
const _email = 'ritual-trial@example.invalid';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('ritual trial', (tester) async {
    final documents = await getApplicationDocumentsDirectory();
    final phase = (await File(
      '${documents.path}/trial_phase',
    ).readAsString()).trim();
    final result = File('${documents.path}/trial_result');
    Future<void> picture(String name) => _picture(tester, documents, name);
    try {
      // Before the app builds its routes: the ritual has one only while on.
      debugRitualOn = true;
      await _startApp(tester);
      switch (phase) {
        case 'guest-morning':
          await _today(tester, RitualSlot.morning);
          await _cardShown(tester, RitualSlot.morning);
          await picture('card');
          await _openRitual(tester);
          await picture('question');
          await _today(tester, RitualSlot.morning);
          await _turnOffOnCard(tester);
          await picture('switched-off');
        case 'guest-stays-off':
          await _today(tester, RitualSlot.morning);
          await _noCard(tester);
          await picture('still-off');
          await _switchInSettings(tester, from: false);
          await picture('settings-on');
          await _today(tester, RitualSlot.morning);
          await _cardShown(tester, RitualSlot.morning);
          await picture('card-back');
        case 'guest-evening':
          await _today(tester, RitualSlot.evening);
          await _cardShown(tester, RitualSlot.evening);
          await picture('card');
          await _openRitual(tester);
          await picture('question');
        case 'account':
          await _signIn(tester);
          await _today(tester, RitualSlot.morning);
          await _cardShown(tester, RitualSlot.morning);
          await picture('card');
          await _turnOffOnCard(tester);
          await _switchInSettings(tester, from: false);
          await _today(tester, RitualSlot.morning);
          await _cardShown(tester, RitualSlot.morning);
          await picture('card-back');
          // In the same start: the stand-in sign-in is not read back by a
          // new one.
          await _deleteAccount(tester, picture);
        case 'after-erase':
          await _today(tester, RitualSlot.morning);
          await _cardShown(tester, RitualSlot.morning);
          await picture('card');
          await _turnOffOnCard(tester);
          await _switchInSettings(tester, from: false);
          await _switchInSettings(tester, from: true);
          await picture('settings-off');
        case 'after-erase-kept':
          await _today(tester, RitualSlot.morning);
          await _noCard(tester);
          await _switchInSettings(tester, from: false);
          await _today(tester, RitualSlot.morning);
          await _cardShown(tester, RitualSlot.morning);
          await picture('card-back');
        default:
          fail('unknown phase $phase');
      }
      await result.writeAsString('PASS', flush: true);
    } catch (error) {
      await picture('failed-$phase');
      await result.writeAsString('FAIL: $error', flush: true);
      rethrow;
    }
  });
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
  await pumpFor(tester, const Duration(seconds: 2));
}

Future<void> _signIn(WidgetTester tester) async {
  await _until(tester, 'sign-in screen', () => _shown(const Key('auth_email')));
  await tester.enterText(find.byKey(const Key('auth_email')), _email);
  await tester.enterText(find.byKey(const Key('auth_password')), 'Invented-1!');
  await pumpFor(tester);
  await tester.ensureVisible(find.byKey(const Key('auth_submit')));
  await tester.tap(find.byKey(const Key('auth_submit')));
  await _until(
    tester,
    'signed in',
    () => find.byType(LifeDock).evaluate().isNotEmpty,
  );
}

/// Today, on a clock that stands in [slot].
Future<void> _today(WidgetTester tester, RitualSlot slot) async {
  expect(
    ritualSlotAt(DateTime.now()),
    slot,
    reason: 'the host sets the time zone; the app reads ${DateTime.now()}',
  );
  router.go('/today');
  await _until(
    tester,
    'Today',
    () => find.byType(LifeDock).evaluate().isNotEmpty,
  );
  // The card is read from the ledger after the screen is up.
  await pumpFor(tester, const Duration(seconds: 4));
  _noReadError(tester);
}

AppLocalizations _l10n(WidgetTester tester) =>
    AppLocalizations.of(tester.element(find.byType(LifeDock)))!;

void _noReadError(WidgetTester tester) =>
    expect(find.text(_l10n(tester).nehirLoadError), findsNothing);

Future<void> _cardShown(WidgetTester tester, RitualSlot slot) async {
  await _until(tester, 'ritual card', () => _shown(_card));
  final l10n = _l10n(tester);
  expect(
    find.descendant(
      of: find.byKey(_card),
      matching: find.text(
        slot == RitualSlot.morning
            ? l10n.ritualTitleMorning
            : l10n.ritualTitleEvening,
      ),
    ),
    findsOneWidget,
  );
}

Future<void> _noCard(WidgetTester tester) async {
  await pumpFor(tester, const Duration(seconds: 3));
  expect(find.byKey(_card), findsNothing);
}

/// A tap on the card opens the ritual with its one open question (no area is
/// in use on a new phone).
Future<void> _openRitual(WidgetTester tester) async {
  final l10n = _l10n(tester);
  await tester.tap(find.byKey(_card));
  await _until(
    tester,
    'ritual question',
    () => _shown(const ValueKey('ritual-question-open')),
  );
  await pumpFor(tester);
  expect(find.text(l10n.nehirLoadError), findsNothing);
}

Future<void> _turnOffOnCard(WidgetTester tester) async {
  await tester.tap(find.byKey(_cardOff));
  await _until(tester, 'card gone', () => !_shown(_card));
  await pumpFor(tester, const Duration(seconds: 3));
  expect(find.text(_l10n(tester).ritualChoiceNotKept), findsNothing);
}

/// Opens Settings, finds the ritual switch at [from] and turns it over.
Future<void> _switchInSettings(
  WidgetTester tester, {
  required bool from,
}) async {
  router.go('/settings');
  await _reach(tester, find.byKey(_switchRow));
  bool value() => tester.widget<SwitchListTile>(find.byKey(_switchRow)).value;
  await _until(tester, 'switch at $from', () => value() == from);
  _noReadError(tester);
  await tester.tap(find.byKey(_switchRow));
  await _until(tester, 'switch turned', () => value() != from);
  await pumpFor(tester, const Duration(seconds: 2));
  expect(find.text(_l10n(tester).ritualChoiceNotKept), findsNothing);
}

/// Account deletion as the person does it: Settings, the typed word, the
/// button. Nobody else has data here, so the whole phone is erased.
Future<void> _deleteAccount(
  WidgetTester tester,
  Future<void> Function(String) picture,
) async {
  final l10n = _l10n(tester);
  final container = ProviderScope.containerOf(
    tester.element(find.byType(LifeDock)),
  );
  router.go('/settings');
  final row = find.text(l10n.settingsRowDeleteAccountTitle);
  await _reach(tester, row);
  await tester.tap(row);
  await pumpFor(tester);
  await tester.enterText(
    find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    ),
    l10n.settingsDeleteConfirmWord,
  );
  await pumpFor(tester);
  await picture('confirm');
  final button = find.widgetWithText(
    ElevatedButton,
    l10n.settingsDeleteAccountButton,
  );
  await tester.ensureVisible(button);
  await tester.tap(button);
  await _until(
    tester,
    'account erased',
    () =>
        container.read(authServiceProvider).currentUser == null &&
        HiveService.readAgeDeclaration() == null,
  );
  await pumpFor(tester, const Duration(seconds: 5));
  await picture('erased');
}

/// Scrolls the screen on top until [finder] is built and visible.
Future<void> _reach(WidgetTester tester, Finder finder) async {
  await pumpFor(tester, const Duration(seconds: 2));
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      250,
      scrollable: find.byType(Scrollable).hitTestable().first,
      maxScrolls: 30,
    );
  }
  await tester.ensureVisible(finder);
  await pumpFor(tester, const Duration(milliseconds: 500));
}

bool _shown(Key key) => find.byKey(key).evaluate().isNotEmpty;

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
Future<void> _picture(
  WidgetTester tester,
  Directory documents,
  String name,
) async {
  final request = File('${documents.path}/trial_shot');
  await request.writeAsString(name, flush: true);
  await _until(tester, 'picture $name', () => !request.existsSync());
}

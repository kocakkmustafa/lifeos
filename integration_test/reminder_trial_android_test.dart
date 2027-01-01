// Screen test for the Android emulator: what a planned reminder holds and
// shows (L2-026). It is not run by `flutter test`:
// integration_test/android_reminder_trial.py builds the app with this file as
// its entry point, starts it once per phase and reads what it writes into the
// app's documents folder:
//   trial_phase   written by the script: what this start has to do
//   trial_result  written here: "PASS ..." or "FAIL: ..."
// The app's own main() runs, and the app plans the reminders itself. A guest,
// invented data only; everything stays on the emulator.
import 'dart:async';
import 'dart:io';
import 'dart:ui';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/localization/locale_preferences.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/main.dart' as app;
import 'package:lifeos/shared/design/life_kit.dart';

import 'helpers/pump_app.dart' show pumpFor;

/// The host script searches everything the system and the reminder package
/// hold for these: they must not be there.
const _routineNames = ['ZZ sample', 'ZZ sample two'];
const _observation = 'ZZ observation (n=12, invented)';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('reminder trial', (tester) async {
    final documents = await getApplicationDocumentsDirectory();
    final phase = (await File(
      '${documents.path}/trial_phase',
    ).readAsString()).trim();
    final result = File('${documents.path}/trial_result');
    try {
      await _startApp(tester);
      var said = '';
      // "plan:5": the reminder is planned that many minutes ahead.
      final [step, ...minutes] = phase.split(':');
      switch (step) {
        case 'plan':
          said = await _plan(tester, int.parse(minutes.single));
        case 'open':
          // The start itself plans and clears; give it time.
          await pumpFor(tester, const Duration(seconds: 10));
        case 'turkish':
          final chosen = await _container(
            tester,
          ).read(localePreferencesProvider.notifier).select('tr');
          expect(chosen, isTrue, reason: 'the language could not be chosen');
          await pumpFor(tester, const Duration(seconds: 3));
        default:
          fail('unknown phase $phase');
      }
      await result.writeAsString('PASS $said', flush: true);
    } catch (error, stack) {
      final where = '$stack'
          .split('\n')
          .where((line) => line.contains('reminder_trial'))
          .join('\n');
      debugPrint('FAIL: $error\n$where');
      await result.writeAsString('FAIL: $error\n$where', flush: true);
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
  unawaited(DatabaseBootManager.opened.then((_) => opened = true));
  await _until(tester, 'database open', () async => opened);
  await pumpFor(tester, const Duration(seconds: 3));
  await HiveService.writeAgeDeclaration('adult');
  await HiveService.writeMedicalDisclaimerAccepted(true);
  await HiveService.writeOnboardingCompleted(true);
  router.go('/home');
  router.refresh();
  await _until(
    tester,
    'home screen',
    () async => find.byType(LifeDock).evaluate().isNotEmpty,
  );
}

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(LifeDock)));

/// Two routines with a reminder in [ahead] minutes, and an observation for
/// the mentor's note. Nothing is planned by hand: the app follows its rows.
/// Returns the notice numbers and the time the reminders are planned for.
Future<String> _plan(WidgetTester tester, int ahead) async {
  expect(
    await AwesomeNotifications().isNotificationAllowed(),
    isTrue,
    reason: 'the script grants the permission before the start',
  );

  final facts = MemoryFactsService();
  const fact = MemoryFact(
    id: 'trial-observation',
    content: _observation,
    addedAt: '2026-01-01T00:00:00.000',
    derivedKey: 'trial-observation',
    sourceRefs: ['sleep', 'mood'],
    positive: true,
  );
  await facts.syncDerived([fact]);
  expect(await facts.approveDerived(fact.id), isTrue);

  final repository = _container(tester).read(routineRepositoryProvider);
  final at = DateTime.now().add(Duration(minutes: ahead));
  final time =
      '${at.hour.toString().padLeft(2, '0')}:'
      '${at.minute.toString().padLeft(2, '0')}';
  final ids = <int>[];
  for (final name in _routineNames) {
    final id = await repository.createCustom(
      name: name,
      moduleType: 'health',
      frequency: 'daily',
      metadata: {'reminderTime': time},
    );
    ids.add(AwesomeRoutineNotificationService.noticeIdOf(id));
  }
  await _until(tester, 'the app planned both reminders', () async {
    final planned = await AwesomeNotifications().listScheduledNotifications();
    final held = planned.map((n) => n.content?.id).toSet();
    return held.containsAll(ids);
  });
  // The mentor's note joins one of them at the end of the same plan.
  await pumpFor(tester, const Duration(seconds: 10));
  return '${ids.join(',')} $time';
}

Future<void> _until(
  WidgetTester tester,
  String what,
  Future<bool> Function() done,
) async {
  for (var i = 0; i < 300; i++) {
    if (await done()) return;
    await pumpFor(tester, const Duration(milliseconds: 200));
  }
  fail('not reached within 60 seconds: $what');
}

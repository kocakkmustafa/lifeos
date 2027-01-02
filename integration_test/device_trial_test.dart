// Screen test for the iPhone simulator. It is not run by `flutter test`:
// integration_test/ios_device_trial.py builds the app with this file as its entry point,
// starts it several times and reads what it writes into Documents:
//   trial_phase   written by the script: what this start has to do
//   trial_shot    written here: "take a picture now"; the script deletes it
//   trial_result  written here: "PASS" or "FAIL: ..."
// The app's own main() runs. All data is invented and stays on the simulator.
import 'dart:io';
import 'dart:ui';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:awesome_notifications_schedules/awesome_notifications_schedules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path_provider/path_provider.dart';

import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/main.dart' as app;
import 'package:lifeos/shared/design/life_kit.dart';

import 'helpers/pump_app.dart' show pumpFor;

/// The host script searches the app's preferences for this name: it must not
/// be there.
const String _routineName = 'Zzqx Trial Routine';

const _banner = ValueKey('legacy-backup-banner');
const _keep = ValueKey('legacy-banner-keep');

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('device trial', (tester) async {
    final documents = await getApplicationDocumentsDirectory();
    final phase = (await File(
      '${documents.path}/trial_phase',
    ).readAsString()).trim();
    final result = File('${documents.path}/trial_result');
    try {
      await _startApp(tester);
      switch (phase) {
        case 'banner':
          await _checkBanner(tester);
          await _picture(tester, documents, 'banner');
        case 'keep':
          await _checkBanner(tester);
          await tester.tap(find.byKey(_keep));
          await _until(tester, 'banner gone', () => _absent(_banner));
          await _picture(tester, documents, 'kept');
        case 'kept':
          // The banner is looked up after the database opened: give it time.
          await pumpFor(tester, const Duration(seconds: 8));
          expect(find.byType(LifeDock), findsOneWidget);
          expect(find.byKey(_banner), findsNothing);
          await _picture(tester, documents, 'after-restart');
        case 'reminder':
          await _planReminder(tester);
          await _picture(tester, documents, 'reminder-planned');
        case 'done-plan':
          // The system asks; ios/RunnerUITests answers, closes the app and
          // presses "Done" on the reminder when it comes.
          await _planSoonReminder(tester);
        case 'done-check':
          await _checkDoneLogged(tester);
          await _picture(tester, documents, 'done-logged');
        default:
          fail('unknown phase $phase');
      }
      await result.writeAsString('PASS', flush: true);
    } catch (error) {
      await _picture(tester, documents, 'failed-$phase');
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
  await _until(
    tester,
    'home screen',
    () => find.byType(LifeDock).evaluate().isNotEmpty,
  );
}

/// The banner stands over the full width and at the very top; its text begins
/// below the status bar, at the start side of the reading direction.
Future<void> _checkBanner(WidgetTester tester) async {
  await _until(tester, 'old-backups banner', () => !_absent(_banner));
  await pumpFor(tester);

  final view = tester.view;
  final width = view.physicalSize.width / view.devicePixelRatio;
  final statusBar = view.padding.top / view.devicePixelRatio;
  expect(statusBar, greaterThan(20), reason: 'needs a phone with a notch');

  final banner = tester.getRect(find.byKey(_banner));
  expect(banner.left, moreOrLessEquals(0, epsilon: 0.5));
  expect(banner.top, moreOrLessEquals(0, epsilon: 0.5));
  expect(banner.width, moreOrLessEquals(width, epsilon: 0.5));

  final textFinder = find
      .descendant(of: find.byKey(_banner), matching: find.byType(Text))
      .first;
  final text = tester.getRect(textFinder);
  expect(text.top, greaterThanOrEqualTo(statusBar));
  if (Directionality.of(tester.element(textFinder)) == TextDirection.rtl) {
    expect(text.right, moreOrLessEquals(width - 16, epsilon: 1));
  } else {
    expect(text.left, moreOrLessEquals(16, epsilon: 1));
  }
}

/// A routine with a reminder some hours ahead, planned the way the app plans
/// it. Provisional permission is given by iOS without a question.
Future<void> _planReminder(WidgetTester tester) async {
  await AwesomeNotifications().requestPermissionToSendNotifications(
    permissions: [NotificationPermission.Provisional],
    openSettingsWhenDenied: false,
  );
  expect(await AwesomeNotifications().isNotificationAllowed(), isTrue);

  final container = ProviderScope.containerOf(
    tester.element(find.byType(LifeDock)),
  );
  final repository = container.read(routineRepositoryProvider);
  final later = DateTime.now().add(const Duration(hours: 3));
  final time =
      '${later.hour.toString().padLeft(2, '0')}:'
      '${later.minute.toString().padLeft(2, '0')}';
  final id = await repository.createCustom(
    name: _routineName,
    moduleType: 'health',
    frequency: 'daily',
    metadata: {'reminderTime': time},
  );
  final routine = await repository.byId(id);
  final service = container.read(routineNotificationServiceProvider);
  expect(await service.schedule(routine!), isTrue);

  final planned = await AwesomeNotificationsSchedules()
      .listScheduledNotifications();
  expect(
    planned.map((n) => n.content?.id),
    contains(AwesomeRoutineNotificationService.noticeIdOf(id)),
  );
  // Let the system write its preferences before the app is closed.
  await pumpFor(tester, const Duration(seconds: 10));
}

/// A reminder one to two minutes ahead, with the permission a person gives.
Future<void> _planSoonReminder(WidgetTester tester) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(LifeDock)),
  );
  final service = container.read(routineNotificationServiceProvider);
  expect(await service.init(), isTrue);
  final repository = container.read(routineRepositoryProvider);
  final soon = DateTime.now().add(const Duration(minutes: 2));
  final id = await repository.createCustom(
    name: _routineName,
    moduleType: 'health',
    frequency: 'daily',
    metadata: {
      'reminderTime':
          '${soon.hour.toString().padLeft(2, '0')}:'
          '${soon.minute.toString().padLeft(2, '0')}',
    },
  );
  expect(await service.schedule((await repository.byId(id))!), isTrue);
  await pumpFor(tester, const Duration(seconds: 5));
}

/// The press made while the app was closed is the routine's log by now.
Future<void> _checkDoneLogged(WidgetTester tester) async {
  final container = ProviderScope.containerOf(
    tester.element(find.byType(LifeDock)),
  );
  final repository = container.read(routineRepositoryProvider);
  final routine = (await repository.listActive()).singleWhere(
    (r) => r.name == _routineName,
  );
  for (var i = 0; i < 150; i++) {
    final logs = await repository.logsForRoutine(routine.id, days: 2);
    if (logs.any((l) => l.completed)) return;
    await pumpFor(tester, const Duration(milliseconds: 200));
  }
  fail('the press on "Done" is not in the log');
}

bool _absent(Key key) => find.byKey(key).evaluate().isEmpty;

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

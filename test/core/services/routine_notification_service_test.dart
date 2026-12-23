// LIFEOS-P0-03 "delete my data" flow — cancelAll() must reach the OS
// scheduler, not just log an intent. No test file for
// routine_notification_service.dart existed before this; these tests cover
// only cancelAll() (the method this task added), not the rest of the
// class's pre-existing, still-untested surface.
import 'package:awesome_notifications/awesome_notifications_platform_interface.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/data/database/app_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('awesome_notifications');
  final realOperatingSystem = AwesomeNotificationsPlatform.operatingSystem;

  late AppDatabase db;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    // AwesomeNotificationsPlatform.instance is a package-global singleton —
    // restore it so an override here can't leak into other test files that
    // happen to share this isolate.
    AwesomeNotificationsPlatform.operatingSystem = realOperatingSystem;
    AwesomeNotificationsPlatform.resetInstance();
  });

  test('NoOpRoutineNotificationService.cancelAll — completes without a '
      'platform channel (test/E2E double)', () async {
    final service = NoOpRoutineNotificationService(db);
    await expectLater(service.cancelAll(), completes);
  });

  test(
      'AwesomeRoutineNotificationService.cancelAll — invokes the '
      'awesome_notifications plugin\'s cancelAllNotifications method, not '
      'just a per-routine cancel', () async {
    // The plugin's platform-interface singleton only routes to the real
    // MethodChannel impl for operatingSystem "android"/"ios" — anything
    // else (including "macos", what `flutter test` reports on this dev
    // machine) resolves to a no-op AwesomeNotificationsEmpty() that never
    // touches the channel at all, so the assertion below would silently
    // vacuously pass without this override. `operatingSystem` and
    // `resetInstance()` are the plugin's own @visibleForTesting seam for
    // exactly this.
    AwesomeNotificationsPlatform.operatingSystem = 'ios';
    AwesomeNotificationsPlatform.resetInstance();

    final recorded = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      recorded.add(call);
      return true;
    });

    final service = AwesomeRoutineNotificationService(db);
    await service.cancelAll();

    expect(recorded.map((c) => c.method), contains('cancelAllNotifications'));
  });

  test('rehydrateAll cancels the asset notice when nothing is due', () async {
    AwesomeNotificationsPlatform.operatingSystem = 'ios';
    AwesomeNotificationsPlatform.resetInstance();
    final recorded = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      recorded.add(call);
      return true;
    });

    await AwesomeRoutineNotificationService(db).rehydrateAll();

    expect(
      recorded
          .where((c) => c.method == 'cancelNotification')
          .map((c) => c.arguments),
      contains(900005),
    );
  });

  test(
      'AwesomeRoutineNotificationService.cancelAll — platform kanalı hiç '
      'bağlı değilken sessizce yutulur, hata fırlatmaz', () async {
    final service = AwesomeRoutineNotificationService(db);
    await expectLater(service.cancelAll(), completes);
  });
}

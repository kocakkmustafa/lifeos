// L2-104: the off switch, permission given later, a new time zone and "Done"
// of a reminder, on the calls that reach the plugin and the rows written.
import 'dart:io';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:awesome_notifications/awesome_notifications_platform_interface.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/notices_follow.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/notice_store.dart';
import 'package:lifeos/core/services/notice_switch.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/routine_writes.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';

const _channel = MethodChannel('awesome_notifications');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final realSystem = AwesomeNotificationsPlatform.operatingSystem;
  late Directory root;
  late AppDatabase db;
  late ProviderContainer container;
  late List<MethodCall> calls;
  late bool allowed;
  late String zone;

  List<int> planned() => [
    for (final c in calls)
      if (c.method == 'createNewNotification')
        ((c.arguments as Map)['content'] as Map)['id'] as int,
  ];
  int count(String method) => calls.where((c) => c.method == method).length;
  final id = AwesomeRoutineNotificationService.noticeIdOf('rtn-x');

  Future<void> routine() => RoutineWrites(db).createRoutine(
    OwnerAtWrite.now(),
    RoutinesCompanion.insert(
      id: 'rtn-x',
      moduleType: 'health',
      name: 'Stretch',
      frequency: 'daily',
      metadataJson: const Value('{"reminderTime":"00:00"}'),
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    ),
  );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    root = Directory.systemTemp.createTempSync('notices_follow_');
    await HiveService.initForTesting(
      root.path,
      cipher: HiveAesCipher(List.generate(32, (i) => i)),
    );
    ScopeService.setCurrentUserId('person-a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    JournaledWriters.current = DriftJournaledWriter(
      db,
      families: writeFamilies(db),
    );
    calls = [];
    allowed = true;
    zone = 'Europe/Istanbul';
    AwesomeNotificationsPlatform.operatingSystem = 'ios';
    AwesomeNotificationsPlatform.resetInstance();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          calls.add(call);
          return switch (call.method) {
            'isNotificationAllowed' => allowed,
            'getLocalTimeZoneIdentifier' => zone,
            _ => true,
          };
        });
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    await routine();
  });

  tearDown(() async {
    container.dispose();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
    AwesomeNotificationsPlatform.operatingSystem = realSystem;
    AwesomeNotificationsPlatform.resetInstance();
    JournaledWriters.current = null;
    await db.close();
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    root.deleteSync(recursive: true);
  });

  Future<NoticesFollow> started() async {
    final follow = container.read(noticesFollowProvider);
    await follow.start(await AwesomeRoutineNotificationService.situation());
    calls.clear();
    return follow;
  }

  Future<void> press(DateTime at) async =>
      NoticeStore.addDone(await SharedPreferences.getInstance(), id, at);
  Future<List<RoutineLogData>> logs() => db.select(db.routineLogs).get();

  test('switched on later in the system: planned at the return', () async {
    allowed = false;
    final follow = await started();
    await follow.onReturn();
    expect(planned(), isEmpty);
    allowed = true;
    // The return itself, as the system reports it.
    for (final s in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      WidgetsBinding.instance.handleAppLifecycleStateChanged(s);
    }
    await follow.onReturn();
    expect(planned(), contains(id));
    // Nothing changed: nothing is planned again.
    calls.clear();
    await follow.onReturn();
    expect(planned(), isEmpty);
  });

  test('a new time zone: planned again in it', () async {
    final follow = await started();
    zone = 'Asia/Tokyo';
    await follow.onReturn();
    final zones = {
      for (final c in calls)
        if (c.method == 'createNewNotification')
          ((c.arguments as Map)['schedule'] as Map)['timeZone'],
    };
    expect(zones, {'Asia/Tokyo'});
  });

  test('off cancels everything and nothing plans again; on plans at '
      'once', () async {
    final notices = container.read(routineNotificationServiceProvider);
    await notices.rehydrateAll();
    expect(await container.read(noticeSwitchProvider.future), isTrue);
    await container.read(noticeSwitchProvider.notifier).set(on: false);
    expect(count('cancelAllNotifications'), 1);
    calls.clear();
    await notices.rehydrateAll();
    await notices.rearmFinanceDue();
    await notices.rearmMentorNotice();
    await notices.scheduleReengagement(
      DateTime.now().add(const Duration(days: 3)),
    );
    expect(planned(), isEmpty);
    calls.clear();
    await container.read(noticeSwitchProvider.notifier).set(on: true);
    expect(planned(), contains(id));
  });

  test('a deleted routine loses its reminder', () async {
    await container.read(routineRepositoryProvider).softDelete('rtn-x');
    await container.read(routineNotificationServiceProvider).rehydrateAll();
    expect(planned(), isNot(contains(id)));
    expect(
      calls
          .where((c) => c.method == 'cancelNotification')
          .map((c) => c.arguments),
      contains(id),
    );
  });

  test('never two invitations on a day, at most three in a week, over many '
      'starts', () async {
    final notices = container.read(routineNotificationServiceProvider);
    for (var i = 0; i < 3; i++) {
      await notices.rehydrateAll();
    }
    final times = NoticeStore.times(await SharedPreferences.getInstance());
    expect(times, isNotEmpty);
    expect({for (final t in times) t.$1}, hasLength(times.length));
    expect({
      for (final t in times) DateTime(t.$2.year, t.$2.month, t.$2.day),
    }, hasLength(times.length));
    final weeks = <DateTime, int>{};
    for (final (_, at) in times) {
      final monday = DateTime(at.year, at.month, at.day - at.weekday + 1);
      weeks.update(monday, (n) => n + 1, ifAbsent: () => 1);
    }
    expect(weeks.values, everyElement(lessThanOrEqualTo(3)));
  });

  test('"Done": the button writes a press, the return the log, once', () async {
    final follow = await started();
    final action = ReceivedAction().fromMap({
      'id': id,
      'channelKey': 'lifeos_routines',
      'buttonKeyPressed': kReminderDoneKey,
    });
    await onReminderAction(action);
    expect(await logs(), isEmpty);
    await follow.onReturn();
    final log = (await logs()).single;
    expect((log.routineId, log.completed), ('rtn-x', true));
    final prefs = await SharedPreferences.getInstance();
    expect(NoticeStore.done(prefs), isEmpty);
    // A second press on the same day adds no second log.
    await onReminderAction(action);
    await follow.onReturn();
    expect(await logs(), hasLength(1));
    // A tap on the notice itself is no "Done".
    await onReminderAction(
      ReceivedAction().fromMap({'id': id, 'channelKey': 'lifeos_routines'}),
    );
    expect(NoticeStore.done(prefs), isEmpty);
  });

  test('"Done" for another account waits for it, not for ever', () async {
    final follow = await started();
    final now = DateTime.now();
    await press(now);
    await press(now.subtract(const Duration(days: 8)));
    ScopeService.setCurrentUserId('person-b');
    await follow.onReturn();
    expect(await logs(), isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(NoticeStore.done(prefs), hasLength(1));
    ScopeService.setCurrentUserId('person-a');
    await follow.onReturn();
    expect(await logs(), hasLength(1));
  });

  test('a full erasure takes the store with it', () async {
    final prefs = await SharedPreferences.getInstance();
    await press(DateTime.now());
    await NoticeStore.setOff(prefs, off: true);
    await AwesomeRoutineNotificationService.cancelEverything();
    expect(prefs.getKeys().where((k) => k.startsWith('notice.')), isEmpty);
  });
}

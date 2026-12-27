// L2-104: the off switch, permission given later, a new time zone and "Done"
// of a reminder, on the calls that reach the plugin and the rows written.
import 'dart:io';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:awesome_notifications/awesome_notifications_platform_interface.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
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
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/routine_writes.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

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
    AwesomeRoutineNotificationService.clock = DateTime.now;
    await routine();
  });

  tearDown(() async {
    container.dispose();
    AwesomeRoutineNotificationService.clock = DateTime.now;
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

  // A Wednesday, ten in the morning.
  final wednesday = DateTime(2027, 1, 6, 10);
  const lookBack = 900001, early = 900002, bill = 900003;
  const reflection = 900004, asset = 900005;

  Future<Map<int, DateTime>> plan() async => {
    for (final t in NoticeStore.times(
      await SharedPreferences.getInstance(),
      now: AwesomeRoutineNotificationService.clock(),
    ))
      if (!t.come) t.id: t.at,
  };
  Future<void> come(int number, DateTime at) async => NoticeStore.plan(
    await SharedPreferences.getInstance(),
    number,
    at,
    now: at.subtract(const Duration(minutes: 1)),
  );
  Future<void> replanAt(DateTime now) {
    AwesomeRoutineNotificationService.clock = () => now;
    return container.read(routineNotificationServiceProvider).rehydrateAll();
  }

  Future<void> bills(List<String> dates) async {
    await db.delete(db.subscriptions).go();
    for (final d in dates) {
      await db
          .into(db.subscriptions)
          .insert(
            SubscriptionsCompanion.insert(
              ownerRef: Value(FinanceOwner.tryCapture()!.ref),
              id: 'sub-$d',
              title: 'Gym',
              amount: 10,
              nextChargeDate: Value(d),
              createdAt: wednesday,
              updatedAt: wednesday,
            ),
          );
    }
  }

  test('three have come this week: the next ones wait for Monday, also '
      'after many starts', () async {
    for (final (n, at) in [
      (900011, DateTime(2027, 1, 4, 9)),
      (900012, DateTime(2027, 1, 5, 9)),
      (900013, DateTime(2027, 1, 6, 9)),
    ]) {
      await come(n, at);
    }
    final notices = container.read(routineNotificationServiceProvider);
    for (var i = 0; i < 3; i++) {
      await replanAt(wednesday);
      await notices.scheduleReengagement(DateTime(2027, 1, 7, 12));
      expect((await plan())[lookBack], DateTime(2027, 1, 11, 12));
      // This Sunday has no room, the next one has.
      expect((await plan())[reflection], DateTime(2027, 1, 17, 20));
    }
  });

  test(
    'no invitation on a day with a bill, also not the second next',
    () async {
      await bills(['2027-01-08', '2027-01-11']);
      await replanAt(wednesday);
      expect((await plan())[bill], DateTime(2027, 1, 8, 9));
      await container
          .read(routineNotificationServiceProvider)
          .scheduleReengagement(DateTime(2027, 1, 11, 12));
      expect((await plan())[lookBack], DateTime(2027, 1, 12, 12));
    },
  );

  test('an unpaid bill is told once, then the next one is', () async {
    await bills(['2027-01-05', '2027-01-20']);
    await replanAt(wednesday);
    expect((await plan())[bill], DateTime(2027, 1, 7, 9));
    await replanAt(DateTime(2027, 1, 7, 10));
    expect((await plan())[bill], DateTime(2027, 1, 20, 9));
  });

  test('opened before nine every day: an unpaid bill still comes', () async {
    await bills(['2027-01-05']);
    await replanAt(wednesday);
    expect((await plan())[bill], DateTime(2027, 1, 7, 9));
    await replanAt(DateTime(2027, 1, 7, 8));
    expect((await plan())[bill], DateTime(2027, 1, 7, 9));
    await replanAt(DateTime(2027, 1, 7, 10));
    expect((await plan())[bill], isNull);
  });

  test('told to one account is not told to another', () async {
    await bills(['2027-01-05']);
    await replanAt(wednesday);
    ScopeService.setCurrentUserId('person-b');
    await bills(['2027-01-05']);
    await replanAt(DateTime(2027, 1, 7, 10));
    expect((await plan())[bill], DateTime(2027, 1, 8, 9));
  });

  group('a bill whose notice never came is told later:', () {
    final wednesdayAfter = DateTime(2027, 1, 7, 10);
    late SharedPreferences prefs;
    RoutineNotificationService notices() =>
        container.read(routineNotificationServiceProvider);

    setUp(() async {
      prefs = await SharedPreferences.getInstance();
      await bills(['2027-01-05']);
      AwesomeRoutineNotificationService.clock = () => wednesday;
    });

    Future<void> tellsAfter() async {
      expect((await plan())[bill], isNull);
      await NoticeStore.setOff(prefs, off: false);
      allowed = true;
      await replanAt(wednesdayAfter);
      expect((await plan())[bill], DateTime(2027, 1, 8, 9));
    }

    test('planned for while the notices were off', () async {
      await NoticeStore.setOff(prefs, off: true);
      await notices().rearmFinanceDue();
      await tellsAfter();
    });

    test('planned, then the notices were switched off', () async {
      await replanAt(wednesday);
      expect((await plan())[bill], DateTime(2027, 1, 7, 9));
      await NoticeStore.setOff(prefs, off: true);
      await notices().rehydrateAll();
      await tellsAfter();
    });

    test('planned, then the phone allowed no notices', () async {
      await replanAt(wednesday);
      allowed = false;
      await notices().rehydrateAll();
      await tellsAfter();
    });

    test('the system did not take it', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            _channel,
            (call) async => switch (call.method) {
              'createNewNotification' => allowed,
              'isNotificationAllowed' => allowed,
              'getLocalTimeZoneIdentifier' => zone,
              'listAllSchedules' => <Object?>[],
              _ => true,
            },
          );
      allowed = false;
      await notices().rearmFinanceDue();
      await tellsAfter();
    });
  });

  test('two plans of the bills at once run one after the other', () async {
    await bills(['2027-01-05']);
    AwesomeRoutineNotificationService.clock = () => wednesday;
    var busy = 0, most = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          if (call.method == 'createNewNotification') {
            most = ++busy > most ? busy : most;
            await Future<void>.delayed(const Duration(milliseconds: 20));
            busy--;
          }
          return true;
        });
    final notices = container.read(routineNotificationServiceProvider);
    await Future.wait([notices.rearmFinanceDue(), notices.rearmFinanceDue()]);
    expect(most, 1);
    expect((await plan())[bill], DateTime(2027, 1, 7, 9));
  });

  test('a bill nobody was told of for two weeks is left alone', () async {
    await bills(['2026-12-20']);
    await replanAt(wednesday);
    expect((await plan())[bill], isNull);
  });

  test('nothing is planned while everything is erased', () async {
    await BackupLifecycle.wipe(() async {
      await container.read(routineNotificationServiceProvider).rehydrateAll();
      await container
          .read(routineNotificationServiceProvider)
          .scheduleReengagement(DateTime.now().add(const Duration(days: 3)));
    });
    expect(planned(), isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys().where((k) => k.startsWith('notice.')), isEmpty);
  });

  test('every provider made new: "Done" is written again', () async {
    followNotices(
      container,
      await AwesomeRoutineNotificationService.situation(),
    );
    await container.read(noticesFollowProvider).onReturn();
    container.invalidate(noticesFollowProvider);
    AwesomeRoutineNotificationService.onDonePressed = null;
    PrivateDataResources.invalidateAll();
    for (
      var i = 0;
      i < 100 && AwesomeRoutineNotificationService.onDonePressed == null;
      i++
    ) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(AwesomeRoutineNotificationService.onDonePressed, isNotNull);
    await container.read(noticesFollowProvider).onReturn();
  });

  test('planning again leaves a reminder that is on the screen', () async {
    await container.read(routineNotificationServiceProvider).rehydrateAll();
    expect(planned(), contains(id));
    expect(
      calls
          .where((c) => c.method == 'cancelNotification')
          .map((c) => c.arguments),
      isNot(contains(id)),
    );
  });

  test('iOS: the day of the press, not of the late delivery', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    try {
      await onReminderAction(
        ReceivedAction().fromMap({
          'id': id,
          'channelKey': 'lifeos_routines',
          'buttonKeyPressed': kReminderDoneKey,
          'actionDate': '2027-01-05 12:00:00 UTC',
        }),
      );
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
    final press = NoticeStore.done(
      await SharedPreferences.getInstance(),
    ).single;
    final there = DateTime.utc(2027, 1, 5, 12).toLocal();
    expect((press.pressed.day, press.pressed.hour), (there.day, there.hour));
  });

  test('a date of today is told when the app opens before nine', () async {
    await db
        .into(db.physicalAssets)
        .insert(
          PhysicalAssetsCompanion.insert(
            id: 'asset-1',
            name: 'Bike',
            warrantyUntil: const Value('2027-01-06'),
            createdAt: wednesday,
            updatedAt: wednesday,
          ),
        );
    await db.customStatement(
      "UPDATE physical_assets SET owner_ref = "
      "(SELECT owner_ref FROM routines WHERE id = 'rtn-x')",
    );
    await replanAt(DateTime(2027, 1, 6, 8));
    expect((await plan())[asset], DateTime(2027, 1, 6, 9));
  });

  test('a moved one whose own time has passed is cancelled, not '
      'forgotten', () async {
    await db
        .into(db.onboardingStates)
        .insertOnConflictUpdate(
          OnboardingStatesCompanion.insert(
            completedAt: Value(DateTime(2026, 12, 23, 22, 30)),
          ),
        );
    await replanAt(wednesday);
    // Wanted at half past ten in the evening.
    expect((await plan())[early], DateTime(2027, 1, 7, 9));
    calls.clear();
    await replanAt(DateTime(2027, 1, 7, 8));
    expect((await plan())[early], isNull);
    expect(
      calls
          .where((c) => c.method == 'cancelNotification')
          .map((c) => c.arguments),
      contains(early),
    );
  });

  test('switched off while the system plans: nothing stays', () async {
    final prefs = await SharedPreferences.getInstance();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          calls.add(call);
          if (call.method == 'createNewNotification') {
            await NoticeStore.setOff(prefs, off: true);
          }
          return true;
        });
    await container
        .read(routineNotificationServiceProvider)
        .scheduleReengagement(DateTime.now().add(const Duration(days: 3)));
    expect(calls.last.method, 'cancelNotification');
    expect(await plan(), isEmpty);
  });

  test('a deleted routine loses its reminder without a new start', () async {
    final follow = NoticesFollow(container, settle: Duration.zero);
    addTearDown(follow.dispose);
    await follow.start(await AwesomeRoutineNotificationService.situation());
    calls.clear();
    await container.read(routineRepositoryProvider).softDelete('rtn-x');
    bool cancelled() =>
        calls.any((c) => c.method == 'cancelNotification' && c.arguments == id);
    for (var i = 0; i < 100 && !cancelled(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(cancelled(), isTrue);
    await follow.onReturn();
  });

  test('one account leaves: the switch and the presses stay', () async {
    final prefs = await SharedPreferences.getInstance();
    await press(DateTime.now());
    await NoticeStore.setOff(prefs, off: true);
    await container.read(routineNotificationServiceProvider).cancelAll();
    expect(count('cancelAllNotifications'), 1);
    expect(NoticeStore.isOff(prefs), isTrue);
    expect(NoticeStore.done(prefs), hasLength(1));
  });

  test('"Done": the button writes a press, the return the log, once', () async {
    final follow = await started();
    final action = ReceivedAction().fromMap({
      'id': id,
      'channelKey': 'lifeos_routines',
      'buttonKeyPressed': kReminderDoneKey,
    });
    // The app is closed: only the press is kept.
    AwesomeRoutineNotificationService.onDonePressed = null;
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

  test('"Done" with the app open is written without a return', () async {
    await started();
    await onReminderAction(
      ReceivedAction().fromMap({
        'id': id,
        'channelKey': 'lifeos_routines',
        'buttonKeyPressed': kReminderDoneKey,
      }),
    );
    for (var i = 0; i < 100 && (await logs()).isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(await logs(), hasLength(1));
    await container.read(noticesFollowProvider).onReturn();
  });

  test('"Done" read long after the press: one log for its day, then the '
      'press is gone', () async {
    for (final days in [29, 31, 400]) {
      final now = DateTime.now();
      final at = DateTime(now.year, now.month, now.day - days, 12);
      await press(at);
      final follow = await started();
      await follow.onReturn();
      await follow.onReturn();
      String two(int n) => '$n'.padLeft(2, '0');
      final key = '${at.year}-${two(at.month)}-${two(at.day)}';
      expect((await logs()).where((l) => l.date == key), hasLength(1));
      final prefs = await SharedPreferences.getInstance();
      expect(NoticeStore.done(prefs), isEmpty, reason: '$days days');
    }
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

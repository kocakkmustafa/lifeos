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

import 'package:lifeos/features/assets/providers/assets_providers.dart';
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
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_handover.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/routine_writes.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/compute/notice_budget.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';

const _channel = MethodChannel('awesome_notifications');
const _device = MethodChannel('lifeos.device.country');

class _NoBrain implements LegacyCopySource {
  const _NoBrain(this.name);
  @override
  String get store => 'brain';
  @override
  final String name;
  @override
  Future<LegacyCopyPage> read({String? after, required int limit}) async =>
      const LegacyCopyPage([], null, done: true);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final realSystem = AwesomeNotificationsPlatform.operatingSystem;
  late Directory root;
  late AppDatabase db;
  late ProviderContainer container;
  late List<MethodCall> calls;
  late bool allowed;
  late String zone;

  /// The zone the notice plugin gives: on Android the one of the app's start.
  late String pluginZone;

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
    zone = pluginZone = 'Europe/Istanbul';
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_device, (_) async => {'zone': zone});
    AwesomeNotificationsPlatform.operatingSystem = 'ios';
    AwesomeNotificationsPlatform.resetInstance();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (call) async {
          calls.add(call);
          return switch (call.method) {
            'isNotificationAllowed' => allowed,
            'getLocalTimeZoneIdentifier' => pluginZone,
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
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_device, null);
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

  Set<Object?> zones() => {
    for (final c in calls)
      if (c.method == 'createNewNotification')
        ((c.arguments as Map)['schedule'] as Map)['timeZone'],
  };

  test('a new time zone while the app lives: planned again in it, once, '
      'though the plugin still gives the old one', () async {
    final follow = await started();
    for (final there in ['Europe/London', 'Asia/Tokyo']) {
      zone = there;
      calls.clear();
      await follow.onReturn();
      expect(zones(), {there});
      expect(planned().where((n) => n == id).toSet(), {id});
      calls.clear();
      await follow.onReturn();
      expect(planned(), isEmpty, reason: 'once');
    }
  });

  test('summer time begins: planned again, once', () async {
    addTearDown(
      () =>
          AwesomeRoutineNotificationService.offsetOf = (d) => d.timeZoneOffset,
    );
    var offset = const Duration(hours: 1);
    AwesomeRoutineNotificationService.offsetOf = (_) => offset;
    final follow = await started();
    offset = const Duration(hours: 2);
    await follow.onReturn();
    expect(planned(), contains(id));
    calls.clear();
    await follow.onReturn();
    expect(planned(), isEmpty);
  });

  test('the system tells the open app of a new zone: planned again without '
      'a return', () async {
    await started();
    zone = 'Asia/Tokyo';
    await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .handlePlatformMessage(
          'lifeos.notice.zone',
          const StandardMethodCodec().encodeMethodCall(
            const MethodCall('changed'),
          ),
          (_) {},
        );
    for (var i = 0; i < 100 && zones().isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(zones(), {'Asia/Tokyo'});
    await container.read(noticesFollowProvider).onReturn();
  });

  test('a new zone keeps the off switch and a press that waits', () async {
    final follow = await started();
    final prefs = await SharedPreferences.getInstance();
    ScopeService.setCurrentUserId('person-b');
    await follow.onReturn();
    await press(DateTime.now());
    await NoticeStore.setOff(prefs, off: true);
    calls.clear();
    zone = 'Asia/Tokyo';
    await follow.onReturn();
    expect(planned(), isEmpty);
    expect(NoticeStore.isOff(prefs), isTrue);
    expect(NoticeStore.done(prefs), hasLength(1));
  });

  test('the phone does not give its zone: the one of the plugin', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_device, null);
    final follow = await started();
    pluginZone = 'Asia/Tokyo';
    await follow.onReturn();
    expect(zones(), {'Asia/Tokyo'});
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

  test('L2-229: bills that are records now: the same notice, and it follows '
      'their change', () async {
    await bills(['2027-01-08', '2027-01-20']);
    await replanAt(wednesday);
    final before = (await plan())[bill];
    expect(before, DateTime(2027, 1, 8, 9));
    // The days of this file lie ahead: a row made later than today does not
    // become a record.
    await db.customStatement(
      'UPDATE subscriptions SET created_at = 1700000000, '
      'updated_at = 1700000000',
    );
    final owner = FinanceOwner.tryCapture()!.ref;
    final moved = await LegacyHandover(db, enabled: true)
        .switchFamily(owner, SingleStoreFamily.recurringPayments, [
          for (final t in db.allTables)
            if (legacyDriftEntry(t.actualTableName) case final e?
                when e.outcome != LegacyOutcome.exempt)
              DriftTableCopySource(db, t.actualTableName, e),
          const _NoBrain('cells'),
          const _NoBrain('edges'),
        ]);
    expect(moved.step, LegacyHandoverStep.switched, reason: moved.reason);
    await replanAt(wednesday);
    expect((await plan())[bill], before);
    // Without a word from anybody: the row changed, the notice follows.
    final follow = NoticesFollow(container, settle: Duration.zero);
    addTearDown(follow.dispose);
    await follow.start(await AwesomeRoutineNotificationService.situation());
    await FinancePlanningRepository(
      db,
    ).advanceSubscription('sub-2027-01-08', '2027-02-08');
    await pumpEventQueue(times: 200);
    await follow.onReturn();
    expect((await plan())[bill], DateTime(2027, 1, 20, 9));
  });

  group('the zone changes while the app is closed:', () {
    /// What the system holds: every plan by its number, the last one counts.
    late Map<int, Map<Object?, Object?>> held;
    bool refuses = false;

    setUp(() async {
      held = {};
      refuses = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_channel, (call) async {
            calls.add(call);
            switch (call.method) {
              case 'createNewNotification':
                if (refuses) throw PlatformException(code: 'x');
                final n = call.arguments as Map<Object?, Object?>;
                held[(n['content']! as Map)['id'] as int] = n;
              case 'cancelSchedule' || 'cancelNotification':
                held.remove(call.arguments);
              case 'listAllSchedules':
                return held.values.toList();
              case 'getLocalTimeZoneIdentifier':
                return pluginZone;
            }
            return true;
          });
      await bills(['2027-01-07']);
      await replanAt(wednesday);
      calls.clear();
    });

    Map<Object?, Object?> schedule(int n) => held[n]!['schedule']! as Map;

    test('every plan keeps its hour on the new clock, its texts and its '
        'button', () async {
      final before = {...held};
      expect(before.keys, containsAll([id, bill]));
      zone = 'Asia/Tokyo';
      await AwesomeRoutineNotificationService.movePlanned();
      expect(held.keys.toSet(), before.keys.toSet());
      for (final n in held.keys) {
        expect(schedule(n)['timeZone'], 'Asia/Tokyo');
        for (final part in ['year', 'month', 'day', 'hour', 'minute']) {
          final was = before[n]!['schedule']! as Map;
          expect(schedule(n)[part], was[part], reason: '$n $part');
        }
        for (final part in ['title', 'body', 'channelKey']) {
          expect(
            (held[n]!['content']! as Map)[part],
            (before[n]!['content']! as Map)[part],
          );
        }
      }
      expect(
        ((held[id]!['actionButtons']! as List).single as Map)['key'],
        kReminderDoneKey,
      );
      // A second call finds nothing to do.
      calls.clear();
      await AwesomeRoutineNotificationService.movePlanned();
      expect(planned(), isEmpty);
    });

    test('a single one whose hour has passed there is not sent late, and '
        'its bill is not taken as told', () async {
      zone = 'Asia/Tokyo';
      AwesomeRoutineNotificationService.clock = () => DateTime(2027, 1, 7, 10);
      // Planned for a moment that is still to come by the old clock.
      final prefs = await SharedPreferences.getInstance();
      final later = DateTime(2027, 1, 7, 15).millisecondsSinceEpoch;
      for (final key in ['notice.told', 'notice.times']) {
        await prefs.setStringList(key, [
          for (final line in prefs.getStringList(key)!)
            if (key == 'notice.told' || line.startsWith('$bill|'))
              '${line.substring(0, line.lastIndexOf('|'))}|$later'
            else
              line,
        ]);
      }
      await AwesomeRoutineNotificationService.movePlanned();
      expect(held.keys, isNot(contains(bill)));
      expect(held.keys, contains(id), reason: 'the daily one goes on');
      expect((await plan())[bill], isNull);
      AwesomeRoutineNotificationService.clock = () => DateTime(2027, 1, 7, 16);
      expect(
        NoticeStore.told(prefs, now: AwesomeRoutineNotificationService.clock()),
        isEmpty,
      );
    });

    test('the system refuses the new plan: the old one stays', () async {
      zone = 'Asia/Tokyo';
      refuses = true;
      await AwesomeRoutineNotificationService.movePlanned();
      expect(held.keys, containsAll([id, bill]));
      expect(schedule(id)['timeZone'], 'Europe/Istanbul');
    });

    test('switched off, or the zone is not known: nothing is done', () async {
      final prefs = await SharedPreferences.getInstance();
      await NoticeStore.setOff(prefs, off: true);
      zone = 'Asia/Tokyo';
      await AwesomeRoutineNotificationService.movePlanned();
      await NoticeStore.setOff(prefs, off: false);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(_device, null);
      await AwesomeRoutineNotificationService.movePlanned();
      expect(planned(), isEmpty);
    });
  });

  group('"Done" pressed on a reminder that came by another clock:', () {
    /// The day the log gets: planned by [clocks] (zone, offset, from) in turn,
    /// the reminder is set for [reminder], pressed at [pressed] (UTC).
    Future<DateTime> dayOf(
      List<(String, int, DateTime)> clocks,
      String reminder,
      DateTime pressed,
    ) async {
      final prefs = await SharedPreferences.getInstance();
      for (final (zone, hours, from) in clocks) {
        await NoticeStore.setPlanOffset(
          prefs,
          Duration(hours: hours),
          zone: zone,
          now: from,
        );
      }
      await NoticeStore.addDone(prefs, id, pressed);
      final press = NoticeStore.done(prefs).single;
      return reminderDayOf(
        press.pressed,
        press.planned,
        reminder,
        clocks: press.clocks,
      );
    }

    final long = DateTime.utc(2026, 12, 1);

    test('west after it came', () async {
      expect(
        await dayOf(
          [
            ('Asia/Tokyo', 9, long),
            ('Europe/London', 0, DateTime.utc(2027, 1, 6, 13, 30)),
          ],
          '21:00',
          DateTime.utc(2027, 1, 6, 13, 40),
        ),
        DateTime(2027, 1, 6),
      );
    });

    test('there and back over a border', () async {
      expect(
        await dayOf(
          [
            ('Europe/Istanbul', 3, long),
            ('Europe/Sofia', 2, DateTime.utc(2027, 1, 6, 5, 20)),
            ('Europe/Istanbul', 3, DateTime.utc(2027, 1, 6, 5, 45)),
          ],
          '08:00',
          DateTime.utc(2027, 1, 6, 5, 50),
        ),
        DateTime(2027, 1, 6),
      );
    });

    test('two flights', () async {
      expect(
        await dayOf(
          [
            ('Asia/Tokyo', 9, long),
            ('Asia/Dubai', 4, DateTime.utc(2027, 1, 7, 0, 30)),
            ('Europe/London', 0, DateTime.utc(2027, 1, 7, 3)),
          ],
          '08:00',
          DateTime.utc(2027, 1, 7, 3, 10),
        ),
        DateTime(2027, 1, 7),
      );
    });

    test('summer time began in the night: the same zone', () async {
      expect(
        await dayOf(
          [
            ('Europe/Berlin', 1, long),
            ('Europe/Berlin', 2, DateTime.utc(2027, 3, 28, 6, 20)),
          ],
          '08:00',
          DateTime.utc(2027, 3, 28, 6, 40),
        ),
        DateTime(2027, 3, 28),
      );
    });

    test('one that came by the new clock counts by it', () async {
      expect(
        await dayOf(
          [
            ('Asia/Tokyo', 9, long),
            ('Europe/London', 0, DateTime.utc(2027, 1, 6, 13, 30)),
          ],
          '21:00',
          DateTime.utc(2027, 1, 7, 8),
        ),
        DateTime(2027, 1, 6),
      );
    });
  });

  test('a due date told at nine is not told again where it is not nine '
      'yet', () async {
    await db
        .into(db.physicalAssets)
        .insert(
          PhysicalAssetsCompanion.insert(
            id: 'asset-1',
            name: 'Bike',
            warrantyUntil: const Value('2027-01-07'),
            createdAt: wednesday,
            updatedAt: wednesday,
          ),
        );
    await db.customStatement(
      "UPDATE physical_assets SET owner_ref = "
      "(SELECT owner_ref FROM routines WHERE id = 'rtn-x')",
    );
    await replanAt(wednesday);
    expect((await plan())[asset], DateTime(2027, 1, 7, 9));
    final west = DateTime(2027, 1, 7, 3);
    final prefs = await SharedPreferences.getInstance();
    final came = west.subtract(const Duration(hours: 1));
    await prefs.setStringList('notice.times', [
      '$asset|2027-01-07T09:00:00.000|${came.millisecondsSinceEpoch}',
    ]);
    await replanAt(west);
    expect((await plan())[asset], isNull);
  });

  test('L2-229: things that are records now: the same notice, and it follows '
      'their change', () async {
    final things = AssetsRepository(db);
    final id = await things.upsertAsset(
      name: 'Bike',
      kind: 'vehicle',
      warrantyUntil: '2027-01-20',
    );
    await things.upsertReminder(assetId: id, dueDate: '2027-01-08');
    await replanAt(wednesday);
    final before = (await plan())[asset];
    expect(before, DateTime(2027, 1, 8, 9));
    final moved = await LegacyHandover(db, enabled: true)
        .switchFamily(OwnerAtWrite.now().ownerRef, SingleStoreFamily.things, [
          for (final t in db.allTables)
            if (legacyDriftEntry(t.actualTableName) case final e?
                when e.outcome != LegacyOutcome.exempt)
              DriftTableCopySource(db, t.actualTableName, e),
          const _NoBrain('cells'),
          const _NoBrain('edges'),
        ]);
    expect(moved.step, LegacyHandoverStep.switched, reason: moved.reason);
    await replanAt(wednesday);
    expect((await plan())[asset], before);
    final follow = NoticesFollow(container, settle: Duration.zero);
    addTearDown(follow.dispose);
    await follow.start(await AwesomeRoutineNotificationService.situation());
    await things.softDeleteReminder((await things.getReminders(id)).single.id);
    await pumpEventQueue(times: 200);
    await follow.onReturn();
    expect((await plan())[asset], DateTime(2027, 1, 20, 9));
  });

  test('a bill told at nine is not told again where it is not nine '
      'yet', () async {
    await bills(['2027-01-07']);
    await replanAt(wednesday);
    expect((await plan())[bill], DateTime(2027, 1, 7, 9));
    // Told in the east; in the west the same morning is still to come.
    final prefs = await SharedPreferences.getInstance();
    final west = DateTime(2027, 1, 7, 3);
    final came = west.subtract(const Duration(hours: 1));
    for (final key in ['notice.told', 'notice.times']) {
      await prefs.setStringList(key, [
        for (final line in prefs.getStringList(key)!)
          '${line.substring(0, line.lastIndexOf('|'))}|'
              '${came.millisecondsSinceEpoch}',
      ]);
    }
    await replanAt(west);
    expect((await plan())[bill], isNull);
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

  test('settings of another phone say this zone was already planned: '
      'everything is planned all the same', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('notice.clocks', ['180|0|$zone']);
    await prefs.setInt('notice.offset', 180);
    final notices = container.read(routineNotificationServiceProvider);
    await notices.rehydrateAll();
    expect(planned(), contains(id));
    expect(zones(), {zone});
  });

  test('the clocks of a journey: only the zone of now by its name; they stay '
      'when an account leaves and go with a full erasure', () async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    for (final (i, there) in ['Europe/Oslo', 'Asia/Tokyo'].indexed) {
      await NoticeStore.setPlanOffset(
        prefs,
        Duration(hours: 1 + 8 * i),
        zone: there,
        now: now.add(Duration(minutes: i)),
      );
    }
    List<String>? kept() => prefs.getStringList('notice.clocks');
    expect(kept(), hasLength(2));
    expect(kept()!.first, endsWith('|Asia/Tokyo'));
    expect(kept()!.join(), isNot(contains('Oslo')));
    // The way back is a change again, not the clock of before.
    await NoticeStore.setPlanOffset(
      prefs,
      const Duration(hours: 1),
      zone: 'Europe/Oslo',
      now: now.add(const Duration(minutes: 5)),
    );
    expect(kept(), hasLength(3));
    await container.read(routineNotificationServiceProvider).cancelAll();
    expect(kept(), hasLength(3));
    await AwesomeRoutineNotificationService.cancelEverything();
    expect(kept(), isNull);
  });

  test('a full erasure takes the store with it', () async {
    final prefs = await SharedPreferences.getInstance();
    await press(DateTime.now());
    await NoticeStore.setOff(prefs, off: true);
    await AwesomeRoutineNotificationService.cancelEverything();
    expect(prefs.getKeys().where((k) => k.startsWith('notice.')), isEmpty);
  });
}

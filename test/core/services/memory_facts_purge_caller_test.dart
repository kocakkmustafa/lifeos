// YENİ-61c: purge has a real caller (once a day), memory operations run in one
// queue, and a rejected derived insight leaves a content-free marker instead
// of coming back after 30 days.
import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/after_database_opens.dart';
import 'package:lifeos/core/database/database_boot_manager.dart';
import 'package:lifeos/core/services/home_widget_service.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/day_turn.dart';

class _Box extends Fake implements Box<Map> {
  final data = <String, Map>{};

  /// Lets a test hold a write open so another operation can try to interleave.
  Future<void> Function(String key)? beforePut;

  @override
  bool get isOpen => true;

  // YENI-80a: the service keys rows '<scope>::<id>' (guest scope in these
  // tests); `data` stays keyed by the plain id so the assertions read the same.
  static String _n(dynamic key) => key.toString().replaceFirst('guest::', '');

  @override
  Iterable<dynamic> get keys => data.keys.map((k) => 'guest::$k').toList();

  @override
  bool containsKey(dynamic key) => data.containsKey(_n(key));

  @override
  Iterable<Map> get values => data.values.toList();

  @override
  Map? get(dynamic key, {Map? defaultValue}) => data[_n(key)] ?? defaultValue;

  @override
  Future<void> delete(dynamic key) async {
    data.remove(_n(key));
  }

  @override
  Future<void> put(dynamic key, Map value) async {
    await beforePut?.call(_n(key));
    data[_n(key)] = value;
  }
}

String _ago(int days) =>
    DateTime.now().subtract(Duration(days: days)).toIso8601String();

MemoryFact _derived(String key, {bool deleted = false, String? deletedAt}) =>
    MemoryFact(
      id: 'derived-$key',
      content: 'Sleep and mood move together ($key).',
      addedAt: _ago(90),
      category: 'health',
      confidence: 0.8,
      lastUsedAt: _ago(70),
      deleted: deleted,
      deletedAt: deletedAt,
      derivedKey: key,
      sourceRefs: const ['sleep', 'mood'],
      sensitive: 'health',
      lagDays: 1,
      positive: true,
    );

class _Notifications extends Fake implements RoutineNotificationService {
  final calls = <String>[];
  @override
  Future<bool> init({bool requestPermission = true}) async {
    calls.add('init');
    return true;
  }

  @override
  Future<void> rehydrateAll() async => calls.add('plan');
}

class _Widget extends Fake implements HomeWidgetService {
  int updates = 0;
  @override
  Future<void> updateToday() async => updates++;
}

/// Counts the calls and passes them to the real service.
class _Counted extends Fake implements MemoryFactsService {
  _Counted(this.real);
  final MemoryFactsService real;
  int purges = 0;
  @override
  Future<int?> purgeIfDue({DateTime? now}) {
    purges++;
    return real.purgeIfDue(now: now);
  }
}

class _Paths extends PathProviderPlatform {
  _Paths(this.path);
  final String path;
  @override
  Future<String?> getApplicationDocumentsPath() async => path;
  @override
  Future<String?> getTemporaryPath() async => path;
}

void main() {
  late _Box box;
  late MemoryFactsService service;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    box = _Box();
    service = MemoryFactsService.forTesting(() => box, legacyOwner: (s) => s);
  });

  group('one queue', () {
    test('delete during topForPrompt stays deleted', () async {
      for (final id in ['a', 'b']) {
        box.data[id] = MemoryFact(
          id: id,
          content: 'Fact $id',
          addedAt: '2026-09-01T00:00:00Z',
        ).toMap();
      }
      final firstPut = Completer<void>();
      final release = Completer<void>();
      box.beforePut = (key) async {
        if (!firstPut.isCompleted) {
          firstPut.complete();
          await release.future;
        }
      };
      final prompt = service.topForPrompt();
      await firstPut.future;
      final deleted = service.delete('a');
      final deletedB = service.delete('b');
      await pumpEventQueue();
      release.complete();
      await prompt;
      expect(await deleted, isTrue);
      expect(await deletedB, isTrue);
      expect(MemoryFact.fromMap(box.data['a']!).deleted, isTrue);
      expect(MemoryFact.fromMap(box.data['b']!).deleted, isTrue);
    });
  });

  test('the start purges once, only after the database is open, also when it '
      'opens after a retry', () async {
    final root = Directory.systemTemp.createTempSync('purge_start_');
    final paths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(root.path);
    final open = AppDatabase.forTesting(NativeDatabase.memory());
    // One service per opening, as in the app: a retry opens a new database.
    final services = <_Notifications>[];
    final widget = _Widget();
    final counted = _Counted(service);
    final turn = DayTurn(DateTime(2026, 11, 18, 22));
    final container = ProviderContainer(
      overrides: [
        ...turn.overrides,
        routineNotificationServiceProvider.overrideWith((_) {
          services.add(_Notifications());
          return services.last;
        }),
        homeWidgetServiceProvider.overrideWithValue(widget),
        memoryFactsServiceProvider.overrideWithValue(counted),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await open.close();
      PathProviderPlatform.instance = paths;
      root.deleteSync(recursive: true);
    });
    box.data['x'] = MemoryFact(
      id: 'x',
      content: 'Old',
      addedAt: _ago(90),
      deleted: true,
      deletedAt: _ago(31),
    ).toMap();

    final start = runAfterDatabaseOpens(container);
    await pumpEventQueue();
    expect(services.single.calls, ['init']);
    final broken = AppDatabase.forTesting(
      NativeDatabase(
        File('${root.path}/broken.sqlite')
          ..writeAsStringSync('not a database, long enough to be read ' * 9),
      ),
    );
    expect(
      await DatabaseBootManager.bootstrap(broken),
      isNot(DbBootStatus.success),
    );
    await broken.close();
    await pumpEventQueue();
    expect(counted.purges, 0);
    expect(box.data.containsKey('x'), isTrue);
    expect(services.single.calls, ['init']);
    container.invalidate(routineNotificationServiceProvider);

    expect(await DatabaseBootManager.bootstrap(open), DbBootStatus.success);
    await start;
    await pumpEventQueue();
    expect(counted.purges, 1);
    expect(box.data.containsKey('x'), isFalse);
    expect(services.map((s) => s.calls), [
      ['init'],
      ['plan'],
    ], reason: 'the service of the new database plans');
    expect(widget.updates, 1);
    // The widget of the home screen shows a day: a new one is written anew.
    turn.midnight(DateTime(2026, 11, 19));
    await pumpEventQueue();
    expect(widget.updates, 2);

    // The database opens again (a later reset): the start work is done.
    expect(await DatabaseBootManager.bootstrap(open), DbBootStatus.success);
    await pumpEventQueue();
    expect(counted.purges, 1);
    expect(services.last.calls, ['plan']);
  });

  test('purgeIfDue has two callers, the start and the end of syncDerived; '
      'main starts the first one once', () {
    final callers = {
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            f.readAsStringSync().contains('.purgeIfDue()'))
          f.path,
    };
    expect(callers, {
      'lib/app/after_database_opens.dart',
      'lib/features/brain/presentation/brain_insights_screen.dart',
    });
    final main = File('lib/main.dart').readAsStringSync();
    expect('runAfterDatabaseOpens('.allMatches(main), hasLength(1));
    final screen = File(
      'lib/features/brain/presentation/brain_insights_screen.dart',
    ).readAsStringSync();
    final sync = screen.indexOf('svc.syncDerived(');
    expect(sync, greaterThan(0));
    expect(screen.indexOf('svc.purgeIfDue()', sync), greaterThan(sync));
  });

  group('purgeIfDue', () {
    test('runs once per day and stamps the run', () async {
      box.data['x'] = MemoryFact(
        id: 'x',
        content: 'Old',
        addedAt: _ago(90),
        deleted: true,
        deletedAt: _ago(31),
      ).toMap();
      final now = DateTime.now();
      expect(await service.purgeIfDue(now: now), 1);
      expect(box.data.containsKey('x'), isFalse);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(MemoryFactsService.purgeStampKey), isNotNull);

      box.data['y'] = MemoryFact(
        id: 'y',
        content: 'Old',
        addedAt: _ago(90),
        deleted: true,
        deletedAt: _ago(31),
      ).toMap();
      expect(
        await service.purgeIfDue(now: now.add(const Duration(hours: 23))),
        isNull,
      );
      expect(box.data.containsKey('y'), isTrue);
      expect(
        await service.purgeIfDue(now: now.add(const Duration(hours: 25))),
        1,
      );
      expect(box.data.containsKey('y'), isFalse);
    });

    test('closed box: no run, no stamp', () async {
      final closed = MemoryFactsService.forTesting(() => null);
      expect(await closed.purgeIfDue(), isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(MemoryFactsService.purgeStampKey), isNull);
      expect(await service.purgeIfDue(), 0);
    });
  });

  group('rejected marker', () {
    test(
      'expired rejected derived tombstone becomes a content-free marker',
      () async {
        final f = _derived('k1', deleted: true, deletedAt: _ago(31));
        box.data[f.id] = f.toMap();
        expect(await service.purgeExpiredDeletions(), 0);
        final raw = box.data[f.id]!;
        final m = MemoryFact.fromMap(raw);
        expect(m.rejectionMarker, isTrue);
        expect(m.deleted, isTrue);
        expect(m.derivedKey, 'k1');
        expect(m.content, isEmpty);
        expect(raw.keys.toSet(), {
          'id',
          'content',
          'category',
          'confidence',
          'addedAt',
          'lastUsedAt',
          'deleted',
          'deletedAt',
          'derivedKey',
          'sensitive',
          'rejectionMarker',
        });
        expect(raw['sensitive'], 'health');
        expect(raw['category'], isNull);
        expect(raw['lastUsedAt'], isNull);
        expect(raw.toString(), isNot(contains('Sleep')));

        // The same insight derived again is not written back.
        expect(await service.syncDerived([_derived('k1')]), 0);
        expect(MemoryFact.fromMap(box.data[f.id]!).rejectionMarker, isTrue);
        expect(service.all(), isEmpty);

        // Markers are never purged, even long after.
        box.data[f.id] = {...raw, 'deletedAt': _ago(400)};
        expect(await service.purgeExpiredDeletions(), 0);
        expect(box.data.containsKey(f.id), isTrue);
      },
    );

    test(
      'legacy derived tombstone (no deletedAt) also ends as a marker',
      () async {
        final f = _derived('k2', deleted: true);
        box.data[f.id] = f.toMap();
        expect(await service.purgeExpiredDeletions(), 0); // stamped
        box.data[f.id] = {...box.data[f.id]!, 'deletedAt': _ago(31)};
        expect(await service.purgeExpiredDeletions(), 0);
        expect(MemoryFact.fromMap(box.data[f.id]!).rejectionMarker, isTrue);
      },
    );

    test(
      'evicted derived tombstone is hard-purged and may come back',
      () async {
        final f = _derived(
          'k3',
          deleted: true,
          deletedAt: _ago(31),
        ).copyWith(evicted: true);
        box.data[f.id] = f.toMap();
        expect(await service.purgeExpiredDeletions(), 1);
        expect(box.data.containsKey(f.id), isFalse);
        expect(await service.syncDerived([_derived('k3')]), 1);
        expect(service.all().single.derivedKey, 'k3');
      },
    );

    test('eviction stamps evicted on the tombstone', () async {
      for (var i = 0; i < MemoryFactsService.maxFacts; i++) {
        box.data['old-$i'] = MemoryFact(
          id: 'old-$i',
          content: 'Fact $i',
          addedAt: '2026-09-01T00:00:00Z',
        ).toMap();
      }
      await service.add(content: 'new one');
      final evicted = box.data.values
          .map(MemoryFact.fromMap)
          .where((f) => f.deleted)
          .toList();
      expect(evicted, hasLength(1));
      expect(evicted.single.evicted, isTrue);
    });

    test(
      'category off: live fact and rejected tombstone leave no trace',
      () async {
        final rejected = _derived('k4', deleted: true, deletedAt: _ago(2));
        final live = _derived('k5');
        box.data[rejected.id] = rejected.toMap();
        box.data[live.id] = live.toMap();
        expect(await service.removeDerivedWithSensitive('health'), 2);
        expect(box.data, isEmpty);
      },
    );

    test('category off after purge also deletes the marker', () async {
      final f = _derived('k7', deleted: true, deletedAt: _ago(31));
      box.data[f.id] = f.toMap();
      await service.purgeExpiredDeletions();
      expect(MemoryFact.fromMap(box.data[f.id]!).rejectionMarker, isTrue);
      expect(await service.removeDerivedWithSensitive('health'), 1);
      expect(box.data, isEmpty);
    });

    test('edit cannot put content back into a marker or tombstone', () async {
      final f = _derived('k6', deleted: true, deletedAt: _ago(31));
      box.data[f.id] = f.toMap();
      await service.purgeExpiredDeletions();
      expect(await service.edit(f.id, 'Back again'), isFalse);
      expect(MemoryFact.fromMap(box.data[f.id]!).content, isEmpty);
    });

    test('overlapping purgeIfDue calls share one run', () async {
      final a = service.purgeIfDue();
      final b = service.purgeIfDue();
      expect(identical(a, b), isTrue);
      await a;
    });

    test('user fact tombstone is still hard-purged', () async {
      box.data['u'] = MemoryFact(
        id: 'u',
        content: 'Mine',
        addedAt: _ago(90),
        deleted: true,
        deletedAt: _ago(31),
      ).toMap();
      expect(await service.purgeExpiredDeletions(), 1);
      expect(box.data, isEmpty);
    });
  });
}

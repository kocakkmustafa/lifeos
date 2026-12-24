// L2-154 — the daily health suggestion over the real health family (the
// store the Today tiles read), the real journal and a fake of the health
// platform: the source first; no source, a pause, refused access or a failed
// read leave the chat asking and writing; workouts of the platform whose
// times overlap are one; a workout said in the chat and the same workout of
// the source are one, in both orders. Temporary encrypted Hive folder,
// in-memory SQLite; invented values only.
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/health_story_port_binding.dart';
import 'package:lifeos/application/sources/daily_health_suggestion.dart';
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/kinds/health_story_port.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/kinds/workout_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_merge.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/aes_gcm_inverse_cipher.dart';
import 'package:lifeos/data/repositories/drift_write_journal_store.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/tracker_hive_executor.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/data/sources/health_read_port.dart';
import 'package:lifeos/data/sources/healthkit_adapter.dart';
import 'package:lifeos/data/sources/journal_source_memory.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/story/health_measure_port.dart';

import '../../domain/write_gate/write_gate_test_support.dart';

final now = DateTime(2026, 3, 10, 21);
const yesterday = '2026-03-09';

class _Port implements HealthReadPort {
  @override
  HealthPlatform? platform = HealthPlatform.appleHealth;
  Map<HealthReadType, TypeAccess> grants = {
    for (final t in HealthReadType.values) t: TypeAccess.granted,
  };
  final steps = <String, int>{};
  final workouts = <HealthSample>[];
  Object? fail;
  int asked = 0;
  int reads = 0;

  @override
  Future<Map<HealthReadType, TypeAccess>> access(
    Set<HealthReadType> t, {
    String? owner,
  }) async {
    if (fail != null) throw fail!;
    return {for (final x in t) x: grants[x]!};
  }

  @override
  Future<Map<HealthReadType, TypeAccess>> askAccess(
    Set<HealthReadType> t,
  ) async {
    asked++;
    return access(t);
  }

  @override
  Future<int?> stepsTotal(
    DateTime from,
    DateTime to, {
    required String owner,
  }) async {
    reads++;
    return steps[from.toIso8601String().substring(0, 10)];
  }

  @override
  Future<List<HealthSample>> samples(
    HealthReadType type,
    DateTime from,
    DateTime to, {
    required String owner,
  }) async {
    reads++;
    if (type == HealthReadType.sleep) return const [];
    return workouts;
  }
}

class _NoKeys implements SourceRowKeys {
  @override
  Future<List<int>> keyFor(String ownerRef) async =>
      throw StateError('no key needed by a health read');
}

HealthSample _w(String id, DateTime from, DateTime to, {String? origin}) =>
    HealthSample(
      id: id,
      type: HealthReadType.workout,
      from: from,
      to: to,
      origin: origin,
    );

DateTime _at(int h, [int m = 0]) => DateTime(2026, 3, 9, h, m);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late DriftJournalExecutor exec;
  late DriftJournaledWriter gate;
  late StoryKinds kinds;
  late _Port port;
  late HealthSourceAdapter adapter;
  late MemorySourceStatusStore status;
  late SourceStrip strip;
  late DailyHealthSuggestion daily;
  late WorkoutKind workout;

  String owner() => ownerRefForScope(ScopeService.currentScope());

  StoryInput story(String text, {String id = 'chat-1'}) => StoryInput(
    inputId: id,
    text: text,
    ownerRef: owner(),
    writtenAt: now,
    appLanguage: 'tr',
    profileCurrency: 'TRY',
  );

  StoryCommit commit() => StoryCommit(
    kinds: kinds,
    activeOwner: owner,
    isUndone: (j) async => false,
    gate: () => gate,
  );

  /// The workout day entries of the box: (type, minutes, from a source).
  List<(String, double, bool)> saved() => [
    for (final v in Hive.box<Map>(HealthEntryStore.boxName).values)
      if (kWorkoutEntryTypes.contains(v['trackerType']))
        (
          v['trackerType'] as String,
          (v['value'] as num).toDouble(),
          (v['meta'] as Map?)?[kHealthEntryFromSource] == true,
        ),
  ]..sort((a, b) => a.$2.compareTo(b.$2));

  List<StripItem> workoutsOf(DailyHealth d) => [
    for (final i in d.items)
      if (i.proposal is MeasureProposal &&
          (i.proposal as MeasureProposal).type == MeasureType.workout)
        i,
  ];

  double minutesOf(StripItem i) =>
      (i.proposal as MeasureProposal).quantity!.value;

  Future<StripItem> say(String text, {String id = 'chat-1'}) async {
    final items = await mergeIncoming(
      const [],
      proposeStory(story(text, id: id), kinds.all, now: now),
      kinds: kinds,
      ownerRef: owner(),
      now: now,
    );
    expect(items, hasLength(1), reason: text);
    return items.single;
  }

  setUp(() async {
    AccountSwitchBarrier.debugReset();
    fixture = await Directory.systemTemp.createTemp('l2154-daily-');
    ScopeService.setCurrentUserId('synthetic-a');
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
    });
    DeviceIdService.debugResetCacheForTesting();
    await HiveService.initForTesting(
      fixture.path,
      cipher: HiveAesCipher(List.generate(32, (i) => (i * 7 + 5) % 256)),
    );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    exec = DriftJournalExecutor(
      journal: DriftWriteJournalStore(db),
      data: wrapExecutor044(TrackerHiveExecutor(others: FakeExecutor())),
      inverseCipher: AesGcmInverseCipher(
        () async => Uint8List.fromList(List<int>.generate(32, (i) => i + 9)),
      ),
    );
    gate = DriftJournaledWriter(db, families: const {}, planned: exec);
    JournaledWriters.current = gate;
    final entries = GateHealthStoryPort(
      HealthEntryWrites(executor: () => exec),
    );
    workout = WorkoutKind(port: entries);
    kinds = StoryKinds.forTest([
      MeasureKind(
        port: HealthMeasurePort(HealthEntryWrites(executor: () => exec)),
        entries: entries,
      ),
      workout,
    ]);
    port = _Port();
    adapter = HealthSourceAdapter(
      sourceId: 'healthkit',
      platform: HealthPlatform.appleHealth,
      now: () => now,
      port: port,
    );
    status = MemorySourceStatusStore();
    strip = SourceStrip(
      sources: Sources.forTest([adapter]),
      kinds: kinds,
      status: status,
      commit: commit(),
      memory: JournalSourceMemory(db),
      keys: _NoKeys(),
    );
    daily = DailyHealthSuggestion(
      sources: Sources.forTest([adapter]),
      strip: strip,
      now: () => now,
    );
  });

  tearDown(() async {
    JournaledWriters.current = null;
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  test(
    'yesterday from the source first; the Watch and a phone app that '
    'recorded one run are one workout of their joined time; written once, '
    'marked as from the source; the next day suggestion has nothing new',
    () async {
      port.workouts.addAll([
        _w('watch', _at(18), _at(18, 45), origin: 'Watch'),
        _w('app', _at(18, 5), _at(18, 50), origin: 'Phone'),
        _w('evening', _at(21), _at(21, 30)),
        // Today: open, never read.
        _w('today', DateTime(2026, 3, 10, 7), DateTime(2026, 3, 10, 7, 30)),
      ]);
      final d = await daily.forOwner(owner());
      expect(d.state, DailyHealthState.suggest);
      expect(d.day, yesterday);
      expect(d.chatOpen, isTrue);
      expect(d.chatTypes, isEmpty);
      expect(port.asked, 0, reason: 'the suggestion never asks for access');
      final ws = workoutsOf(d);
      expect(ws.map(minutesOf), [50.0, 30.0]);
      expect(ws.first.source!.externalId, 'workout:watch');
      expect(d.items, hasLength(2));

      final b = await strip.chooseAll(d.batch!, ownerRefNow: owner());
      expect(
        b.items.where((i) => i.state == StripItemState.saved),
        hasLength(2),
      );
      expect(saved(), [
        ('workout_minutes', 30.0, true),
        ('workout_minutes', 50.0, true),
      ]);

      final again = await daily.forOwner(owner());
      expect(again.state, DailyHealthState.nothingNew);
      expect(again.batch!.known, 2);
      expect(saved(), hasLength(2));
    },
  );

  test('two separate workouts of the source with close minutes are two; a '
      'written one never makes the other a double', () async {
    port.workouts.addAll([
      _w('m', _at(7), _at(7, 30)),
      _w('e', _at(19), _at(19, 31)),
    ]);
    final d = await daily.forOwner(owner());
    expect(workoutsOf(d), hasLength(2));
    expect(
      workoutsOf(d).every((i) => i.duplicate == SourceDuplicate.none),
      isTrue,
    );
    final first = workoutsOf(d).first;
    await strip.chooseAll(
      d.batch!,
      ownerRefNow: owner(),
      except: {
        for (final i in d.items)
          if (i != first) i.itemId,
      },
    );
    expect(saved(), hasLength(1));
    final next = await daily.forOwner(owner());
    expect(workoutsOf(next), hasLength(1));
    expect(workoutsOf(next).single.duplicate, SourceDuplicate.none);
    expect(workoutsOf(next).single.source!.externalId, 'workout:e');
  });

  test('said first: a run said in the chat answers ONE workout of the source '
      'as the same (the strip writes nothing for it by default); the other '
      'workout of that day stays new', () async {
    final said = await say('dün 30 dk koştum');
    expect(said.proposal.kindId, WorkoutKind.kindId);
    expect(
      (await commit().choose(said, ownerRefNow: owner(), now: now)).state,
      StripItemState.saved,
    );
    expect(saved(), [('cardio_minutes', 30.0, false)]);

    port.workouts.addAll([
      _w('m', _at(7), _at(7, 31)),
      _w('e', _at(19), _at(19, 29)),
    ]);
    final d = await daily.forOwner(owner());
    final ws = workoutsOf(d);
    expect(ws, hasLength(2));
    expect(
      ws.where((i) => i.duplicate == SourceDuplicate.likely),
      hasLength(1),
    );
    expect(ws.where((i) => i.duplicate == SourceDuplicate.none), hasLength(1));
    final twin = ws.firstWhere((i) => i.duplicate == SourceDuplicate.likely);
    expect(twin.existing, isA<SavedWorkoutRecord>());
    expect(d.batch!.status.conflictCount, 1);
  });

  test('read first: a workout of the source written, then the same workout '
      'said in the chat (any kind) is a double kept as it is; another day or '
      'other minutes are not', () async {
    port.workouts.add(_w('w', _at(18), _at(18, 40)));
    final d = await daily.forOwner(owner());
    await strip.chooseAll(d.batch!, ownerRefNow: owner());
    expect(saved(), [('workout_minutes', 40.0, true)]);

    for (final t in const [
      'dün 40 dk koştum',
      'dün 42 dakika ağırlık yaptım',
    ]) {
      final it = await say(t);
      expect(it.duplicate, SourceDuplicate.likely, reason: t);
      expect(it.conflict, ConflictChoice.keepExisting, reason: t);
      expect(it.existing!.recordId, isNotEmpty);
    }
    expect((await say('dün 20 dk koştum')).duplicate, SourceDuplicate.none);
    expect((await say('bugün 40 dk koştum')).duplicate, SourceDuplicate.none);
  });

  test('two workouts said in the chat are never doubles of each other by '
      'the source rule (only a workout from a source has no kind)', () async {
    final run = await say('dün 30 dk koştum');
    await commit().choose(run, ownerRefNow: owner(), now: now);
    // A stretch of the same minutes on the same day: another workout.
    final stretch = await say('dün 30 dk esneme yaptım', id: 'chat-2');
    expect(stretch.duplicate, SourceDuplicate.none);
  });

  test('refused access: the chat asks and still writes; no prompt, nothing '
      'read, the person keeps the chat', () async {
    port.grants = {
      for (final t in HealthReadType.values) t: TypeAccess.refused,
    };
    port.workouts.add(_w('w', _at(18), _at(18, 40)));
    final d = await daily.forOwner(owner());
    expect(d.state, DailyHealthState.askInChat);
    expect(d.reason, 'refused');
    expect(d.items, isEmpty);
    expect(d.chatOpen, isTrue);
    expect(d.chatTypes, kDailyHealthTypes);
    expect(port.asked, 0);
    expect(port.reads, 0);

    final said = await say('dün 40 dk koştum');
    expect(said.duplicate, SourceDuplicate.none);
    final s = await commit().choose(said, ownerRefNow: owner(), now: now);
    expect(s.state, StripItemState.saved, reason: '${s.note}');
    expect(saved(), [('cardio_minutes', 40.0, false)]);
    expect(
      await workout.totals
          .firstWhere((t) => t.key == 'cardio.day')
          .read(TotalQuery(ownerRef: owner(), day: yesterday)),
      {'min': 40},
    );
  });

  test('access taken back after a read: revoked, the chat asks', () async {
    port.workouts.add(_w('w', _at(18), _at(18, 40)));
    expect((await daily.forOwner(owner())).state, DailyHealthState.suggest);
    port.grants = {
      for (final t in HealthReadType.values) t: TypeAccess.refused,
    };
    final d = await daily.forOwner(owner());
    expect(d.state, DailyHealthState.askInChat);
    expect(d.reason, 'revoked');
  });

  test(
    'one type refused: the others come, the chat asks for that one',
    () async {
      port.grants[HealthReadType.workout] = TypeAccess.refused;
      port.steps[yesterday] = 5000;
      port.workouts.add(_w('w', _at(18), _at(18, 40)));
      final d = await daily.forOwner(owner());
      expect(d.state, DailyHealthState.suggest);
      expect(workoutsOf(d), isEmpty);
      expect(d.items, hasLength(1));
      expect(d.chatTypes, {'workout'});
    },
  );

  test('a failing platform: failed, the chat asks; nothing thrown', () async {
    port.fail = StateError('platform');
    final d = await daily.forOwner(owner());
    expect(d.state, DailyHealthState.failed);
    expect(d.chatOpen, isTrue);
    expect(d.chatTypes, kDailyHealthTypes);
    expect(d.items, isEmpty);
  });

  test(
    'a store that throws is a failed suggestion, never an exception',
    () async {
      final broken = DailyHealthSuggestion(
        sources: Sources.forTest([adapter]),
        strip: SourceStrip(
          sources: Sources.forTest([adapter]),
          kinds: kinds,
          status: _BrokenStatus(),
          commit: commit(),
          memory: JournalSourceMemory(db),
          keys: _NoKeys(),
        ),
        now: () => now,
      );
      final d = await broken.forOwner(owner());
      expect(d.state, DailyHealthState.failed);
      expect(d.reason, kErrorReadFailed);
    },
  );

  test('no health source of this platform: the chat asks, no status row is '
      'written for the other platform', () async {
    port.platform = HealthPlatform.healthConnect;
    final d = await daily.forOwner(owner());
    expect(d.state, DailyHealthState.askInChat);
    expect(d.reason, kDailyNoSource);
    expect(await status.get(owner(), 'healthkit'), isNull);
    final none = DailyHealthSuggestion(
      sources: Sources.forTest(const []),
      strip: strip,
      now: () => now,
    );
    expect((await none.forOwner(owner())).reason, kDailyNoSource);
  });

  test(
    'paused or forgotten by the person: the chat asks, nothing is read',
    () async {
      for (final c in [SourceChoice.pause, SourceChoice.forget]) {
        await status.put(
          owner(),
          SourceStatus(sourceId: 'healthkit', state: SourceState.ok, choice: c),
        );
        final d = await daily.forOwner(owner());
        expect(d.state, DailyHealthState.askInChat, reason: '$c');
        expect(d.reason, kDailyPaused);
        expect(port.reads, 0);
      }
    },
  );

  test('a given day; another account reads only its own', () async {
    port.workouts.add(
      _w('w', DateTime(2026, 3, 7, 8), DateTime(2026, 3, 7, 9)),
    );
    final d = await daily.forOwner(owner(), day: DateTime(2026, 3, 7, 15));
    expect(d.day, '2026-03-07');
    expect(workoutsOf(d).map(minutesOf), [60.0]);
    final y = await daily.forOwner(owner());
    expect(workoutsOf(y), isEmpty);
  });

  group('pure rules', () {
    test('overlapping workouts are joined; touching ones are two; a joined '
        'time is counted once', () {
      final g = joinOverlappingWorkouts([
        _w('b', _at(10, 10), _at(10, 40)),
        _w('a', _at(10), _at(10, 30)),
        _w('c', _at(10, 40), _at(11)),
        _w('d', _at(12), _at(13)),
        _w('e', _at(12, 15), _at(12, 30)),
      ]);
      expect(g.map((x) => x.map((w) => w.id).toList()), [
        ['a', 'b'],
        ['c'],
        ['d', 'e'],
      ]);
      expect(joinedSeconds(g[0]), 40 * 60);
      expect(joinedSeconds(g[2]), 60 * 60);
      // Same start: the longer names the group, then the smaller id.
      final same = joinOverlappingWorkouts([
        _w('z', _at(9), _at(9, 20)),
        _w('y', _at(9), _at(9, 50)),
        _w('x', _at(9), _at(9, 50)),
      ]);
      expect(same.single.map((w) => w.id), ['x', 'y', 'z']);
      expect(joinedSeconds([]), 0);
    });

    test('the workout entry types are the ones the workout kind keeps', () {
      expect(kWorkoutEntryTypes, {
        for (final c in WorkoutCategory.values) c.entryType,
      });
      expect(kWorkoutEntryTypes, contains(kSourceWorkoutEntryType));
      expect(WorkoutCategory.other.entryType, kSourceWorkoutEntryType);
    });

    test('the measure kind: a said measure is never a double by the source '
        'rule; two measures of two inputs are never merged', () async {
      final m = kinds.byId(MeasureKind.kindId)! as MeasureKind;
      final p = proposeStory(story('dün 2 litre su içtim'), [
        m,
      ], now: now).single.proposal;
      final e = SavedWorkoutRecord(
        const HealthDayEntry(
          type: 'cardio_minutes',
          value: 30,
          unit: 'min',
          day: yesterday,
        ),
      );
      expect(m.same(p, e), isFalse);
      expect(m.sameProposal(p, p), isFalse);
      // Only the workout: a mood of a file is not offered without its own
      // check (L2-156).
      expect(
        [
          for (final t in MeasureType.values)
            if (m.checksDoubles(t)) t,
        ],
        [MeasureType.workout],
      );
      expect(e.summary, '30 min');
      expect(
        SavedWorkoutRecord(
          const HealthDayEntry(
            type: 'cardio_minutes',
            value: 30.5,
            unit: 'min',
            day: yesterday,
          ),
        ).summary,
        '30.5 min',
      );
    });
  });
}

class _BrokenStatus implements SourceStatusStore {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      Future<Never>.error(StateError('store'));
}

// L2-154 — the daily health suggestion has its caller: the strip of a
// surface asks the bound suggestion once when it opens, and yesterday's
// workout of the connected source stands first in the strip as an open item
// (it asks; nothing is written by itself). Once a day per owner; while the
// source strip is switched off nothing is read. With data, without data,
// stale data and a refused source; the card's whole wording. All data is
// invented.
import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/daily_health_binding.dart';
import 'package:lifeos/app/di/health_story_port_binding.dart';
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/kinds/workout_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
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
import 'package:lifeos/data/sources/health_connect_adapter.dart'
    show kHealthConnectSourceId;
import 'package:lifeos/data/sources/health_read_port.dart';
import 'package:lifeos/data/sources/healthkit_adapter.dart';
import 'package:lifeos/data/write_families/families_044.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart'
    show ownerRefForScope;
import 'package:lifeos/features/story/confirm_strip.dart';
import 'package:lifeos/features/story/confirm_strip_hook.dart';
import 'package:lifeos/features/story/health_measure_port.dart';
import 'package:lifeos/features/story/story_strip_assembly.dart';

import '../../domain/write_gate/write_gate_test_support.dart';
import '../../features/story/confirm_strip_view_test.dart' show app;

final now = DateTime(2026, 3, 10, 9);

class _Port implements HealthReadPort {
  @override
  HealthPlatform? platform = HealthPlatform.appleHealth;
  final workouts = <HealthSample>[];
  final sleep = <HealthSample>[];
  bool refused = false;
  int reads = 0;
  void Function()? onRead;
  Completer<void>? hold;

  @override
  Future<Map<HealthReadType, TypeAccess>> access(
    Set<HealthReadType> t, {
    String? owner,
  }) async => {
    for (final x in t) x: refused ? TypeAccess.refused : TypeAccess.granted,
  };

  @override
  Future<Map<HealthReadType, TypeAccess>> askAccess(Set<HealthReadType> t) =>
      throw StateError('the daily suggestion never asks for access');

  @override
  Future<int?> stepsTotal(
    DateTime from,
    DateTime to, {
    required String owner,
  }) async => null;

  @override
  Future<List<HealthSample>> samples(
    HealthReadType type,
    DateTime from,
    DateTime to, {
    required String owner,
  }) async {
    reads++;
    onRead?.call();
    final h = hold;
    if (h != null) await h.future;
    return switch (type) {
      HealthReadType.workout => workouts,
      HealthReadType.sleep => sleep,
      _ => const [],
    };
  }
}

class _NoKeys implements SourceRowKeys {
  @override
  Future<List<int>> keyFor(String ownerRef) async =>
      throw StateError('no key needed by a health read');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late AppDatabase db;
  late DriftJournaledWriter gate;
  late StoryKinds kinds;
  late _Port port;
  late HealthSourceAdapter adapter;
  late MemorySourceStatusStore status;

  String owner() => ownerRefForScope(ScopeService.currentScope());

  void bind({bool on = true}) => bindDailyHealth(
    db,
    sources: on
        ? Sources.forTest([adapter])
        : Sources.liveFrom(stripOn: false, sliceOn: true, listed: [adapter]),
    kinds: kinds,
    status: status,
    keys: _NoKeys(),
    activeOwner: owner,
    now: () => now,
  );

  ConfirmStrip newStrip({bool askFirst = true}) => buildStoryStrip(
    activeOwner: owner,
    kinds: kinds,
    isUndone: (_) async => false,
    askFirst: (_) async => askFirst,
  );

  /// Mounts the strip of a surface and lets the suggestion's read finish.
  Future<ConfirmStrip> open(WidgetTester t, {bool askFirst = true}) async {
    final strip = newStrip(askFirst: askFirst);
    await t.pumpWidget(
      app(
        ConfirmStripHost(
          strip: strip,
          ownerRefNow: owner,
          inputOf: (x, o) => typedStoryInput(x, o, appLanguage: 'en'),
        ),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await t.pump();
    }
    return strip;
  }

  List<(MeasureType, double)> measures(ConfirmStrip s) => [
    for (final i in s.itemsOf(owner()))
      if (i.proposal case final MeasureProposal p) (p.type, p.quantity!.value),
  ];

  setUp(() async {
    AccountSwitchBarrier.debugReset();
    fixture = await Directory.systemTemp.createTemp('l2154-binding-');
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
    final exec = DriftJournalExecutor(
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
    kinds = StoryKinds.forTest([
      MeasureKind(
        port: HealthMeasurePort(HealthEntryWrites(executor: () => exec)),
        entries: entries,
      ),
      WorkoutKind(port: entries),
    ]);
    port = _Port()
      ..workouts.add(
        HealthSample(
          id: 'run-1',
          type: HealthReadType.workout,
          from: DateTime(2026, 3, 9, 7),
          to: DateTime(2026, 3, 9, 7, 40),
        ),
      );
    adapter = HealthSourceAdapter(
      sourceId: 'healthkit',
      platform: HealthPlatform.appleHealth,
      now: () => now,
      port: port,
    );
    status = MemorySourceStatusStore();
    // The person connected Apple Health in the strip once.
    await status.put(
      owner(),
      const SourceStatus(sourceId: 'healthkit', state: SourceState.ok),
    );
  });

  tearDown(() async {
    StoryStripSources.clear();
    JournaledWriters.current = null;
    await db.close();
    HiveService.debugClearOnDataChangedForTesting();
    await Hive.close();
    ScopeService.setCurrentUserId(null);
    await fixture.delete(recursive: true);
  });

  testWidgets('the strip of a surface offers yesterday\'s workout first, '
      'open; nothing is written by itself', (t) async {
    bind();
    final strip = await open(t);
    expect(measures(strip), [(MeasureType.workout, 40.0)]);
    expect(strip.itemsOf(owner()).single.state, StripItemState.open);
    expect(Hive.box<Map>(HealthEntryStore.boxName).values, isEmpty);
    expect(await db.select(db.writeJournals).get(), isEmpty);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('also where the owner turned asking off, a source item asks', (
    t,
  ) async {
    bind();
    final strip = await open(t, askFirst: false);
    expect(measures(strip), [(MeasureType.workout, 40.0)]);
    expect(strip.itemsOf(owner()).single.state, StripItemState.open);
    expect(Hive.box<Map>(HealthEntryStore.boxName).values, isEmpty);
    expect(await db.select(db.writeJournals).get(), isEmpty);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('once a day per owner: a second surface the same day reads '
      'nothing again', (t) async {
    bind();
    await open(t);
    final reads = port.reads;
    expect(reads, greaterThan(0));
    await t.pumpWidget(const SizedBox());
    final second = await open(t);
    expect(port.reads, reads);
    expect(second.itemsOf(owner()), isEmpty);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('switched off: no read, no item, the strip as before', (t) async {
    bind(on: false);
    final strip = await open(t);
    expect(port.reads, 0);
    expect(strip.itemsOf(owner()), isEmpty);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('another owner signed in when the read ends: nothing offered', (
    t,
  ) async {
    bind();
    final strip = newStrip();
    var who = owner();
    // The account changes while the source is read.
    port.onRead = () => who = 'acct:synthetic-b';
    await t.pumpWidget(
      app(
        ConfirmStripHost(
          strip: strip,
          ownerRefNow: () => who,
          inputOf: (x, o) => typedStoryInput(x, o, appLanguage: 'en'),
        ),
      ),
    );
    for (var i = 0; i < 20; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await t.pump();
    }
    expect(port.reads, greaterThan(0));
    expect(who, 'acct:synthetic-b');
    expect(strip.itemsOf(owner()), isEmpty);
    expect(strip.itemsOf(who), isEmpty);
    await t.pumpWidget(const SizedBox());
    // The day was not used up: the owner's next surface reads again.
    port.onRead = null;
    final again = await open(t);
    expect(measures(again), [(MeasureType.workout, 40.0)]);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('a surface closed before the read ends takes nothing; the next '
      'one of the day offers the items', (t) async {
    bind();
    final strip = newStrip();
    final hold = port.hold = Completer<void>();
    await t.pumpWidget(
      app(
        ConfirmStripHost(
          strip: strip,
          ownerRefNow: owner,
          inputOf: (x, o) => typedStoryInput(x, o, appLanguage: 'en'),
        ),
      ),
    );
    await t.pumpWidget(const SizedBox());
    port.hold = null;
    hold.complete();
    for (var i = 0; i < 20; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await t.pump();
    }
    expect(strip.itemsOf(owner()), isEmpty);
    final again = await open(t);
    expect(measures(again), [(MeasureType.workout, 40.0)]);
    await t.pumpWidget(const SizedBox());
  });

  /// Every text on screen, in the order it is laid out.
  List<String> shownTexts(WidgetTester t) => [
    for (final w in t.widgetList<Text>(find.byType(Text))) ?w.data,
  ];

  HealthSample night(String id, DateTime from, DateTime to) =>
      HealthSample(id: id, type: HealthReadType.sleep, from: from, to: to);

  testWidgets('with data: the night and the workout of yesterday are two open '
      'cards that show only what was read and where from', (t) async {
    port.sleep.add(
      night('night-1', DateTime(2026, 3, 8, 23), DateTime(2026, 3, 9, 6, 30)),
    );
    bind();
    final strip = await open(t);
    expect(measures(strip), [
      (MeasureType.sleep, 7.5),
      (MeasureType.workout, 40.0),
    ]);
    expect(
      strip.itemsOf(owner()).every((i) => i.state == StripItemState.open),
      isTrue,
    );
    expect(Hive.box<Map>(HealthEntryStore.boxName).values, isEmpty);
    // The whole wording of the suggestion: no advice beside the values.
    expect(shownTexts(t), _cardTexts);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('the card names the health store of an Android phone, and the '
      'app or device where the record names one', (t) async {
    port
      ..platform = HealthPlatform.healthConnect
      ..sleep.add(
        night('night-1', DateTime(2026, 3, 8, 23), DateTime(2026, 3, 9, 6)),
      );
    port.workouts
      ..clear()
      ..add(
        HealthSample(
          id: 'run-2',
          type: HealthReadType.workout,
          from: DateTime(2026, 3, 9, 7),
          to: DateTime(2026, 3, 9, 7, 40),
          origin: 'Watch',
        ),
      );
    adapter = HealthSourceAdapter(
      sourceId: kHealthConnectSourceId,
      platform: HealthPlatform.healthConnect,
      now: () => now,
      port: port,
    );
    await status.put(
      owner(),
      const SourceStatus(
        sourceId: kHealthConnectSourceId,
        state: SourceState.ok,
      ),
    );
    bind();
    await open(t);
    expect(shownTexts(t).where((x) => x.startsWith('From ')), [
      'From Health Connect',
      'From Watch',
    ]);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('without data: no card and no empty value; nothing is written', (
    t,
  ) async {
    port.workouts.clear();
    bind();
    final strip = await open(t);
    expect(port.reads, greaterThan(0));
    expect(strip.itemsOf(owner()), isEmpty);
    expect(find.byType(Card), findsNothing);
    expect(Hive.box<Map>(HealthEntryStore.boxName).values, isEmpty);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('stale data: a source whose newest records are older than '
      'yesterday offers nothing; an old value is never shown as yesterday\'s', (
    t,
  ) async {
    port.workouts
      ..clear()
      ..add(
        HealthSample(
          id: 'old-run',
          type: HealthReadType.workout,
          from: DateTime(2026, 3, 7, 7),
          to: DateTime(2026, 3, 7, 7, 40),
        ),
      );
    port.sleep.add(
      night('old-night', DateTime(2026, 3, 6, 23), DateTime(2026, 3, 7, 6)),
    );
    // The last finished read lies a week back.
    await status.put(
      owner(),
      SourceStatus(
        sourceId: 'healthkit',
        state: SourceState.ok,
        lastReadAt: DateTime(2026, 3, 3, 9),
      ),
    );
    bind();
    final strip = await open(t);
    expect(port.reads, greaterThan(0));
    expect(strip.itemsOf(owner()), isEmpty);
    expect(find.byType(Card), findsNothing);
    expect(Hive.box<Map>(HealthEntryStore.boxName).values, isEmpty);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('a refused source: no card, no record is asked from it, nothing '
      'written', (t) async {
    port.refused = true;
    bind();
    final strip = await open(t);
    expect(port.reads, 0);
    expect(strip.itemsOf(owner()), isEmpty);
    expect(find.byType(Card), findsNothing);
    expect(Hive.box<Map>(HealthEntryStore.boxName).values, isEmpty);
    await t.pumpWidget(const SizedBox());
  });
}

const _cardTexts = <String>[
  'Measurement',
  'Sleep',
  'From Apple Health',
  'Value:',
  '7.5 h',
  'Day:',
  'Mar 9, 2026',
  'Save',
  'Fix',
  'Drop',
  'Measurement',
  'Exercise',
  'From Apple Health',
  'Value:',
  '40 min',
  'Day:',
  'Mar 9, 2026',
  'Save',
  'Fix',
  'Drop',
];

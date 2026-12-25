// L2-152, L2-154 — a person reaches the connect screen of the phone's
// health source, connects and sees the first result, through the REAL start
// of the write gate (StoryBindingHarness: red without the call line in
// write_gate_runtime.dart) and the real binding. The strip's switch is
// passed in (it stays off in the app): off, the health card keeps its old
// way; on, its Connect opens the strip's screen, the platform's sheet is
// asked once, the counts are shown, a save writes only after yes and one
// undo takes the records back. Another account writes nothing, a retry
// writes nothing twice, a refused source saves nothing and the chat stays
// open. The platform package cannot run in a test: a fake port stands in
// for it after the start bound the real one. All data is invented.
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/health_read_port_binding.dart';
import 'package:lifeos/app/di/health_source_connect_binding.dart';
import 'package:lifeos/application/sources/daily_health_suggestion.dart';
import 'package:lifeos/application/sources/health_source_connect.dart';
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/sources/health_read_port.dart';
import 'package:lifeos/data/sources/healthkit_adapter.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/domain/sources/source_adapter.dart'
    show SourceCancelFlag;
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart'
    show ownerRefForScope;
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/widgets/health_connect_card.dart';
import 'package:lifeos/features/sources/health_source_connect_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import 'package:lifeos/data/sources/health_connect_adapter.dart';

import 'story_binding_harness.dart';

class _Port implements HealthReadPort {
  @override
  HealthPlatform? platform = HealthPlatform.appleHealth;
  TypeAccess grant = TypeAccess.granted;
  final samplesOf = <HealthReadType, List<HealthSample>>{};
  int asked = 0;

  /// Types this store cannot give.
  Set<HealthReadType> unavailable = {};

  /// The types of the last ask, and every type read.
  Set<HealthReadType> askedTypes = {};
  final readTypes = <HealthReadType>{};

  /// When set, a read waits for it (a slow platform).
  Completer<void>? hold;

  /// When set, the system sheet stays open until it completes.
  Completer<void>? holdAsk;

  @override
  Future<Map<HealthReadType, TypeAccess>> access(
    Set<HealthReadType> t, {
    String? owner,
  }) async => {
    for (final x in t)
      x: unavailable.contains(x) ? TypeAccess.unavailable : grant,
  };

  @override
  Future<Map<HealthReadType, TypeAccess>> askAccess(
    Set<HealthReadType> t,
  ) async {
    asked++;
    askedTypes = t;
    await holdAsk?.future;
    return access(t);
  }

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
    readTypes.add(type);
    await hold?.future;
    return [
      for (final s in samplesOf[type] ?? const <HealthSample>[])
        if (!s.from.isBefore(from) && s.from.isBefore(to)) s,
    ];
  }
}

class _NoKeys implements SourceRowKeys {
  @override
  Future<List<int>> keyFor(String ownerRef) async =>
      throw StateError('no key needed by a health read');
}

class _Consents extends ConsentSnapshotNotifier {
  @override
  ConsentSnapshot build() => ConsentSnapshot(const []);
}

final _en = lookupAppLocalizations(const Locale('en'));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late _Port port;
  late String owner;

  String active() => ownerRefForScope(ScopeService.currentScope());

  setUp(() async {
    await h.setUp();
    owner = active();
    HealthReadPorts.current = null;
    port = _Port()
      ..samplesOf[HealthReadType.workout] = [
        HealthSample(
          id: 'run-1',
          type: HealthReadType.workout,
          from: DateTime(2026, 12, 23, 7),
          to: DateTime(2026, 12, 23, 7, 40),
        ),
      ]
      ..samplesOf[HealthReadType.sleep] = [
        HealthSample(
          id: 'night-1',
          type: HealthReadType.sleep,
          from: DateTime(2026, 12, 22, 23),
          to: DateTime(2026, 12, 23, 6, 30),
        ),
      ];
  });

  tearDown(() async {
    HealthReadPorts.current = null;
    await h.tearDown();
  });

  /// The start's two calls with the switch passed in: the read port behind
  /// the switch (the platform's package), then the fake that stands in for
  /// the platform; the connect way over the health adapter with its release
  /// on (the release switches stay off in the app).
  HealthSourceConnect switchOn({String Function()? who}) {
    final c = ProviderContainer(
      overrides: [
        consentSnapshotProvider.overrideWith(_Consents.new),
        consentAccountIdProvider.overrideWithValue('user-a'),
      ],
    );
    addTearDown(c.dispose);
    startHealthReadPort(c.read, on: true, platform: HealthPlatform.appleHealth);
    expect(HealthReadPorts.current, isA<PackageHealthReadPort>());
    HealthReadPorts.current = port;
    bindHealthSourceConnect(
      h.db,
      sources: Sources.forTest([
        HealthSourceAdapter(
          sourceId: 'healthkit',
          platform: HealthPlatform.appleHealth,
          release: KindRelease.on,
          now: () => h.now,
        ),
      ]),
      kinds: StoryKinds.forTest([MeasureKind()]),
      keys: _NoKeys(),
      activeOwner: who,
      clock: () => h.now,
    );
    return HealthSourceConnects.current!;
  }

  /// Until the port is really reading (waiting on [_Port.hold]).
  Future<void> reading() async {
    for (var i = 0; i < 2000 && port.readTypes.isEmpty; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    expect(port.readTypes, isNotEmpty, reason: 'the read never began');
  }

  Map<String, Object?> rowOf(SourceStatus? s) => sourceStatusToJson(s!);

  Future<int> journalRows() async =>
      (await h.db.select(h.db.writeJournals).get()).length;

  Widget card({bool? strip}) => ProviderScope(
    overrides: [
      healthPlatformServiceProvider.overrideWithValue(
        HealthPlatformServiceStub(),
      ),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: strip == null
            ? const HealthConnectCard()
            : HealthConnectCard(sourceStrip: strip),
      ),
    ),
  );

  test('the real start binds the connect way; with the switch off it offers '
      'no source', () {
    final bound = HealthSourceConnects.current;
    expect(bound, isNotNull);
    expect(bound!.offered, isNull);
    // The start leaves the read port unbound while the switch is off.
    expect(HealthReadPorts.current, isNull);
  });

  test('switch on with both health adapters: the one of this phone\'s store '
      'is offered (Health Connect on Android, never Apple Health)', () {
    HealthReadPorts.current = port..platform = HealthPlatform.healthConnect;
    bindHealthSourceConnect(
      h.db,
      sources: Sources.forTest([
        HealthSourceAdapter(
          sourceId: 'healthkit',
          platform: HealthPlatform.appleHealth,
          release: KindRelease.on,
          now: () => h.now,
        ),
        healthConnectAdapter(release: KindRelease.on, now: () => h.now),
      ]),
      kinds: StoryKinds.forTest([MeasureKind()]),
      keys: _NoKeys(),
      clock: () => h.now,
    );
    expect(HealthSourceConnects.current!.offered, kHealthConnectSourceId);
    port.platform = HealthPlatform.appleHealth;
    expect(HealthSourceConnects.current!.offered, 'healthkit');
  });

  testWidgets('switch off: the card keeps its old way, no connect screen', (
    t,
  ) async {
    await t.pumpWidget(card());
    await t.pump(const Duration(milliseconds: 50));
    await t.tap(find.widgetWithText(FilledButton, _en.healthConnectCta));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(HealthSourceConnectScreen), findsNothing);
  });

  testWidgets('switch on: the card\'s Connect opens the strip\'s connect '
      'screen with the bound way; nothing is asked before the tap', (t) async {
    final way = switchOn();
    await t.pumpWidget(card(strip: true));
    await t.pump(const Duration(milliseconds: 50));
    await t.tap(find.widgetWithText(FilledButton, _en.healthConnectCta));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 50));
    }
    final screen = t.widget<HealthSourceConnectScreen>(
      find.byType(HealthSourceConnectScreen),
    );
    expect(identical(screen.connector, way), isTrue);
    expect(screen.sourceId, 'healthkit');
    expect(port.asked, 0);
  });

  test(
    'switch on: connect asks the sheet once, the first result has its '
    'counts and writes no record; yes saves; one undo takes it back',
    () async {
      final way = switchOn();
      final base = await journalRows();
      final r = await way.connect('healthkit');
      expect(port.asked, 1);
      expect(r.failed, isFalse);
      expect(r.toAdd, 2);
      expect(r.alreadyThere, 0);
      expect(await journalRows(), base);
      // The read leaves the status row: the source is connected now, and the
      // daily suggestion reads it.
      final st = await const PersonalMetaSourceStatusStore().get(
        owner,
        'healthkit',
      );
      expect(st!.state, SourceState.ok);
      final s = await way.save(r);
      expect(s.saved, 2);
      expect(s.otherOwner, isFalse);
      expect(await journalRows(), greaterThan(base));
      expect(await way.undo(s), 2);
    },
  );

  test('switch on, access refused: nothing to save; the daily suggestion '
      'asks in the chat, the chat stays open', () async {
    final way = switchOn();
    port.grant = TypeAccess.refused;
    final r = await way.connect('healthkit');
    expect(r.refused, isTrue);
    expect(r.toAdd, 0);
    final daily = await DailyHealthSuggestion(
      sources: way.sources,
      strip: way.strip,
      now: () => h.now,
    ).forOwner(owner);
    expect(daily.state, DailyHealthState.askInChat);
    expect(daily.chatOpen, isTrue);
  });

  test(
    'a retry writes nothing twice; another account writes nothing',
    () async {
      var who = owner;
      final way = switchOn(who: () => who);
      final r = await way.connect('healthkit');
      expect(r.toAdd, 2);
      final base = await journalRows();
      final s = await way.save(r);
      expect(s.saved, 2);
      final rows = await journalRows();
      expect(rows, greaterThan(base));
      final again = await way.save(r);
      expect(again.saved, 0);
      expect(await journalRows(), rows);
      // The same days read again: all known.
      final next = await way.connect('healthkit');
      expect(next.toAdd, 0);
      expect(next.alreadyThere, 2);

      // Another account between the read and the save: nothing written.
      port.samplesOf[HealthReadType.workout]!.add(
        HealthSample(
          id: 'run-2',
          type: HealthReadType.workout,
          from: DateTime(2026, 12, 22, 18),
          to: DateTime(2026, 12, 22, 18, 30),
        ),
      );
      final fresh = await way.connect('healthkit');
      expect(fresh.toAdd, 1);
      who = 'acct:user-b';
      final other = await way.save(fresh);
      expect(other.saved, 0);
      expect(other.otherOwner, isTrue);
      expect(await journalRows(), rows);
    },
  );

  test('types and period: the preset is sleep and workouts of the last 7 '
      'days; a type this store cannot give is not offered; only the chosen '
      'types are asked and read, only the chosen period; the choice is kept '
      'for the owner', () async {
    port
      ..unavailable = {HealthReadType.steps}
      ..samplesOf[HealthReadType.sleep]!.add(
        HealthSample(
          id: 'night-old',
          type: HealthReadType.sleep,
          from: DateTime(2026, 12, 10, 23),
          to: DateTime(2026, 12, 11, 6),
        ),
      );
    final way = switchOn();
    final preset = await way.choice('healthkit');
    expect(preset.offered, ['sleep', 'workout']);
    expect(preset.types, {'sleep', 'workout'});
    expect(preset.days, 7);

    final r = await way.connect('healthkit', types: {'sleep'}, days: 30);
    expect(port.askedTypes, {HealthReadType.sleep});
    expect(port.readTypes, {HealthReadType.sleep});
    // Both nights of the 30 days, no workout.
    expect(r.toAdd, 2);
    final kept = await way.choice('healthkit');
    expect(kept.types, {'sleep'});
    expect(kept.days, 30);

    // Another owner has its own choice: the preset.
    final other = switchOn(who: () => 'acct:other');
    expect((await other.choice('healthkit')).types, {'sleep', 'workout'});
  });

  test('pause: nothing is asked or read until the person goes on; read now '
      'goes on', () async {
    final way = switchOn();
    await way.connect('healthkit');
    final asked = port.asked;
    port.readTypes.clear();
    await way.choose('healthkit', SourceChoice.pause);
    final r = await way.connect('healthkit');
    expect(r.paused, isTrue);
    expect(r.toAdd, 0);
    expect(port.asked, asked);
    expect(port.readTypes, isEmpty);
    expect((await way.status('healthkit'))!.choice, SourceChoice.pause);

    await way.choose('healthkit', SourceChoice.readNow);
    final again = await way.connect('healthkit');
    expect(again.paused, isFalse);
    expect(port.readTypes, isNotEmpty);
  });

  test('forget: the connection, its marks and the choice go; saved records '
      'stay', () async {
    final way = switchOn();
    final r = await way.connect('healthkit', types: {'sleep'}, days: 30);
    await way.save(r);
    final rows = await journalRows();
    await way.choose('healthkit', SourceChoice.forget);
    expect(await way.status('healthkit'), isNull);
    expect((await way.choice('healthkit')).days, 7);
    expect(await journalRows(), rows);
    // Read again: what was saved is known, nothing new.
    final again = await way.connect('healthkit', types: {'sleep'}, days: 30);
    expect(again.toAdd, 0);
  });

  test('cancel: a late answer of the port changes nothing, nothing of it can '
      'be saved, the next read starts clean', () async {
    final way = switchOn();
    await way.connect('healthkit');
    final stored = rowOf(await way.status('healthkit'));
    final base = await journalRows();
    port
      ..readTypes.clear()
      ..hold = Completer<void>();
    final flag = SourceCancelFlag();
    final running = way.connect('healthkit', cancel: flag);
    await reading();
    flag.cancelled = true;
    port.hold!.complete();
    final r = await running;
    expect(r.cancelled, isTrue);
    expect(r.toAdd, 0);
    // The stored row is the one before the cancelled read.
    expect(rowOf(await way.status('healthkit')), stored);
    await way.save(r);
    expect(await journalRows(), base);

    port.hold = null;
    final next = await way.connect('healthkit');
    expect(next.cancelled, isFalse);
    expect(next.toAdd, 2);
  });

  test(
    'another account while the read runs: nothing of it is offered',
    () async {
      var who = owner;
      final way = switchOn(who: () => who);
      await way.connect('healthkit', types: {'sleep'});
      final stored = rowOf(await way.status('healthkit'));
      // One more record: a read that wrote would change the counts.
      port
        ..samplesOf[HealthReadType.sleep]!.add(
          HealthSample(
            id: 'night-2',
            type: HealthReadType.sleep,
            from: DateTime(2026, 12, 21, 23),
            to: DateTime(2026, 12, 22, 6),
          ),
        )
        ..readTypes.clear()
        ..hold = Completer<void>();
      final running = way.connect('healthkit');
      await reading();
      who = 'acct:other';
      port.hold!.complete();
      final r = await running;
      expect(r.cancelled, isTrue);
      expect(r.toAdd, 0);
      // The first account's row is not touched by the read.
      who = owner;
      expect(rowOf(await way.status('healthkit')), stored);
    },
  );

  test('a forget given while a read runs stays: neither the late answer of '
      'a cancelled read nor a read that ends makes the row again', () async {
    final way = switchOn();
    await way.connect('healthkit');
    expect(await way.status('healthkit'), isNotNull);

    // Cancelled, then forgotten, then the port answers.
    port
      ..readTypes.clear()
      ..hold = Completer<void>();
    final flag = SourceCancelFlag();
    final cancelled = way.connect('healthkit', cancel: flag);
    await reading();
    flag.cancelled = true;
    await way.choose('healthkit', SourceChoice.forget);
    port.hold!.complete();
    expect((await cancelled).cancelled, isTrue);
    expect(await way.status('healthkit'), isNull);

    // A read that is not cancelled (as the daily one) ends after a forget.
    await way.connect('healthkit');
    port
      ..readTypes.clear()
      ..hold = Completer<void>();
    final running = way.connect('healthkit');
    await reading();
    await way.choose('healthkit', SourceChoice.forget);
    port.hold!.complete();
    await running;
    expect(await way.status('healthkit'), isNull);
  });

  test('the late answer of a cancelled read does not cover the read that '
      'came after it', () async {
    final way = switchOn();
    await way.connect('healthkit');
    port
      ..readTypes.clear()
      ..hold = Completer<void>();
    final late = port.hold!;
    final flag = SourceCancelFlag();
    final first = way.connect('healthkit', cancel: flag);
    await reading();
    flag.cancelled = true;

    port.hold = null;
    final next = await way.connect('healthkit');
    expect(next.cancelled, isFalse);
    final after = rowOf(await way.status('healthkit'));
    expect(after['state'], isNot(SourceState.cancelled.name));

    late.complete();
    expect((await first).cancelled, isTrue);
    expect(rowOf(await way.status('healthkit')), after);
  });

  test(
    'a cancel while the system sheet is open: the store is not read',
    () async {
      final way = switchOn();
      port.holdAsk = Completer<void>();
      final flag = SourceCancelFlag();
      final running = way.connect('healthkit', cancel: flag);
      for (var i = 0; i < 2000 && port.asked == 0; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
      expect(port.asked, 1);
      flag.cancelled = true;
      port.holdAsk!.complete();
      final r = await running;
      expect(r.cancelled, isTrue);
      expect(port.readTypes, isEmpty);

      // Another account while the sheet is open: nothing is read for the
      // first one.
      var who = owner;
      final other = switchOn(who: () => who);
      port
        ..asked = 0
        ..holdAsk = Completer<void>();
      final switching = other.connect('healthkit');
      for (var i = 0; i < 2000 && port.asked == 0; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
      who = 'acct:other';
      port.holdAsk!.complete();
      expect((await switching).cancelled, isTrue);
      expect(port.readTypes, isEmpty);
    },
  );

  test('the daily read: only the types the person chose; a first connect '
      'that was cancelled connects nothing', () async {
    final way = switchOn();
    DailyHealthSuggestion daily() => DailyHealthSuggestion(
      sources: way.sources,
      strip: way.strip,
      now: () => h.now,
    );

    // A first connect cancelled while the sheet was open: no daily read.
    port.holdAsk = Completer<void>();
    final flag = SourceCancelFlag();
    final first = way.connect('healthkit', cancel: flag);
    for (var i = 0; i < 2000 && port.asked == 0; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 1));
    }
    flag.cancelled = true;
    port.holdAsk!.complete();
    expect((await first).cancelled, isTrue);
    port.holdAsk = null;
    final none = await daily().forOwner(owner);
    expect(none.reason, kDailyNotConnected);
    expect(port.readTypes, isEmpty);

    // Only workouts chosen: the daily read never reads sleep.
    await way.connect('healthkit', types: {'workout'}, days: 7);
    port.readTypes.clear();
    await daily().forOwner(owner);
    expect(port.readTypes, {HealthReadType.workout});
  });
}

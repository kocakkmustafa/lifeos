// L2-153 — Health Connect through the strip, against a fake of the health
// port: partial permission, a type taken back between two reads is revoked
// (and stays so until it is allowed again), the earlier records stay, a day
// without data is no 0, a sleep session without stages counts and one with
// stages never twice, only manifest permissions are asked, off.
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';
import 'package:lifeos/application/sources/adapters/adapters_153.dart';
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/sources/health_connect_adapter.dart';
import 'package:lifeos/data/sources/health_read_port.dart';
import 'package:lifeos/data/sources/healthkit_adapter.dart';
import 'package:lifeos/data/sources/journal_source_memory.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

final _now = DateTime(2026, 12, 20, 9);

class _Port implements HealthReadPort {
  @override
  HealthPlatform? platform = HealthPlatform.healthConnect;
  Map<HealthReadType, TypeAccess> grants = {
    for (final t in HealthReadType.values) t: TypeAccess.granted,
  };
  final steps = <String, int>{};
  final sleep = <HealthSample>[];
  final stepDays = <String>[];

  @override
  Future<Map<HealthReadType, TypeAccess>> access(
    Set<HealthReadType> t, {
    String? owner,
  }) async => {for (final x in t) x: grants[x]!};

  @override
  Future<Map<HealthReadType, TypeAccess>> askAccess(Set<HealthReadType> t) =>
      access(t);

  @override
  Future<int?> stepsTotal(
    DateTime from,
    DateTime to, {
    required String owner,
  }) async {
    final d = from.toIso8601String().substring(0, 10);
    stepDays.add(d);
    return steps[d];
  }

  @override
  Future<List<HealthSample>> samples(
    HealthReadType type,
    DateTime from,
    DateTime to, {
    required String owner,
  }) async => [
    if (type == HealthReadType.sleep)
      for (final s in sleep)
        if (!s.from.isBefore(from) && s.from.isBefore(to)) s,
  ];
}

class _Entries implements TxFamily, MeasureEntryPort {
  final rows = <String, Map<String, Object?>>{};
  @override
  String get kind => 'health_entry';
  @override
  Future<Map<String, Object?>?> read(String recordId) async => rows[recordId];
  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    if (state == null) {
      rows.remove(recordId);
    } else {
      rows[recordId] = state;
    }
  }

  @override
  Future<WriteResult> writeEntry(
    KindWriteContext c, {
    required MeasureType type,
    required Quantity value,
    required String day,
  }) => c.gate.run(
    TxWrite(
      kind: 'health_entry',
      op: c.op,
      recordId: c.recordId,
      ownerRef: c.ownerRef,
      source: c.source,
      occurredAt: c.occurredAt.millisecondsSinceEpoch,
      idempotencyKey: c.key,
    ),
    () async => rows[c.recordId] = {
      'owner': c.ownerRef,
      'type': type.name,
      'value': value.value,
      'day': day,
    },
  );

  @override
  Future<Map<String, num>> total(String o, String d, MeasureType t) async =>
      const {};
}

HealthSample _sleep(
  String id,
  DateTime from,
  DateTime to, {
  bool session = false,
  bool asleep = true,
}) => HealthSample(
  id: id,
  type: HealthReadType.sleep,
  from: from,
  to: to,
  session: session,
  asleep: asleep,
);

class _NoKeys implements SourceRowKeys {
  @override
  Future<List<int>> keyFor(String ownerRef) async =>
      throw StateError('no key needed by a health read');
}

void main() {
  late AppDatabase db;
  late _Port port;
  late _Entries entries;
  late SourceStrip strip;
  late MemorySourceStatusStore store;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    port = _Port();
    entries = _Entries();
    store = MemorySourceStatusStore();
    final adapter = healthConnectAdapter(now: () => _now, port: port);
    final gate = DriftJournaledWriter(db, families: {entries.kind: entries});
    final kinds = StoryKinds.forTest([MeasureKind(port: entries)]);
    strip = SourceStrip(
      sources: Sources.forTest([adapter]),
      kinds: kinds,
      status: store,
      commit: StoryCommit(
        kinds: kinds,
        gate: () => gate,
        activeOwner: () => 'acct:a',
        isUndone: (j) async => false,
      ),
      memory: JournalSourceMemory(db),
      keys: _NoKeys(),
    );
  });
  tearDown(() => db.close());

  Future<SourceBatch> read({String owner = 'acct:a'}) => strip.read(
    kHealthConnectSourceId,
    SourceReadRequest(
      ownerRef: owner,
      types: const {'steps', 'sleep', 'workout'},
      from: DateTime(2026, 12, 17),
      to: DateTime(2026, 12, 21),
    ),
    SourceCancelFlag(),
  );

  void sample() {
    port.steps.addAll({'2026-12-17': 4200, '2026-12-18': 0});
    port.sleep.add(
      _sleep('n', DateTime(2026, 12, 17, 23), DateTime(2026, 12, 18, 6)),
    );
  }

  Set<String> ids(SourceBatch b) => {for (final i in b.items) i.itemId};

  test('partial permission: allowed types come, a refused or unasked type '
      'gives no record; a day without data and a 0 are no record', () async {
    sample();
    port.grants
      ..[HealthReadType.sleep] = TypeAccess.refused
      ..[HealthReadType.workout] = TypeAccess.notAsked;
    final b = await read();
    expect(ids(b), {'src:health_connect:steps:2026-12-17'});
    expect(b.status.state, SourceState.partial);
    expect(b.status.access, {
      'steps': TypeAccess.granted,
      'sleep': TypeAccess.refused,
      'workout': TypeAccess.notAsked,
    });
    expect(port.stepDays, ['2026-12-17', '2026-12-18', '2026-12-19']);
    expect(b.status.newCount, 1, reason: 'the 18th (0) and 19th (none): none');
  });

  test('a type taken back between two reads is revoked, stays revoked, its '
      'written records stay; allowed again it is read again', () async {
    sample();
    final first = await read();
    expect(first.status.state, SourceState.ok);
    await strip.chooseAll(first, ownerRefNow: 'acct:a');
    expect(entries.rows, hasLength(2));

    port.grants[HealthReadType.sleep] = TypeAccess.refused;
    final second = await read();
    expect(second.status.state, SourceState.revoked);
    expect(second.status.access['sleep'], TypeAccess.revoked);
    expect(second.items, isEmpty);
    expect(entries.rows, hasLength(2), reason: 'written records stay');

    final third = await read();
    expect(third.status.access['sleep'], TypeAccess.revoked);

    // Another owner never had it: refused, not revoked.
    final other = await read(owner: 'acct:b');
    expect(other.status.access['sleep'], TypeAccess.refused);
    expect(other.status.state, SourceState.partial);

    port.grants[HealthReadType.sleep] = TypeAccess.granted;
    final back = await read();
    expect(back.status.state, SourceState.ok);
    expect(back.status.knownCount, 2, reason: 'nothing written twice');
  });

  test('withRevoked: refused after granted or revoked is revoked; refused '
      'never granted stays refused; a read without refusal is kept', () {
    SourceRead r(Map<String, TypeAccess> a) => SourceRead(
      sourceId: 'health_connect',
      readAt: _now,
      records: const [],
      access: a,
    );
    SourceStatus before(TypeAccess a) => SourceStatus(
      sourceId: 'health_connect',
      state: SourceState.ok,
      access: {'sleep': a},
    );
    final refused = r(const {
      'sleep': TypeAccess.refused,
      'steps': TypeAccess.granted,
    });
    expect(withRevoked(refused, null).access['sleep'], TypeAccess.refused);
    expect(
      withRevoked(refused, before(TypeAccess.refused)).access['sleep'],
      TypeAccess.refused,
    );
    expect(withRevoked(refused, before(TypeAccess.granted)).access, {
      'sleep': TypeAccess.revoked,
      'steps': TypeAccess.granted,
    });
    expect(
      withRevoked(refused, before(TypeAccess.revoked)).access['sleep'],
      TypeAccess.revoked,
    );
    final fine = r(const {'sleep': TypeAccess.granted});
    expect(
      identical(withRevoked(fine, before(TypeAccess.granted)), fine),
      isTrue,
    );
  });

  test('sleep: a session without stages counts whole; a session with its '
      'own stages counts by its asleep stages, never twice; another app\'s '
      'session beside a device\'s stages is joined; a session with only '
      'awake stages is no sleep', () async {
    port.sleep.addAll([
      // Night to the 17th: a session only (a sleep app without stages).
      _sleep(
        's1',
        DateTime(2026, 12, 16, 23),
        DateTime(2026, 12, 17, 6),
        session: true,
      ),
      // Night to the 18th: a session of 8 h with 6 h of its own asleep
      // stages (they carry its id) and one awake stage.
      _sleep(
        's2',
        DateTime(2026, 12, 17, 22),
        DateTime(2026, 12, 18, 6),
        session: true,
      ),
      _sleep('s2', DateTime(2026, 12, 17, 23), DateTime(2026, 12, 18, 2)),
      _sleep(
        's2',
        DateTime(2026, 12, 18, 2),
        DateTime(2026, 12, 18, 2, 30),
        asleep: false,
      ),
      _sleep(
        's2',
        DateTime(2026, 12, 18, 2, 30),
        DateTime(2026, 12, 18, 5, 30),
      ),
      // Night to the 19th: the phone app's session 22:00-07:00 without
      // stages, a device's own session with stages only 05:00-07:00.
      _sleep(
        'phone',
        DateTime(2026, 12, 18, 22),
        DateTime(2026, 12, 19, 7),
        session: true,
      ),
      _sleep(
        'ring',
        DateTime(2026, 12, 19, 5),
        DateTime(2026, 12, 19, 7),
        session: true,
      ),
      _sleep('ring', DateTime(2026, 12, 19, 5), DateTime(2026, 12, 19, 7)),
      // Night to the 20th would be today: left out. One more night of a
      // session with only awake stages is no sleep at all.
      _sleep(
        'awake',
        DateTime(2026, 12, 16, 13),
        DateTime(2026, 12, 16, 15),
        session: true,
      ),
      _sleep(
        'awake',
        DateTime(2026, 12, 16, 13),
        DateTime(2026, 12, 16, 15),
        asleep: false,
      ),
    ]);
    port.grants
      ..[HealthReadType.steps] = TypeAccess.refused
      ..[HealthReadType.workout] = TypeAccess.refused;
    final b = await read();
    final v = {
      for (final i in b.items)
        i.itemId: (i.proposal.toJson()['value']! as Map)['value'],
    };
    expect(v, {
      'src:health_connect:sleep:2026-12-17': 7.0,
      'src:health_connect:sleep:2026-12-18': 6.0,
      'src:health_connect:sleep:2026-12-19': 9.0,
    });
  });

  test('only types the manifest already asks for: no new permission', () {
    final manifest = File(
      'android/app/src/main/AndroidManifest.xml',
    ).readAsStringSync();
    const permissionOf = {
      HealthDataType.STEPS: 'READ_STEPS',
      HealthDataType.SLEEP_ASLEEP: 'READ_SLEEP',
      HealthDataType.SLEEP_LIGHT: 'READ_SLEEP',
      HealthDataType.SLEEP_DEEP: 'READ_SLEEP',
      HealthDataType.SLEEP_REM: 'READ_SLEEP',
      HealthDataType.SLEEP_SESSION: 'READ_SLEEP',
      HealthDataType.SLEEP_AWAKE: 'READ_SLEEP',
      HealthDataType.SLEEP_AWAKE_IN_BED: 'READ_SLEEP',
      HealthDataType.SLEEP_OUT_OF_BED: 'READ_SLEEP',
      HealthDataType.SLEEP_UNKNOWN: 'READ_SLEEP',
      HealthDataType.WORKOUT: 'READ_EXERCISE',
    };
    final asked = healthPlatformTypes(
      HealthPlatform.healthConnect,
    ).values.expand((l) => l).toSet();
    expect(asked, contains(HealthDataType.SLEEP_SESSION));
    for (final t in asked) {
      final p = permissionOf[t];
      expect(p, isNotNull, reason: '$t has no known permission');
      expect(
        manifest,
        contains('android.permission.health.$p"'),
        reason: '$t needs $p',
      );
    }
    expect(
      healthPlatformTypes(HealthPlatform.appleHealth)[HealthReadType.sleep],
      isNot(contains(HealthDataType.SLEEP_SESSION)),
    );
  });

  test('off: listed with release off, Health Connect platform, no source in '
      'the app', () {
    final a = adapters153.single as HealthSourceAdapter;
    expect(a.sourceId, kHealthConnectSourceId);
    expect(a.release, KindRelease.off);
    expect(a.platform, HealthPlatform.healthConnect);
    expect(Sources.live().all, isEmpty);
    expect(healthConnectAdapter().release, KindRelease.off);
  });
}

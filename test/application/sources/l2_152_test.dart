// L2-152 — Apple Health through the strip, against a fake of the health
// port: chosen types and period only, today left out, no 0 for a day
// without data, counts add up, a second read knows what was written, the
// journal says import and names the source, owners apart, cancel, refused
// type, platform error, no consent, off.
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/sources/adapters/adapters_152.dart';
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/app/di/health_read_port_binding.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/sources/health_read_port.dart';
import 'package:lifeos/data/sources/healthkit_adapter.dart';
import 'package:lifeos/data/sources/journal_source_memory.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

final _now = DateTime(2026, 12, 20, 9);

class _Port implements HealthReadPort {
  @override
  HealthPlatform? platform = HealthPlatform.appleHealth;
  Map<HealthReadType, TypeAccess> grants = {
    for (final t in HealthReadType.values) t: TypeAccess.granted,
  };
  final steps = <String, int>{};
  final sleep = <HealthSample>[];
  final workouts = <HealthSample>[];
  Object? fail;

  /// A platform error of one type only.
  final failType = <HealthReadType, Object>{};
  final stepDays = <String>[];
  void Function()? onSteps;

  /// Owner named in each call (null = the active account).
  final owners = <String?>[];

  @override
  Future<Map<HealthReadType, TypeAccess>> access(
    Set<HealthReadType> t, {
    String? owner,
  }) async {
    owners.add(owner);
    if (fail != null) throw fail!;
    return {for (final x in t) x: grants[x]!};
  }

  @override
  Future<Map<HealthReadType, TypeAccess>> askAccess(Set<HealthReadType> t) =>
      access(t);

  @override
  Future<int?> stepsTotal(
    DateTime from,
    DateTime to, {
    required String owner,
  }) async {
    owners.add(owner);
    if (failType[HealthReadType.steps] case final e?) throw e;
    final d = from.toIso8601String().substring(0, 10);
    stepDays.add(d);
    onSteps?.call();
    return steps[d];
  }

  @override
  Future<List<HealthSample>> samples(
    HealthReadType type,
    DateTime from,
    DateTime to, {
    required String owner,
  }) async {
    owners.add(owner);
    if (failType[type] case final e?) throw e;
    return _samples(type, from, to);
  }

  List<HealthSample> _samples(
    HealthReadType type,
    DateTime from,
    DateTime to,
  ) => [
    // Workouts come unfiltered: the adapter keeps only its period itself.
    // Sleep as the package gives it: by the start of a period.
    for (final s in type == HealthReadType.sleep ? sleep : workouts)
      if (type == HealthReadType.workout ||
          (!s.from.isBefore(from) && s.from.isBefore(to)))
        s,
  ];
}

/// Day entries of the health family, written through the real journal.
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

  List<Map<String, Object?>> of(String owner) => [
    for (final r in rows.values)
      if (r['owner'] == owner) r,
  ];
}

HealthSample _s(
  String id,
  HealthReadType t,
  DateTime from,
  DateTime to, {
  String? origin,
}) => HealthSample(id: id, type: t, from: from, to: to, origin: origin);

SourceReadRequest _req(
  String owner, {
  Set<String> types = const {'steps', 'sleep', 'workout'},
  DateTime? from,
  DateTime? to,
}) => SourceReadRequest(
  ownerRef: owner,
  types: types,
  from: from ?? DateTime(2026, 12, 17),
  to: to ?? DateTime(2026, 12, 21),
);

void main() {
  late AppDatabase db;
  late _Port port;
  late _Entries entries;
  late SourceStrip strip;
  late HealthSourceAdapter adapter;
  late MemorySourceStatusStore store;
  var active = 'acct:a';

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    port = _Port();
    entries = _Entries();
    active = 'acct:a';
    store = MemorySourceStatusStore();
    adapter = HealthSourceAdapter(
      sourceId: 'healthkit',
      platform: HealthPlatform.appleHealth,
      now: () => _now,
      port: port,
    );
    final gate = DriftJournaledWriter(db, families: {entries.kind: entries});
    final kinds = StoryKinds.forTest([MeasureKind(port: entries)]);
    strip = SourceStrip(
      sources: Sources.forTest([adapter]),
      kinds: kinds,
      status: store,
      commit: StoryCommit(
        kinds: kinds,
        gate: () => gate,
        activeOwner: () => active,
        isUndone: (j) async => false,
      ),
      memory: JournalSourceMemory(db),
      keys: _NoKeys(),
    );
  });
  tearDown(() => db.close());

  Future<SourceBatch> read(String owner, {Set<String>? types, DateTime? to}) =>
      strip.read(
        'healthkit',
        _req(
          owner,
          types: types ?? const {'steps', 'sleep', 'workout'},
          to: to,
        ),
        SourceCancelFlag(),
      );

  void sample() {
    port.steps.addAll({
      '2026-12-17': 4200,
      '2026-12-19': 8100,
      '2026-12-20': 900, // today: open, never read
    });
    port.sleep.addAll([
      // Night to the 17th (first day): began the evening before.
      _s(
        'p1',
        HealthReadType.sleep,
        DateTime(2026, 12, 16, 22),
        DateTime(2026, 12, 17, 5),
      ),
      // A nap on the 16th: before the period, never a record.
      _s(
        'p0',
        HealthReadType.sleep,
        DateTime(2026, 12, 16, 13),
        DateTime(2026, 12, 16, 14, 30),
      ),
      // Night to the 18th: a Watch stage that ends before midnight belongs
      // to it; phone and Watch overlap; 22:30-22:50 + 23:00-06:00 = 7 h 20.
      _s(
        'n0',
        HealthReadType.sleep,
        DateTime(2026, 12, 17, 22, 30),
        DateTime(2026, 12, 17, 22, 50),
      ),
      _s(
        'n1',
        HealthReadType.sleep,
        DateTime(2026, 12, 17, 23),
        DateTime(2026, 12, 18, 5),
      ),
      _s(
        'n2',
        HealthReadType.sleep,
        DateTime(2026, 12, 18, 1),
        DateTime(2026, 12, 18, 6),
      ),
      // Night to today: open.
      _s(
        'n3',
        HealthReadType.sleep,
        DateTime(2026, 12, 19, 23),
        DateTime(2026, 12, 20, 6),
      ),
    ]);
    port.workouts.addAll([
      _s(
        'w1',
        HealthReadType.workout,
        DateTime(2026, 12, 18, 18),
        DateTime(2026, 12, 18, 18, 45),
        origin: 'Watch',
      ),
      _s(
        'w0',
        HealthReadType.workout,
        DateTime(2026, 12, 16, 7),
        DateTime(2026, 12, 16, 7, 30),
      ),
      _s(
        'w2',
        HealthReadType.workout,
        DateTime(2026, 12, 20, 7),
        DateTime(2026, 12, 20, 7, 30),
      ),
    ]);
  }

  Map<String, Object?> json(StripItem i) => i.proposal.toJson();

  test('chosen types and period only; today left out; a day without steps '
      'has no item and no 0; Watch and phone sleep counted once', () async {
    sample();
    final b = await read('acct:a');
    expect(entries.rows, isEmpty, reason: 'reading writes nothing');
    expect(port.stepDays, [
      '2026-12-17',
      '2026-12-18',
      '2026-12-19',
    ], reason: 'from the 17th, not today');
    final byId = {for (final i in b.items) i.itemId: json(i)};
    expect(byId.keys.toSet(), {
      'src:healthkit:steps:2026-12-17',
      'src:healthkit:steps:2026-12-19',
      'src:healthkit:sleep:2026-12-17',
      'src:healthkit:sleep:2026-12-18',
      'src:healthkit:workout:w1',
    });
    expect(
      (byId['src:healthkit:sleep:2026-12-17']!['value']! as Map)['value'],
      7.0,
    );
    expect(
      (byId['src:healthkit:sleep:2026-12-18']!['value']! as Map)['value'],
      7.33,
    );
    expect((byId['src:healthkit:workout:w1']!['value']! as Map)['value'], 45.0);
    expect(
      byId.values.every((j) => (j['value']! as Map)['value'] != 0),
      isTrue,
    );
    final w = b.items.firstWhere((i) => i.itemId.endsWith('w1'));
    expect(w.source!.origin, 'Watch');
    expect(w.canChoose, isTrue);
    expect(b.status.state, SourceState.ok);
    expect(
      b.status.newCount +
          b.status.knownCount +
          b.status.conflictCount +
          b.status.rejectCount,
      5,
    );

    final steps = await read('acct:a', types: {'steps'});
    expect(
      steps.items.map((i) => i.itemId).every((i) => i.contains('steps')),
      isTrue,
    );
  });

  test(
    'choose all: one journaled write per record, source import, key names '
    'the source; the same read again has 0 new; owner B sees its own',
    () async {
      sample();
      final b = await read('acct:a');
      final saved = await strip.chooseAll(b, ownerRefNow: 'acct:a');
      expect(saved.items.every((i) => i.state == StripItemState.saved), isTrue);
      expect(entries.of('acct:a'), hasLength(5));
      final j = await db
          .customSelect('SELECT journal_id, source FROM write_journals')
          .get();
      expect(j, hasLength(5));
      for (final r in j) {
        expect(r.read<String>('source'), 'import');
        expect(
          r.read<String>('journal_id'),
          startsWith('j-src:acct:a:healthkit:'),
        );
      }
      final again = await read('acct:a');
      expect(again.items, isEmpty);
      expect([again.status.newCount, again.status.knownCount], [0, 5]);

      // A later, higher total of a finished day is known: never a second record.
      port.steps['2026-12-19'] = 9000;
      expect((await read('acct:a')).items, isEmpty);
      expect(entries.of('acct:a'), hasLength(5));

      final other = await read('acct:b');
      expect(other.items, hasLength(5), reason: 'B never wrote them');
      expect(entries.of('acct:b'), isEmpty);
      final byA = await strip.chooseAll(other, ownerRefNow: 'acct:a');
      expect(byA.items.first.note, StripNote.foreignOwner);
      expect(entries.of('acct:b'), isEmpty);
    },
  );

  test('steps of 0 from the platform are no record', () async {
    port.steps['2026-12-18'] = 0;
    final b = await read('acct:a', types: {'steps'});
    expect(b.items, isEmpty);
    expect(b.status.newCount, 0);
  });

  test(
    'a refused type gives no record, the others still come (partial)',
    () async {
      sample();
      port.grants[HealthReadType.sleep] = TypeAccess.refused;
      final b = await read('acct:a');
      expect(b.status.state, SourceState.partial);
      expect(b.items.where((i) => i.itemId.contains('sleep')), isEmpty);
      expect(b.items.where((i) => i.itemId.contains('steps')), hasLength(2));
      expect(b.status.access['sleep'], TypeAccess.refused);
    },
  );

  test('cancel during the read: no item, status cancelled', () async {
    sample();
    final flag = SourceCancelFlag();
    port.onSteps = () => flag.cancelled = true;
    final b = await strip.read('healthkit', _req('acct:a'), flag);
    expect(b.items, isEmpty);
    expect(b.status.state, SourceState.cancelled);
    expect(port.stepDays, hasLength(1), reason: 'stops at the next day');
  });

  test('platform error, no consent, no port, other platform: an error, '
      'never an empty ok read', () async {
    sample();
    port.fail = StateError('quota');
    expect((await read('acct:a')).status.errorCode, kHealthPlatformError);
    port.fail = const HealthConsentMissing();
    expect((await read('acct:a')).status.errorCode, kHealthNoConsent);
    port
      ..fail = null
      ..platform = HealthPlatform.healthConnect;
    final b = await read('acct:a');
    expect(b.status.state, SourceState.error);
    expect(b.status.errorCode, kHealthNoPort);
    expect(await adapter.access({'steps'}), {'steps': TypeAccess.unavailable});
    port
      ..platform = HealthPlatform.appleHealth
      ..fail = const HealthConsentMissing();
    expect(await adapter.askAccess({'steps'}), {'steps': TypeAccess.notAsked});
  });

  test('`to` before today: a night across the end is read whole and never '
      'gives a partial night of the day before', () async {
    port.sleep.addAll([
      // Ends before midnight: alone it would be a short night of the 18th.
      _s(
        'a',
        HealthReadType.sleep,
        DateTime(2026, 12, 18, 22, 45),
        DateTime(2026, 12, 18, 23, 45),
      ),
      // Watch stages that begin after midnight, in the same night.
      _s(
        'b',
        HealthReadType.sleep,
        DateTime(2026, 12, 19, 0, 15),
        DateTime(2026, 12, 19, 3),
      ),
      _s(
        'c',
        HealthReadType.sleep,
        DateTime(2026, 12, 19, 3),
        DateTime(2026, 12, 19, 6),
      ),
    ]);
    // Period 17th and 18th (`to` is the first day after it).
    final b = await read(
      'acct:a',
      types: {'sleep'},
      to: DateTime(2026, 12, 19),
    );
    expect(b.items, isEmpty, reason: 'the night ends on the 19th: outside');
    expect(b.status.newCount, 0);
    final c = await read(
      'acct:a',
      types: {'sleep'},
      to: DateTime(2026, 12, 20),
    );
    final night = {for (final i in c.items) i.itemId: json(i)};
    expect(night.keys, ['src:healthkit:sleep:2026-12-19']);
    expect(
      (night['src:healthkit:sleep:2026-12-19']!['value']! as Map)['value'],
      6.75,
      reason: 'one night: 60 + 165 + 180 minutes',
    );
  });

  test('a read just after midnight leaves out the whole day of a night that '
      'may still grow; '
      'a workout after a `to` before today is no record', () async {
    port.sleep.addAll([
      _s(
        'n',
        HealthReadType.sleep,
        DateTime(2026, 12, 18, 23),
        DateTime(2026, 12, 19, 7),
      ),
      // A nap in the evening of the 19th: the person may sleep again soon.
      _s(
        'nap',
        HealthReadType.sleep,
        DateTime(2026, 12, 19, 21),
        DateTime(2026, 12, 19, 22),
      ),
    ]);
    port.workouts.add(
      _s(
        'late',
        HealthReadType.workout,
        DateTime(2026, 12, 19, 18),
        DateTime(2026, 12, 19, 18, 30),
      ),
    );
    final early = HealthSourceAdapter(
      sourceId: 'healthkit',
      platform: HealthPlatform.appleHealth,
      now: () => DateTime(2026, 12, 20, 1),
      port: port,
    );
    final r = await early.read(
      _req('acct:a', types: {'sleep'}),
      SourceCancelFlag(),
    );
    expect(
      r.records,
      isEmpty,
      reason: 'the nap ends 3 h before the read: the 19th waits whole',
    );
    final later = HealthSourceAdapter(
      sourceId: 'healthkit',
      platform: HealthPlatform.appleHealth,
      now: () => DateTime(2026, 12, 20, 2, 30),
      port: port,
    );
    final r2 = await later.read(
      _req('acct:a', types: {'sleep'}),
      SourceCancelFlag(),
    );
    expect(r2.records.map((x) => (x.ref.externalId, x.value)), [
      ('sleep:2026-12-19', 9.0),
    ], reason: 'the nap is its own night; one record of the whole day');

    final w = await adapter.read(
      _req('acct:a', types: {'workout'}, to: DateTime(2026, 12, 19)),
      SourceCancelFlag(),
    );
    expect(w.records, isEmpty, reason: 'the 19th is outside the period');
  });

  test('a platform error of one type: the other types come as read, the '
      'broken one is shown not available, never as read or empty', () async {
    sample();
    port.failType[HealthReadType.sleep] = StateError('sleep store busy');
    final b = await read('acct:a');
    expect(b.status.state, SourceState.partial);
    expect(b.status.errorCode, isNull);
    expect(b.status.access['sleep'], TypeAccess.unavailable);
    expect(b.status.access['steps'], TypeAccess.granted);
    expect(b.status.access['workout'], TypeAccess.granted);
    final ids = b.items.map((i) => i.itemId).toSet();
    expect(ids.where((i) => i.contains('sleep')), isEmpty);
    expect(ids, {
      'src:healthkit:steps:2026-12-17',
      'src:healthkit:steps:2026-12-19',
      'src:healthkit:workout:w1',
    });

    // Every chosen type broken: an error, never an empty ok read.
    port.failType[HealthReadType.steps] = StateError('x');
    port.failType[HealthReadType.workout] = StateError('y');
    final all = await read('acct:a');
    expect(all.status.state, SourceState.error);
    expect(all.status.errorCode, kHealthPlatformError);
    expect(all.items, isEmpty);

    // Consent gone in the middle: the whole read says so.
    port.failType
      ..clear()
      ..[HealthReadType.workout] = const HealthConsentMissing();
    expect((await read('acct:a')).status.errorCode, kHealthNoConsent);
  });

  test('every platform call of a read names the owner of the read', () async {
    sample();
    active = 'acct:b';
    await read('acct:a');
    expect(port.owners, isNotEmpty);
    expect(port.owners.toSet(), {'acct:a'});
  });

  test('the consent asked is the read owner\'s, not the active account\'s', () {
    ConsentEntry grant(String account) => ConsentEntry(
      purpose: ConsentPurpose.health,
      granted: true,
      decidedAt: _now,
      source: 'test',
      textVersion: ConsentPurpose.health.textVersion,
      scopeVersion: ConsentPurpose.health.scopeVersion,
      accountId: account,
    );
    final onlyB = ConsentSnapshot([grant('b')]);
    expect(healthConsentOf(onlyB, 'acct:a', activeAccount: 'b'), isFalse);
    expect(healthConsentOf(onlyB, 'acct:b', activeAccount: 'a'), isTrue);
    expect(healthConsentOf(onlyB, null, activeAccount: 'b'), isTrue);
    expect(healthConsentOf(onlyB, null, activeAccount: 'a'), isFalse);
    for (final o in ['guest', 'acct:', 'acct: ', 'b', '']) {
      expect(healthConsentOf(onlyB, o, activeAccount: 'b'), isFalse, reason: o);
    }
    final port = PackageHealthReadPort(
      platform: HealthPlatform.appleHealth,
      consented: (o) => healthConsentOf(onlyB, o, activeAccount: 'b'),
    );
    expect(
      port.stepsTotal(_now, _now, owner: 'acct:a'),
      throwsA(isA<HealthConsentMissing>()),
      reason: 'no consent of A: the platform is never called',
    );
  });

  test('a fix of the value keeps the source record', () {
    final rec = SourceRecord(
      ref: SourceRecordRef(
        sourceId: 'healthkit',
        externalId: 'steps:2026-12-17',
        readAt: _now,
      ),
      type: 'steps',
      day: '2026-12-17',
      value: 4200,
    );
    final kinds = <StoryKind>[MeasureKind(port: entries)];
    final p = adapter.toProposal(rec, kinds)!;
    expect(p.source, rec.ref);
    final fixed = p.withField('value', const Quantity(4300, 'steps'));
    expect(fixed.source, rec.ref);
    expect((fixed as MeasureProposal).quantity!.value, 4300);
    expect(adapter.toProposal(rec, const []), isNull, reason: 'no kind');
    expect(
      adapter.toProposal(
        SourceRecord(ref: rec.ref, type: 'steps', day: rec.day, value: 0),
        kinds,
      ),
      isNull,
    );
  });

  test(
    'off: listed with release off; the app gets no source; no port bound',
    () {
      expect(adapters152.single.sourceId, 'healthkit');
      expect(adapters152.single.release, KindRelease.off);
      expect(Sources.live().all, isEmpty);
      expect(HealthReadPorts.current, isNull);
      expect(
        healthPlatformHere(ios: true, android: false),
        HealthPlatform.appleHealth,
      );
      expect(
        healthPlatformHere(ios: false, android: true),
        HealthPlatform.healthConnect,
      );
      expect(healthPlatformHere(ios: false, android: false), isNull);
    },
  );
}

class _NoKeys implements SourceRowKeys {
  @override
  Future<List<int>> keyFor(String ownerRef) async =>
      throw StateError('no key needed by a health read');
}

// L2-151 — a source read becomes strip items and one status row; choose
// writes once per record through the real journal; a second read knows them.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/sources/journal_source_memory.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart';
import 'package:lifeos/domain/sources/source_switch.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';

final _readAt = DateTime(2026, 12, 20, 9);

class _Steps extends Proposal {
  const _Steps(this.ref, this.day, this.value);
  final SourceRecordRef ref;
  final String day;
  final int value;
  @override
  String get kindId => 'steps_t';
  @override
  int get partIndex => -1;
  @override
  SourceSpan get span => const SourceSpan(0, 0);
  @override
  List<SourcedField> get fields => const [];
  @override
  Proposal withField(String key, Object? value) => this;
  @override
  Map<String, Object?> toJson() => {'day': day, 'steps': value};
  @override
  SourceRecordRef? get source => ref;
}

/// Records of the test kind over the `records` table, written through the
/// real journaled writer.
class _Family implements TxFamily {
  _Family(this.db);
  final AppDatabase db;
  @override
  String get kind => 'steps_t';
  @override
  Future<Map<String, Object?>?> read(String recordId) async =>
      (await (db.select(
        db.records,
      )..where((t) => t.id.equals(recordId))).getSingleOrNull())?.toJson();
  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    await (db.delete(db.records)..where((t) => t.id.equals(recordId))).go();
    if (state != null) {
      await db.into(db.records).insert(RecordRow.fromJson(state));
    }
  }

  Future<int> count(String owner) async => (await (db.select(
    db.records,
  )..where((t) => t.ownerRef.equals(owner))).get()).length;
}

class _Writer implements KindWriter {
  _Writer(this.db);
  final AppDatabase db;
  int? cutAfter;
  var writes = 0;

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
    if (cutAfter != null && writes >= cutAfter!) throw StateError('cut');
    final s = p as _Steps;
    final r = await c.gate.run(
      TxWrite(
        kind: 'steps_t',
        op: c.op,
        recordId: c.recordId,
        ownerRef: c.ownerRef,
        source: c.source,
        occurredAt: c.occurredAt.millisecondsSinceEpoch,
        idempotencyKey: c.key,
      ),
      () => db
          .into(db.records)
          .insertOnConflictUpdate(
            RecordsCompanion.insert(
              id: c.recordId,
              ownerRef: Value(c.ownerRef),
              sourceRef: '${s.ref.sourceId}/${s.ref.externalId}',
              kind: 'steps_t',
              kindVersion: 1,
              occurredAt: 1,
              recordedAt: 1,
              localDay: s.day,
              utcOffsetMinutes: 180,
              source: 'import',
              payload: jsonEncode(s.toJson()),
            ),
          ),
    );
    writes++;
    return KindWriteResult(
      r.duplicate
          ? StoryWriteStatus.duplicate
          : (r.ok ? StoryWriteStatus.applied : StoryWriteStatus.failed),
      journalId: r.journalId,
      recordId: c.recordId,
    );
  }

  @override
  Future<void> settle(String ownerRef, String day) async {}
}

class _Kind implements StoryKind, KindDuplicates {
  _Kind(this._writer);
  final _Writer _writer;

  /// Records saved by another path (a typed story), per owner and day.
  final typed = <(String, String), List<ExistingRecord>>{};

  @override
  String get id => 'steps_t';
  @override
  int get version => 1;
  @override
  KindRelease get release => KindRelease.off;
  @override
  Set<MessageRoute> get routes => const {MessageRoute.record};
  @override
  Set<String> get replaces => const {};
  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) => const [];
  @override
  ModelRow toModelRow(Proposal p) => const ModelRow();
  @override
  List<FieldProblem> validate(Proposal p, StoryContext ctx) => const [];
  @override
  Proposal? fromModel(Map<String, Object?> row, int i, StoryContext ctx) =>
      null;
  @override
  KindWriter get writer => _writer;
  @override
  List<KindTotal> get totals => const [];

  @override
  Future<List<ExistingRecord>> existingOn(String ownerRef, String day) async =>
      [
        ...typed[(ownerRef, day)] ?? const <ExistingRecord>[],
        // What the source writes is read back like a screen reads it.
        for (final r
            in await (_writer.db.select(_writer.db.records)..where(
                  (t) =>
                      t.ownerRef.equals(ownerRef) &
                      t.localDay.equals(day) &
                      t.source.equals('import'),
                ))
                .get())
          ExistingRecord(
            recordId: r.id,
            kindId: 'steps_t',
            summary: '$day/${jsonDecode(r.payload)['steps']}',
            sourceRef: SourceRecordRef(
              sourceId: r.sourceRef.split('/').first,
              externalId: r.sourceRef.split('/').last,
              readAt: _readAt,
            ),
          ),
      ];

  /// Same day; a written record also the same steps.
  @override
  bool same(Proposal p, ExistingRecord e) {
    final s = p as _Steps;
    final parts = e.summary.split('/');
    return parts.first == s.day &&
        (parts.length == 1 || parts[1] == '${s.value}');
  }

  @override
  bool sameProposal(Proposal a, Proposal b) =>
      (a as _Steps).day == (b as _Steps).day;
}

class _Adapter implements SourceAdapter {
  _Adapter(this.records);
  List<SourceRecord> records;
  Map<String, TypeAccess> grants = const {};
  List<SourceReject> rejects = const [];
  bool cancelDuringRead = false;
  bool fail = false;
  Future<void> Function()? during;
  final asked = <SourceReadRequest>[];

  @override
  SourceId get sourceId => 'healthkit';
  @override
  KindRelease get release => KindRelease.off;
  @override
  Set<String> get types => const {'steps', 'sleep'};
  @override
  Future<Map<String, TypeAccess>> access(Set<String> t) async => grants;
  @override
  Future<Map<String, TypeAccess>> askAccess(Set<String> t) async => grants;
  @override
  Future<SourceRead> read(SourceReadRequest r, SourceCancel cancel) async {
    asked.add(r);
    await during?.call();
    if (fail) throw StateError('platform');
    if (cancelDuringRead) (cancel as SourceCancelFlag).cancelled = true;
    return SourceRead(
      sourceId: sourceId,
      readAt: _readAt,
      records: records,
      access: grants,
      rejects: rejects,
    );
  }

  @override
  Proposal? toProposal(SourceRecord rec, List<StoryKind> kinds) =>
      rec.type == 'steps' && rec.value is int
      ? _Steps(rec.ref, rec.day, rec.value! as int)
      : null;
  @override
  String rejectReason(SourceRecord rec) => 'no_target_yet';
}

class _Keys implements SourceRowKeys {
  final asked = <String>[];
  @override
  Future<List<int>> keyFor(String ownerRef) async {
    asked.add(ownerRef);
    return List<int>.generate(32, (i) => ownerRef.codeUnits.last + i);
  }
}

SourceRecord _rec(
  String id, {
  String day = '2026-12-18',
  String type = 'steps',
  Object? value = 4200,
  String? origin,
}) => SourceRecord(
  ref: SourceRecordRef(
    sourceId: 'healthkit',
    externalId: id,
    readAt: _readAt,
    origin: origin,
  ),
  type: type,
  day: day,
  value: value,
);

SourceReadRequest _req(String owner, {Set<String> types = const {'steps'}}) =>
    SourceReadRequest(
      ownerRef: owner,
      types: types,
      from: DateTime(2026, 12, 1),
      to: DateTime(2026, 12, 19),
    );

void main() {
  late AppDatabase db;
  late _Family fam;
  late _Writer writer;
  late _Kind kind;
  late _Adapter adapter;
  late MemorySourceStatusStore store;
  late SourceStrip strip;
  late _Keys keys;

  /// The account signed in now (the app's scope).
  var active = 'acct:a';

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    fam = _Family(db);
    writer = _Writer(db);
    kind = _Kind(writer);
    adapter = _Adapter([
      _rec('a'),
      _rec('b', day: '2026-12-17'),
      _rec('s', type: 'sleep', value: 7),
    ]);
    store = MemorySourceStatusStore();
    keys = _Keys();
    active = 'acct:a';
    final gate = DriftJournaledWriter(db, families: {fam.kind: fam});
    final kinds = StoryKinds.forTest([kind]);
    strip = SourceStrip(
      sources: Sources.forTest([adapter]),
      kinds: kinds,
      status: store,
      commit: StoryCommit(
        kinds: kinds,
        gate: () => gate,
        activeOwner: () => active,
        isUndone: (j) async =>
            (await db
                    .customSelect(
                      'SELECT 1 FROM write_journals WHERE journal_id = ?',
                      variables: [Variable.withString('j-undo-$j')],
                    )
                    .get())
                .isNotEmpty,
      ),
      memory: JournalSourceMemory(db),
      keys: keys,
    );
  });
  tearDown(() => db.close());

  Future<SourceBatch> read(String owner, {Set<String>? types}) => strip.read(
    'healthkit',
    _req(owner, types: types ?? const {'steps'}),
    SourceCancelFlag(),
  );

  test('read writes nothing; items carry source, id and the fixed verdict; '
      'a type not chosen is a reject with its reason', () async {
    final b = await read('acct:a');
    expect(await fam.count('acct:a'), 0);
    expect(b.items.map((i) => i.itemId), [
      'src:healthkit:a',
      'src:healthkit:b',
    ]);
    for (final i in b.items) {
      expect(i.source, isNotNull);
      expect(i.verdict.gaps, isEmpty);
      expect(i.canChoose, isTrue);
      expect(i.input.ownerRef, 'acct:a');
      expect(i.attempt, 1);
    }
    expect(b.rejects.single.reason, kRejectTypeNotChosen);
    expect(b.status.newCount, 2);
    expect(b.status.rejectCount, 1);
    expect((await store.get('acct:a', 'healthkit'))!.newCount, 2);
  });

  test('a record no kind takes is a reject "no target yet", never dropped; '
      'new + known + conflicts + rejects = what the source gave', () async {
    adapter.records = [..._samples(), _rec('n', value: null)];
    adapter.rejects = const [SourceReject(7, 'bad_row')];
    kind.typed[('acct:a', '2026-12-16')] = const [
      ExistingRecord(recordId: 'r', kindId: 'steps_t', summary: '2026-12-16'),
    ];
    final first = await read('acct:a', types: {'steps', 'sleep'});
    await strip.chooseAll(
      first,
      ownerRefNow: 'acct:a',
      except: {'src:healthkit:b'},
    );
    final b = await read('acct:a', types: {'steps', 'sleep'});
    final s = b.status;
    final given = adapter.records.length + adapter.rejects.length;
    expect(s.newCount + s.knownCount + s.conflictCount + s.rejectCount, given);
    expect(
      [s.newCount, s.knownCount, s.conflictCount, s.rejectCount],
      [
        1, // b
        1, // a
        1, // c meets the typed record
        3, // bad_row, sleep without target, n without value
      ],
    );
    expect(
      b.rejects.map((r) => r.reason),
      containsAll(['bad_row', 'no_target_yet']),
    );
  });

  test('same read twice: the second has 0 new, all known; a cut in chooseAll '
      'and a second chooseAll writes only the rest', () async {
    adapter.records = [
      _rec('a'),
      _rec('b', day: '2026-12-17'),
      _rec('c', day: '2026-12-15'),
    ];
    writer.cutAfter = 1;
    final b = await read('acct:a');
    await expectLater(
      strip.chooseAll(b, ownerRefNow: 'acct:a'),
      throwsStateError,
    );
    expect(await fam.count('acct:a'), 1);
    writer.cutAfter = null;
    final again = await strip.chooseAll(b, ownerRefNow: 'acct:a');
    expect(again.items.map((i) => i.state).toSet(), {StripItemState.saved});
    expect(await fam.count('acct:a'), 3);
    expect(writer.writes, 4); // one of them answered as duplicate
    final second = await read('acct:a');
    expect(second.items, isEmpty);
    expect([second.status.newCount, second.status.knownCount], [0, 3]);
  });

  test('undo: the record stays known as undone; offered again it writes '
      'attempt 2', () async {
    adapter.records = [_rec('a')];
    final saved = await strip.chooseAll(
      await read('acct:a'),
      ownerRefNow: 'acct:a',
    );
    final undone = await strip.undoAll(saved, ownerRefNow: 'acct:a');
    expect(undone.items.single.state, StripItemState.undone);
    expect(await fam.count('acct:a'), 0);
    final b = await read('acct:a');
    expect(b.items, isEmpty);
    expect([b.status.knownCount, b.status.undoneCount], [1, 1]);
    final again = await strip.read(
      'healthkit',
      _req('acct:a'),
      SourceCancelFlag(),
      offerUndone: true,
    );
    expect(again.items.single.attempt, 2);
    final saved2 = await strip.chooseAll(again, ownerRefNow: 'acct:a');
    expect(saved2.items.single.state, StripItemState.saved);
    expect(saved2.items.single.note, StripNote.none);
    expect(await fam.count('acct:a'), 1);
    final after = await read('acct:a');
    expect([after.items.length, after.status.undoneCount], [0, 0]);
  });

  test('doubles: typed first, then read: one conflict, the default writes '
      'nothing, keep both writes one', () async {
    adapter.records = [_rec('a')];
    kind.typed[('acct:a', '2026-12-18')] = const [
      ExistingRecord(recordId: 'r1', kindId: 'steps_t', summary: '2026-12-18'),
    ];
    final b = await read('acct:a');
    final c = b.items.single;
    expect(c.duplicate, SourceDuplicate.likely);
    expect(c.existing!.recordId, 'r1');
    expect(c.canChoose, isFalse);
    expect(b.status.conflictCount, 1);
    await strip.chooseAll(b, ownerRefNow: 'acct:a');
    expect(await fam.count('acct:a'), 0);
    final both = b.withItems([c.copyWith(conflict: ConflictChoice.keepBoth)]);
    await strip.chooseAll(both, ownerRefNow: 'acct:a');
    expect(await fam.count('acct:a'), 1);
  });

  group('keep existing (section 11)', () {
    void typed() => kind.typed[('acct:a', '2026-12-18')] = const [
      ExistingRecord(recordId: 'r1', kindId: 'steps_t', summary: '2026-12-18'),
    ];

    test('answered once, the same value is not asked again; it is counted '
        'known; the row holds keyed hex only', () async {
      adapter.records = [_rec('a')];
      typed();
      final b = await read('acct:a');
      final k = await strip.keepExisting(
        b,
        ownerRefNow: 'acct:a',
        itemIds: {b.items.single.itemId},
      );
      expect(k.items.single.state, StripItemState.dropped);
      expect(await fam.count('acct:a'), 0);
      final row = (await store.get('acct:a', 'healthkit'))!;
      expect(row.kept, hasLength(1));
      final j = jsonEncode(sourceStatusToJson(row));
      expect(j, isNot(contains('4200')));
      expect(j, isNot(contains('2026-12-18')));
      expect(j, isNot(contains(':a')));
      for (final e in row.kept.entries) {
        expect(e.key, matches(RegExp(r'^[0-9a-f]{32}$')));
        expect(e.value, matches(RegExp(r'^[0-9a-f]{32}$')));
      }
      final again = await read('acct:a');
      expect(again.items, isEmpty);
      expect(
        [
          again.status.newCount,
          again.status.knownCount,
          again.status.conflictCount,
        ],
        [0, 1, 0],
      );
      expect(again.status.kept, row.kept, reason: 'a read keeps the answers');
    });

    test('each record has its own answer; the counts move to known; the '
        'owner key is the one of the read', () async {
      adapter.records = [_rec('a'), _rec('c')];
      typed();
      final b = await read('acct:a');
      expect(b.items, hasLength(2));
      final k = await strip.keepExisting(
        b,
        ownerRefNow: 'acct:a',
        itemIds: {'src:healthkit:a'},
      );
      expect(keys.asked, ['acct:a']);
      expect([k.status.conflictCount, k.status.knownCount], [1, 1]);
      expect(k.known, 1);
      final again = await read('acct:a');
      expect(again.items.single.itemId, 'src:healthkit:c');
    });

    test(
      'answers given while a read runs stay: keep, pause and forget',
      () async {
        adapter.records = [_rec('a')];
        typed();
        final b = await read('acct:a');
        adapter.during = () async {
          adapter.during = null;
          await strip.keepExisting(
            b,
            ownerRefNow: 'acct:a',
            itemIds: {b.items.single.itemId},
          );
          await strip.choose('acct:a', 'healthkit', SourceChoice.pause);
        };
        await read('acct:a');
        final row = (await store.get('acct:a', 'healthkit'))!;
        expect(row.kept, hasLength(1));
        expect(row.choice, SourceChoice.pause);
        expect((await read('acct:a')).items, isEmpty);
        adapter.during = () async {
          adapter.during = null;
          await strip.choose('acct:a', 'healthkit', SourceChoice.forget);
        };
        final after = await read('acct:a');
        expect(after.status.choice, isNull);
        expect(after.status.kept, isEmpty);
      },
    );

    test('a keep given after a forget does not make the row again', () async {
      adapter.records = [_rec('a')];
      typed();
      final b = await read('acct:a');
      await strip.choose('acct:a', 'healthkit', SourceChoice.forget);
      final k = await strip.keepExisting(
        b,
        ownerRefNow: 'acct:a',
        itemIds: {b.items.single.itemId},
      );
      expect(k, same(b));
      expect(await store.get('acct:a', 'healthkit'), isNull);
    });

    test('another value from the source is asked again', () async {
      adapter.records = [_rec('a')];
      typed();
      final b = await read('acct:a');
      await strip.keepExisting(
        b,
        ownerRefNow: 'acct:a',
        itemIds: {b.items.single.itemId},
      );
      adapter.records = [_rec('a', value: 5000)];
      final again = await read('acct:a');
      expect(again.items.single.duplicate, SourceDuplicate.likely);
      expect(again.status.conflictCount, 1);
    });

    test('another owner now changes nothing; owners never share answers; '
        'forget erases them; a choice keeps them', () async {
      adapter.records = [_rec('a')];
      typed();
      kind.typed[('acct:b', '2026-12-18')] =
          kind.typed[('acct:a', '2026-12-18')]!;
      final b = await read('acct:a');
      final f = await strip.keepExisting(
        b,
        ownerRefNow: 'acct:b',
        itemIds: {b.items.single.itemId},
      );
      expect(f.items.single.note, StripNote.foreignOwner);
      expect(f.items.single.state, StripItemState.open);
      expect((await store.get('acct:a', 'healthkit'))!.kept, isEmpty);
      await strip.keepExisting(
        b,
        ownerRefNow: 'acct:a',
        itemIds: {b.items.single.itemId},
      );
      expect((await read('acct:b')).status.conflictCount, 1);
      await strip.choose('acct:a', 'healthkit', SourceChoice.pause);
      expect((await store.get('acct:a', 'healthkit'))!.kept, hasLength(1));
      await strip.choose('acct:a', 'healthkit', SourceChoice.forget);
      expect((await read('acct:a')).status.conflictCount, 1);
    });

    test('an item not named, a new item or a saved one is not remembered; '
        'no key is asked without an answer', () async {
      adapter.records = [_rec('a'), _rec('b', day: '2026-12-17')];
      typed();
      final b = await read('acct:a');
      expect(keys.asked, isEmpty);
      final same = await strip.keepExisting(
        b,
        ownerRefNow: 'acct:a',
        itemIds: {'src:healthkit:b', 'nothing'},
      );
      expect(identical(same, b), isTrue);
      expect((await store.get('acct:a', 'healthkit'))!.kept, isEmpty);
      expect(keys.asked, isEmpty);
    });
  });

  test(
    'a saved record that names the ref is known (rule 1, second half)',
    () async {
      adapter.records = [_rec('a')];
      kind.typed[('acct:a', '2026-12-18')] = [
        ExistingRecord(
          recordId: 'r1',
          kindId: 'steps_t',
          summary: '2026-12-18',
          sourceRef: _rec('a').ref,
        ),
      ];
      final b = await read('acct:a');
      expect(b.items, isEmpty);
      expect(b.known, 1);
    },
  );

  test('two records of one read for the same thing are one item with two '
      'alternatives (Watch and phone)', () async {
    adapter.records = [
      _rec('w', origin: 'Watch'),
      _rec('p', origin: 'Phone', value: 4100),
    ];
    final b = await read('acct:a');
    expect(b.items.single.alternatives, hasLength(2));
    expect(b.items.single.source!.origin, 'Watch');
  });

  test('owner: a read of A never shows or writes in B; status rows per '
      'owner; a choose by B writes nothing', () async {
    adapter.records = [_rec('a')];
    final a = await read('acct:a');
    final byB = await strip.chooseAll(a, ownerRefNow: 'acct:b');
    expect(byB.items.single.note, StripNote.foreignOwner);
    expect(await fam.count('acct:a') + await fam.count('acct:b'), 0);
    await strip.chooseAll(a, ownerRefNow: 'acct:a');
    final b = await read('acct:b');
    expect(b.items, hasLength(1), reason: 'B never wrote it');
    expect(await store.get('acct:b', 'healthkit'), isNotNull);
    expect((await store.get('acct:a', 'healthkit'))!.newCount, 1);
    active = 'acct:b';
    final bSaved = await strip.chooseAll(b, ownerRefNow: 'acct:b');
    expect(bSaved.items.single.state, StripItemState.saved);
    expect([await fam.count('acct:a'), await fam.count('acct:b')], [1, 1]);
  });

  test(
    'cancel gives no item, status cancelled, last finished time kept',
    () async {
      await read('acct:a');
      adapter.cancelDuringRead = true;
      final b = await read('acct:a');
      expect(b.items, isEmpty);
      expect(b.status.state, SourceState.cancelled);
      expect(b.status.lastReadAt!.isAtSameMomentAs(_readAt), isTrue);
    },
  );

  test('a cancelled first read leaves no row: the source is not connected '
      'by it', () async {
    adapter.cancelDuringRead = true;
    final b = await read('acct:a');
    expect(b.status.state, SourceState.cancelled);
    expect(await store.get('acct:a', 'healthkit'), isNull);
  });

  test('refused type gives no record, others still come (partial)', () async {
    adapter.grants = const {
      'steps': TypeAccess.granted,
      'sleep': TypeAccess.refused,
    };
    final b = await read('acct:a', types: {'steps', 'sleep'});
    expect(b.status.state, SourceState.partial);
    expect(b.items, hasLength(2));
    expect(b.rejects.single.reason, kRejectTypeNotGranted);
  });

  test('unknown source: error status, nothing read', () async {
    final b = await strip.read('file:x', _req('acct:a'), SourceCancelFlag());
    expect(b.status.state, SourceState.error);
    expect(b.status.errorCode, kRejectNoAdapter);
  });

  test(
    'forget empties the status row, never a saved record; pause is kept',
    () async {
      adapter.records = [_rec('a')];
      await strip.chooseAll(await read('acct:a'), ownerRefNow: 'acct:a');
      await strip.choose('acct:a', 'healthkit', SourceChoice.pause);
      expect(
        (await store.get('acct:a', 'healthkit'))!.choice,
        SourceChoice.pause,
      );
      await strip.choose('acct:a', 'healthkit', SourceChoice.forget);
      expect(await store.get('acct:a', 'healthkit'), isNull);
      expect(await fam.count('acct:a'), 1);
    },
  );

  test('status JSON keeps counts, times, access and choice; no value', () {
    final s = SourceStatus(
      sourceId: 'healthkit',
      state: SourceState.partial,
      lastReadAt: _readAt,
      access: const {'steps': TypeAccess.granted},
      newCount: 2,
      knownCount: 3,
      undoneCount: 1,
      conflictCount: 1,
      rejectCount: 4,
      choice: SourceChoice.pause,
      kept: const {'ab': 'cd'},
    );
    final j = sourceStatusToJson(s);
    final back = sourceStatusFromJson(
      jsonDecode(jsonEncode(j)) as Map<String, Object?>,
    )!;
    expect(sourceStatusToJson(back), j);
    expect(back.kept, {'ab': 'cd'});
    expect(sourceStatusFromJson(const {'sourceId': 1}), isNull);
  });

  test('a failing platform gives an error status, no item', () async {
    await read('acct:a');
    adapter.fail = true;
    final b = await read('acct:a');
    expect(b.items, isEmpty);
    expect(b.status.state, SourceState.error);
    expect(b.status.errorCode, kErrorReadFailed);
    expect((await store.get('acct:a', 'healthkit'))!.state, SourceState.error);
  });

  test('changed at the source: a saved record names the ref but is no longer '
      'the same: a conflict with replace, never a second record', () async {
    adapter.records = [_rec('a')];
    kind.typed[('acct:a', '2026-12-18')] = [
      ExistingRecord(
        recordId: 'r1',
        kindId: 'steps_t',
        summary: 'older value',
        sourceRef: _rec('a').ref,
      ),
    ];
    final b = await read('acct:a');
    expect(b.items.single.duplicate, SourceDuplicate.likely);
    expect(b.items.single.existing!.recordId, 'r1');
    expect(b.known, 0);
  });

  test('changed at the source after it was written: a conflict with the '
      'written record, replace updates it, never a second record', () async {
    adapter.records = [_rec('a')];
    await strip.chooseAll(await read('acct:a'), ownerRefNow: 'acct:a');
    expect(await fam.count('acct:a'), 1);
    adapter.records = [_rec('a', value: 5000)];
    final b = await read('acct:a');
    final c = b.items.single;
    expect(c.duplicate, SourceDuplicate.likely);
    expect(c.existing!.sourceRef, _rec('a').ref);
    expect([b.status.knownCount, b.status.conflictCount], [0, 1]);
    final saved = await strip.chooseAll(
      b.withItems([c.copyWith(conflict: ConflictChoice.replace)]),
      ownerRefNow: 'acct:a',
    );
    expect(saved.items.single.state, StripItemState.saved);
    expect(await fam.count('acct:a'), 1);
    final again = await read('acct:a');
    expect(again.items, isEmpty);
    expect(again.known, 1);
  });

  test(
    'a repeat of one ref is a reject "repeat", so the counts add up',
    () async {
      adapter.records = [_rec('a'), _rec('a')];
      final b = await read('acct:a');
      expect(b.items, hasLength(1));
      expect(b.rejects.single.reason, kRejectRepeat);
      expect(b.status.newCount + b.status.rejectCount, 2);
    },
  );

  test('Watch and phone in one item: after choose, a new read has 0 new, '
      '0 conflicts, both known', () async {
    adapter.records = [
      _rec('w', origin: 'Watch'),
      _rec('p', origin: 'Phone', value: 4100),
    ];
    await strip.chooseAll(await read('acct:a'), ownerRefNow: 'acct:a');
    expect(await fam.count('acct:a'), 1);
    final b = await read('acct:a');
    expect(b.items, isEmpty);
    expect([b.status.newCount, b.status.conflictCount, b.known], [0, 0, 2]);
  });

  test('Watch and phone with the same steps: the phone meets the written '
      'Watch record, still known with it, no conflict', () async {
    adapter.records = [_rec('w', origin: 'Watch'), _rec('p', origin: 'Phone')];
    await strip.chooseAll(await read('acct:a'), ownerRefNow: 'acct:a');
    expect(await fam.count('acct:a'), 1);
    final b = await read('acct:a');
    expect(b.items, isEmpty);
    expect([b.status.newCount, b.status.conflictCount, b.known], [0, 0, 2]);
  });

  test(
    'replace changes the existing record in one journaled write; undo '
    'restores it; the journal row says import and names the source',
    () async {
      await db
          .into(db.records)
          .insert(
            RecordsCompanion.insert(
              id: 'r1',
              ownerRef: const Value('acct:a'),
              sourceRef: 'typed/r1',
              kind: 'steps_t',
              kindVersion: 1,
              occurredAt: 1,
              recordedAt: 1,
              localDay: '2026-12-18',
              utcOffsetMinutes: 180,
              source: 'chat',
              payload: jsonEncode({'steps': 1000}),
            ),
          );
      adapter.records = [_rec('a')];
      kind.typed[('acct:a', '2026-12-18')] = const [
        ExistingRecord(
          recordId: 'r1',
          kindId: 'steps_t',
          summary: '2026-12-18',
        ),
      ];
      final b = await read('acct:a');
      final rep = b.withItems([
        b.items.single.copyWith(conflict: ConflictChoice.replace),
      ]);
      final saved = await strip.chooseAll(rep, ownerRefNow: 'acct:a');
      expect(saved.items.single.state, StripItemState.saved);
      Future<String> payload() async => (await (db.select(
        db.records,
      )..where((t) => t.id.equals('r1'))).getSingle()).payload;
      expect(jsonDecode(await payload())['steps'], 4200);
      expect(await fam.count('acct:a'), 1);
      final j = await db
          .customSelect('SELECT journal_id, source, op FROM write_journals')
          .get();
      expect(j.single.read<String>('source'), 'import');
      expect(j.single.read<String>('op'), 'update');
      expect(
        j.single.read<String>('journal_id'),
        'j-src:acct:a:healthkit:a:1:replace',
      );
      await strip.undoAll(saved, ownerRefNow: 'acct:a');
      expect(jsonDecode(await payload())['steps'], 1000);
    },
  );

  test('off: the strip switch is off and the app gets no source', () {
    expect(kSourceStrip, isFalse);
    expect(Sources.live().all, isEmpty);
    final on = _Adapter(const []);
    expect(
      Sources.liveFrom(stripOn: true, sliceOn: false, listed: [on]).all,
      isEmpty,
    );
    expect(
      Sources.liveFrom(stripOn: true, sliceOn: true, listed: [on]).all,
      isEmpty,
      reason: 'release off',
    );
    expect(Sources.forTest([on]).byId('healthkit'), same(on));
    expect(Sources.forTest([on]).byId('x'), isNull);
  });
}

List<SourceRecord> _samples() => [
  _rec('a'),
  _rec('b', day: '2026-12-17'),
  _rec('c', day: '2026-12-16'),
  _rec('s', type: 'sleep', value: 7),
];

// L2-161 — undo of a whole import run: one plan per run, kept before the
// first record is touched and carried out through the journal. A record the
// person changed after the import stays and is counted for them; a cut in
// the middle goes on with the rest; nothing is undone twice; another owner
// neither sees nor carries on a plan.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/sources/import_run_undo.dart';
import 'package:lifeos/application/sources/source_status_store.dart';
import 'package:lifeos/application/sources/source_strip.dart';
import 'package:lifeos/application/sources/sources.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/sources/journal_source_memory.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/sources/source_adapter.dart';
import 'package:lifeos/domain/sources/source_types.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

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
  List<SourcedField> get fields => [
    SourcedField(key: 'day', spec: const DaySpec(), value: day),
  ];
  @override
  Proposal withField(String key, Object? value) => this;
  @override
  Map<String, Object?> toJson() => {'day': day, 'steps': value};
  @override
  SourceRecordRef? get source => ref;
}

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

  Future<List<RecordRow>> rows(String owner) =>
      (db.select(db.records)..where((t) => t.ownerRef.equals(owner))).get();
}

class _Writer implements KindWriter {
  _Writer(this.db);
  final AppDatabase db;
  final settled = <(String, String)>[];

  @override
  Future<KindWriteResult> write(Proposal p, KindWriteContext c) async {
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
    return KindWriteResult(
      r.duplicate
          ? StoryWriteStatus.duplicate
          : (r.ok ? StoryWriteStatus.applied : StoryWriteStatus.failed),
      journalId: r.journalId,
      recordId: c.recordId,
    );
  }

  @override
  Future<void> settle(String ownerRef, String day) async =>
      settled.add((ownerRef, day));
}

class _Kind implements StoryKind {
  _Kind(this._writer);
  final _Writer _writer;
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
}

class _Adapter implements SourceAdapter {
  _Adapter(this.records);
  List<SourceRecord> records;
  @override
  SourceId get sourceId => 'file:daylio';
  @override
  KindRelease get release => KindRelease.off;
  @override
  Set<String> get types => const {'steps'};
  @override
  Future<Map<String, TypeAccess>> access(Set<String> t) async => const {};
  @override
  Future<Map<String, TypeAccess>> askAccess(Set<String> t) async => const {};
  @override
  Future<SourceRead> read(SourceReadRequest r, SourceCancel cancel) async =>
      SourceRead(sourceId: sourceId, readAt: _readAt, records: records);
  @override
  Proposal? toProposal(SourceRecord rec, List<StoryKind> kinds) =>
      _Steps(rec.ref, rec.day, rec.value! as int);
  @override
  String rejectReason(SourceRecord rec) => 'no_target_yet';
}

class _Keys implements SourceRowKeys {
  @override
  Future<List<int>> keyFor(String ownerRef) async =>
      List<int>.generate(32, (i) => ownerRef.codeUnits.last + i);
}

/// The real gate, counting undos; [before] runs before each undo (a cut or
/// a sign-in meanwhile), [answer] may stand in for the gate's answer.
class _Gate implements JournaledWriter {
  _Gate(this.inner);
  final JournaledWriter inner;
  var undos = 0;
  void Function(int n)? before;
  UndoResult? Function(String journalId)? answer;

  @override
  Future<WriteResult> run(TxWrite w, Future<void> Function() apply) =>
      inner.run(w, apply);

  @override
  Future<UndoResult> undo(String journalId, {required String ownerRef}) async {
    before?.call(undos);
    final a = answer?.call(journalId);
    if (a != null) return a;
    undos++;
    return inner.undo(journalId, ownerRef: ownerRef);
  }
}

/// A store whose [cutAt]-th put fails, as a process cut after the gate's
/// undo and before the plan knows it.
class _CutStore extends MemoryRunUndoStore {
  int? cutAt;
  @override
  Future<void> put(RunUndoPlan plan) async {
    if (cutAt != null && puts + 1 == cutAt) {
      cutAt = null;
      throw StateError('cut');
    }
    await super.put(plan);
  }
}

class _Origins implements StoryOriginStore {
  final forgotten = <String>[];
  @override
  Future<void> forget(String ownerRef, String journalId) async =>
      forgotten.add(journalId);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

SourceRecord _rec(String id, String day, int value) => SourceRecord(
  ref: SourceRecordRef(
    sourceId: 'file:daylio',
    externalId: id,
    readAt: _readAt,
  ),
  type: 'steps',
  day: day,
  value: value,
);

void main() {
  late AppDatabase db;
  late _Family fam;
  late _Writer writer;
  late _Gate gate;
  late SourceStrip strip;
  late StoryKinds kinds;
  late _CutStore plans;
  late _Origins origins;
  var active = 'acct:a';

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    fam = _Family(db);
    writer = _Writer(db);
    active = 'acct:a';
    gate = _Gate(DriftJournaledWriter(db, families: {fam.kind: fam}));
    kinds = StoryKinds.forTest([_Kind(writer)]);
    plans = _CutStore();
    origins = _Origins();
    strip = SourceStrip(
      sources: Sources.forTest([
        _Adapter([
          _rec('a', '2026-12-16', 1000),
          _rec('b', '2026-12-17', 2000),
          _rec('c', '2026-12-17', 3000),
        ]),
      ]),
      kinds: kinds,
      status: MemorySourceStatusStore(),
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
      keys: _Keys(),
    );
  });
  tearDown(() => db.close());

  ImportRunUndo undoer({int progressEvery = 1}) => ImportRunUndo(
    kinds: kinds,
    store: plans,
    progressEvery: progressEvery,
    activeOwner: () => active,
    gate: () => gate,
    origins: () => origins,
  );

  Future<SourceBatch> read(String owner) => strip.read(
    'file:daylio',
    SourceReadRequest(
      ownerRef: owner,
      types: const {'steps'},
      from: DateTime(2026, 12, 1),
      to: DateTime(2026, 12, 19),
    ),
    SourceCancelFlag(),
  );

  Future<SourceBatch> imported(String owner) async =>
      strip.chooseAll(await read(owner), ownerRefNow: owner);

  Future<int> undoRows() async =>
      (await db
              .customSelect(
                "SELECT COUNT(*) AS n FROM write_journals WHERE journal_id LIKE 'j-undo-%'",
              )
              .getSingle())
          .read<int>('n');

  /// The person changes record [ext] after the import (another write).
  Future<void> changeLater(String owner, String ext) async {
    final row = (await fam.rows(
      owner,
    )).singleWhere((r) => r.sourceRef.endsWith('/$ext'));
    await gate.run(
      TxWrite(
        kind: 'steps_t',
        op: WriteOp.update,
        recordId: row.id,
        ownerRef: owner,
        source: WriteSource.ui,
        occurredAt: 2,
        idempotencyKey: 'edit-$ext',
      ),
      () => (db.update(db.records)..where((t) => t.id.equals(row.id))).write(
        const RecordsCompanion(payload: Value('{"steps":2500}')),
      ),
    );
  }

  test('the whole run is undone; a record changed later stays with the '
      'person\'s value and is counted; derived rows settled once per day; '
      'the next read counts the undone ones', () async {
    final b = await imported('acct:a');
    expect(b.items.where((i) => i.state == StripItemState.saved), hasLength(3));
    await changeLater('acct:a', 'b');
    writer.settled.clear();
    final r = (await undoer().undoBatch(b, ownerRefNow: 'acct:a'))!;
    expect([r.undone, r.keptChanged, r.open, r.finished], [2, 1, 0, true]);
    final left = await fam.rows('acct:a');
    expect(left.single.sourceRef, 'file:daylio/b');
    expect(left.single.payload, '{"steps":2500}');
    expect(writer.settled.toSet(), {
      ('acct:a', '2026-12-16'),
      ('acct:a', '2026-12-17'),
    });
    expect(writer.settled, hasLength(2));
    expect(origins.forgotten, hasLength(2));
    final again = await read('acct:a');
    expect(again.items, isEmpty);
    expect([again.status.knownCount, again.status.undoneCount], [3, 2]);
  });

  test('the plan stands before the first record is touched; the same run '
      'asked again touches nothing and answers as it stands', () async {
    final b = await imported('acct:a');
    var keptFirst = -1;
    gate.before = (n) {
      if (n == 0) keptFirst = plans.puts;
    };
    final u = undoer();
    final first = (await u.undoBatch(b, ownerRefNow: 'acct:a'))!;
    expect(first.undone, 3);
    expect(keptFirst, 1, reason: 'the plan is kept before the first undo');
    // The finished plan is dropped; asked again, the gate answers every
    // record as undone before: nothing twice, the counts stay true.
    expect(await plans.all('acct:a'), isEmpty);
    final second = (await u.undoBatch(b, ownerRefNow: 'acct:a'))!;
    expect([second.undone, second.finished], [3, true]);
    expect(await undoRows(), 3);
  });

  test('a cut in the middle goes on at the next start with the rest; each '
      'record is undone once', () async {
    final b = await imported('acct:a');
    gate.before = (n) {
      if (n == 1) throw StateError('cut');
    };
    await expectLater(
      undoer().undoBatch(b, ownerRefNow: 'acct:a'),
      throwsStateError,
    );
    expect(await fam.rows('acct:a'), hasLength(2));
    final kept = (await plans.all('acct:a')).single;
    expect([kept.count(RunUndoMark.undone), kept.finished], [1, false]);
    gate.before = null;
    final resumed = await undoer().resume(ownerRefNow: 'acct:a');
    expect(resumed.single.undone, 3);
    expect(resumed.single.finished, isTrue);
    expect(await fam.rows('acct:a'), isEmpty);
    expect(await undoRows(), 3);
    expect(await undoer().resume(ownerRefNow: 'acct:a'), isEmpty);
  });

  test('a cut after the gate undid a record but before the plan knew it: '
      'the record is not undone twice and counts once', () async {
    final b = await imported('acct:a');
    // put 1: the plan before the first undo; put 2: after it.
    plans.cutAt = 2;
    await expectLater(
      undoer().undoBatch(b, ownerRefNow: 'acct:a'),
      throwsStateError,
    );
    expect(await undoRows(), 1);
    expect((await plans.all('acct:a')).single.count(RunUndoMark.undone), 0);
    final r = (await undoer().resume(ownerRefNow: 'acct:a')).single;
    expect([r.undone, r.finished], [3, true]);
    expect(await undoRows(), 3);
    expect(await fam.rows('acct:a'), isEmpty);
  });

  test('a storage error leaves the record open, never dropped; the next '
      'resume finishes it', () async {
    final b = await imported('acct:a');
    writer.settled.clear();
    final failing = b.items.first.journalId;
    gate.answer = (j) =>
        j == failing ? const UndoResult(UndoStatus.failed) : null;
    final r = (await undoer().undoBatch(b, ownerRefNow: 'acct:a'))!;
    expect([r.undone, r.open, r.finished], [2, 1, false]);
    expect(writer.settled, isEmpty);
    gate.answer = null;
    final done = (await undoer().resume(ownerRefNow: 'acct:a')).single;
    expect([done.undone, done.open, done.finished], [3, 0, true]);
  });

  test('another owner: asked for or signed in, nothing is touched; a sign-in '
      'meanwhile stops the run and the owner carries it on later', () async {
    final b = await imported('acct:a');
    final other = await undoer().undoBatch(b, ownerRefNow: 'acct:b');
    expect(other!.notOwner, isTrue);
    active = 'acct:b';
    final signedIn = await undoer().undoBatch(b, ownerRefNow: 'acct:a');
    expect(signedIn!.notOwner, isTrue);
    expect(gate.undos, 0);
    expect(await plans.all('acct:a'), isEmpty);

    active = 'acct:a';
    // Signed in while the second undo runs: the third is not started.
    gate.before = (n) {
      if (n == 1) active = 'acct:b';
    };
    final cut = (await undoer().undoBatch(b, ownerRefNow: 'acct:a'))!;
    expect([cut.undone, cut.open, cut.finished], [2, 1, false]);
    gate.before = null;
    expect(await undoer().resume(ownerRefNow: 'acct:b'), isEmpty);
    expect(await plans.all('acct:b'), isEmpty);
    active = 'acct:a';
    final r = (await undoer().resume(ownerRefNow: 'acct:a')).single;
    expect([r.undone, r.finished], [3, true]);
  });

  test('a record whose prior value is gone, or whose row is missing, stays '
      'and is counted; the run still finishes', () async {
    final b = await imported('acct:a');
    final ids = [for (final i in b.items) i.journalId];
    gate.answer = (j) => j == ids[0]
        ? const UndoResult(UndoStatus.expired)
        : j == ids[1]
        ? const UndoResult(UndoStatus.unknown)
        : null;
    final r = (await undoer().undoBatch(b, ownerRefNow: 'acct:a'))!;
    expect([r.undone, r.expired, r.missing, r.finished], [1, 1, 1, true]);
    expect(await fam.rows('acct:a'), hasLength(2));
  });

  test('progress is written every n marks, not after each record; a '
      'finished plan is dropped', () async {
    final b = await imported('acct:a');
    final r = (await undoer(
      progressEvery: 50,
    ).undoBatch(b, ownerRefNow: 'acct:a'))!;
    expect(r.undone, 3);
    expect(plans.puts, 1, reason: 'only the plan before the first undo');
    expect(await plans.all('acct:a'), isEmpty);
  });

  test('the run id hangs on owner, source and journal ids, not on their '
      'order; a batch that saved nothing has no plan', () async {
    expect(
      ImportRunUndo.runIdOf('acct:a', 's', ['j1', 'j2']),
      ImportRunUndo.runIdOf('acct:a', 's', ['j2', 'j1']),
    );
    expect(
      ImportRunUndo.runIdOf('acct:a', 's', ['j1']),
      isNot(ImportRunUndo.runIdOf('acct:b', 's', ['j1'])),
    );
    expect(ImportRunUndo.planOf(await read('acct:a')), isNull);
  });

  group('kept in the personal meta of the owner', () {
    late Map<String, Map<String, dynamic>> scopes;
    late PersonalMetaRunUndoStore store;

    setUp(() {
      scopes = {};
      store = PersonalMetaRunUndoStore(
        read: ({String? scope}) => scopes[scope] ?? {},
        write: (data, {String? scope}) async =>
            (scopes[scope!] ??= {}).addAll(data),
      );
    });

    RunUndoPlan plan(String owner, String run) => RunUndoPlan(
      runId: run,
      ownerRef: owner,
      sourceId: 'file:daylio',
      entries: const [
        RunUndoEntry(journalId: 'j1', kindId: 'steps_t', day: '2026-12-17'),
      ],
    );

    test('each owner sees only their plans; a plan naming another owner or '
        'one this version cannot read is never carried on', () async {
      await store.put(plan('acct:a', 'run:1'));
      await store.put(plan('guest', 'run:2'));
      expect((await store.all('acct:a')).map((p) => p.runId), ['run:1']);
      expect((await store.all('guest')).map((p) => p.runId), ['run:2']);
      expect(await store.get('acct:b', 'run:1'), isNull);
      scopes['a']![importUndoKey]['run:3'] = plan('acct:x', 'run:3').toJson();
      scopes['a']![importUndoKey]['run:4'] = {
        'run': 'run:4',
        'owner': 'acct:a',
      };
      scopes['a']![importUndoKey]['run:5'] = {
        ...plan('acct:a', 'run:5').toJson(),
        'entries': [
          {'m': 'open'},
        ],
      };
      expect((await store.all('acct:a')).map((p) => p.runId), ['run:1']);
      final back = (await store.get('acct:a', 'run:1'))!;
      expect(back.entries.single.day, '2026-12-17');
      expect(back.entries.single.mark, RunUndoMark.open);
      // Journal ids, kinds, days and marks only; no value of a record.
      expect(
        (scopes['a']![importUndoKey]['run:1']['entries'] as List).single.keys
            .toSet(),
        {'j', 'k', 'd', 'm'},
      );
    });
  });
}

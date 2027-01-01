// L2-081 — tasks through the real gate of the main database (in-memory
// SQLite, the record store, the task family beside the families of the
// list): one journaled write per choose, a done task closes the open one
// (the same record), undo restores exactly, a cut leaves nothing, the change
// of day loses nothing, another owner reads and writes nothing. Invented
// values only.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/application/story/kinds/task_story_port.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// A Tuesday evening.
final now = DateTime(2026, 3, 10, 21);
const today = '2026-03-10';

void main() {
  late AppDatabase db;
  late DriftJournaledWriter gate;
  late GateTaskStoryPort port;
  late TaskKind kind;
  late DateTime clock;
  TxStep? cut;

  String owner() => FinanceOwnerRefs.forScope(ScopeService.currentScope());

  StoryInput story(
    String text, {
    String id = 'in-1',
    String lang = 'tr',
    DateTime? at,
  }) => StoryInput(
    inputId: id,
    text: text,
    ownerRef: owner(),
    writtenAt: at ?? now,
    appLanguage: lang,
  );

  StoryCommit commit() => StoryCommit(
    kinds: StoryKinds.forTest([kind]),
    activeOwner: owner,
    isUndone: (j) async =>
        (await db.select(db.writeJournals).get()).any((r) => r.undoOf == j),
    gate: () => gate,
  );

  /// Proposed and prepared (the open task a done one closes is found).
  Future<StripItem> item(
    String text, {
    String id = 'in-1',
    String lang = 'tr',
    DateTime? at,
  }) async {
    final it = proposeStory(story(text, id: id, lang: lang, at: at), [
      kind,
    ], now: at ?? now).single;
    return commit().prepare(it, at ?? now);
  }

  Future<Map<String, Map<String, num>>> totals([String day = today]) =>
      readTotals(kind.totals, TotalQuery(ownerRef: owner(), day: day));

  Future<List<RecordRow>> rows() => db.select(db.records).get();
  Future<List<WriteJournalRow>> journal() => db.select(db.writeJournals).get();
  Map<String, Object?> payload(RecordRow r) =>
      Map<String, Object?>.from(jsonDecode(r.payload) as Map);

  setUp(() async {
    AccountSwitchBarrier.debugReset();
    ScopeService.setCurrentUserId('synthetic-a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    cut = null;
    clock = now;
    gate = DriftJournaledWriter(
      db,
      // The task family is one of the registered families since L2-081.
      families: writeFamilies(db),
      cutAt: (s) {
        if (s == cut) throw StateError('cut at ${s.name}');
      },
    );
    port = GateTaskStoryPort(db, clock: () => clock);
    kind = TaskKind(port: port);
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  test('an open task: one record, one journal row; choose twice is the same '
      'record; undo takes it back exactly', () async {
    expect(await totals(), {'task.open': {}, 'task.done': {}});
    final saved = await commit().choose(
      await item('bugün raporu yaz'),
      ownerRefNow: owner(),
    );
    expect(saved.state, StripItemState.saved);
    final r = (await rows()).single;
    expect(
      (r.kind, r.kindVersion, r.ownerRef, r.localDay, r.deleted),
      (kTaskKind, 1, owner(), today, false),
    );
    expect(r.sourceRef, 'new/${r.id}');
    expect(payload(r), {
      'title': 'raporu yaz',
      'state': 'open',
      'due': today,
      'week': null,
      'doneOn': null,
    });
    final j = (await journal()).single;
    expect(
      (j.kind, j.op, j.status, j.ownerRef, j.recordId),
      (kTaskKind, 'create', 'applied', owner(), r.id),
    );
    expect(saved.journalId, j.journalId);
    // No value of the record in a plain column of the journal.
    for (final v in [j.kind, j.op, j.recordId, j.source, j.journalId]) {
      expect(v.contains('rapor'), isFalse);
    }
    expect(await totals(), {
      'task.open': {'count': 1},
      'task.done': {},
    });

    // Choose again under the same key: the same record, nothing new.
    final key = storyWriteKey(saved);
    final again = await kind.writer.write(
      saved.proposal,
      KindWriteContext(
        ownerRef: owner(),
        key: key,
        recordId: 'task:$key',
        source: WriteSource.ui,
        occurredAt: now,
        gate: gate,
      ),
    );
    expect(again.status, StoryWriteStatus.duplicate);
    expect(again.journalId, j.journalId);
    expect(await rows(), hasLength(1));

    final undone = await commit().undo(saved, ownerRefNow: owner());
    expect(undone.state, StripItemState.undone);
    expect(await rows(), isEmpty);
    expect(await totals(), {'task.open': {}, 'task.done': {}});
    final second = await commit().undo(undone, ownerRefNow: owner());
    expect(second.note, StripNote.duplicate);
    expect(
      (await gate.undo(j.journalId, ownerRef: owner())).status,
      UndoStatus.duplicate,
    );
  });

  test('done closes the open task: the same record becomes done, never a '
      'second; undo makes it open again', () async {
    final planned = await commit().choose(
      await item('yarın raporu yaz'),
      ownerRefNow: owner(),
    );
    expect(planned.state, StripItemState.saved);
    final id = (await rows()).single.id;
    final before = (await rows()).single;
    expect(await totals('2026-03-11'), {
      'task.open': {'count': 1},
      'task.done': {},
    });

    final doneItem = await item('raporu bitirdim', id: 'in-2');
    expect((doneItem.proposal as TaskProposal).closes, id);
    final done = await commit().choose(doneItem, ownerRefNow: owner());
    expect(done.state, StripItemState.saved);
    final r = (await rows()).single;
    expect(r.id, id);
    expect(payload(r)['state'], 'done');
    expect(payload(r)['doneOn'], today);
    expect(payload(r)['title'], 'raporu yaz');
    expect(r.revision, 2);
    final j = (await journal()).last;
    expect((j.op, j.recordId, j.kind), ('update', id, kTaskKind));
    expect(await totals(), {
      'task.open': {},
      'task.done': {'count': 1},
    });
    expect(await totals('2026-03-11'), {'task.open': {}, 'task.done': {}});

    // Undo of the close: the open task as it was, the totals as before.
    await commit().undo(done, ownerRefNow: owner());
    final back = (await rows()).single;
    expect(back.toJson(), before.toJson());
    expect(await totals(), {'task.open': {}, 'task.done': {}});
    expect(await totals('2026-03-11'), {
      'task.open': {'count': 1},
      'task.done': {},
    });
  });

  test('done with no open task of that name: a done task of its own on that '
      'day; an open one of another name stays open', () async {
    await commit().choose(await item('bugün annemi ara'), ownerRefNow: owner());
    final done = await commit().choose(
      await item('dün raporu bitirdim', id: 'in-2'),
      ownerRefNow: owner(),
    );
    expect(done.state, StripItemState.saved);
    final all = await rows();
    expect(all, hasLength(2));
    final d = all.firstWhere((r) => payload(r)['state'] == 'done');
    expect((d.localDay, payload(d)['doneOn']), ('2026-03-09', '2026-03-09'));
    expect(await totals('2026-03-09'), {
      'task.open': {},
      'task.done': {'count': 1},
    });
    expect(await totals(), {
      'task.open': {'count': 1},
      'task.done': {},
    });
  });

  test('nothing lost at the change of day: an open task of an earlier day is '
      'still open on the days after', () async {
    await commit().choose(await item('bugün raporu yaz'), ownerRefNow: owner());
    for (final day in ['2026-03-11', '2026-03-20', '2027-01-01']) {
      expect((await totals(day))['task.open'], {'count': 1}, reason: day);
    }
    // Not before its due day.
    expect((await totals('2026-03-09'))['task.open'], isEmpty);
    // A week task is due on the week's last day.
    await commit().choose(
      await item('bu hafta sunumu bitir', id: 'in-2'),
      ownerRefNow: owner(),
    );
    final w = (await rows()).firstWhere((r) => payload(r)['week'] != null);
    expect((w.localDay, payload(w)['week']), ('2026-03-15', '2026-W11'));
    expect((await totals('2026-03-15'))['task.open'], {'count': 2});
  });

  test('a story of 23:59 chosen after midnight keeps its day; a cut at '
      'midnight and a try the next day write it once, on that day', () async {
    final late = DateTime(2026, 3, 10, 23, 59);
    clock = DateTime(2026, 3, 11, 0, 1);
    cut = TxStep.afterJournal;
    final first = await commit().choose(
      await item('bugün raporu yaz', at: late),
      ownerRefNow: owner(),
    );
    expect(first.state, isNot(StripItemState.saved));
    expect(await rows(), isEmpty);
    expect(await journal(), isEmpty);
    cut = null;
    clock = DateTime(2026, 3, 11, 9);
    // The strip checks the item again with the new day's clock.
    final rechecked = await commit().prepare(first, clock);
    expect(rechecked.problems, isEmpty);
    final second = await commit().choose(rechecked, ownerRefNow: owner());
    expect(second.state, StripItemState.saved);
    final r = (await rows()).single;
    expect((r.localDay, payload(r)['due']), (today, today));
    expect(payload(r)['state'], 'open');
    expect((await journal()).single.status, 'applied');
    // Open on its day and on the day after.
    expect((await totals())['task.open'], {'count': 1});
    expect((await totals('2026-03-11'))['task.open'], {'count': 1});

    // A done story of 23:59 chosen after midnight is done on its own day.
    final done = await commit().choose(
      await item('raporu bitirdim', id: 'in-2', at: late),
      ownerRefNow: owner(),
    );
    expect(done.state, StripItemState.saved);
    expect(payload((await rows()).single)['doneOn'], today);
    expect((await totals())['task.done'], {'count': 1});
    expect((await totals('2026-03-11'))['task.done'], isEmpty);
  });

  for (final step in [
    TxStep.afterRead,
    TxStep.afterApply,
    TxStep.afterJournal,
  ]) {
    test(
      'a cut at ${step.name} leaves nothing; the next try writes once',
      () async {
        cut = step;
        final first = await commit().choose(
          await item('yarın raporu yaz'),
          ownerRefNow: owner(),
        );
        expect(first.state, isNot(StripItemState.saved));
        expect(await rows(), isEmpty);
        expect(await journal(), isEmpty);
        cut = null;
        final second = await commit().choose(first, ownerRefNow: owner());
        expect(second.state, StripItemState.saved);
        expect(await rows(), hasLength(1));

        // The close too: a cut leaves the task open.
        cut = step;
        final d1 = await commit().choose(
          await item('raporu bitirdim', id: 'in-2'),
          ownerRefNow: owner(),
        );
        expect(d1.state, isNot(StripItemState.saved));
        expect(payload((await rows()).single)['state'], 'open');
        expect(await journal(), hasLength(1));
        cut = null;
        final d2 = await commit().choose(d1, ownerRefNow: owner());
        expect(d2.state, StripItemState.saved);
        expect(await rows(), hasLength(1));
        expect(payload((await rows()).single)['state'], 'done');
      },
    );
  }

  test('R2-7 a close of a task done meanwhile writes nothing new: the same '
      'task, answered as a duplicate of its close', () async {
    await commit().choose(await item('yarın raporu yaz'), ownerRefNow: owner());
    final taskId = (await rows()).single.id;
    final a = await item('raporu bitirdim', id: 'in-2');
    final b = await item('raporu bitirdim', id: 'in-3');
    expect((b.proposal as TaskProposal).closes, taskId);
    final first = await commit().choose(a, ownerRefNow: owner());
    expect(first.state, StripItemState.saved);
    final late = await commit().choose(b, ownerRefNow: owner());
    expect(late.state, StripItemState.saved);
    expect(late.note, StripNote.duplicate);
    // It points to the close that made the task done.
    expect(late.journalId, first.journalId);
    final all = await rows();
    expect(all, hasLength(1));
    expect((all.single.id, payload(all.single)['state']), (taskId, 'done'));
    expect(await journal(), hasLength(2));
    // The writer's answer names the task.
    final key = storyWriteKey(late);
    final again = await kind.writer.write(
      late.proposal,
      KindWriteContext(
        ownerRef: owner(),
        key: '$key-x',
        recordId: 'task:$key-x',
        source: WriteSource.ui,
        occurredAt: now,
        gate: gate,
      ),
    );
    expect(
      (again.status, again.recordId),
      (StoryWriteStatus.duplicate, taskId),
    );
    expect(await rows(), hasLength(1));
    expect(await journal(), hasLength(2));
  });

  test('a close the person took away stays away: choose closes nothing and '
      'saves a done task of its own', () async {
    await commit().choose(await item('yarın raporu yaz'), ownerRefNow: owner());
    final open = (await rows()).single.id;
    final close = await item('raporu bitirdim', id: 'in-2');
    expect((close.proposal as TaskProposal).closes, open);
    final own = commit().fix(close, 'closes', null, now);
    final saved = await commit().choose(own, ownerRefNow: owner());
    expect(saved.state, StripItemState.saved);
    expect((saved.proposal as TaskProposal).closes, isNull);
    final all = {for (final r in await rows()) r.id: payload(r)['state']};
    expect(all, hasLength(2));
    expect(all[open], 'open');
  });

  test('a close shown to the person is the one written, also when a second '
      'task with the same words came meanwhile', () async {
    await commit().choose(await item('yarın raporu yaz'), ownerRefNow: owner());
    final shown = (await rows()).single.id;
    final close = await item('raporu bitirdim', id: 'in-2');
    await commit().choose(
      await item('cuma günü raporu yaz', id: 'in-3'),
      ownerRefNow: owner(),
    );
    expect(await rows(), hasLength(2));
    await commit().choose(close, ownerRefNow: owner());
    final all = {for (final r in await rows()) r.id: payload(r)['state']};
    expect(all, hasLength(2));
    expect(all[shown], 'done');
  });

  test('a stale close: the task to close was undone; choose writes one done '
      'task of its own, a second choose is the same', () async {
    final x = await commit().choose(
      await item('yarın raporu yaz'),
      ownerRefNow: owner(),
    );
    final close = await item('raporu bitirdim', id: 'in-2');
    expect((close.proposal as TaskProposal).closes, isNotNull);
    await commit().undo(x, ownerRefNow: owner());
    expect(await rows(), isEmpty);
    final saved = await commit().choose(close, ownerRefNow: owner());
    expect(saved.state, StripItemState.saved);
    final r = (await rows()).single;
    expect(
      (payload(r)['state'], payload(r)['title'], payload(r)['doneOn']),
      ('done', 'raporu', today),
    );
    final created = (await journal()).where((j) => j.recordId == r.id);
    expect(created.single.op, 'create');
    final key = storyWriteKey(saved);
    final again = await kind.writer.write(
      saved.proposal,
      KindWriteContext(
        ownerRef: owner(),
        key: key,
        recordId: 'task:$key',
        source: WriteSource.ui,
        occurredAt: now,
        gate: gate,
      ),
    );
    expect(again.status, StoryWriteStatus.duplicate);
    expect(await rows(), hasLength(1));
    // Undo takes the done task of its own back.
    await commit().undo(saved, ownerRefNow: owner());
    expect(await rows(), isEmpty);
  });

  test('two accounts: B never reads, closes or undoes A\'s tasks', () async {
    final a = owner();
    final saved = await commit().choose(
      await item('bugün raporu yaz'),
      ownerRefNow: a,
    );
    expect(saved.state, StripItemState.saved);
    ScopeService.setCurrentUserId('synthetic-b');
    final b = owner();
    expect(b, isNot(a));
    expect(await totals(), {'task.open': {}, 'task.done': {}});
    expect(await port.openTasks(a), isEmpty);
    expect(await port.openOn(a, today), isEmpty);
    expect(await port.doneOn(a, today), isEmpty);
    // B taps A's undo: refused, A's task stays.
    final refused = await commit().undo(saved, ownerRefNow: b);
    expect(refused.note, StripNote.foreignOwner);
    expect(await rows(), hasLength(1));
    // A write under A's owner while B is active: nothing written.
    final r = await kind.writer.write(
      saved.proposal,
      KindWriteContext(
        ownerRef: a,
        key: 'story:in-9:x:1',
        recordId: 'task:story:in-9:x:1',
        source: WriteSource.ui,
        occurredAt: now,
        gate: gate,
      ),
    );
    expect(r.status, StoryWriteStatus.foreignOwner);
    expect(await rows(), hasLength(1));
    // B's done sentence never closes A's open task.
    final bDone = await item('raporu bitirdim', id: 'in-b');
    expect((bDone.proposal as TaskProposal).closes, isNull);
    final written = await commit().choose(bDone, ownerRefNow: b);
    expect(written.state, StripItemState.saved);
    final all = await rows();
    expect(all, hasLength(2));
    expect(payload(all.firstWhere((x) => x.ownerRef == a))['state'], 'open');
    expect(all.where((x) => x.ownerRef == b), hasLength(1));
    // A done write that names A's task id under B: refused, nothing changed.
    final forged = (bDone.proposal as TaskProposal).closing(
      all.firstWhere((x) => x.ownerRef == a).id,
      'raporu yaz',
    );
    final f = await kind.writer.write(
      forged,
      KindWriteContext(
        ownerRef: b,
        key: 'story:in-f:x:1',
        recordId: 'task:story:in-f:x:1',
        source: WriteSource.ui,
        occurredAt: now,
        gate: gate,
      ),
    );
    // The gate refuses a record that names another owner before the change.
    expect(f.status, StoryWriteStatus.rejected);
    expect(
      payload((await rows()).firstWhere((x) => x.ownerRef == a))['state'],
      'open',
    );
    expect((await totals())['task.done'], {'count': 1});
    ScopeService.setCurrentUserId('synthetic-a');
    expect(await totals(), {
      'task.open': {'count': 1},
      'task.done': {},
    });
  });

  test('the strip\'s replace of a task told twice rewrites that record; '
      'undo restores it', () async {
    final first = await commit().choose(
      await item('yarın raporu yaz'),
      ownerRefNow: owner(),
    );
    expect(first.state, StripItemState.saved);
    final before = (await rows()).single;
    final p = (await item('cuma raporu yaz', id: 'in-2')).proposal;
    final r = await kind.writer.write(
      p,
      KindWriteContext(
        ownerRef: owner(),
        key: 'story:in-2:x:1:replace',
        recordId: before.id,
        source: WriteSource.ui,
        occurredAt: now,
        gate: gate,
        op: WriteOp.update,
        replaces: before.id,
      ),
    );
    expect(r.status, StoryWriteStatus.applied);
    final after = (await rows()).single;
    expect((after.id, after.localDay), (before.id, '2026-03-13'));
    expect(payload(after)['due'], '2026-03-13');
    await gate.undo(r.journalId!, ownerRef: owner());
    expect((await rows()).single.toJson(), before.toJson());
    // An update without the record it replaces is refused.
    final bad = await kind.writer.write(
      p,
      KindWriteContext(
        ownerRef: owner(),
        key: 'story:in-3:x:1',
        recordId: 'task:x',
        source: WriteSource.ui,
        occurredAt: now,
        gate: gate,
        op: WriteOp.update,
      ),
    );
    expect(bad.status, StoryWriteStatus.rejected);
  });

  test('the writer refuses what is asked, another kind, and works only with '
      'a port', () async {
    final p = (await item('yarın raporu yaz')).proposal;
    KindWriteContext ctx(String k) => KindWriteContext(
      ownerRef: owner(),
      key: k,
      recordId: 'task:$k',
      source: WriteSource.ui,
      occurredAt: now,
      gate: gate,
    );
    expect(
      (await TaskWriter().write(p, ctx('k1'))).status,
      StoryWriteStatus.noGate,
    );
    for (final (key, value) in [
      ('title', ''),
      ('title', 'x' * 121),
      ('day', 'nope'),
      ('state', 'nope'),
    ]) {
      expect(
        (await kind.writer.write(
          p.withField(key, value),
          ctx('k-$key'),
        )).status,
        StoryWriteStatus.rejected,
        reason: '$key $value',
      );
    }
    expect(await rows(), isEmpty);
    expect(await journal(), isEmpty);
    // A row of another kind under the same id is no task: never restored
    // over and never read as one.
    final family = TaskRecordFamily(db);
    expect(family.kind, kTaskKind);
    expect(await family.readOf(owner(), 'missing'), isNull);
    // An id alone names no record: two owners may hold the same one.
    expect(() => family.read('missing'), throwsUnsupportedError);
  });

  test('R2-8 "kilo aldım", "hata yaptım": saved only as the close of an open '
      'task of the same verb, never a done task alone', () async {
    KindWriteContext ctx(String k) => KindWriteContext(
      ownerRef: owner(),
      key: k,
      recordId: 'task:$k',
      source: WriteSource.ui,
      occurredAt: now,
      gate: gate,
    );
    final sctx = storyContextOf(story('x'), now);
    for (final text in ['Bu hafta kilo aldım', 'Hata yaptım']) {
      final it = await item(text);
      final p = it.proposal as TaskProposal;
      expect(p.closes, isNull, reason: text);
      expect(
        kind.validate(p, sctx),
        contains(const FieldProblem('state', 'closeOnly')),
        reason: text,
      );
      expect(
        (await kind.writer.write(p, ctx('k-$text'))).status,
        StoryWriteStatus.rejected,
        reason: text,
      );
      expect(
        (await commit().choose(it, ownerRefNow: owner())).state,
        isNot(StripItemState.saved),
        reason: text,
      );
    }
    expect(await rows(), isEmpty);
    expect(await journal(), isEmpty);
    // With an open task of the same verb it closes that task.
    await commit().choose(await item('bugün ödevi yap'), ownerRefNow: owner());
    final openId = (await rows()).single.id;
    final close = await item('ödevi yaptım', id: 'in-2');
    final cp = close.proposal as TaskProposal;
    expect(cp.closes, isNotNull);
    expect(kind.validate(cp, sctx), isEmpty);
    expect(
      (await commit().choose(close, ownerRefNow: owner())).state,
      StripItemState.saved,
    );
    final r = (await rows()).single;
    expect(r.id, openId);
    expect(payload(r)['state'], 'done');
  });
}

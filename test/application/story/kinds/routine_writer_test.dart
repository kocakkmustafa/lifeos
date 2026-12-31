// L2-082 — routine logs and new routines through the real gate of the main
// database (in-memory SQLite, the routine family of L2-042): one tap is one
// log row, a day already done gets no second row, undo restores exactly, a
// cut leaves nothing, another owner reads and writes nothing, a refused
// notification permission never touches the write, the story's day survives
// midnight, and the prepare step run again at choose writes what the person
// saw. Invented values only.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/routine_kind.dart';
import 'package:lifeos/application/story/kinds/routine_story_port.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

final now = DateTime(2026, 3, 10, 21);
const today = '2026-03-10';

void main() {
  late AppDatabase db;
  late DriftJournaledWriter gate;
  late GateRoutineStoryPort port;
  late RoutineKind kind;
  late DateTime clock;
  TxStep? cut;

  String owner() => OwnerAtWrite.now().ownerRef;

  StoryInput story(
    String text, {
    String id = 'in-1',
    DateTime? at,
    String lang = 'en',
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

  Future<StripItem> item(
    String text, {
    String id = 'in-1',
    DateTime? at,
    String lang = 'en',
  }) async {
    final it = proposeStory(story(text, id: id, at: at, lang: lang), [
      kind,
    ], now: at ?? now).single;
    return commit().prepare(it, at ?? now);
  }

  Future<Map<String, Map<String, num>>> totals([String day = today]) =>
      readTotals(kind.totals, TotalQuery(ownerRef: owner(), day: day));

  Future<List<RoutineData>> routines() => db.select(db.routines).get();
  Future<List<RoutineLogData>> logs() => db.select(db.routineLogs).get();
  Future<List<WriteJournalRow>> journal() => db.select(db.writeJournals).get();

  Future<String> ownRoutine(String name) async {
    final id = 'routine-${name.toLowerCase().replaceAll(' ', '-')}';
    await db
        .into(db.routines)
        .insert(
          RoutinesCompanion.insert(
            id: id,
            moduleType: 'life',
            name: name,
            frequency: 'daily',
            createdAt: now,
            updatedAt: now,
            ownerRef: Value(owner()),
          ),
        );
    return id;
  }

  KindWriteContext ctx(String key) => KindWriteContext(
    ownerRef: owner(),
    key: key,
    recordId: 'routine:$key',
    source: WriteSource.ui,
    occurredAt: now,
    gate: gate,
  );

  setUp(() async {
    AccountSwitchBarrier.debugReset();
    ScopeService.setCurrentUserId('synthetic-a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    cut = null;
    clock = now;
    gate = DriftJournaledWriter(
      db,
      families: writeFamilies(db),
      cutAt: (s) {
        if (s == cut) throw StateError('cut at ${s.name}');
      },
    );
    port = GateRoutineStoryPort(db, clock: () => clock);
    kind = RoutineKind(port: port);
  });

  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    await db.close();
  });

  test('a meditation: one log row with its minutes, one journal row; choose '
      'twice is the same row; undo restores every total exactly', () async {
    final id = await ownRoutine('Meditation');
    final before = await totals();
    expect(before, {
      'routine.done': {},
      'routine.skipped': {},
      'routine.min': {},
      'routine.active': {'count': 1},
    });
    final saved = await commit().choose(
      await item('I meditated for 15 minutes'),
      ownerRefNow: owner(),
    );
    expect(saved.state, StripItemState.saved);
    final l = (await logs()).single;
    expect(
      (l.routineId, l.date, l.completed, l.skipped, l.value),
      (id, today, true, false, 15.0),
    );
    final j = (await journal()).single;
    expect(
      (j.kind, j.op, j.status, j.ownerRef, j.recordId),
      (Kinds042.routineLog, 'create', 'applied', owner(), l.id),
    );
    expect(saved.journalId, j.journalId);
    // No value of the record in a plain column of the journal.
    for (final v in [j.kind, j.op, j.recordId, j.source, j.journalId]) {
      expect(v.toLowerCase().contains('medit'), isFalse);
    }
    expect(await totals(), {
      'routine.done': {'count': 1},
      'routine.skipped': {},
      'routine.min': {'min': 15},
      'routine.active': {'count': 1},
    });

    // The same tap again: one event.
    final again = await commit().choose(saved, ownerRefNow: owner());
    expect(again.note, StripNote.duplicate);
    final key = j.journalId.substring(2);
    final direct = await kind.writer.write(saved.proposal, ctx(key));
    expect(direct.status, StoryWriteStatus.duplicate);
    expect(direct.journalId, j.journalId);
    expect(await logs(), hasLength(1));

    final undone = await commit().undo(saved, ownerRefNow: owner());
    expect(undone.state, StripItemState.undone);
    expect(await logs(), isEmpty);
    expect(await totals(), before);
    expect(
      (await commit().undo(undone, ownerRefNow: owner())).note,
      StripNote.duplicate,
    );
    expect(
      (await gate.undo(j.journalId, ownerRef: owner())).status,
      UndoStatus.duplicate,
    );
  });

  test('a second story of the same routine on a done day: the existing log, '
      'never a doubled count', () async {
    await ownRoutine('Evening walk');
    final first = await commit().choose(
      await item('I did my evening walk'),
      ownerRefNow: owner(),
    );
    expect(first.state, StripItemState.saved);
    final second = await commit().choose(
      await item('I did my evening walk', id: 'in-2'),
      ownerRefNow: owner(),
    );
    expect(second.state, StripItemState.saved);
    expect(second.note, StripNote.duplicate);
    // Never the first story's journal row: the second item has none.
    expect(second.journalId, isNot(first.journalId));
    expect(await logs(), hasLength(1));
    expect(await journal(), hasLength(1));
    expect((await totals())['routine.done'], {'count': 1});
    // The undo of the second item takes nothing back: story 1's log stays.
    final undo2 = await commit().undo(second, ownerRefNow: owner());
    expect(undo2.state, isNot(StripItemState.undone));
    expect(await logs(), hasLength(1));
    expect((await totals())['routine.done'], {'count': 1});
    expect(await journal(), hasLength(1));
    // The answer names the existing log.
    final direct = await kind.writer.write(
      (await item('I did my evening walk', id: 'in-5')).proposal,
      ctx('story:in-5:x:1'),
    );
    expect(direct.status, StoryWriteStatus.duplicate);
    expect(direct.journalId, isNull);
    expect(direct.recordId, (await logs()).single.id);
    // A day logged by the screen without a journal row: still one row.
    await db.delete(db.routineLogs).go();
    await db.delete(db.writeJournals).go();
    await RoutineScreenLog(db).done(owner(), 'routine-evening-walk', today);
    final third = await kind.writer.write(
      (await item('I did my evening walk', id: 'in-3')).proposal,
      ctx('story:in-3:x:1'),
    );
    expect(third.status, StoryWriteStatus.duplicate);
    expect(await logs(), hasLength(1));
  });

  test('skipped is a skipped log, never completed; done after a skip wins, '
      'a skip after done is the existing log', () async {
    final id = await ownRoutine('Yoga');
    final skip = await commit().choose(
      await item('bugün yogayı pas geçtim', lang: 'tr'),
      ownerRefNow: owner(),
    );
    expect(skip.state, StripItemState.saved);
    final l = (await logs()).single;
    expect(
      (l.routineId, l.completed, l.skipped, l.value),
      (id, false, true, null),
    );
    expect((await totals())['routine.skipped'], {'count': 1});
    expect((await totals())['routine.done'], isEmpty);
    // A second skip of that day: the existing log.
    final skip2 = await commit().choose(
      await item('bugün yogayı pas geçtim', id: 'in-2', lang: 'tr'),
      ownerRefNow: owner(),
    );
    expect(skip2.note, StripNote.duplicate);
    expect(await logs(), hasLength(1));
    final done = await commit().choose(
      await item('just did my yoga', id: 'in-3'),
      ownerRefNow: owner(),
    );
    expect(done.state, StripItemState.saved);
    expect(await logs(), hasLength(2));
    expect((await totals())['routine.done'], {'count': 1});
    expect((await totals())['routine.skipped'], isEmpty);
    final skip3 = await commit().choose(
      await item('bugün yogayı pas geçtim', id: 'in-4', lang: 'tr'),
      ownerRefNow: owner(),
    );
    expect(skip3.note, StripNote.duplicate);
    expect(await logs(), hasLength(2));
  });

  test(
    'a new routine: frequency, minutes and reminder time as its own '
    'fields; undo removes it; a second of that name is the existing one',
    () async {
      final before = await totals();
      final saved = await commit().choose(
        await item(
          "hafta içi her gün 07:30'da 10 dakika meditasyon yapacağım",
          lang: 'tr',
        ),
        ownerRefNow: owner(),
      );
      expect(saved.state, StripItemState.saved);
      final r = (await routines()).single;
      expect(
        (r.name, r.frequency, r.frequencyType, r.specificDays, r.ownerRef),
        (
          'meditasyon',
          'specific_days',
          'weekly_specific_days',
          '[1,2,3,4,5]',
          owner(),
        ),
      );
      expect(jsonDecode(r.metadataJson), {
        'type': {'kind': 'duration', 'target': 10},
        'reminderTime': '07:30',
      });
      final j = (await journal()).single;
      expect((j.kind, j.op, j.recordId), (Kinds042.routine, 'create', r.id));
      expect((await totals())['routine.active'], {'count': 1});

      final daily = await commit().choose(
        await item('every evening stretch', id: 'in-2'),
        ownerRefNow: owner(),
      );
      expect(daily.state, StripItemState.saved);
      final s = (await routines()).firstWhere((x) => x.name == 'stretch');
      expect(
        (s.frequency, s.specificDays, s.metadataJson),
        ('daily', '[]', '{}'),
      );

      final twice = await commit().choose(
        await item('every morning stretch', id: 'in-3'),
        ownerRefNow: owner(),
      );
      expect(twice.note, StripNote.duplicate);
      expect(await routines(), hasLength(2));

      await commit().undo(daily, ownerRefNow: owner());
      await commit().undo(saved, ownerRefNow: owner());
      expect(await routines(), isEmpty);
      expect(await totals(), before);
    },
  );

  test('a refused notification permission cannot block the write: nothing '
      'in the write path reaches the notification layer (the source scan of '
      'routine_kind_test fails if the kind, its port or its writes import '
      'it); a routine with a reminder time and its log are written', () async {
    final saved = await commit().choose(
      await item('every weekday walk at 7:30'),
      ownerRefNow: owner(),
    );
    expect(saved.state, StripItemState.saved);
    final r = (await routines()).single;
    expect(jsonDecode(r.metadataJson), {'reminderTime': '07:30'});
    final log = await commit().choose(
      await item('I did my walk', id: 'in-2'),
      ownerRefNow: owner(),
    );
    expect(log.state, StripItemState.saved);
    expect(await logs(), hasLength(1));
  });

  test('midnight: a story of 23:59 chosen at 00:01 keeps its day', () async {
    await ownRoutine('Evening walk');
    final late = DateTime(2026, 3, 10, 23, 59);
    clock = DateTime(2026, 3, 11, 0, 1);
    final it = proposeStory(story('I did my evening walk', at: late), [
      kind,
    ], now: clock).single;
    final ready = await commit().prepare(it, clock);
    final saved = await commit().choose(
      ready,
      ownerRefNow: owner(),
      now: clock,
    );
    expect(saved.state, StripItemState.saved);
    expect((await logs()).single.date, today);
    expect((await totals())['routine.done'], {'count': 1});
    expect((await totals('2026-03-11'))['routine.done'], isEmpty);
  });

  for (final step in [
    TxStep.afterRead,
    TxStep.afterApply,
    TxStep.afterJournal,
  ]) {
    test(
      'a cut at ${step.name} leaves nothing; the next try writes once',
      () async {
        await ownRoutine('Meditation');
        final before = await totals();
        cut = step;
        final first = await commit().choose(
          await item('meditated 15 minutes'),
          ownerRefNow: owner(),
        );
        expect(first.state, isNot(StripItemState.saved));
        expect(await logs(), isEmpty);
        expect(await journal(), isEmpty);
        expect(await totals(), before);
        final plan = await commit().choose(
          await item('every evening stretch', id: 'in-2'),
          ownerRefNow: owner(),
        );
        expect(plan.state, isNot(StripItemState.saved));
        expect(await routines(), hasLength(1));
        cut = null;
        final second = await commit().choose(first, ownerRefNow: owner());
        expect(second.state, StripItemState.saved);
        expect(await logs(), hasLength(1));
        expect((await totals())['routine.min'], {'min': 15});
      },
    );
  }

  test('two accounts: B never gets A\'s log, totals or undo', () async {
    final a = owner();
    await ownRoutine('Yoga');
    final saved = await commit().choose(
      await item('just did my yoga'),
      ownerRefNow: a,
    );
    expect(saved.state, StripItemState.saved);
    ScopeService.setCurrentUserId('synthetic-b');
    final b = owner();
    expect(b, isNot(a));
    expect(await totals(), {
      'routine.done': {},
      'routine.skipped': {},
      'routine.min': {},
      'routine.active': {},
    });
    expect(await port.routines(a), isEmpty);
    expect(await port.logsOn(a, today), isEmpty);
    expect(await port.numbersOn(a, today), isEmpty);
    expect(
      (await commit().undo(saved, ownerRefNow: b)).note,
      StripNote.foreignOwner,
    );
    expect(await logs(), hasLength(1));
    // A write under A while B is active: nothing written.
    final r = await kind.writer.write(
      saved.proposal,
      KindWriteContext(
        ownerRef: a,
        key: 'story:in-2:x:1',
        recordId: 'routine:story:in-2:x:1',
        source: WriteSource.ui,
        occurredAt: now,
        gate: gate,
      ),
    );
    expect(r.status, StoryWriteStatus.foreignOwner);
    final plan = await kind.writer.write(
      proposeStory(
        StoryInput(
          inputId: 'in-3',
          text: 'every evening stretch',
          ownerRef: a,
          writtenAt: now,
        ),
        [kind],
        now: now,
      ).single.proposal,
      KindWriteContext(
        ownerRef: a,
        key: 'story:in-3:x:1',
        recordId: 'routine:story:in-3:x:1',
        source: WriteSource.ui,
        occurredAt: now,
        gate: gate,
      ),
    );
    expect(plan.status, StoryWriteStatus.foreignOwner);
    expect(await logs(), hasLength(1));
    expect(await routines(), hasLength(1));
    // B's own "yoga" finds no routine of A.
    final bItem = await item('just did my yoga', id: 'in-b');
    expect((bItem.proposal as RoutineLogProposal).routineId, isNull);
    expect(bItem.canChoose, isFalse);
    ScopeService.setCurrentUserId('synthetic-a');
    expect((await totals())['routine.done'], {'count': 1});
  });

  group('the prepare step run again at choose writes what the person saw', () {
    test(
      'a routine the person cleared stays cleared: nothing written',
      () async {
        await ownRoutine('Yoga');
        final it = await item('just did my yoga');
        expect((it.proposal as RoutineLogProposal).routineId, isNotNull);
        final cleared = commit().fix(it, 'routine', null, now);
        final chosen = await commit().choose(cleared, ownerRefNow: owner());
        expect(chosen.state, isNot(StripItemState.saved));
        expect((chosen.proposal as RoutineLogProposal).routineId, isNull);
        expect(await logs(), isEmpty);
      },
    );

    test('a routine named by the person is the one written', () async {
      final yoga = await ownRoutine('Yoga');
      await ownRoutine('Yoga flow');
      final it = await item('I did my practice');
      expect(it.canChoose, isFalse);
      final named = await commit().prepare(
        commit().fix(it, 'routine', 'yoga', now),
        now,
      );
      final chosen = await commit().choose(named, ownerRefNow: owner());
      expect(chosen.state, StripItemState.saved);
      expect((await logs()).single.routineId, yoga);
    });

    test('a second routine of those words made meanwhile after the item '
        'was shown: the shown routine is written, once', () async {
      final shown = await ownRoutine('Evening walk');
      final it = await item('I did my walk');
      expect((it.proposal as RoutineLogProposal).routineId, shown);
      await ownRoutine('Morning walk');
      final chosen = await commit().choose(it, ownerRefNow: owner());
      expect(chosen.state, StripItemState.saved);
      expect((await logs()).single.routineId, shown);
    });

    test('the shown routine deleted meanwhile: nothing written, no other '
        'routine taken', () async {
      final shown = await ownRoutine('Evening walk');
      final it = await item('I did my walk');
      await (db.update(db.routines)..where((t) => t.id.equals(shown))).write(
        RoutinesCompanion(deletedAt: Value(now)),
      );
      await ownRoutine('Morning walk');
      final chosen = await commit().choose(it, ownerRefNow: owner());
      expect(chosen.state, isNot(StripItemState.saved));
      expect(await logs(), isEmpty);
      // Written straight to the port: the gone routine is refused.
      final r = await port.writeLog(
        ctx('story:in-9:x:1'),
        routineId: shown,
        day: today,
        state: RoutineLogState.done,
      );
      expect(
        (r.result.status, r.result.error, r.existing),
        (WriteStatus.failed, kRoutineGone, null),
      );
      expect(await journal(), isEmpty);
    });
  });

  test('without a port, a replace, an asked field: nothing written', () async {
    await ownRoutine('Yoga');
    final it = await item('just did my yoga');
    expect(
      (await RoutineWriter().write(it.proposal, ctx('k1'))).status,
      StoryWriteStatus.noGate,
    );
    final replace = KindWriteContext(
      ownerRef: owner(),
      key: 'k2',
      recordId: 'x',
      source: WriteSource.ui,
      occurredAt: now,
      gate: gate,
      op: WriteOp.update,
      replaces: 'x',
    );
    expect((await kind.writer.write(it.proposal, replace)).error, 'asked');
    expect(
      (await port.writeLog(
        replace,
        routineId: 'routine-yoga',
        day: today,
        state: RoutineLogState.done,
      )).result.error,
      'asked',
    );
    expect(
      (await port.createRoutine(
        replace,
        name: 'x',
        frequency: RoutineFrequency.daily,
      )).result.error,
      'asked',
    );
    final asked = it.proposal.withField('minutes', const Quantity(0, 'min'));
    expect((await kind.writer.write(asked, ctx('k3'))).error, 'asked');
    final plan = proposeStory(story('every evening stretch'), [
      kind,
    ], now: now).single.proposal;
    for (final p in [
      plan.withField('name', ''),
      plan.withField('frequency', 'x'),
      plan.withField('frequency', 'storyRoutineFreqDays'),
      plan.withField('time', '99:99'),
      plan.withField('minutes', const Quantity(5000, 'min')),
    ]) {
      expect((await kind.writer.write(p, ctx('k4'))).error, 'asked');
    }
    final foreign = await kind.writer.write(const _Other(), ctx('k5'));
    expect(foreign.error, 'kind');
    expect(await logs(), isEmpty);
    expect(await port.numbersOn(owner(), 'not a day'), isEmpty);
    await kind.writer.settle(owner(), today);
  });

  for (final user in [null, 'synthetic-a']) {
    test('a new name through the writer: another routine spelled exactly so '
        'keeps it, one that differs by the circumflex does not, '
        '${user == null ? 'guest' : 'account'}', () async {
      ScopeService.setCurrentUserId(user);
      await ownRoutine('Kar');
      final id = await ownRoutine('Ders');
      Future<WriteResult> rename(String name, String key) => port.amendRoutine(
        KindWriteContext(
          ownerRef: owner(),
          key: key,
          recordId: id,
          source: WriteSource.ui,
          occurredAt: now,
          gate: gate,
          op: WriteOp.update,
        ),
        name: name,
      );
      Future<String> name() async =>
          (await routines()).singleWhere((r) => r.id == id).name;

      final refused = await rename('Kar', 'k1');
      expect(refused.status, WriteStatus.rejected);
      expect(await name(), 'Ders');
      final accepted = await rename('Kâr', 'k2');
      expect(accepted.status, WriteStatus.applied, reason: accepted.error);
      expect(await name(), 'Kâr');
    });
  }
}

class _Other extends Proposal {
  const _Other();
  @override
  String get kindId => 'other';
  @override
  int get partIndex => 0;
  @override
  SourceSpan get span => const SourceSpan(0, 0);
  @override
  List<SourcedField> get fields => const [];
  @override
  Proposal withField(String key, Object? value) => this;
  @override
  Map<String, Object?> toJson() => const {};
}

/// A done log the routines screen writes (its own path, no story key).
class RoutineScreenLog {
  RoutineScreenLog(this._db);
  final AppDatabase _db;
  Future<void> done(String owner, String routineId, String day) => _db
      .into(_db.routineLogs)
      .insert(
        RoutineLogsCompanion.insert(
          id: 'screen-log',
          routineId: routineId,
          date: day,
          completed: true,
          createdAt: now,
          updatedAt: now,
        ),
      );
}

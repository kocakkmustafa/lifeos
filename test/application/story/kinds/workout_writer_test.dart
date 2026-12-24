// L2-075 — a chosen workout is ONE journaled write through the gate (over a
// stand-in of the health family): one journal row, a double tap is a
// duplicate, undo puts every total back, a cut leaves nothing and the retry
// writes once, another owner writes and reads nothing.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/health_story_port.dart';
import 'package:lifeos/application/story/kinds/workout_kind.dart';
import 'package:lifeos/application/story/story_merge.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../../domain/write_gate/write_gate_test_support.dart';
import 'health_port_fake.dart';

void main() {
  final now = DateTime(2026, 3, 10, 21);
  const a = 'acct:a', b = 'acct:b';
  const day = '2026-03-10';
  late HealthHarness h;
  late WorkoutKind kind;

  setUp(() {
    h = HealthHarness((port) => [kind = WorkoutKind(port: port)]);
  });
  tearDown(() => h.close());

  StoryInput story(String text, String owner, [String id = 'in-1']) =>
      StoryInput(
        inputId: id,
        text: text,
        ownerRef: owner,
        writtenAt: now,
        appLanguage: 'tr',
      );

  List<StripItem> items(String text, String owner) =>
      proposeStory(story(text, owner), h.kinds.all, now: now);

  Future<Map<String, Map<String, num>>> totals(String owner) =>
      readTotals(kind.totals, TotalQuery(ownerRef: owner, day: day));

  test(
    'choose: one journal row; twice a duplicate; undo puts totals back',
    () async {
      final t0 = await totals(a);
      expect(t0.values.every((m) => m.isEmpty), isTrue);
      final it = items('30 dk koştum ve 10 dk esneme yaptım', a);
      expect(it, hasLength(2));
      final c = h.commit();
      final cardio = await c.choose(it[0], ownerRefNow: a, now: now);
      final stretch = await c.choose(it[1], ownerRefNow: a, now: now);
      expect(cardio.state, StripItemState.saved);
      expect(stretch.state, StripItemState.saved);
      final rows = await h.journal();
      expect(rows, hasLength(2));
      for (final r in rows) {
        expect(r.status, 'applied');
        expect(r.ownerRef, a);
        expect(r.kind, 'health_story');
        expect(r.op, 'create');
        // No value of the record in a plain column of the journal.
        for (final col in [
          r.kind,
          r.recordId,
          r.journalId,
          r.source,
          r.origin,
        ]) {
          expect(col, isNot(contains('koş')));
          expect(col, isNot(contains('esneme')));
          expect(col, isNot(contains('30')));
        }
      }
      final t1 = await totals(a);
      expect(t1['cardio.day'], {'min': 30});
      expect(t1['stretch.day'], {'min': 10});
      expect(t1['workout.day'], isEmpty);
      final stored = h.data.data.values.map((v) => v['type']).toSet();
      expect(stored, {'cardio_minutes', 'stretch_minutes'});

      final again = await c.choose(it[0], ownerRefNow: a, now: now);
      expect(again.note, StripNote.duplicate);
      expect(await h.journal(), hasLength(2));
      expect((await totals(a))['cardio.day'], {'min': 30});

      final u1 = await c.undo(cardio, ownerRefNow: a);
      final u2 = await c.undo(stretch, ownerRefNow: a);
      expect(u1.state, StripItemState.undone);
      expect(u2.state, StripItemState.undone);
      expect(await totals(a), t0);
      expect((await c.undo(u1, ownerRefNow: a)).note, StripNote.duplicate);
      expect(await totals(a), t0);
    },
  );

  test('strength and other add to the workout total', () async {
    final c = h.commit();
    await c.choose(
      items('45 dk ağırlık çalıştım', a).single,
      ownerRefNow: a,
      now: now,
    );
    expect((await totals(a))['workout.day'], {'min': 45});
    final saved = h.data.data.values.single;
    expect(saved['meta'], {
      'category': 'strength',
      'activity': 'ağırlık çalıştım',
      // L2-154: a said workout is marked as not read from a health source.
      'fromSource': false,
    });
  });

  test(
    'a cut at the entry step leaves nothing; the retry writes once',
    () async {
      final it = items('30 dk koştum', a).single;
      h.exec.armed = true;
      await expectLater(
        h.commit().choose(it, ownerRefNow: a, now: now),
        throwsA(isA<SimulatedCrash>()),
      );
      expect(h.data.data, isEmpty);
      expect((await h.journal()).where((r) => r.status == 'applied'), isEmpty);
      await Recovery.run(h.exec, (_) async => null);
      expect((await h.journal()).where((r) => r.status == 'intent'), isEmpty);
      expect(h.data.data, isEmpty);
      final retry = await h.commit().choose(
        it.copyWith(attempt: it.attempt + 1),
        ownerRefNow: a,
        now: now,
      );
      expect(retry.state, StripItemState.saved);
      expect((await totals(a))['cardio.day'], {'min': 30});
      expect(h.data.data, hasLength(1));
    },
  );

  test('another owner: choose and undo of A by B change nothing; B reads '
      'nothing of A', () async {
    final it = items('30 dk koştum', a).single;
    final byB = await h.commit().choose(it, ownerRefNow: b, now: now);
    expect(byB.note, StripNote.foreignOwner);
    expect(await h.journal(), isEmpty);
    final saved = await h.commit().choose(it, ownerRefNow: a, now: now);
    final undoB = await h.commit().undo(saved, ownerRefNow: b);
    expect(undoB.note, StripNote.foreignOwner);
    expect((await totals(a))['cardio.day'], {'min': 30});
    h.active = b;
    expect((await totals(b))['cardio.day'], isEmpty);
    expect((await totals(a))['cardio.day'], isEmpty, reason: 'A not active');
    // A story of A while B is signed in writes nothing anywhere.
    final late = await h.commit().choose(
      items('20 dk yürüdüm', a).single,
      ownerRefNow: b,
      now: now,
    );
    expect(late.note, StripNote.foreignOwner);
    expect(h.data.data, hasLength(1));
  });

  test(
    'the writer refuses what is asked or wrong, and without a port',
    () async {
      final w = WorkoutWriter(h.port);
      final ctx = KindWriteContext(
        ownerRef: a,
        key: 'k',
        recordId: 'workout:k',
        source: WriteSource.ui,
        occurredAt: now,
        gate: h.gate,
      );
      final asked = items('bugün spor yaptım', a).single.proposal;
      expect((await w.write(asked, ctx)).error, 'asked');
      final p = items('30 dk koştum', a).single.proposal;
      final big = p.withField('minutes', const Quantity(2000, 'min'));
      expect((await w.write(big, ctx)).error, 'value');
      final unit = p.withField('minutes', const Quantity(30, 'h'));
      expect((await w.write(unit, ctx)).error, 'value');
      expect(
        (await WorkoutWriter().write(p, ctx)).status,
        StoryWriteStatus.noGate,
      );
      expect(h.data.data, isEmpty);
      await w.settle(a, day);
      HealthStoryPorts.current = null;
      expect(
        await WorkoutTotal(
          WorkoutCategory.cardio,
        ).read(const TotalQuery(ownerRef: a, day: day)),
        isEmpty,
      );
      expect(
        (await w.write(_Other(), ctx)).error,
        'kind',
        reason: 'another kind of proposal is never written',
      );
      final nan = p.withField('minutes', const Quantity(double.nan, 'min'));
      expect((await w.write(nan, ctx)).error, 'value');
      expect(h.data.data, isEmpty);
    },
  );

  test('the same key after a cut is never answered as saved', () async {
    final it = items('30 dk koştum', a).single;
    h.exec.armed = true;
    await expectLater(
      h.commit().choose(it, ownerRefNow: a, now: now),
      throwsA(isA<SimulatedCrash>()),
    );
    await Recovery.run(h.exec, (_) async => null);
    final same = await h.commit().choose(it, ownerRefNow: a, now: now);
    expect(same.state, isNot(StripItemState.saved));
    expect(same.journalId, isNull);
    expect((await totals(a))['cardio.day'], isEmpty);
  });

  test('a cut after the entry before applied: all or nothing after '
      'Recovery, never twice', () async {
    final it = items('30 dk koştum', a).single;
    h.exec.armedApplied = true;
    await expectLater(
      h.commit().choose(it, ownerRefNow: a, now: now),
      throwsA(isA<SimulatedCrash>()),
    );
    await Recovery.run(h.exec, (_) async => null);
    final rows = await h.journal();
    expect(rows.where((r) => r.status == 'intent'), isEmpty);
    final applied = rows.any((r) => r.status == 'applied');
    expect((await totals(a))['cardio.day'], applied ? {'min': 30} : isEmpty);
    final next = await h.commit().choose(
      it.copyWith(attempt: applied ? it.attempt : it.attempt + 1),
      ownerRefNow: a,
      now: now,
    );
    expect(next.state, StripItemState.saved);
    expect((await totals(a))['cardio.day'], {'min': 30});
    expect(h.data.data, hasLength(1));
  });

  test(
    'a cut undo leaves the saved workout; it is never half removed',
    () async {
      final saved = await h.commit().choose(
        items('30 dk koştum', a).single,
        ownerRefNow: a,
        now: now,
      );
      h.exec.armedDelete = true;
      // The gate catches the cut and answers failed; nothing says undone.
      final cut = await h.commit().undo(saved, ownerRefNow: a);
      expect(cut.state, StripItemState.saved);
      expect(cut.note, StripNote.failed);
      await Recovery.run(h.exec, (_) async => null);
      expect((await totals(a))['cardio.day'], {'min': 30});
      expect(h.data.data, hasLength(1));
      // The gate keeps the rolled-back undo row: asking again is answered
      // failed and still removes nothing (the gate's rule, not the kind's).
      final again = await h.commit().undo(saved, ownerRefNow: a);
      expect(again.state, StripItemState.saved);
      expect(again.note, StripNote.failed);
      expect((await totals(a))['cardio.day'], {'min': 30});
      expect(h.data.data, hasLength(1));
    },
  );

  test(
    'replace a saved workout: one update, undo brings the old one back',
    () async {
      final c = h.commit();
      final first = await c.choose(
        items('30 dk koştum', a).single,
        ownerRefNow: a,
        now: now,
      );
      final key = h.data.data.keys.single;
      // A program session the story does not own stays with the record.
      (h.data.data[key]!['meta']! as Map)['sessionId'] = 'program-1';
      // The real merge marks the second as a likely twin of the saved one.
      final second = (await mergeIncoming(
        const [],
        proposeStory(story('32 dk koştum', a, 'in-2'), h.kinds.all, now: now),
        kinds: h.kinds,
        ownerRef: a,
        now: now,
      )).single;
      final existing = await kind.existingOn(a, day);
      expect(second.existing?.recordId, existing.single.recordId);
      expect(second.conflict, ConflictChoice.keepExisting);
      final replaced = await c.choose(
        second.copyWith(conflict: ConflictChoice.replace),
        ownerRefNow: a,
        now: now,
      );
      expect(replaced.state, StripItemState.saved);
      expect(h.data.data, hasLength(1));
      expect((await totals(a))['cardio.day'], {'min': 32});
      expect((h.data.data[key]!['meta']! as Map)['sessionId'], 'program-1');
      final rows = await h.journal();
      expect(rows.map((r) => r.op), containsAll(['create', 'update']));
      await c.undo(replaced, ownerRefNow: a);
      expect((await totals(a))['cardio.day'], {'min': 30});
      // The program's session id was written by another part after the
      // first save: undo of that create is refused, the record stays whole.
      final late = await c.undo(first, ownerRefNow: a);
      expect(late.note, StripNote.interfered);
      expect((await totals(a))['cardio.day'], {'min': 30});
      expect((h.data.data[key]!['meta']! as Map)['sessionId'], 'program-1');
    },
  );

  test('the total adds a day entry of its type whatever unit it carries, '
      'like Today', () async {
    h.data.data['hive/health_story/a/today-1'] = {
      'type': 'cardio_minutes',
      'value': 5.0,
      'unit': 'dk',
      'day': day,
      'meta': <String, Object?>{},
    };
    await h.commit().choose(
      items('30 dk koştum', a).single,
      ownerRefNow: a,
      now: now,
    );
    expect((await totals(a))['cardio.day'], {'min': 35});
  });

  test(
    'the port itself refuses another owner, also without the commit',
    () async {
      h.active = b;
      final p = items('30 dk koştum', a).single.proposal;
      final r = await WorkoutWriter(h.port).write(
        p,
        KindWriteContext(
          ownerRef: a,
          key: 'k-a',
          recordId: 'workout:k-a',
          source: WriteSource.ui,
          occurredAt: now,
          gate: h.gate,
        ),
      );
      expect(r.status, StoryWriteStatus.foreignOwner);
      expect(h.data.data, isEmpty);
      expect(await h.journal(), isEmpty);
      expect(await h.port.dayEntries(a, day), isEmpty);
    },
  );
}

class _Other extends Proposal {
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

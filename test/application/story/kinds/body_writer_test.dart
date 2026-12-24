// L2-077 — a chosen body measure is ONE journaled write through the gate
// (over a stand-in of the health family's body door): one journal row, a
// double tap is a duplicate, undo puts every total back, a cut leaves
// nothing, another owner writes and reads nothing, no gate is noGate and a
// replace is one update. All numbers are invented.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/body_kind.dart';
import 'package:lifeos/application/story/kinds/health_story_port.dart';
import 'package:lifeos/application/story/story_merge.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/recovery.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import '../../../domain/write_gate/write_gate_test_support.dart';
import 'body_port_fake.dart';

void main() {
  final now = DateTime(2026, 3, 10, 21);
  const a = 'acct:a', b = 'acct:b';
  const day = '2026-03-10';
  late BodyHarness h;
  late BodyKind kind;

  setUp(() {
    h = BodyHarness((port) => [kind = BodyKind(port: port)]);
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

  List<StripItem> items(String text, String owner, [String id = 'in-1']) =>
      proposeStory(story(text, owner, id), h.kinds.all, now: now);

  Future<Map<String, Map<String, num>>> totals(String owner) =>
      readTotals(kind.totals, TotalQuery(ownerRef: owner, day: day));

  KindWriteContext ctx(String owner, [String key = 'k']) => KindWriteContext(
    ownerRef: owner,
    key: key,
    recordId: 'body:$key',
    source: WriteSource.ui,
    occurredAt: now,
    gate: h.gate,
  );

  test(
    'choose: one journal row; twice a duplicate; undo puts totals back',
    () async {
      final t0 = await totals(a);
      expect(t0.values.every((m) => m.isEmpty), isTrue);
      final it = items('kilom 72,4, belim 85 cm', a);
      expect(it, hasLength(2));
      final c = h.commit();
      final weight = await c.choose(it[0], ownerRefNow: a, now: now);
      final waist = await c.choose(it[1], ownerRefNow: a, now: now);
      expect(weight.state, StripItemState.saved);
      expect(waist.state, StripItemState.saved);
      final rows = await h.journal();
      expect(rows, hasLength(2));
      for (final r in rows) {
        expect(r.status, 'applied');
        expect(r.ownerRef, a);
        expect(r.kind, 'body_story');
        expect(r.op, 'create');
        // No value of the record in a plain column of the journal.
        for (final col in [
          r.kind,
          r.recordId,
          r.journalId,
          r.source,
          r.origin,
        ]) {
          expect(col, isNot(contains('72')));
          expect(col, isNot(contains('85')));
          expect(col, isNot(contains('kilo')));
        }
      }
      expect(
        h.data.data.values.map((v) => Map.of(v)).toList(),
        containsAll([
          {'metric': 'weight', 'value': 72.4, 'unit': 'kg', 'day': day},
          {'metric': 'waist', 'value': 85.0, 'unit': 'cm', 'day': day},
        ]),
      );
      final t1 = await totals(a);
      expect(t1['body.weight.day'], {'kg': 72.4});
      expect(t1['body.waist.day'], {'cm': 85});
      expect(t1['body.body_fat.day'], isEmpty);

      final again = await c.choose(it[0], ownerRefNow: a, now: now);
      expect(again.note, StripNote.duplicate);
      expect(await h.journal(), hasLength(2));

      final u1 = await c.undo(weight, ownerRefNow: a);
      final u2 = await c.undo(waist, ownerRefNow: a);
      expect(u1.state, StripItemState.undone);
      expect(u2.state, StripItemState.undone);
      expect(await totals(a), t0);
      expect(h.data.data, isEmpty);
      expect((await c.undo(u1, ownerRefNow: a)).note, StripNote.duplicate);
      expect(await totals(a), t0);
    },
  );

  test(
    'a cut at the entry step leaves nothing; the retry writes once',
    () async {
      final it = items('tartıldım 71,8 kg', a).single;
      h.exec.armed = true;
      await expectLater(
        h.commit().choose(it, ownerRefNow: a, now: now),
        throwsA(isA<SimulatedCrash>()),
      );
      expect(h.data.data, isEmpty);
      await Recovery.run(h.exec, (_) async => null);
      expect((await h.journal()).where((r) => r.status == 'intent'), isEmpty);
      expect(h.data.data, isEmpty);
      final same = await h.commit().choose(it, ownerRefNow: a, now: now);
      expect(same.state, isNot(StripItemState.saved));
      expect((await totals(a))['body.weight.day'], isEmpty);
      final retry = await h.commit().choose(
        it.copyWith(attempt: it.attempt + 1),
        ownerRefNow: a,
        now: now,
      );
      expect(retry.state, StripItemState.saved);
      expect((await totals(a))['body.weight.day'], {'kg': 71.8});
      expect(h.data.data, hasLength(1));
    },
  );

  test('a cut after the entry before applied: all or nothing after '
      'Recovery, never twice', () async {
    final it = items('belim 85 cm', a).single;
    h.exec.armedApplied = true;
    await expectLater(
      h.commit().choose(it, ownerRefNow: a, now: now),
      throwsA(isA<SimulatedCrash>()),
    );
    await Recovery.run(h.exec, (_) async => null);
    final rows = await h.journal();
    expect(rows.where((r) => r.status == 'intent'), isEmpty);
    final applied = rows.any((r) => r.status == 'applied');
    expect((await totals(a))['body.waist.day'], applied ? {'cm': 85} : isEmpty);
    final next = await h.commit().choose(
      it.copyWith(attempt: applied ? it.attempt : it.attempt + 1),
      ownerRefNow: a,
      now: now,
    );
    expect(next.state, StripItemState.saved);
    expect((await totals(a))['body.waist.day'], {'cm': 85});
    expect(h.data.data, hasLength(1));
  });

  test('a cut undo leaves the saved measure whole', () async {
    final saved = await h.commit().choose(
      items('kilom 72', a).single,
      ownerRefNow: a,
      now: now,
    );
    h.exec.armedDelete = true;
    final cut = await h.commit().undo(saved, ownerRefNow: a);
    expect(cut.state, StripItemState.saved);
    await Recovery.run(h.exec, (_) async => null);
    expect((await totals(a))['body.weight.day'], {'kg': 72});
    expect(h.data.data, hasLength(1));
  });

  test('another owner: choose and undo of A by B change nothing; B reads '
      'nothing of A', () async {
    final it = items('kilom 72', a).single;
    final byB = await h.commit().choose(it, ownerRefNow: b, now: now);
    expect(byB.note, StripNote.foreignOwner);
    expect(await h.journal(), isEmpty);
    final saved = await h.commit().choose(it, ownerRefNow: a, now: now);
    final undoB = await h.commit().undo(saved, ownerRefNow: b);
    expect(undoB.note, StripNote.foreignOwner);
    expect((await totals(a))['body.weight.day'], {'kg': 72});
    h.active = b;
    expect((await totals(b))['body.weight.day'], isEmpty);
    expect((await totals(a))['body.weight.day'], isEmpty, reason: 'A inactive');
    expect(await kind.existingOn(a, day), isEmpty);
    expect(await h.port.bodyEntries(a, day), isEmpty);
    // The port itself refuses A's write while B is active.
    final r = await BodyWriter(h.port).write(it.proposal, ctx(a, 'k-a'));
    expect(r.status, StoryWriteStatus.foreignOwner);
    expect(h.data.data, hasLength(1));
    expect(await h.journal(), hasLength(1));
  });

  test(
    'the writer refuses what is asked or wrong, and without a port',
    () async {
      final w = BodyWriter(h.port);
      final asked = items('bel ölçüm 85', a).single.proposal;
      expect((await w.write(asked, ctx(a))).error, 'asked');
      final p = items('kilom 72', a).single.proposal;
      expect(
        (await w.write(p.withField('metric', null), ctx(a))).error,
        'asked',
      );
      expect((await w.write(p.withField('day', null), ctx(a))).error, 'asked');
      for (final bad in [
        p.withField('value', const Quantity(160, 'lb')),
        p.withField('value', const Quantity(401, 'kg')),
        p.withField('value', const Quantity(19, 'kg')),
        p.withField('value', const Quantity(double.nan, 'kg')),
        p.withField('value', const Quantity(double.infinity, 'kg')),
        p.withField('metric', 'storyBodyHeight'),
        p.withField('metric', BodyMetric.bodyFat.option),
      ]) {
        expect((await w.write(bad, ctx(a))).error, 'value');
      }
      final foreign = items('waist 34 inches', a).single.proposal;
      expect((await w.write(foreign, ctx(a))).error, 'value');
      expect((await w.write(_Other(), ctx(a))).error, 'kind');
      BodyStoryPorts.current = null;
      expect(
        (await BodyWriter().write(p, ctx(a))).status,
        StoryWriteStatus.noGate,
      );
      expect(
        (await BodyKind().writer.write(p, ctx(a))).status,
        StoryWriteStatus.noGate,
      );
      await w.settle(a, day);
      expect(h.data.data, isEmpty);
      expect(await h.journal(), isEmpty);
    },
  );

  test('a bound port answering no_gate is noGate, never a refusal', () async {
    final p = items('kilom 72', a).single.proposal;
    final r = await BodyWriter(_NoGatePort()).write(p, ctx(a));
    expect(r.status, StoryWriteStatus.noGate);
    BodyStoryPorts.current = h.port;
    addTearDown(() => BodyStoryPorts.current = null);
    final bound = await BodyWriter().write(p, ctx(a, 'k-bound'));
    expect(bound.status, StoryWriteStatus.applied);
  });

  test(
    'replace a saved measure: one update, undo brings the old one back',
    () async {
      final c = h.commit();
      await c.choose(items('kilom 72', a).single, ownerRefNow: a, now: now);
      final second = (await mergeIncoming(
        const [],
        items('tartıldım 71,6 kg', a, 'in-2'),
        kinds: h.kinds,
        ownerRef: a,
        now: now,
      )).single;
      final existing = await kind.existingOn(a, day);
      expect(second.existing?.recordId, existing.single.recordId);
      expect(second.conflict, ConflictChoice.keepExisting);
      expect(second.canChoose, isFalse);
      final replaced = await c.choose(
        second.copyWith(conflict: ConflictChoice.replace),
        ownerRefNow: a,
        now: now,
      );
      expect(replaced.state, StripItemState.saved);
      expect(h.data.data, hasLength(1));
      expect((await totals(a))['body.weight.day'], {'kg': 71.6});
      final rows = await h.journal();
      expect(rows.map((r) => r.op).toList()..sort(), ['create', 'update']);
      await c.undo(replaced, ownerRefNow: a);
      expect((await totals(a))['body.weight.day'], {'kg': 72});
      expect(h.data.data, hasLength(1));
    },
  );
}

class _NoGatePort implements BodyStoryPort {
  @override
  Future<WriteResult> writeBodyEntry(KindWriteContext c, BodyEntry e) async =>
      const WriteResult(status: WriteStatus.rejected, error: kHealthNoGate);
  @override
  Future<List<BodyEntry>> bodyEntries(String ownerRef, String day) async =>
      const [];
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

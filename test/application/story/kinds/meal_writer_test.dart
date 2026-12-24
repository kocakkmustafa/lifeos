// L2-076 — a chosen meal is ONE journaled write through the gate (over a
// stand-in of the health family): a meal without a said calorie is kept with
// no value and adds nothing; a double tap is a duplicate, undo puts the total
// back, a cut leaves nothing, a picture and the words of one meal are written
// once, another owner writes and reads nothing.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/health_story_port.dart';
import 'package:lifeos/application/story/kinds/meal_kind.dart';
import 'package:lifeos/application/story/kinds/workout_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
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
  late MealKind kind;

  setUp(() {
    h = HealthHarness((port) => [kind = MealKind(port: port)]);
  });
  tearDown(() => h.close());

  StoryInput story(
    String text,
    String owner, [
    String id = 'in-1',
    StoryOrigin origin = StoryOrigin.typed,
  ]) => StoryInput(
    inputId: id,
    text: text,
    ownerRef: owner,
    writtenAt: now,
    appLanguage: 'tr',
    origin: origin,
  );

  List<StripItem> items(String text, String owner, [String id = 'in-1']) =>
      proposeStory(story(text, owner, id), h.kinds.all, now: now);

  Future<Map<String, num>> kcal(String owner) async => (await readTotals(
    kind.totals,
    TotalQuery(ownerRef: owner, day: day),
  ))['kcal.day']!;

  test('choose: one row; no calorie said = no value and nothing added; '
      'twice a duplicate; undo puts it back', () async {
    final c = h.commit();
    final plain = await c.choose(
      items('tavuk ve pilav yedim', a).single,
      ownerRefNow: a,
      now: now,
    );
    expect(plain.state, StripItemState.saved);
    final stored = h.data.data.values.single;
    expect(stored['type'], 'diet_kcal');
    expect(stored['value'], isNull);
    expect(stored['meta'], {
      'meal': null,
      'foods': 'tavuk ve pilav yedim',
      'grams': null,
    });
    expect(await kcal(a), isEmpty);

    final said = await c.choose(
      items('akşam yemeğinde 600 kcal makarna yedim', a, 'in-2').single,
      ownerRefNow: a,
      now: now,
    );
    expect(said.state, StripItemState.saved);
    expect(await kcal(a), {'kcal': 600});
    final rows = await h.journal();
    expect(rows, hasLength(2));
    for (final r in rows) {
      expect(r.kind, 'health_story');
      expect(r.ownerRef, a);
      for (final col in [r.kind, r.recordId, r.journalId, r.source]) {
        expect(col, isNot(contains('makarna')));
        expect(col, isNot(contains('600')));
      }
    }
    final again = await c.choose(
      items('akşam yemeğinde 600 kcal makarna yedim', a, 'in-2').single,
      ownerRefNow: a,
      now: now,
    );
    expect(again.note, StripNote.duplicate);
    expect(await h.journal(), hasLength(2));
    final u = await c.undo(said, ownerRefNow: a);
    expect(u.state, StripItemState.undone);
    expect(await kcal(a), isEmpty);
    await c.undo(plain, ownerRefNow: a);
    expect(h.data.data, isEmpty);
  });

  test('a picture and the words of one meal are written once', () async {
    final pic = proposeStory(
      story('Tavuk pilav', a, 'pic', StoryOrigin.picture),
      h.kinds.all,
      now: now,
    );
    final typed = items('öğle yemeğinde tavuk pilav yedim', a, 'typed');
    final merged = await mergeIncoming(
      pic,
      typed,
      kinds: h.kinds,
      ownerRef: a,
      now: now,
    );
    expect(merged, hasLength(1));
    final c = h.commit();
    // The picture alone is not chosen: it never says the person ate it.
    final refused = await c.choose(merged.single, ownerRefNow: a, now: now);
    expect(refused.state, isNot(StripItemState.saved));
    expect(h.data.data, isEmpty);
    final words = await c.choose(
      c.switchAlternative(merged.single, 1, now),
      ownerRefNow: a,
      now: now,
    );
    expect(words.state, StripItemState.saved);
    expect(h.data.data, hasLength(1));
    expect(h.data.data.values.single['meta'], {
      'meal': 'lunch',
      'foods': 'öğle yemeğinde tavuk pilav yedim',
      'grams': null,
    });
  });

  test('a saved meal met again: kept by default, replace is one update '
      'and undo brings the old one back', () async {
    final c = h.commit();
    final first = await c.choose(
      items('öğle yemeğinde 500 kcal 300 gram tavuk yedim', a).single,
      ownerRefNow: a,
      now: now,
    );
    expect(first.state, StripItemState.saved);
    final second = (await mergeIncoming(
      const [],
      items('öğle yemeğinde tavuklu salata yedim', a, 'in-2'),
      kinds: h.kinds,
      ownerRef: a,
      now: now,
    )).single;
    expect(second.conflict, ConflictChoice.keepExisting);
    expect(second.canChoose, isFalse);
    final replaced = await c.choose(
      second.copyWith(conflict: ConflictChoice.replace),
      ownerRefNow: a,
      now: now,
    );
    expect(replaced.state, StripItemState.saved);
    expect(h.data.data, hasLength(1));
    // The new words say no calorie: none is kept, the old one is not
    // carried over as if said.
    expect(await kcal(a), isEmpty);
    expect(
      (h.data.data.values.single['meta']! as Map)['grams'],
      isNull,
      reason: 'grams not said again are not kept',
    );
    await c.undo(replaced, ownerRefNow: a);
    expect(await kcal(a), {'kcal': 500});
  });

  test('a cut leaves nothing; the same key is never answered saved', () async {
    final it = items('tost yedim', a).single;
    h.exec.armed = true;
    await expectLater(
      h.commit().choose(it, ownerRefNow: a, now: now),
      throwsA(isA<SimulatedCrash>()),
    );
    await Recovery.run(h.exec, (_) async => null);
    expect(h.data.data, isEmpty);
    final same = await h.commit().choose(it, ownerRefNow: a, now: now);
    expect(same.state, isNot(StripItemState.saved));
    final retry = await h.commit().choose(
      it.copyWith(attempt: it.attempt + 1),
      ownerRefNow: a,
      now: now,
    );
    expect(retry.state, StripItemState.saved);
    expect(h.data.data, hasLength(1));
  });

  test(
    'another owner: B writes nothing for A and reads nothing of A',
    () async {
      final it = items('tost yedim', a).single;
      h.active = b;
      final refused = await h.commit().choose(it, ownerRefNow: a, now: now);
      expect(refused.state, isNot(StripItemState.saved));
      expect(h.data.data, isEmpty);
      h.active = a;
      final saved = await h.commit().choose(it, ownerRefNow: a, now: now);
      expect(saved.state, StripItemState.saved);
      h.active = b;
      expect(await kind.existingOn(a, day), isEmpty);
      expect(
        (await h.commit().undo(saved, ownerRefNow: b)).state,
        StripItemState.saved,
      );
      final r = await MealWriter(h.port).write(
        it.proposal,
        KindWriteContext(
          ownerRef: a,
          key: 'k-a',
          recordId: 'meal:k-a',
          source: WriteSource.ui,
          occurredAt: now,
          gate: h.gate,
        ),
      );
      expect(r.status, StoryWriteStatus.foreignOwner);
      expect(h.data.data, hasLength(1));
    },
  );

  test(
    'the writer refuses what is asked or wrong, and without a port',
    () async {
      final p = items('tost yedim', a).single.proposal as MealProposal;
      final ctx = KindWriteContext(
        ownerRef: a,
        key: 'k',
        recordId: 'meal:k',
        source: WriteSource.ui,
        occurredAt: now,
        gate: h.gate,
      );
      final w = MealWriter(h.port);
      expect(
        (await MealWriter().write(p, ctx)).status,
        StoryWriteStatus.noGate,
      );
      expect((await w.write(_Other(), ctx)).error, 'kind');
      expect((await w.write(p.withField('foods', ' '), ctx)).error, 'asked');
      expect((await w.write(p.withField('day', null), ctx)).error, 'asked');
      for (final bad in [
        p.withField('kcal', const Quantity(0, 'kcal')),
        p.withField('kcal', const Quantity(double.nan, 'kcal')),
        p.withField('kcal', const Quantity(100, 'g')),
        p.withField('grams', const Quantity(-1, 'g')),
        p.withField('grams', const Quantity(100, 'kcal')),
        p.withField('meal', 'brunchy'),
      ]) {
        expect((await w.write(bad, ctx)).error, 'value');
      }
      expect(h.data.data, isEmpty);
      expect(await h.journal(), isEmpty);
    },
  );

  test('the family without a gate is noGate, never a refusal', () async {
    final ctx = KindWriteContext(
      ownerRef: a,
      key: 'k',
      recordId: 'meal:k',
      source: WriteSource.ui,
      occurredAt: now,
      gate: h.gate,
    );
    final meal = items('tost yedim', a).single.proposal;
    final r = await MealWriter(_NoGatePort()).write(meal, ctx);
    expect(r.status, StoryWriteStatus.noGate);
    final workout = proposeStory(
      story('30 dk koştum', a),
      StoryKinds.forTest([WorkoutKind()]).all,
      now: now,
    ).single.proposal;
    final w = await WorkoutWriter(_NoGatePort()).write(workout, ctx);
    expect(w.status, StoryWriteStatus.noGate);
  });
}

class _NoGatePort implements HealthStoryPort {
  @override
  Future<WriteResult> writeDayEntry(
    KindWriteContext c,
    HealthDayEntry e,
  ) async =>
      const WriteResult(status: WriteStatus.rejected, error: kHealthNoGate);
  @override
  Future<List<HealthDayEntry>> dayEntries(String ownerRef, String day) async =>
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

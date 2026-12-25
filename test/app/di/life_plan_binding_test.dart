// L2-084 — the life plan kinds are bound by the real start of the write
// gate: a plan told in chat is one long-term goal the goals screen's own
// repository reads, a progress step one log under it; a retry makes no
// second row, undo takes it away, another owner is refused, and a reset (a
// new database or an account switch) clears the port. The kinds stay off.
// Invented values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/life_plan_binding.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/kinds_084.dart';
import 'package:lifeos/application/story/kinds/life_plan_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/data/repositories/read/life_read_repository_impl.dart';
import 'package:lifeos/data/story/life_plan_story_port.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;
  const text = 'new project: kitchen renovation';

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([
      LifePlanKind(release: KindRelease.on),
      LifePlanProgressKind(release: KindRelease.on),
    ]);
  });
  tearDown(h.tearDown);

  Future<StripItem> told(String t, {String id = 'in-1'}) =>
      h.commit(kinds).prepare(h.items(kinds, t, id: id).single, h.now);

  test('start binds the plan port and both families; a reset clears it', () {
    expect(LifePlanStoryPorts.current, isA<GateLifePlanStoryPort>());
    final kindsOfGate = lifePlanFamilies(h.db).map((f) => f.kind).toSet();
    expect(kindsOfGate, {LifePlanKind.kindId, LifePlanProgressKind.kindId});
    // The gate of the start holds them: the writes below go through it.
    WriteGateRuntime.resetForTest();
    expect(LifePlanStoryPorts.current, isNull);
  });

  test('the kinds stay off in the app list until their release step', () {
    for (final k in kinds084()) {
      expect(k.release, KindRelease.off, reason: k.id);
    }
  });

  test('create writes one plan the goals screen reads, a retry no second, '
      'undo removes it', () async {
    final c = h.commit(kinds);
    final saved = await c.choose(await told(text), ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    final goals = await LifeReadRepositoryImpl(h.db).getLongTermGoals();
    expect(goals, hasLength(1));
    expect(goals.single.title, 'kitchen renovation');
    // Never a finance goal.
    expect(await h.db.select(h.db.financeGoals).get(), isEmpty);

    final again = await c.choose(saved, ownerRefNow: a, now: h.now);
    expect(again.note, StripNote.duplicate);
    expect(await h.db.select(h.db.longTermGoals).get(), hasLength(1));

    await c.undo(saved, ownerRefNow: a);
    expect(await LifeReadRepositoryImpl(h.db).getLongTermGoals(), isEmpty);
  });

  test('progress under the plan is one log, undone exactly', () async {
    final c = h.commit(kinds);
    final plan = await c.choose(await told(text), ownerRefNow: a, now: h.now);
    expect(plan.state, StripItemState.saved, reason: '${plan.note}');
    final step = await c.choose(
      await told('kitchen renovation 40% done', id: 'in-2'),
      ownerRefNow: a,
      now: h.now,
    );
    expect(step.state, StripItemState.saved, reason: '${step.note}');
    final logs = await h.db.select(h.db.goalProgressLogs).get();
    expect(logs, hasLength(1));
    expect(
      logs.single.goalId,
      (await h.db.select(h.db.longTermGoals).get()).single.id,
    );
    await c.undo(step, ownerRefNow: a);
    expect(await h.db.select(h.db.goalProgressLogs).get(), isEmpty);
    expect(await h.db.select(h.db.longTermGoals).get(), hasLength(1));
  });

  test('another owner than the signed-in one is refused', () async {
    final r = await h
        .commit(kinds)
        .choose(await told(text), ownerRefNow: 'acct:user-b', now: h.now);
    expect(r.note, StripNote.foreignOwner);
    expect(await h.db.select(h.db.longTermGoals).get(), isEmpty);
    expect(await LifePlanStoryPorts.current!.plans('acct:user-b'), isEmpty);
  });
}

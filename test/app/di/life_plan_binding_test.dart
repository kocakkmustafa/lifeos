// L2-084 — the life plan kinds are bound by the real start of the write
// gate: a plan told in chat is one long-term goal the goals screen's own
// repository reads, a progress step one log under it; a retry makes no
// second row, undo takes it away, another owner is refused, and a reset (a
// new database or an account switch) clears the port. The kinds stay off.
// Invented values only.
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/kinds_084.dart';
import 'package:lifeos/application/story/kinds/life_plan_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/read/life_read_repository_impl.dart';
import 'package:lifeos/data/repositories/write/life_write_repository_impl.dart';
import 'package:lifeos/data/story/life_plan_story_port.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';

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

  test('start binds the plan port; a reset or a failed new start clears '
      'it', () async {
    expect(LifePlanStoryPorts.current, isA<GateLifePlanStoryPort>());
    WriteGateRuntime.resetForTest();
    expect(LifePlanStoryPorts.current, isNull);
    // A new database (account switch, wipe): the old port goes first, and a
    // start that fails leaves none bound to the old database.
    await startWriteGateRuntime(h.db, diag: (_) {});
    expect(LifePlanStoryPorts.current, isNotNull);
    final other = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(other.close);
    await startWriteGateRuntime(
      other,
      build: (_) => throw StateError('no gate'),
      diag: (_) {},
    );
    expect(LifePlanStoryPorts.current, isNull);
  });

  test('the kinds stay off in the app list until their release step', () {
    for (final k in kinds084()) {
      expect(k.release, KindRelease.off, reason: k.id);
    }
  });

  test('create writes one plan the goals screen reads (the gate holds its '
      'family), a retry no second, undo removes only it', () async {
    // A goal made on the goals screen itself stays whatever the chat does.
    await LifeWriteRepositoryImpl(h.db).insertLongTermGoal(
      LongTermGoal(
        id: 'hand-made',
        horizon: '1Y',
        title: 'run a marathon',
        description: '',
        targetDate: '',
        createdAt: h.now,
        updatedAt: h.now,
      ),
    );
    final c = h.commit(kinds);
    final saved = await c.choose(await told(text), ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    final goals = await LifeReadRepositoryImpl(h.db).getLongTermGoals();
    expect(goals.map((g) => g.title), containsAll(['kitchen renovation']));
    // Never a finance goal.
    expect(await h.db.select(h.db.financeGoals).get(), isEmpty);

    // The same sentence prepared and chosen again reaches the gate: the
    // gate knows its key and writes no second row.
    final again = await c.choose(await told(text), ownerRefNow: a, now: h.now);
    expect(again.note, StripNote.duplicate);
    expect(await h.db.select(h.db.longTermGoals).get(), hasLength(2));

    final undone = await c.undo(saved, ownerRefNow: a);
    expect(undone.state, StripItemState.undone, reason: '${undone.note}');
    final left = await h.db.select(h.db.longTermGoals).get();
    expect(left.map((g) => g.id), ['hand-made']);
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

  test('another owner than the signed-in one is refused, by the strip, '
      'the port and the gate', () async {
    final r = await h
        .commit(kinds)
        .choose(await told(text), ownerRefNow: 'acct:user-b', now: h.now);
    expect(r.note, StripNote.foreignOwner);
    expect(await h.db.select(h.db.longTermGoals).get(), isEmpty);

    final saved = await h
        .commit(kinds)
        .choose(await told(text), ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    // Signed in as B: A's plan is neither read nor undone.
    ScopeService.setCurrentUserId('user-b');
    expect(await LifePlanStoryPorts.current!.plans(a), isEmpty);
    expect(await LifePlanStoryPorts.current!.plans('acct:user-b'), isEmpty);
    final u = await JournaledWriters.current!.undo(
      saved.journalId!,
      ownerRef: 'acct:user-b',
    );
    expect(u.status, UndoStatus.foreignOwner);
    expect(await h.db.select(h.db.longTermGoals).get(), hasLength(1));
    ScopeService.setCurrentUserId('user-a');
    expect(await LifePlanStoryPorts.current!.plans(a), hasLength(1));
  });

  test('progress goes to the plan spelled as said', () async {
    for (final (id, title) in [('old', 'Kar'), ('new', 'Kâr')]) {
      await LifeWriteRepositoryImpl(h.db).insertLongTermGoal(
        LongTermGoal(
          id: id,
          horizon: '1Y',
          title: title,
          description: '',
          targetDate: '',
          linkedModule: 'project',
          createdAt: h.now,
          updatedAt: h.now,
        ),
      );
    }
    final r = await LifePlanStoryPorts.current!.writeProgress(
      KindWriteContext(
        ownerRef: a,
        key: 'story:twin',
        recordId: 'twin',
        source: WriteSource.chat,
        occurredAt: h.now,
        gate: JournaledWriters.current!,
      ),
      plan: 'Kâr',
      percent: 40,
      day: '2026-12-23',
    );
    expect(r.status, WriteStatus.applied, reason: '${r.error}');
    final logs = await h.db.select(h.db.goalProgressLogs).get();
    expect(logs.single.goalId, 'new');
  });

  test('a new title through the writer: another plan spelled exactly so keeps '
      'it, one that differs by the circumflex does not', () async {
    for (final (id, title) in [('other', 'Kar'), ('mine', 'Ders')]) {
      await LifeWriteRepositoryImpl(h.db).insertLongTermGoal(
        LongTermGoal(
          id: id,
          horizon: '1Y',
          title: title,
          description: '',
          targetDate: '',
          linkedModule: 'project',
          createdAt: h.now,
          updatedAt: h.now,
        ),
      );
    }
    Future<WriteResult> rename(String title, String key) =>
        (LifePlanStoryPorts.current! as GateLifePlanStoryPort).amendPlan(
          KindWriteContext(
            ownerRef: a,
            key: key,
            recordId: 'mine',
            source: WriteSource.ui,
            occurredAt: h.now,
            gate: JournaledWriters.current!,
            op: WriteOp.update,
          ),
          type: 'project',
          title: title,
          horizon: '1Y',
        );
    Future<String> title() async =>
        (await h.db.select(h.db.longTermGoals).get())
            .singleWhere((g) => g.id == 'mine')
            .title;

    final refused = await rename('Kar', 'k1');
    expect(refused.status, WriteStatus.rejected);
    expect(await title(), 'Ders');
    final accepted = await rename('Kâr', 'k2');
    expect(accepted.status, WriteStatus.applied, reason: accepted.error);
    expect(await title(), 'Kâr');
  });
}

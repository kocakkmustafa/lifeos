// L2-081 — the task kind is bound by the real start of the write gate: a
// told task is one record through the gate (its family registered), a retry
// is no second record, undo takes it away, a later "done" closes the same
// record, another owner is refused and reads nothing. Invented values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/application/story/kinds/task_story_port.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;
  const today = '2026-12-24';

  setUp(() async {
    await h.setUp();
    // The kind without its own port: it uses the bound one.
    kinds = StoryKinds.forTest([TaskKind()]);
  });
  tearDown(h.tearDown);

  Future<int> tasks() async => (await h.db.select(h.db.records).get())
      .where((r) => r.kind == kTaskKind && !r.deleted)
      .length;

  Future<StripItem> item(String text, {String id = 'in-1'}) =>
      h.commit(kinds).prepare(h.items(kinds, text, id: id).single, h.now);

  test('start binds the task port; a reset clears it', () {
    expect(TaskStoryPorts.current, isA<GateTaskStoryPort>());
    WriteGateRuntime.resetForTest();
    expect(TaskStoryPorts.current, isNull);
  });

  test(
    'a told task is one record, a retry no second, undo removes it',
    () async {
      final c = h.commit(kinds);
      final it = await item('bugün raporu yaz');
      final saved = await c.choose(it, ownerRefNow: a, now: h.now);
      expect(saved.state, StripItemState.saved, reason: '${saved.note}');
      expect(await tasks(), 1);
      final port = TaskStoryPorts.current!;
      expect(
        [for (final t in await port.openOn(a, today)) t.title],
        ['raporu yaz'],
      );

      final again = await c.choose(it, ownerRefNow: a, now: h.now);
      expect(again.note, StripNote.duplicate);
      expect(await tasks(), 1);
      expect(await h.db.select(h.db.writeJournals).get(), hasLength(1));

      final undone = await c.undo(saved, ownerRefNow: a);
      expect(undone.state, StripItemState.undone);
      expect(await tasks(), 0);
      expect(await port.openOn(a, today), isEmpty);
    },
  );

  test('done closes the same record; open and done read apart', () async {
    final c = h.commit(kinds);
    await c.choose(await item('bugün raporu yaz'), ownerRefNow: a, now: h.now);
    final done = await c.choose(
      await item('raporu bitirdim', id: 'in-2'),
      ownerRefNow: a,
      now: h.now,
    );
    expect(done.state, StripItemState.saved, reason: '${done.note}');
    expect(await tasks(), 1);
    final port = TaskStoryPorts.current!;
    expect(await port.openOn(a, today), isEmpty);
    expect(
      [for (final t in await port.doneOn(a, today)) t.title],
      ['raporu yaz'],
    );
  });

  test('an open task stays open on the next days', () async {
    await h
        .commit(kinds)
        .choose(await item('bugün raporu yaz'), ownerRefNow: a, now: h.now);
    final port = TaskStoryPorts.current!;
    expect(await port.openOn(a, '2026-12-27'), hasLength(1));
    expect(await port.doneOn(a, '2026-12-27'), isEmpty);
  });

  test(
    'another signed-in owner reads nothing of A and cannot undo A',
    () async {
      final saved = await h
          .commit(kinds)
          .choose(await item('bugün raporu yaz'), ownerRefNow: a, now: h.now);
      expect(saved.state, StripItemState.saved);
      ScopeService.setCurrentUserId('user-b');
      final port = TaskStoryPorts.current!;
      // The port reads only for the signed-in owner: neither A's rows
      // under A's name nor anything under B's.
      expect(await port.openOn(a, today), isEmpty);
      expect(await port.openOn('acct:user-b', today), isEmpty);
      expect(
        (await JournaledWriters.current!.undo(
          saved.journalId!,
          ownerRef: 'acct:user-b',
        )).status,
        UndoStatus.foreignOwner,
      );
      ScopeService.setCurrentUserId('user-a');
      expect(await tasks(), 1);
      expect(await port.openOn(a, today), hasLength(1));
    },
  );
}

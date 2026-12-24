// L2-082 — the routine kind is bound by the real start of the write gate:
// a story sentence becomes one routine log through the gate, a retry is no
// second row, undo takes it away, another owner is refused and reads
// nothing, a meditation without minutes stores none. Invented values only.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/routine_kind.dart';
import 'package:lifeos/application/story/kinds/routine_story_port.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([RoutineKind()]);
  });
  tearDown(h.tearDown);

  Future<void> own(String id, String name, String owner) => h.db
      .into(h.db.routines)
      .insert(
        RoutinesCompanion.insert(
          id: id,
          moduleType: 'life',
          name: name,
          frequency: 'daily',
          createdAt: h.now,
          updatedAt: h.now,
          ownerRef: Value(owner),
        ),
      );

  /// The strip's prepare step: names the routine the owner keeps.
  Future<StripItem> prepared(String text) async =>
      h.commit(kinds).prepare(h.items(kinds, text).single, h.now);

  Future<List<RoutineLogData>> logs() => h.db.select(h.db.routineLogs).get();

  test('start binds the routine port; a reset clears it', () {
    expect(RoutineStoryPorts.current, isA<GateRoutineStoryPort>());
    WriteGateRuntime.resetForTest();
    expect(RoutineStoryPorts.current, isNull);
  });

  test('create writes one log, a retry no second, undo removes it, '
      'another owner reads nothing', () async {
    await own('r-yoga', 'Yoga', a);
    final item = await prepared('bugün yogamı yaptım');
    final c = h.commit(kinds);
    final saved = await c.choose(item, ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    final l = (await logs()).single;
    expect((l.routineId, l.completed), ('r-yoga', true));
    expect(await h.db.select(h.db.writeJournals).get(), hasLength(1));
    final port = RoutineStoryPorts.current!;
    expect(await port.logsOn(a, l.date), hasLength(1));
    expect(await port.logsOn('acct:user-b', l.date), isEmpty);
    expect(await port.routines('acct:user-b'), isEmpty);

    final again = await c.choose(item, ownerRefNow: a, now: h.now);
    expect(again.note, StripNote.duplicate);
    expect(await logs(), hasLength(1));
    expect(await h.db.select(h.db.writeJournals).get(), hasLength(1));

    await c.undo(saved, ownerRefNow: a);
    expect(await logs(), isEmpty);
  });

  test('a write for another owner than the signed-in one is refused', () async {
    await own('r-yoga', 'Yoga', a);
    final item = await prepared('bugün yogamı yaptım');
    final r = await h
        .commit(kinds)
        .choose(item, ownerRefNow: 'acct:user-b', now: h.now);
    expect(r.state, isNot(StripItemState.saved));
    expect(await logs(), isEmpty);
  });

  test('a meditation sentence without minutes stores no minutes', () async {
    await own('r-med', 'Meditasyon', a);
    final item = await prepared('meditasyon yaptım');
    final saved = await h
        .commit(kinds)
        .choose(item, ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    final l = (await logs()).single;
    expect((l.routineId, l.completed), ('r-med', true));
    expect(l.value, isNull);
  });
}

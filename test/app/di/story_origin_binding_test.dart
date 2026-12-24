// L2-063 — the origin memory is bound by the real start of the write gate:
// a saved story record keeps its sentence under its journal id, a retry
// keeps one entry, an undo forgets it, a permanent erase of the record
// forgets it, another owner reads nothing. Invented values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/story_origin_binding.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/story/story_history_index.dart';
import 'package:lifeos/data/repositories/write/finance_story_expense_store.dart'
    show financeStoryTxId;
import 'package:lifeos/data/story/story_origin_memory.dart';
import 'package:lifeos/domain/story/story_origin.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';

import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  const a = storyBindingOwnerA;
  const text = 'dün 2 litre su içtim';
  const index = PersonalMetaHistoryIndex();

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([MeasureKind()]);
  });
  tearDown(h.tearDown);

  test('start binds the store and the erasure wrap; a reset clears them', () {
    expect(StoryOriginStores.current, isA<PersonalMetaOriginStore>());
    expect(RecordErasureHook.ownedHandler, isNotNull);
    WriteGateRuntime.resetForTest();
    expect(StoryOriginStores.current, isNull);
    expect(RecordErasureHook.ownedHandler, isNull);
  });

  test('create keeps one entry with the sentence; a retry keeps one; undo '
      'forgets it; another owner reads nothing', () async {
    final item = h.items(kinds, text).single;
    final c = h.commit(kinds);
    final saved = await c.choose(item, ownerRefNow: a, now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    var entries = await index.entriesOf(a);
    expect(entries.keys, [saved.journalId]);
    expect(entries.values.single.story, text);
    expect(await index.entriesOf('acct:user-b'), isEmpty);

    await c.choose(item, ownerRefNow: a, now: h.now);
    expect((await index.entriesOf(a)).keys, [saved.journalId]);

    await c.undo(saved, ownerRefNow: a);
    entries = await index.entriesOf(a);
    expect(entries, isEmpty);
  });

  test('erasing a story expense movement by its movement id forgets the '
      'origin kept under its story record id', () async {
    const story = 'dün markete 85 lira verdim';
    await StoryOriginStores.current!.put(
      a,
      'j-exp-1',
      const StoryOriginRef(
        inputId: 'in-exp',
        itemId: 'it-exp',
        kindId: 'expense',
        origin: RecordOrigin.said,
        story: story,
        start: 0,
        end: story.length,
        recordId: 'expense:k-exp-1',
      ),
    );
    expect((await index.entriesOf(a)).keys, ['j-exp-1']);
    await RecordErasureHook.erased(
      financeStoryTxId('2026-12-23', 'k-exp-1'),
      ownerRef: a,
    );
    expect(await index.entriesOf(a), isEmpty);
  });

  test('the sentence is forgotten even when the journal clean-up before it '
      'fails', () async {
    await h
        .commit(kinds)
        .choose(h.items(kinds, text).single, ownerRefNow: a, now: h.now);
    final entry = (await index.entriesOf(a)).values.single;
    // Start wrapped the real handler; replace what it wraps by a failing one
    // and wrap again the way start does.
    RecordErasureHook.ownedHandler = (id, owner) async =>
        throw StateError('journal closed');
    bindStoryOrigins();
    await RecordErasureHook.erased(entry.recordId!, ownerRef: a);
    expect(await index.entriesOf(a), isEmpty);
  });

  test('a permanent erase of the record forgets its origin, and keeps the '
      'erasure working when the forget fails', () async {
    final saved = await h
        .commit(kinds)
        .choose(h.items(kinds, text).single, ownerRefNow: a, now: h.now);
    final entry = (await index.entriesOf(a)).values.single;
    expect(entry.recordId, isNotNull);
    await RecordErasureHook.erased(entry.recordId!, ownerRef: a);
    expect(await index.entriesOf(a), isEmpty, reason: '${saved.journalId}');

    // A failing forget is only logged: the handler before it still ran.
    var innerRan = false;
    final inner = RecordErasureHook.ownedHandler!;
    StoryOriginStores.current = _Failing();
    RecordErasureHook.ownedHandler = (id, owner) async {
      innerRan = true;
      await inner(id, owner);
    };
    await RecordErasureHook.erased('rec-x', ownerRef: a);
    expect(innerRan, isTrue);
  });
}

class _Failing implements StoryOriginStore {
  @override
  Future<void> forgetRecord(String ownerRef, String recordId) =>
      throw StateError('disk');
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

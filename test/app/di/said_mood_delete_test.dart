// L2-156 — a mood said in the chat and deleted from the story history takes
// only itself along: the check-in, the mood said before it and what a file
// added stand again, the undo brings the whole cell back, and the search by
// meaning holds the words of the mood that stands. Each time the WHOLE cell
// is compared. Real start of the write gate, real stores, invented values.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/mood_entry_port_binding.dart';
import 'package:lifeos/app/di/story_brain_binding.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/integrations/brain_embedder.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/chat/chat_story_refresh.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart'
    show MoodLevel;
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart'
    show StoryHistoryIndexes;
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';

/// One direction per mood value, so a stale vector points elsewhere.
class _ByValue implements BrainEmbedder {
  @override
  Future<List<double>> embed(
    String text, {
    EmbeddingPurpose purpose = EmbeddingPurpose.document,
  }) async {
    final v = int.parse(RegExp(r'value: (\d)').firstMatch(text)!.group(1)!);
    return [for (var i = 1; i <= 5; i++) i == v ? 1 : 0];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  const a = storyBindingOwnerA;
  const id = 'mood:2026-12-24';
  final day = DateTime(2026, 12, 24);
  late StoryKinds kinds;
  late BrainDatabase brain;
  late BrainStore store;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      MemoryCategoryPreferences.key('health'): true,
    });
    await h.setUp();
    brain = BrainDatabase(NativeDatabase.memory());
    store = BrainStore(
      repository: DriftBrainRepository(brain),
      index: DriftSemanticIndex(brain),
      erase: brain.eraseAll,
      legacyClaimant: (o) => o,
    );
    kinds = StoryKinds.forTest([MeasureKind()]);
  });
  tearDown(() async {
    unbindStoryBrain();
    await storyBrainSettled();
    await store.close();
    await brain.close();
    await h.tearDown();
  });

  StoryHistory history() => StoryHistory(
    kinds: kinds,
    index: StoryHistoryIndexes.current!,
    journal: StoryJournalLookups.current!,
    activeOwner: () => ownerRefForScope(ScopeService.currentScope()),
  );

  MoodBrainController screen() => MoodBrainController(
    BrainService(repo: store.session.repository, index: store.session.index),
  );

  /// Everything the day's cell holds; null when there is none.
  Future<Map<String, Object?>?> whole() async {
    await storyBrainSettled();
    final c = await store.session.repository.cellById(id);
    return c == null
        ? null
        : {
            'kind': c.kind,
            'label': c.label,
            'occurredAt': c.occurredAt.millisecondsSinceEpoch,
            'recordedAt': c.recordedAt.millisecondsSinceEpoch,
            'provenance': c.provenance,
            'confidence': c.confidence,
            'data': c.data,
          };
  }

  var said = 0;

  /// Says a mood in the chat; on a day that has one the person replaces it.
  Future<void> say(int value) async {
    final commit = h.commit(kinds);
    final item = await commit.prepare(
      h
          .items(kinds, 'my mood was $value out of 5 today', id: 'in-${said++}')
          .single,
      h.now,
      twins: true,
    );
    final saved = await commit.choose(
      item.existing == null
          ? item
          : item.copyWith(conflict: ConflictChoice.replace),
      ownerRefNow: a,
      now: h.now,
    );
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
  }

  Future<void> checkIn(int value) => screen().submit(
    MoodEntry(
      mood: value,
      energy: 3,
      factors: const ['work', 'sleep'],
      date: day,
      note: 'a long walk',
      gratitude: 'tea',
    ),
  );

  Future<HistoryRecord> only() async => (await history().list(a)).single;

  Future<HistoryResult> remove(String tap) async => history().delete(
    await only(),
    confirmed: true,
    ownerRefNow: a,
    actionId: tap,
    now: h.now,
  );

  /// Deletes the said mood: [before] stands; the undo gives all of it back.
  Future<void> deleteAndBack(
    Map<String, Object?>? before, {
    HistoryState state = HistoryState.deleted,
  }) async {
    final full = await whole();
    final gone = await remove('del');
    expect(gone.status, HistoryStatus.applied);
    expect(await whole(), before);
    final r = await only();
    expect(r.state, state);
    final undo = await history().undo(r, gone.journalId!, ownerRefNow: a);
    expect(undo.status, HistoryStatus.applied);
    expect(await whole(), full);
    expect((await only()).canDelete, isTrue);
  }

  test('said alone: the day is empty, and full again', () async {
    await say(4);
    await deleteAndBack(null);
  });

  test('said over a check-in: the check-in stands again with its note, '
      'gratitude and factors', () async {
    await checkIn(3);
    final before = await whole();
    await say(4);
    expect((await whole())!['data'], containsPair('note', 'a long walk'));
    await deleteAndBack(before);
  });

  test('said, checked in, said again: the check-in stands again', () async {
    await say(5);
    await checkIn(3);
    final before = await whole();
    await say(2);
    await deleteAndBack(before);
  });

  test('said twice: the first one stands again and can be deleted '
      'too', () async {
    await say(4);
    final first = await whole();
    await say(2);
    await deleteAndBack(first, state: HistoryState.changed);
    await remove('one');
    expect(await whole(), first);
    expect(
      ((await only()).proposal! as MeasureProposal).quantity,
      const Quantity(4, 'score'),
    );
    expect((await remove('two')).status, HistoryStatus.applied);
    expect(await whole(), isNull);
    expect((await only()).state, HistoryState.deleted);
  });

  test('corrected after it replaced a check-in: the check-in stands '
      'again', () async {
    await checkIn(3);
    final before = await whole();
    await say(4);
    final fix = await history().correct(
      await only(),
      {'value': const Quantity(1, 'score')},
      ownerRefNow: a,
      actionId: 'fix',
      now: h.now,
    );
    expect(fix.status, HistoryStatus.applied);
    await deleteAndBack(before);
  });

  test('a check-in made after the said one: nothing is offered and nothing '
      'of it is touched', () async {
    await say(4);
    final record = await only();
    await checkIn(3);
    final before = await whole();
    expect((await only()).canDelete, isFalse);
    final gone = await history().delete(
      record,
      confirmed: true,
      ownerRefNow: a,
      actionId: 'del',
      now: h.now,
    );
    expect(gone.written, isFalse);
    expect(await whole(), before);
  });

  group('the file of another app adds its note to a said mood', () {
    test('said alone: the file\'s own entry stands when the said one '
        'goes', () async {
      await say(4);
      await screen().importMood(2, day, note: 'from the file');
      final data = (await whole())!['data']! as Map;
      expect((data['value'], data['note']), (4, 'from the file'));
      final full = await whole();
      final gone = await remove('del');
      expect(gone.status, HistoryStatus.applied);
      final left = (await whole())!['data']! as Map;
      expect((left['value'], left['note']), (2, 'from the file'));
      expect((await only()).state, HistoryState.deleted);
      await history().undo(await only(), gone.journalId!, ownerRefNow: a);
      expect(await whole(), full);
      // The same file again adds nothing.
      await screen().importMood(2, day, note: 'from the file');
      expect(await whole(), full);
    });

    test('said over a mood without words: the note stays with that '
        'one', () async {
      await screen().submitMoodOnly(3, day);
      await say(4);
      await screen().importMood(2, day, note: 'from the file');
      expect((await remove('del')).status, HistoryStatus.applied);
      final left = (await whole())!['data']! as Map;
      expect((left['value'], left['note']), (3, 'from the file'));
    });
  });

  test('the search by meaning holds the mood that stands: after a save, a '
      'correction, a deletion and each undo', () async {
    MoodEntryPorts.current = GateMoodEntryPort(embedder: _ByValue());
    Future<int?> meant() async {
      for (var v = 1; v <= 5; v++) {
        final near = await store.session.index.nearest([
          for (var i = 1; i <= 5; i++) i == v ? 1 : 0,
        ]);
        if (near.any((s) => s.score > 0.9)) return v;
      }
      return null;
    }

    await checkIn(3);
    expect(await meant(), isNull);
    await say(4);
    expect(await meant(), 4);
    final fix = await history().correct(
      await only(),
      {'value': const Quantity(1, 'score')},
      ownerRefNow: a,
      actionId: 'fix',
      now: h.now,
    );
    expect(await meant(), 1);
    await history().undo(await only(), fix.journalId!, ownerRefNow: a);
    expect(await meant(), 4);
    final gone = await remove('del');
    expect(await meant(), 3);
    await history().undo(await only(), gone.journalId!, ownerRefNow: a);
    expect(await meant(), 4);
  });

  test('a said mood that is deleted is not found by its meaning', () async {
    MoodEntryPorts.current = GateMoodEntryPort(embedder: _ByValue());
    await say(4);
    expect(await store.session.index.size(), 1);
    await remove('del');
    expect(await store.session.index.size(), 0);
  });

  test('when the chat has its lists read again, the mood of today and the '
      'mood list are read again too', () async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final c = ProviderContainer(
      overrides: [brainStoreProvider.overrideWithValue(store)],
    );
    addTearDown(c.dispose);
    Future<int?> card() async => (await c.read(moodTodayProvider.future))?.mood;
    Future<List<int>> list() async => [
      for (final m in await c.read(moodHistoryProvider.future)) m.mood,
    ];
    void told() => refreshStoryAreas(c.invalidate, () {});
    await screen().submit(MoodEntry(mood: 4, energy: 3, date: today));
    expect(await card(), 4);
    expect(await list(), [4]);
    await screen().submit(MoodEntry(mood: 3, energy: 3, date: today));
    told();
    expect(await card(), 3);
    expect(await list(), [3]);
  });

  group('the mood section of the health screen reads the day\'s mood', () {
    final today = DateTime.now();
    Future<List<MoodLevel>> shown() async {
      final c = ProviderContainer(
        overrides: [brainStoreProvider.overrideWithValue(store)],
      );
      addTearDown(c.dispose);
      final sub = c.listen(moodRecordsProvider, (_, _) {});
      addTearDown(sub.close);
      return [for (final m in await c.read(moodRecordsProvider.future)) m.mood];
    }

    test('of a check-in', () async {
      expect(await shown(), isEmpty);
      await screen().submit(MoodEntry(mood: 2, energy: 3, date: today));
      expect(await shown(), [MoodLevel.bad]);
    });

    test('of a file', () async {
      await screen().importMood(5, today, note: 'from the file');
      expect(await shown(), [MoodLevel.great]);
    });

    test('of the chat', () async {
      await store.session.repository.upsertCell(
        Cell(
          id: 'mood:said',
          family: CellFamily.measurement,
          domain: LifeDomain.health,
          kind: 'mood',
          label: 'Ruh hali',
          occurredAt: DateTime(today.year, today.month, today.day),
          recordedAt: today,
          provenance: Provenance.userStated,
          data: const {'value': 4, 'source': 'story'},
        ),
      );
      expect(await shown(), [MoodLevel.good]);
    });
  });
}

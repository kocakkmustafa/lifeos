// L2-156 — every measure a sentence can become is really kept: said, saved
// through the REAL start of the write gate, read back in the unit its store
// uses, listed, found by the search, corrected, deleted and brought back,
// with the brain's day cell the insights read. A new [MeasureType] without a
// case here turns the first test red. All values are invented.
import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/story_brain_binding.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/data/sources/old_entries_search_source.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_search_source.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/story/strip_words.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';

typedef _Case = ({
  String text,
  String day,
  Quantity was,
  num cell,
  Quantity to,
  num cellTo,
  String metric,
});

const _cases = <MeasureType, _Case>{
  MeasureType.water: (
    text: 'dün 2 litre su içtim',
    day: '2026-12-23',
    was: Quantity(2000, 'ml'),
    cell: 2000,
    to: Quantity(1500, 'ml'),
    cellTo: 1500,
    metric: 'water_ml',
  ),
  MeasureType.sleep: (
    text: 'dün gece 7 saat uyudum',
    day: '2026-12-24',
    was: Quantity(7, 'h'),
    cell: 7,
    to: Quantity(6, 'h'),
    cellTo: 6,
    metric: 'sleep_hours',
  ),
  MeasureType.caffeine: (
    text: 'dün 2 kahve içtim',
    day: '2026-12-23',
    was: Quantity(2, 'count'),
    cell: 2,
    to: Quantity(3, 'count'),
    cellTo: 3,
    metric: 'caffeine_count',
  ),
  MeasureType.steps: (
    text: 'dün 8000 adım attım',
    day: '2026-12-23',
    was: Quantity(8000, 'steps'),
    cell: 8000,
    to: Quantity(9000, 'steps'),
    cellTo: 9000,
    metric: 'steps',
  ),
  MeasureType.mood: (
    text: 'my mood was 4 out of 5 today',
    day: '2026-12-24',
    was: Quantity(4, 'score'),
    cell: 4,
    to: Quantity(2, 'score'),
    cellTo: 2,
    metric: 'mood',
  ),
  MeasureType.workout: (
    text: 'dün 30 dakika antrenman yaptım',
    day: '2026-12-23',
    was: Quantity(30, 'min'),
    cell: 30,
    to: Quantity(45, 'min'),
    cellTo: 45,
    metric: 'workout_minutes',
  ),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late StoryKinds kinds;
  late BrainDatabase brain;
  late BrainStore store;
  const a = storyBindingOwnerA;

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

  Future<Cell?> cell(String id) async {
    await storyBrainSettled();
    return store.session.repository.cellById(id);
  }

  Future<num?> value(String id) async =>
      (await cell(id))?.data['value'] as num?;

  Future<StripItem> choose(String text, {String id = 'in-1'}) => h
      .commit(kinds)
      .choose(
        h.items(kinds, text, id: id).single,
        ownerRefNow: a,
        now: h.now,
      );

  /// The metric names the search finds the owner's records by.
  Future<List<Object?>> found() async => [
    for (final r in [
      ...await OldEntriesSearchSource(
        h.db,
        financeDays: (_) => const [],
      ).recordsOf(a),
      ...await BrainSearchSource().recordsOf(a),
    ])
      (jsonDecode(r.payload) as Map)['metric'],
  ];

  test('every measure has its case', () {
    expect(_cases.keys.toSet(), MeasureType.values.toSet());
  });

  for (final MapEntry(key: type, value: c) in _cases.entries) {
    test('${type.name}: said, kept in the unit of its store, listed, found, '
        'corrected, deleted and back', () async {
      final id = '${type.captureType.name}:${c.day}';
      final item = h.items(kinds, c.text).single;
      expect((item.proposal as MeasureProposal).type, type);
      final saved = await choose(c.text);
      expect(saved.state, StripItemState.saved, reason: '${saved.note}');
      expect(await value(id), c.cell);
      expect(await found(), [c.metric]);
      if (type.store == MeasureStore.dayEntry) {
        expect((await HealthEntryStore.open()).length, 1);
      }

      final r = (await history().list(a)).single;
      expect(r.state, HistoryState.saved);
      expect((r.proposal! as MeasureProposal).type, type);
      expect((r.proposal! as MeasureProposal).quantity, c.was);
      expect(r.proposal!.field('day')!.value, c.day);

      final fix = await history().correct(
        r,
        {'value': c.to},
        ownerRefNow: a,
        actionId: 'fix',
        now: h.now,
      );
      expect(fix.status, HistoryStatus.applied, reason: '$fix');
      expect(await value(id), c.cellTo);
      final fixed = (await history().list(a)).single;
      expect((fixed.proposal! as MeasureProposal).quantity, c.to);
      final back = await history().undo(fixed, fix.journalId!, ownerRefNow: a);
      expect(back.status, HistoryStatus.applied, reason: '$back');
      expect(await value(id), c.cell);

      final gone = await history().delete(
        (await history().list(a)).single,
        confirmed: true,
        ownerRefNow: a,
        actionId: 'del',
        now: h.now,
      );
      expect(gone.status, HistoryStatus.applied, reason: '$gone');
      expect(await cell(id), isNull);
      expect(await found(), isEmpty);
      final deleted = (await history().list(a)).single;
      expect(deleted.state, HistoryState.deleted);
      final again = await history().undo(
        deleted,
        gone.journalId!,
        ownerRefNow: a,
      );
      expect(again.status, HistoryStatus.applied, reason: '$again');
      expect(await value(id), c.cell);
      expect(await found(), [c.metric]);
    });

    test('${type.name}: the undo of the save leaves nothing', () async {
      final saved = await choose(c.text);
      await h.commit(kinds).undo(saved, ownerRefNow: a);
      expect(await cell('${type.captureType.name}:${c.day}'), isNull);
      expect(await found(), isEmpty);
    });
  }

  group('a day that has a mood', () {
    const id = 'mood:2026-12-24';
    Future<void> onScreen(int v) => store.session.repository.upsertCell(
      Cell(
        id: id,
        family: CellFamily.measurement,
        domain: LifeDomain.health,
        kind: 'mood',
        label: 'Ruh hali',
        occurredAt: DateTime(2026, 12, 24),
        recordedAt: h.now,
        provenance: Provenance.userStated,
        data: {'value': v, 'note': 'a day', 'source': 'mood_tracker'},
      ),
    );

    test('is asked about: kept, or replaced with its words kept, and the '
        'undo brings it back', () async {
      await onScreen(3);
      final item = await h
          .commit(kinds)
          .prepare(
            h.items(kinds, 'my mood was 4 out of 5 today').single,
            h.now,
            twins: true,
          );
      expect(item.existing, isNotNull);
      expect(item.conflict, ConflictChoice.keepExisting);
      final words = StripWords(
        lookupAppLocalizations(const Locale('en')),
        'en',
      );
      expect(words.offersKeepBoth(MeasureKind.kindId, item.proposal), isFalse);
      expect(await value(id), 3);

      final saved = await h
          .commit(kinds)
          .choose(
            item.copyWith(conflict: ConflictChoice.replace),
            ownerRefNow: a,
            now: h.now,
          );
      expect(saved.state, StripItemState.saved, reason: '${saved.note}');
      final now = (await cell(id))!;
      expect(now.data['value'], 4);
      expect(now.data['note'], 'a day');

      final undone = await h.commit(kinds).undo(saved, ownerRefNow: a);
      expect(undone.state, isNot(StripItemState.saved));
      final before = (await cell(id))!;
      expect(
        (before.data['value'], before.data['source']),
        (3, 'mood_tracker'),
      );
    });

    test('a mood changed on the mood screen since is not changed or deleted '
        'from the chat', () async {
      await choose('my mood was 4 out of 5 today');
      final r = (await history().list(a)).single;
      await onScreen(2);
      final d = await history().delete(
        r,
        confirmed: true,
        ownerRefNow: a,
        actionId: 'del',
        now: h.now,
      );
      expect(d.written, isFalse);
      final f = await history().correct(
        r,
        {'value': const Quantity(5, 'score')},
        ownerRefNow: a,
        actionId: 'fix',
        now: h.now,
      );
      expect(f.written, isFalse);
      expect(await value(id), 2);
    });
  });

  test('steps told another way come back when the said ones go, also after a '
      'second undo', () async {
    const id = 'steps:2026-12-24';
    await CaptureBrainBridge(
      store.session.repository,
      (_) async {},
    ).ingest(CaptureType.steps, 5000, h.now);
    expect(await value(id), 5000);
    final saved = await choose('bugün 8000 adım attım');
    expect(await value(id), 8000);
    await h.commit(kinds).undo(saved, ownerRefNow: a);
    expect(await value(id), 5000);
    expect((await cell(id))!.data.keys, isNot(contains('story_before')));
  });

  test('caffeine told twice is the sum of the day', () async {
    await choose('dün 2 kahve içtim');
    await choose('dün 1 kahve içtim', id: 'in-2');
    expect(await value('caffeine:2026-12-23'), 3);
  });
}

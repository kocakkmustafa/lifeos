// L2-080 — a mood saved by the released app (every switch off) is corrected,
// deleted and brought back from the list of moods: over the REAL start of the
// write gate, the production capture commit and stores. Each time the WHOLE
// cell and the sentences are compared. Invented values only.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/domain/capture/saved_record_change.dart';
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_origin.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/saved_mood_change.dart';
import 'package:lifeos/shared/widgets/story_origin_line.dart'
    show StoryHistoryIndexes;
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';
import '../../helpers/health_value_gate_fake.dart';

const _day = '2026-12-24';
const _id = 'mood:$_day';
final _date = DateTime(2026, 12, 24);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late BrainDatabase brain;
  late BrainStore store;
  late ProviderContainer c;
  var tellings = 0;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      MemoryCategoryPreferences.key('health'): true,
    });
    await h.setUp();
    RecordErasureHook.locker = recordEraseLocker;
    brain = BrainDatabase(NativeDatabase.memory());
    store = BrainStore(
      repository: DriftBrainRepository(brain),
      index: DriftSemanticIndex(brain),
      erase: brain.eraseAll,
      legacyClaimant: (o) => o,
    );
    c = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(h.db),
        brainStoreProvider.overrideWithValue(store),
      ],
    );
  });
  tearDown(() async {
    c.dispose();
    RecordErasureHook.locker = null;
    await store.close();
    await brain.close();
    await h.tearDown();
  });

  SavedMoodChange change() => c.read(savedMoodChangeProvider);
  MoodBrainController screen() => c.read(moodBrainControllerProvider);

  /// What Approve in the chat does.
  Future<void> tell(String text) async {
    final now = DateTime(2026, 12, 24, 9).add(Duration(seconds: tellings++));
    final cands = [
      for (final x in parseCaptureCandidates(text, now: now))
        x.canPersist ? x : x.confirm(now),
    ];
    final r = await c
        .read(captureCommitProvider)
        .commit(
          cands,
          day: _date,
          ownerRef: currentCaptureOwnerRef(),
          currencyCode: 'TRY',
          replaceMood: true,
        );
    expect(r.outcomes, everyElement(CandidateWriteOutcome.written));
    // Two moods of one day are told apart by when they were told.
    await Future<void>.delayed(const Duration(milliseconds: 3));
  }

  Future<void> checkIn(int value) async {
    await screen().submit(
      MoodEntry(
        mood: value,
        energy: 3,
        anxiety: 4,
        factors: const ['work'],
        date: _date,
        note: 'a long walk',
        gratitude: 'tea',
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 3));
  }

  Future<Map<String, Object?>?> cell(String id) async {
    final x = await store.session.repository.cellById(id);
    return x == null
        ? null
        : {
            'at': x.occurredAt.millisecondsSinceEpoch,
            'recordedAt': x.recordedAt.millisecondsSinceEpoch,
            'data': x.data,
          };
  }

  Future<List<CaptureCandidateRow>> rows() async =>
      (await h.db.select(h.db.captureCandidates).get())
        ..sort((a, b) => a.id.compareTo(b.id));

  Future<List<String>> words() async =>
      [for (final r in await rows()) r.rawText]..sort();

  Future<int?> value() async =>
      ((await cell(_id))?['data'] as Map?)?['value'] as int?;

  Future<ShownMood> shown() async => (await change().on(_day))!;

  for (final user in [null, 'user-a']) {
    group(user == null ? 'guest' : 'account', () {
      setUp(() => ScopeService.setCurrentUserId(user));

      test('told in the chat: corrected in place, taken back', () async {
        await tell('ruh halim 4');
        final before = await cell(_id);
        final said = await words();
        expect(said, hasLength(1));
        expect(await change().wordsOf(await shown()), said.single);

        final r = await change().correct(await shown(), 2);
        expect(r.change, RecordChange.done);
        expect(await cell(_id), {
          ...before!,
          'data': {...before['data']! as Map, 'value': 2},
        });
        expect(await words(), said, reason: 'what was said stays as said');

        expect(await r.undo!(), RecordChange.done);
        expect(await cell(_id), before);
      });

      test('told in the chat: deleted with its sentence, both back', () async {
        await tell('ruh halim 4');
        final (before, said) = (await cell(_id), await rows());
        final r = await change().delete(await shown());
        expect(r.change, RecordChange.done);
        expect(await cell(_id), isNull);
        expect(await rows(), isEmpty);
        expect(await change().on(_day), isNull);

        expect(await r.undo!(), RecordChange.done);
        expect(await cell(_id), before);
        expect(await rows(), said);
      });

      test('a check-in goes with its words; energy and anxiety stay', () async {
        await checkIn(4);
        final before = await cell(_id);
        final energy = await cell('energy:$_day');
        final anxiety = await cell('anxiety:$_day');
        expect([energy, anxiety], everyElement(isNotNull));
        final r = await change().delete(await shown());
        expect(await cell(_id), isNull);
        expect(await cell('energy:$_day'), energy);
        expect(await cell('anxiety:$_day'), anxiety);
        expect(await r.undo!(), RecordChange.done);
        expect(await cell(_id), before);
      });

      test('the mood it took the place of stands again', () async {
        await checkIn(4);
        final first = await cell(_id);
        await tell('ruh halim 2');
        final second = await cell(_id);
        final r = await change().delete(await shown());
        expect(await cell(_id), first);
        expect(await rows(), isEmpty);
        expect(await r.undo!(), RecordChange.done);
        expect(await cell(_id), second);
        expect(await rows(), hasLength(1));
      });

      test('of two tellings only the words of the deleted one go', () async {
        await tell('ruh halim 4');
        final first = await words();
        await tell('ruh halim 2');
        final both = await words();
        expect(both, hasLength(2));
        final r = await change().delete(await shown());
        expect(await value(), 4);
        expect(await words(), first);
        expect(await r.undo!(), RecordChange.done);
        expect(await value(), 2);
        expect(await words(), both);
      });
    });
  }

  test('L2-173: without the consent a mood is not corrected, but deleted and '
      'brought back; a correction goes back after a withdrawal', () async {
    await checkIn(4);
    await tell('ruh halim 3');
    final before = await cell(_id);
    final gate = bindFakeHealthGate();
    final no = await change().correct(await shown(), 2);
    expect((no.change, no.told), (RecordChange.notDone, true));
    expect(await cell(_id), before);
    expect(gate.asked, hasLength(1));

    // The mood it had replaced stands again, and goes again.
    final gone = await change().delete(await shown());
    expect(gone.change, RecordChange.done);
    expect(await value(), 4);
    expect(await gone.undo!(), RecordChange.done);
    expect(await cell(_id), before);
    expect(gate.asked, hasLength(1));

    gate.yes = true;
    final yes = await change().correct(await shown(), 2);
    expect(await value(), 2);
    gate.open = false;
    expect(await yes.undo!(), RecordChange.done);
    expect(await cell(_id), before);
  });

  test('a mood told since the list was read is not touched', () async {
    await tell('ruh halim 4');
    final old = await shown();
    await tell('ruh halim 2');
    expect((await change().correct(old, 5)).change, RecordChange.notDone);
    expect((await change().delete(old)).change, RecordChange.notDone);
    expect(await value(), 2);
    expect(await words(), hasLength(2));
  });

  test('an undo after a later change takes nothing back', () async {
    await tell('ruh halim 4');
    final r = await change().correct(await shown(), 2);
    await change().correct(await shown(), 5);
    expect(await r.undo!(), RecordChange.changedSince);
    expect(await value(), 5);

    final gone = await change().delete(await shown());
    await checkIn(3);
    expect(await gone.undo!(), RecordChange.changedSince);
    expect(await value(), 3);
    expect(await words(), isEmpty, reason: 'the deleted mood does not stand');
  });

  for (final user in [null, 'user-a']) {
    test('without the write gate nothing goes, ${user ?? 'guest'}', () async {
      ScopeService.setCurrentUserId(user);
      await tell('ruh halim 4');
      final (before, said) = (await cell(_id), await rows());
      final mood = await shown();
      final gate = JournaledWriters.current;
      expect(gate, isNotNull);
      JournaledWriters.current = null;
      addTearDown(() => JournaledWriters.current = gate);
      expect((await change().delete(mood)).change, RecordChange.notDone);
      expect((await change().correct(mood, 2)).change, RecordChange.notDone);
      expect(await cell(_id), before);
      expect(await rows(), said);
    });
  }

  test('only a whole number of one to five is written', () async {
    await tell('ruh halim 4');
    for (final v in [0.0, 6.0, 2.5, -1.0, double.nan, double.infinity]) {
      final r = await change().correct(await shown(), v);
      expect((r.change, r.undo), (RecordChange.notDone, null), reason: '$v');
    }
    expect(await value(), 4);
  });

  test('another account: neither the mood nor its undo is touched', () async {
    await tell('ruh halim 4');
    final mine = await shown();
    final r = await change().correct(mine, 2);
    final now = await shown();
    ScopeService.setCurrentUserId('user-b');
    expect(await change().on(_day), isNull);
    expect(await r.undo!(), RecordChange.notDone);
    expect((await change().correct(now, 5)).change, RecordChange.notDone);
    expect((await change().delete(now)).change, RecordChange.notDone);
    ScopeService.setCurrentUserId('user-a');
    expect(await value(), 2);
    expect(await words(), hasLength(1));
  });

  test('a mood of a file is deleted and never corrected', () async {
    await screen().importMood(4, _date, note: 'from the file');
    final before = await cell(_id);
    final mood = await shown();
    expect(SavedMoodChange.fromFile(mood.cell), isTrue);
    expect((await change().correct(mood, 2)).change, RecordChange.notDone);
    expect(await cell(_id), before);
    final r = await change().delete(mood);
    expect(r.change, RecordChange.done);
    expect(await cell(_id), isNull);
    expect(await r.undo!(), RecordChange.done);
    expect(await cell(_id), before);

    // A mood the person told over it is theirs; the file's stands again.
    await tell('ruh halim 2');
    await change().delete(await shown());
    expect(await cell(_id), before);
  });

  group('said in a story while it was switched on', () {
    final kinds = StoryKinds.forTest([MeasureKind()]);
    var said = 0;

    Future<void> say(int v) async {
      final commit = h.commit(kinds);
      final item = await commit.prepare(
        h
            .items(kinds, 'my mood was $v out of 5 today', id: 'in-${said++}')
            .single,
        h.now,
        twins: true,
      );
      final saved = await commit.choose(
        item.existing == null
            ? item
            : item.copyWith(conflict: ConflictChoice.replace),
        ownerRefNow: storyBindingOwnerA,
        now: h.now,
      );
      expect(saved.state, StripItemState.saved, reason: '${saved.note}');
      await Future<void>.delayed(const Duration(milliseconds: 3));
    }

    Future<Map<String, Object?>> origins() async => {
      for (final MapEntry(:key, :StoryOriginRef value)
          in (await StoryHistoryIndexes.current!.entriesOf(
            storyBindingOwnerA,
          )).entries)
        key: value.toJson(),
    };

    test('corrected and deleted with its sentence, both back', () async {
      await say(4);
      final (before, told) = (await cell(_id), await origins());
      expect(told, hasLength(1));
      expect(await change().wordsOf(await shown()), contains('4 out of 5'));
      final fix = await change().correct(await shown(), 2);
      expect(await value(), 2);
      expect(await origins(), told);
      expect(await fix.undo!(), RecordChange.done);

      final r = await change().delete(await shown());
      expect(await cell(_id), isNull);
      expect(await origins(), isEmpty);
      expect(await r.undo!(), RecordChange.done);
      expect(await cell(_id), before);
      expect(await origins(), told);
    });

    test('of three tellings only the last one\'s sentence goes', () async {
      for (final v in [4, 2, 5]) {
        await say(v);
      }
      final told = await origins();
      expect(told, hasLength(3));
      final r = await change().delete(await shown());
      expect(await value(), 2);
      expect(
        [for (final o in (await origins()).values) (o as Map?)?['story']],
        [contains('4 out of'), contains('2 out of')],
      );
      expect(await r.undo!(), RecordChange.done);
      expect(await origins(), told);
    });

    test('left to its own history while that is offered', () async {
      await say(4);
      final offered = SavedMoodChange(
        c.read(captureSentencesProvider),
        storyOffered: () => true,
      );
      expect(await offered.on(_day), isNull);
    });
  });
}

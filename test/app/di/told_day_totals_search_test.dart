// A total of the day told in the chat (a training, steps) is kept only as a
// cell of the brain: the record search finds it, deletes it and takes the
// delete back. "Pas" said as the French negation is not the word for steps.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/found_record_delete.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/app/di/search_language_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/record_search.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/story_day_cells.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';
import '../../helpers/health_value_gate_fake.dart';

const _all = SearchSensitive.all;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late ProviderContainer container;
  late BrainDatabase brain;

  final day = DateTime(2026, 11, 8);
  const workout = 'brain:workout:2026-11-08';
  const steps = 'brain:steps:2026-11-08';

  Future<void> start([String language = 'tr']) async {
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(h.db),
        brainStoreProvider.overrideWithValue(BrainStore.bound!),
        searchLanguageProvider.overrideWithValue(language),
      ],
    );
    container.read(searchIndexProvider);
    await container.read(memoryCategoryPreferencesProvider.future);
  }

  setUp(() async {
    await h.setUp();
    SharedPreferences.setMockInitialValues({
      for (final c in MemoryCategoryPreferences.categories)
        MemoryCategoryPreferences.key(c): true,
    });
    brain = BrainDatabase(NativeDatabase.memory());
    BrainStore.bound = BrainStore(
      repository: DriftBrainRepository(brain),
      index: DriftSemanticIndex(brain),
      erase: brain.eraseAll,
      legacyClaimant: (_) => null,
    );
  });

  tearDown(() async {
    container.dispose();
    BrainStore.bound = null;
    await brain.close();
    await h.tearDown();
  });

  String owner() => RecordErasureHook.currentOwnerRef();
  FoundRecordDelete deletes() => container.read(foundRecordDeleteProvider);
  Future<Cell?> cell(String ref) => container
      .read(brainServiceProvider)
      .repo
      .cellById(ref.substring('brain:'.length));

  Future<List<SearchHit>> ask(String words, [String language = 'tr']) =>
      searchRecords(
        container.read(searchIndexProvider),
        raw: words,
        now: DateTime(2026, 11, 9, 12),
        owner: owner(),
        enabledMask: _all,
        language: language,
      );
  Future<List<String>> refs(String words, [String language = 'tr']) async => [
    for (final hit in await ask(words, language)) hit.ref,
  ];

  var tellings = 0;
  Future<void> tell(String text) async {
    final now = DateTime(2026, 11, 8, 9).add(Duration(seconds: tellings++));
    final r = await container
        .read(captureCommitProvider)
        .commit(
          [
            for (final x in parseCaptureCandidates(text, now: now))
              x.canPersist ? x : x.confirm(now),
          ],
          day: day,
          ownerRef: owner(),
          currencyCode: 'TRY',
          replaceMood: true,
        );
    expect(r.written, 1, reason: text);
  }

  Future<void> tellBoth() async {
    await tell('30 dakika koştum');
    await tell('8000 adım attım');
  }

  test('told in the chat, found by their words', () async {
    await start();
    await tellBoth();
    for (final words in ['spor', 'antrenman', 'dün spor']) {
      expect(await refs(words), [workout], reason: words);
    }
    for (final words in ['adım', 'kaç adım attım', 'dün kaç adım attım']) {
      expect(await refs(words), [steps], reason: words);
    }
    // "What is my name" and "a first step" ask for no steps.
    for (final words in ['benim adım ne', 'adım neydi']) {
      expect(await refs(words), isEmpty, reason: words);
    }
  });

  // language: (a question for the training, one for the steps)
  const asked = {
    'tr': ('antrenman', 'adım'),
    'en': ('workout', 'steps'),
    'de': ('training', 'schritte'),
    'es': ('entrenamiento', 'pasos'),
    'fr': ('entraînement', 'combien de pas'),
    'it': ('allenamento', 'passi'),
    'pt': ('treino', 'passos'),
    'pl': ('trening', 'kroki'),
    'id': ('latihan', 'langkah'),
    'ar': ('تمرين', 'الخطوات'),
    'hi': ('व्यायाम', 'कदम'),
    'ko': ('운동', '걸음'),
    'ja': ('トレーニング', '歩数'),
    'zh': ('锻炼', '步数'),
  };
  for (final MapEntry(key: language, value: (training, walked))
      in asked.entries) {
    test('$language: both are found', () async {
      await start(language);
      await tellBoth();
      expect(await refs(training, language), [workout], reason: training);
      expect(await refs(walked, language), [steps], reason: walked);
    });
  }

  test('"pas" of a negation is not the word for steps', () async {
    await start('fr');
    await container
        .read(healthEntriesProvider(day).notifier)
        .addEntry(
          DailyEntry(
            id: 'steps-1',
            date: day,
            trackerType: TrackerTypes.steps,
            value: 8000,
            unit: 'steps',
          ),
        );
    for (final words in [
      "je n'ai pas mangé hier",
      'je n’ai pas mangé hier',
      "je n'ai pas dormi",
      'je ne mange pas',
      "j'ai pas mangé hier",
      "ce n'est pas vrai",
    ]) {
      expect(
        await refs(words, 'fr'),
        isNot(contains('health:steps-1')),
        reason: words,
      );
    }
    for (final words in [
      'pas',
      'mes pas',
      'mes pas hier',
      'combien de pas',
      'combien de pas hier',
      "combien de pas n'ai-je fait hier",
    ]) {
      expect(await refs(words, 'fr'), ['health:steps-1'], reason: words);
    }
  });

  test('"adım" stays the steps beside a day, a sum or a number', () async {
    await start();
    await container
        .read(healthEntriesProvider(day).notifier)
        .addEntry(
          DailyEntry(
            id: 'steps-1',
            date: day,
            trackerType: TrackerTypes.steps,
            value: 8000,
            unit: 'steps',
          ),
        );
    const times = ['', 'dün', 'dünkü', 'bu ay', 'kasım', 'geçen hafta'];
    const sums = ['', 'toplam', 'kaç', 'ne kadar', '8000'];
    const forms = [
      'adım',
      'adım ne',
      'adım nedir',
      'adım ne oldu',
      'adım kaç',
      'benim adım',
      'benim adım ne',
      'benim adım kaç',
    ];
    // The bare question for the person's name, and nothing else.
    const name = {
      'adım ne',
      'adım neydi',
      'adım nedir',
      'benim adım ne',
      'benim adım neydi',
      'benim adım nedir',
    };
    final questions = {
      for (final time in times)
        for (final sum in sums)
          for (final form in forms) ...[
            [time, sum, form].where((w) => w.isNotEmpty).join(' '),
            [form, sum, time].where((w) => w.isNotEmpty).join(' '),
          ],
      ...name,
      'Adım ne?',
      'Benim adım neydi?',
    };
    // A month before a number reads as its year: nothing is found, as before.
    questions.removeWhere((q) => q.contains('kasım 8000'));
    final wrong = [
      for (final q in questions)
        if ((await refs(q)).contains('health:steps-1') ==
            (name.contains(q) || q == 'Adım ne?' || q == 'Benim adım neydi?'))
          q,
    ];
    expect(wrong, isEmpty);
  });

  Future<void> deleteAndUndo(String words, String ref, num value) async {
    final hit = (await ask(words)).single;
    expect(hit.ref, ref);
    expect(await deletes().offered(hit), isTrue);
    expect(
      await deletes().delete(hit, owner: owner()),
      FoundDeleteResult.deleted,
    );
    expect(await cell(ref), isNull);
    expect(await ask(words), isEmpty);
    expect(deletes().undoable(hit), isTrue);
    expect(await deletes().undo(hit, owner: owner()), isTrue);
    expect((await cell(ref))!.data['value'], value);
    expect(await refs(words), [ref]);
    expect(deletes().undoable(hit), isFalse);
  }

  test('a found total is deleted and comes back with the undo', () async {
    await start();
    await tellBoth();
    await deleteAndUndo('spor', workout, 30);
    await deleteAndUndo('adım', steps, 8000);
  });

  test('a total told anew after the delete is not overwritten', () async {
    await start();
    await tell('30 dakika koştum');
    final hit = (await ask('spor')).single;
    await deletes().delete(hit, owner: owner());
    await tell('10 dakika koştum');
    expect(await deletes().undo(hit, owner: owner()), isFalse);
    expect((await cell(workout))!.data['value'], 10);
  });

  test('no total comes back after the brain was reset', () async {
    await start();
    await tell('30 dakika koştum');
    final hit = (await ask('spor')).single;
    await deletes().delete(hit, owner: owner());
    await StoryShareReset.mark(DateTime.now().add(const Duration(seconds: 1)));
    expect(await deletes().undo(hit, owner: owner()), isFalse);
    expect(await cell(workout), isNull);
  });

  test('the share of the day entries stays in the day total', () async {
    await start();
    await tell('30 dakika koştum');
    final repo = container.read(brainServiceProvider).repo;
    final told = (await cell(workout))!;
    // A story's entry of 20 minutes stands beside it; the entry itself is
    // found on its own.
    await repo.upsertCell(
      told.copyWith(
        data: {
          ...told.data,
          'value': 50.0,
          kStoryShare: {'entry-1': 20.0},
        },
      ),
    );
    final hit = (await ask('spor')).single;
    expect(hit.body, contains('30'));
    expect(hit.body, isNot(contains('50')));
    expect(
      await deletes().delete(hit, owner: owner()),
      FoundDeleteResult.deleted,
    );
    expect((await cell(workout))!.data['value'], 20);
    expect(await ask('spor'), isEmpty);
    expect(await deletes().undo(hit, owner: owner()), isTrue);
    expect((await cell(workout))!.data['value'], 50);
  });

  test('a delete and its undo ask for no health consent', () async {
    await start();
    await tell('30 dakika koştum');
    final repo = container.read(brainServiceProvider).repo;
    final told = (await cell(workout))!;
    await repo.upsertCell(
      told.copyWith(
        data: {
          ...told.data,
          'value': 50.0,
          kStoryShare: {'entry-1': 20.0},
        },
      ),
    );
    final gate = bindFakeHealthGate();
    final hit = (await ask('spor')).single;
    expect(
      await deletes().delete(hit, owner: owner()),
      FoundDeleteResult.deleted,
    );
    expect((await cell(workout))!.data['value'], 20);
    expect(await deletes().undo(hit, owner: owner()), isTrue);
    expect((await cell(workout))!.data['value'], 50);
    expect(gate.asked, isEmpty);
  });
}

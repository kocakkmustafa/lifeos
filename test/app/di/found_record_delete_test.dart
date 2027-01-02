// L2-093: a record found by the search is deleted where it is opened, by its
// own id, for every kind the search can give: saved the way the app saves it
// (the capture, the screens' repositories, the owner's boxes), found by the
// app's own index after the REAL start, deleted through the same provider the
// opened record uses. As a guest and in an account. An equal record next to it
// stays; a record deleted in the meantime or of another account is "gone" and
// nothing is touched; a kind without a delete of its own offers none.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/expense_port_binding.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/notification_service.dart';
import 'package:lifeos/data/repositories/write/life_plan_story_writes.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/brain/capture_brain_bridge.dart';
import 'package:lifeos/features/brain/routine_brain_sync.dart';
import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/finance/domain/finance_story_expense.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/today/domain/capture_record_eraser.dart';
import 'package:lifeos/app/di/found_record_delete.dart';
import 'package:lifeos/app/di/legacy_copy_runtime.dart';
import 'package:lifeos/app/di/legacy_hold_erasure_binding.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/bloodwork_entry_store.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/brain_service.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';
import 'package:lifeos/features/education/providers/courses_providers.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/journal/domain/models/journal_entry.dart';
import 'package:lifeos/features/journal/domain/providers/journal_provider.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/models/identity_models.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/providers/identity_provider.dart';
import 'package:lifeos/core/search/old_record_search.dart';
import 'package:lifeos/core/search/search_document.dart';
import 'package:lifeos/core/storage/owned_archive_stores.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_copy_store.dart';
import 'package:lifeos/data/repositories/legacy_handover.dart';
import 'package:lifeos/data/repositories/write/program_writes.dart';
import 'package:lifeos/data/repositories/write/task_story_writes.dart'
    show kTaskKind;
import 'package:lifeos/data/sources/old_archive_search_source.dart';
import 'package:lifeos/data/sources/old_boxes_search_source.dart';
import 'package:lifeos/data/sources/old_entries_search_source.dart';
import 'package:lifeos/data/sources/old_tables_search_source.dart';
import 'package:lifeos/data/sources/personal_words_search_source.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/features/brain/data/brain_search_source.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/mood_replacement.dart';
import 'package:lifeos/features/search/records/search_hit_place.dart';

import 'package:lifeos/app/di/search_language_provider.dart';
import 'package:lifeos/core/search/record_search.dart';
import 'legacy_copy_living.dart';
import 'story_binding_harness.dart';
import '../../helpers/health_value_gate_fake.dart';

const _all = SearchSensitive.all;

/// L2-173: every delete of this file runs as if the consent for health values
/// were missing, and asks for nothing: what is deleted needs none.
class _WithoutConsent {
  _WithoutConsent(this._d);
  final FoundRecordDelete _d;

  Future<bool> offered(SearchHit hit) => _d.offered(hit);

  Future<FoundDeleteResult> delete(SearchHit hit, {required String owner}) =>
      _closed(() => _d.delete(hit, owner: owner));

  Future<bool> forgetCapture(String id, {required String owner}) =>
      _closed(() => _d.forgetCapture(id, owner: owner));

  static Future<T> _closed<T>(Future<T> Function() body) async {
    final gate = FakeHealthValueGate();
    HealthValueConsent.gate = gate;
    try {
      return await body();
    } finally {
      HealthValueConsent.gate = null;
      expect(gate.asked, isEmpty);
    }
  }
}

/// The brain has nothing to copy (the handover must name it).
class _EmptyBrain implements LegacyCopySource {
  const _EmptyBrain(this.name);
  @override
  String get store => 'brain';
  @override
  final String name;
  @override
  Future<LegacyCopyPage> read({String? after, required int limit}) async =>
      const LegacyCopyPage([], null, done: true);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late ProviderContainer container;
  late BrainDatabase brain;

  // An older day than any screen lists.
  final day = DateTime(2026, 11, 8);
  const dayKey = '2026-11-08';

  /// The app's providers over the fixture; [eraser] in place of the real one.
  Future<void> start({CaptureRecordEraser? eraser}) async {
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(h.db),
        brainStoreProvider.overrideWithValue(BrainStore.bound!),
        // The words the screens show, in Turkish.
        searchLanguageProvider.overrideWithValue('tr'),
        if (eraser != null)
          captureRecordEraserProvider.overrideWithValue(eraser),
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
    for (final store in [
      HealthRecordsStore.store,
      BloodworkEntryStore.store,
      OwnedRecordStores.habits,
      OwnedRecordStores.habitLogs,
      OwnedRecordStores.lifeCenterEntries,
      OwnedRecordStores.educationTasks,
      OwnedRecordStores.educationTrackers,
      OwnedRecordStores.educationAssignments,
      OwnedRecordStores.quarterlyPlans,
      OwnedRecordStores.routineTemplates,
      OwnedRecordStores.educationPlans,
      OwnedArchiveStores.meals,
      OwnedArchiveStores.vehicles,
      OwnedArchiveStores.legacyDaily,
      OwnedArchiveStores.events,
      OwnedArchiveStores.snapshots,
      PersonalMetaBox.store,
    ]) {
      await store.open();
    }
    await start();
  });

  tearDown(() async {
    container.dispose();
    BrainStore.bound = null;
    await brain.close();
    await h.tearDown();
  });

  String owner() => RecordErasureHook.currentOwnerRef();
  String scope() => ScopeService.currentScope();
  SearchIndex index() => container.read(searchIndexProvider);
  _WithoutConsent deletes() =>
      _WithoutConsent(container.read(foundRecordDeleteProvider));

  Future<List<String>> search(String words) => index().search(
    SearchQuery(text: words),
    owner: owner(),
    enabledMask: _all,
  );

  Future<SearchHit> open(String ref) async {
    final hit = await index().open(ref, owner: owner(), enabledMask: _all);
    expect(hit, isNotNull, reason: ref);
    return hit!;
  }

  /// A telling confirmed in the chat, each its own (its own second).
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

  Future<List<String>> captures() async => [
    for (final c in await h.db.select(h.db.captureCandidates).get()) c.rawText,
  ];

  /// Finds the one record of [words], deletes it, and it is gone.
  Future<void> findAndDelete(String words, String prefix) async {
    final found = await search(words);
    expect(found, hasLength(1), reason: words);
    expect(found.single, startsWith(prefix), reason: words);
    final hit = await open(found.single);
    expect(await deletes().offered(hit), isTrue, reason: words);
    expect(
      await deletes().delete(hit, owner: owner()),
      FoundDeleteResult.deleted,
      reason: words,
    );
    expect(await search(words), isEmpty, reason: words);
    expect(
      await deletes().delete(hit, owner: owner()),
      FoundDeleteResult.gone,
      reason: 'a second time: $words',
    );
  }

  Future<void> healthList(String key, Map<String, Object?> row) =>
      HealthRecordsStore.store.put(scope(), key, {
        'list': [
          row,
          // A row this version cannot read stays as it is.
          {'id': 'broken-$key', 'date': 7, 'createdAt': 7},
        ],
      });

  for (final account in ['user-a', null]) {
    final who = account ?? 'a guest';

    group(who, () {
      setUp(() => ScopeService.setCurrentUserId(account));

      test('water: the found glass goes, an equal one of the day stays, the '
          'day\'s sum and the told words follow', () async {
        await tell('250 ml su içtim');
        await tell('250 ml su içtim');
        final repo = container.read(brainServiceProvider).repo;
        final entries = container
            .read(healthEntriesProvider(day))
            .where((e) => e.trackerType == TrackerTypes.hydrationMl)
            .toList();
        expect(entries, hasLength(2));
        expect((await repo.cellById('water:$dayKey'))?.data['value'], 500);

        final second = 'health:${entries.last.id}';
        final hit = await open(second);
        expect(await deletes().offered(hit), isTrue);
        expect(
          await deletes().delete(hit, owner: owner()),
          FoundDeleteResult.deleted,
        );
        expect(
          [for (final e in container.read(healthEntriesProvider(day))) e.id],
          [entries.first.id],
        );
        expect((await repo.cellById('water:$dayKey'))?.data['value'], 250);
        expect(await captures(), hasLength(1));
        expect(
          await deletes().delete(hit, owner: owner()),
          FoundDeleteResult.gone,
        );
        expect((await repo.cellById('water:$dayKey'))?.data['value'], 250);
      });

      test('sleep and a step count typed by hand', () async {
        await tell('7 saat uyudum');
        await container
            .read(healthEntriesProvider(day).notifier)
            .addEntry(
              DailyEntry(
                id: 'steps-1',
                date: day,
                trackerType: TrackerTypes.stretchMinutes,
                value: 41,
                unit: 'min',
              ),
            );
        for (final e in container.read(healthEntriesProvider(day)).toList()) {
          final hit = await open('health:${e.id}');
          expect(
            await deletes().delete(hit, owner: owner()),
            FoundDeleteResult.deleted,
            reason: e.trackerType,
          );
        }
        expect(container.read(healthEntriesProvider(day)), isEmpty);
        final repo = container.read(brainServiceProvider).repo;
        expect(await repo.cellById('sleep:$dayKey'), isNull);
        expect(await captures(), isEmpty);
      });

      test('an expense: exactly the found one of two equal ones; the day\'s '
          'spending keeps the other', () async {
        await tell('kahve 50 TL');
        await tell('kahve 50 TL');
        final found = await search('kahve');
        expect(found, hasLength(2));
        final stores = container.read(captureEraseStoresProvider);
        final cell = stores.spendingCellId(day);
        final repo = container.read(brainServiceProvider).repo;
        expect((await repo.cellById(cell))?.data['value'], 100);
        final hit = await open(found.first);
        expect(
          await deletes().delete(hit, owner: owner()),
          FoundDeleteResult.deleted,
        );
        expect(await search('kahve'), [found.last]);
        expect((await repo.cellById(cell))?.data['value'], 50);
        expect(await captures(), hasLength(1));
        expect(
          await deletes().delete(hit, owner: owner()),
          FoundDeleteResult.gone,
        );
        expect((await repo.cellById(cell))?.data['value'], 50);
      });

      test('an income, and an expense entered by hand, which does not take '
          'from the told spending', () async {
        await tell('market 80 TL');
        final service = container.read(financeEntryServiceProvider);
        await service.record(
          type: 'income',
          amount: 900,
          note: 'maaş avansı',
          date: day,
        );
        await service.record(
          type: 'expense',
          amount: 30,
          note: 'simit',
          date: day,
        );
        final stores = container.read(captureEraseStoresProvider);
        final repo = container.read(brainServiceProvider).repo;
        final cell = stores.spendingCellId(day);
        final before = (await repo.cellById(cell))?.data['value'];
        await findAndDelete('avansı', 'money:');
        await findAndDelete('simit', 'money:');
        expect((await repo.cellById(cell))?.data['value'], before);
        expect(await search('market'), hasLength(1));
      });

      test(
        'a told mood, and one written with the person\'s own words',
        () async {
          await tell('ruh halim 4');
          const ref = 'brain:mood:$dayKey';
          final hit = await open(ref);
          expect(await deletes().offered(hit), isTrue);
          expect(
            await deletes().delete(hit, owner: owner()),
            FoundDeleteResult.deleted,
          );
          expect(
            await index().open(ref, owner: owner(), enabledMask: _all),
            isNull,
          );
          expect(await captures(), isEmpty);

          await container
              .read(moodBrainControllerProvider)
              .submitMoodOnly(4, day, note: 'sahilde yürüdüm');
          await findAndDelete('sahilde', ref);
        },
      );

      test('a journal entry, a tracker entry and a tracker plan', () async {
        final kept = await container
            .read(journalProvider.notifier)
            .addEntry(
              JournalEntry.create(
                date: day,
                title: 'Pazar',
                content: 'balkonda çay içtik',
              ),
            );
        expect(kept, isTrue);
        await findAndDelete('balkonda', 'journal:');

        final tracker = await TrackerWriter.createTracker(
          title: 'Kitap sayfası',
        );
        await TrackerEntryWriter.addEntryWithId(
          trackerId: tracker,
          occurredAt: day,
          valueNum: 37,
          note: 'dostoyevski',
        );
        await findAndDelete('dostoyevski', 'tracker:');
        await TrackerPlanWriter.upsertPlan(
          trackerId: tracker,
          cadence: PlanCadence.weekly,
          title: 'Haftada iki roman',
        );
        await findAndDelete('roman', 'plan:');
      });

      test('budgets and saving goals of an owner handed over to the record '
          'store: found once, deleted by the same way', () async {
        final finance = container.read(financePlanningRepoProvider);
        await finance.upsertBudget(category: 'kırtasiye', monthlyLimit: 300);
        final kept = await finance.upsertGoal(
          name: 'Karavan',
          targetAmount: 90000,
        );
        await h.db.customStatement(
          "UPDATE finance_goals SET id = 'finance_goal:story:1' WHERE id = ?",
          [kept],
        );
        final o = await LegacyHandover(h.db, enabled: true)
            .switchFamily(owner(), SingleStoreFamily.moneyPlans, [
              for (final t in h.db.allTables)
                if (legacyDriftEntry(t.actualTableName) case final e?
                    when e.outcome != LegacyOutcome.exempt)
                  DriftTableCopySource(h.db, t.actualTableName, e),
              const _EmptyBrain('cells'),
              const _EmptyBrain('edges'),
            ]);
        expect(o.step, LegacyHandoverStep.switched, reason: o.reason);
        await finance.upsertGoal(name: 'Teleskop', targetAmount: 5);
        for (final word in ['kırtasiye', 'karavan', 'teleskop']) {
          final found = await search(word);
          expect(found, hasLength(1), reason: word);
          expect(found.single, isNot(contains(':')), reason: 'a record');
          final hit = await open(found.single);
          expect(await deletes().offered(hit), isTrue, reason: word);
          expect(
            await deletes().delete(hit, owner: owner()),
            FoundDeleteResult.deleted,
            reason: word,
          );
          expect(await search(word), isEmpty, reason: word);
        }
        expect(await finance.getGoals(), isEmpty);
        expect(await finance.getBudgets(), isEmpty);
        // The old rows were not written: they stand as at the handover.
        expect(
          (await h.db.select(h.db.financeGoals).get()).single.deletedAt,
          isNull,
        );
      });

      test(
        'things, services and reminders in the record store: found once, '
        'deleted by the same way; a thing says that its rows go too',
        () async {
          final things = container.read(assetsRepositoryProvider);
          final o = await LegacyHandover(h.db, enabled: true)
              .switchFamily(owner(), SingleStoreFamily.things, [
                for (final t in h.db.allTables)
                  if (legacyDriftEntry(t.actualTableName) case final e?
                      when e.outcome != LegacyOutcome.exempt)
                    DriftTableCopySource(h.db, t.actualTableName, e),
                const _EmptyBrain('cells'),
                const _EmptyBrain('edges'),
              ]);
          expect(o.step, LegacyHandoverStep.switched, reason: o.reason);
          final id = await things.upsertAsset(name: 'Karavan', kind: 'vehicle');
          await things.insertRecord(
            assetId: id,
            type: 'service',
            date: DateTime(2026, 12, 1),
            note: 'fren balatası',
          );
          await things.upsertReminder(assetId: id, title: 'teleskop yağı');
          for (final (word, more) in [
            ('balatası', false),
            ('teleskop', false),
            ('karavan', true),
          ]) {
            final found = await search(word);
            expect(found, hasLength(1), reason: word);
            final hit = await open(found.single);
            expect(
              await container.read(foundRecordDeleteProvider).takesOthers(hit),
              more,
              reason: word,
            );
            expect(await deletes().offered(hit), isTrue, reason: word);
            expect(
              await deletes().delete(hit, owner: owner()),
              FoundDeleteResult.deleted,
              reason: word,
            );
            expect(await search(word), isEmpty, reason: word);
          }
          expect(await things.getAssets(), isEmpty);
          expect(await h.db.select(h.db.physicalAssets).get(), isEmpty);
        },
      );

      test('a plan, a step to it and a run of a program in the record store: '
          'found once, deleted by the same way', () async {
        final programs = ProgramsRepository(h.db);
        await programs.seedDefaultsIfEmpty();
        final o = await LegacyHandover(h.db, enabled: true)
            .switchFamily(owner(), SingleStoreFamily.lifePlans, [
              for (final t in h.db.allTables)
                if (legacyDriftEntry(t.actualTableName) case final e?
                    when e.outcome != LegacyOutcome.exempt)
                  DriftTableCopySource(h.db, t.actualTableName, e),
              const _EmptyBrain('cells'),
              const _EmptyBrain('edges'),
            ]);
        expect(o.step, LegacyHandoverStep.switched, reason: o.reason);
        final writes = LifePlanStoryWrites(h.db);
        final me = OwnerAtWrite.now();
        LifePlanStoryWrite told(String id) => LifePlanStoryWrite(
          gate: JournaledWriters.current!,
          owner: me,
          key: 'told-$id',
          storyRecordId: id,
          source: WriteSource.chat,
          occurredAt: day,
        );
        expect(
          (await writes.writePlan(
            told('plan'),
            type: 'project',
            title: 'Karavan',
            keyOf: (t) => t,
            horizon: '1Y',
            targetDate: '2027-12-31',
            now: day,
          )).ok,
          isTrue,
        );
        expect(
          (await writes.writeProgress(
            told('step'),
            goalId: lifePlanIdOf('plan'),
            percent: 37,
            day: dayKey,
            now: day,
          )).ok,
          isTrue,
        );
        await programs.enroll('seed.sleep-reset-7');

        Future<void> take(String word, String form) async {
          // The goal's name is found at the goal and at its step.
          final hits = [
            for (final ref in await search(word))
              if ((await (h.db.select(
                    h.db.records,
                  )..where((r) => r.id.equals(ref))).getSingleOrNull())?.form ==
                  form)
                ref,
          ];
          expect(hits, hasLength(1), reason: form);
          final hit = await open(hits.single);
          expect(await deletes().offered(hit), isTrue, reason: form);
          expect(
            await deletes().delete(hit, owner: owner()),
            FoundDeleteResult.deleted,
            reason: form,
          );
          expect(await search(word), isNot(contains(hits.single)));
        }

        await take('karavan', 'goal_progress');
        expect(await writes.progressOf(me, lifePlanIdOf('plan')), isEmpty);
        await take('karavan', 'life_goal');
        expect(await writes.activePlans(me), isEmpty);
        // A run has no words of its own: opened by its record.
        final run = (await (h.db.select(
          h.db.records,
        )..where((r) => r.form.equals('programme_run'))).getSingle()).id;
        final hit = await open(run);
        expect(await deletes().offered(hit), isTrue);
        expect(
          await deletes().delete(hit, owner: owner()),
          FoundDeleteResult.deleted,
        );
        expect(await programs.allEnrollments(), isEmpty);
        expect(await h.db.select(h.db.longTermGoals).get(), isEmpty);
      });

      test('the rows of the app\'s tables', () async {
        final finance = container.read(financePlanningRepoProvider);
        await finance.upsertBudget(category: 'kırtasiye', monthlyLimit: 300);
        await finance.upsertGoal(name: 'Karavan', targetAmount: 90000);
        await finance.upsertAsset(assetName: 'Gümüş', assetType: 'metal');
        await finance.upsertSubscription(title: 'Netflix', amount: 199);
        await findAndDelete('kırtasiye', 'table:finance_budgets:');
        await findAndDelete('karavan', 'table:finance_goals:');
        await findAndDelete('gümüş', 'table:assets:');
        await findAndDelete('netflix', 'table:subscriptions:');

        await container
            .read(coursesRepositoryProvider)
            .upsertCourse(
              name: 'Hat sanatı',
              type: 'course',
              startDate: dayKey,
            );
        await findAndDelete('hat sanatı', 'table:courses:');
        await container
            .read(routineRepositoryProvider)
            .createCustom(
              name: 'Sabah koşusu',
              moduleType: 'health',
              frequency: 'daily',
            );
        await findAndDelete('koşusu', 'table:routines:');

        final assets = container.read(assetsRepositoryProvider);
        final id = await assets.upsertAsset(name: 'Bisiklet', kind: 'bike');
        await assets.insertRecord(
          assetId: id,
          type: 'service',
          date: day,
          note: 'zincir yağlandı',
        );
        await assets.upsertReminder(assetId: id, title: 'fren balatası');
        await findAndDelete('zincir', 'table:asset_maintenance_records:');
        await findAndDelete('balatası', 'table:asset_reminders:');
        await findAndDelete('bisiklet', 'table:physical_assets:');
      });

      test('the health lists: only the found row, a row this version cannot '
          'read stays', () async {
        const at = '2026-11-08T18:30:00.000';
        final rows = <String, (String, String, Map<String, Object?>)>{
          'güç': (
            'workouts',
            'workouts_list',
            {'id': 'x', 'date': at, 'programName': 'Güç programı'},
          ),
          'sahil': (
            'cardio',
            'cardio_list',
            {'id': 'x', 'date': at, 'activityName': 'Sahil koşusu'},
          ),
          'mercimek': (
            'nutrition',
            'nutrition_list',
            {'id': 'x', 'date': at, 'mealName': 'Mercimek'},
          ),
          'acıbadem': (
            'bloodTests',
            'bloodTests_list',
            {'id': 'x', 'date': at, 'labName': 'Acıbadem lab'},
          ),
          'kardiyoloji': (
            'medDocs',
            'medDocs_list',
            {'id': 'x', 'date': at, 'title': 'Kardiyoloji raporu'},
          ),
          'levotiron': (
            'medications',
            'medications_list',
            {'id': 'x', 'startDate': at, 'name': 'Levotiron'},
          ),
          'toplantı': (
            'mood',
            'mood_list',
            {'id': 'x', 'date': at, 'mood': 1, 'notes': 'toplantı sonrası'},
          ),
          'magnezyum': (
            'medsPlan',
            'health_meds_management',
            {'id': 'x', 'createdAt': at, 'name': 'Magnezyum'},
          ),
          'fıtığı': (
            'trainingPlan',
            'health_training_programs',
            {'id': 'x', 'createdAt': at, 'name': 'Bel fıtığı programı'},
          ),
          'ramazan': (
            'eatingPlan',
            'health_nutrition_plans',
            {'id': 'x', 'createdAt': at, 'name': 'Ramazan düzeni'},
          ),
          'esneme': (
            'healthRoutine',
            'health_routines',
            {'id': 'x', 'createdAt': at, 'name': 'Uyku öncesi esneme'},
          ),
          'parol': (
            'medsDay:meds_2026_11_8',
            'meds_2026_11_8',
            {'id': 'x', 'name': 'Parol', 'dosage': '500 mg'},
          ),
        };
        for (final MapEntry(key: words, value: (part, key, row))
            in rows.entries) {
          await healthList(key, row);
          await findAndDelete(words, 'box:$part:x');
          final left = HealthRecordsStore.store.view(scope()).get(key);
          expect(left?['list'], [
            {'id': 'broken-$key', 'date': 7, 'createdAt': 7},
          ], reason: key);
        }
      });

      test('the other boxes of the screens', () async {
        await BloodworkEntryStore.store.put(scope(), 'lab-1', {
          'id': 'lab-1',
          'markerId': 'ldl',
          'value': 131,
          'date': '2026-11-08T08:00:00.000',
          'note': 'kontrol tahlili',
        });
        await OwnedRecordStores.lifeCenterEntries.put(scope(), 'lc-1', {
          'id': 'lc-1',
          'date': '2026-11-08T00:00:00.000',
          'text': 'babamla uzun sohbet',
          'category': 'aile',
          'createdAt': '2026-11-08T19:00:00.000',
        });
        await OwnedRecordStores.educationTasks.put(scope(), 'et-1', {
          'id': 'et-1',
          'title': 'Lineer cebir',
          'createdAt': '2026-11-08T09:00:00.000',
        });
        await OwnedRecordStores.educationTrackers.put(scope(), 'tr-1', {
          'id': 'tr-1',
          'title': 'Gitar kursu',
          'createdAt': '2026-11-08T09:00:00.000',
        });
        await OwnedRecordStores.educationAssignments.put(scope(), 'ea-1', {
          'id': 'ea-1',
          'title': 'Portre çizimi',
          'createdAt': '2026-11-08T09:00:00.000',
        });
        await OwnedRecordStores.routineTemplates.put(scope(), 'wt-1', {
          'id': 'wt-1',
          'name': 'Final haftası',
          'createdAt': '2026-11-08T09:00:00.000',
          'days': <String, Object?>{},
        });
        await OwnedRecordStores.quarterlyPlans.put(scope(), 'q-1', {
          'id': 'q-1',
          'title': 'Sakin çeyrek',
          'startDate': '2026-10-01T00:00:00.000',
        });
        final lifestyle = Hive.box<Map>('lifeos_lifestyle');
        await lifestyle.put('${scope()}::act-1', {
          'id': 'act-1',
          'category': 'hobby',
          'title': 'Seramik atölyesi',
          'createdAtEpochMs': day.millisecondsSinceEpoch,
        });
        await lifestyle.put('${scope()}::lf_$dayKey', {
          'date': '${dayKey}T00:00:00.000',
          'caffeineCups': 3,
          'notes': 'gece geç yattım',
        });
        await findAndDelete('kontrol', 'box:bloodwork:');
        await findAndDelete('babamla', 'box:lifecenter:');
        await findAndDelete('lineer', 'box:eduTask:');
        await findAndDelete('gitar', 'box:eduTracker:');
        await findAndDelete('portre', 'box:eduAssignment:');
        await findAndDelete('final', 'box:eduTemplate:');
        await findAndDelete('sakin', 'box:quarterlyPlan:');
        await findAndDelete('seramik', 'box:lifestyle:act-1');
        await findAndDelete('yattım', 'box:lifestyle:lf_');
      });

      test('a habit goes with its days, and the question says so; one of its '
          'days goes alone', () async {
        await OwnedRecordStores.habits.put(scope(), 'h-1', {
          'id': 'h-1',
          'name': 'Akşam esneme',
          'createdAt': '2026-11-01T10:00:00.000',
        });
        await OwnedRecordStores.habitLogs.put(scope(), 'h-1_$dayKey', {
          'habitId': 'h-1',
          'date': '${dayKey}T00:00:00.000',
          'count': 1,
          'notes': 'bele iyi geldi',
        });
        await OwnedRecordStores.habitLogs.put(scope(), 'h-1_2026-11-09', {
          'habitId': 'h-1',
          'date': '2026-11-09T00:00:00.000',
          'count': 1,
          'notes': 'omuz rahatladı',
        });
        final habit = await open('box:habit:h-1');
        expect(FoundRecordDelete.takesMore(habit), isTrue);
        await findAndDelete('bele', 'box:habitLog:');
        expect(await search('rahatladı'), hasLength(1));
        expect(
          await deletes().delete(habit, owner: owner()),
          FoundDeleteResult.deleted,
        );
        expect(await search('akşam'), isEmpty);
        expect(await search('rahatladı'), isEmpty);
      });

      test('a plan with its step, a study session and a day of a '
          'routine', () async {
        final writes = LifePlanStoryWrites(h.db);
        LifePlanStoryWrite w(String id) => LifePlanStoryWrite(
          gate: JournaledWriters.current!,
          owner: OwnerAtWrite.now(),
          key: 'k-$id',
          storyRecordId: id,
          source: WriteSource.ui,
          occurredAt: day,
        );
        String keyOf(String x) => x.toLowerCase();
        final plan = await writes.writePlan(
          w('p-1'),
          type: lifePlanTypes.first,
          title: 'Kapadokya gezisi',
          keyOf: keyOf,
          horizon: 'year',
          targetDate: '2027-05-01',
          now: day,
        );
        expect(plan.ok, isTrue, reason: '${plan.error}');
        final step = await writes.writeProgress(
          w('s-1'),
          goalId: lifePlanIdOf('p-1'),
          percent: 40,
          day: dayKey,
          now: day,
        );
        expect(step.ok, isTrue, reason: '${step.error}');

        await container
            .read(coursesRepositoryProvider)
            .upsertCourse(name: 'Hat', type: 'course', startDate: dayKey);
        expect(
          await container
              .read(studyLogServiceProvider)
              .logStudy(minutes: 25, courseName: 'Hat', date: day),
          isTrue,
        );
        final routines = container.read(routineRepositoryProvider);
        final routine = await routines.createCustom(
          name: 'Esneme',
          moduleType: 'health',
          frequency: 'daily',
        );
        await routines.markCompleted(routine, day, note: 'bele iyi geldi');
        await container
            .read(routineBrainSyncProvider)
            .ingestCompletion(
              routineId: routine,
              date: day,
              note: 'bele iyi geldi',
            );
        final repo = container.read(brainServiceProvider).repo;
        expect(await repo.cellById('rt:$routine:$dayKey'), isNotNull);

        expect(
          await search('Kapadokya'),
          containsAll([
            'table:long_term_goals:${lifePlanIdOf('p-1')}',
            'table:goal_progress_logs:${lifePlanProgressIdOf('s-1')}',
          ]),
        );

        final session = (await h.db.select(h.db.studyDailyLogs).get()).single;
        final log = (await h.db.select(h.db.routineLogs).get()).single;
        for (final ref in [
          'table:goal_progress_logs:${lifePlanProgressIdOf('s-1')}',
          'table:long_term_goals:${lifePlanIdOf('p-1')}',
          'table:study_daily_logs:${session.id}',
          'table:routine_logs:${log.id}',
        ]) {
          final hit = await open(ref);
          expect(await deletes().offered(hit), isTrue, reason: ref);
          expect(
            await deletes().delete(hit, owner: owner()),
            FoundDeleteResult.deleted,
            reason: ref,
          );
          expect(
            await deletes().delete(hit, owner: owner()),
            FoundDeleteResult.gone,
            reason: ref,
          );
        }
        expect(await repo.cellById('rt:$routine:$dayKey'), isNull);
        expect(await search('geldi'), isEmpty);
        // The course and the routine themselves stay.
        expect(await routines.byId(routine), isNotNull);
        expect(await search('hat'), hasLength(1));
      });

      test('a reminder', () async {
        NotificationService.addReminder(
          const ScheduledReminder(
            id: 'rm-1',
            title: 'Balık yağı iç',
            category: 'custom',
            hour: 9,
            minute: 0,
          ),
        );
        await NotificationService.settled;
        await findAndDelete('balık', 'reminder:');
        expect(NotificationService.reminders, isEmpty);
      });

      test('a study plan of the day; a spending line of the day without a '
          'movement', () async {
        await OwnedRecordStores.educationPlans.put(scope(), dayKey, {
          'id': 'ep-1',
          'date': dayKey,
          'items': [
            {'id': 'i-1', 'title': 'Osmanlıca okuma', 'status': 'planned'},
          ],
        });
        await findAndDelete('osmanlıca', 'box:eduPlan:');
        final days = Hive.box<Map>('finance_daily_entries');
        await days.put('fd-1', {
          'id': 'fd-1',
          'date': '2026-11-08T00:00:00.000',
          'type': 'expense',
          'amount': 80.0,
          'category': 'Kitap',
          'note': 'kırtasiye defter',
          'createdAt': '2026-11-08T09:00:00.000',
          '_financeOwnerV1': owner(),
        });
        await findAndDelete('kırtasiye', 'moneyday:');
        expect(days.containsKey('fd-1'), isFalse);
      });

      test('a habit\'s day this version cannot read goes with the '
          'habit', () async {
        await OwnedRecordStores.habits.put(scope(), 'h-2', {
          'id': 'h-2',
          'name': 'Su içme',
          'createdAt': '2026-11-01T10:00:00.000',
        });
        for (final id in ['h-2', 'h-20']) {
          await OwnedRecordStores.habitLogs.put(scope(), '${id}_$dayKey', {
            'habitId': id,
            'date': 7,
          });
        }
        await findAndDelete('içme', 'box:habit:');
        expect(OwnedRecordStores.habitLogs.view(scope()).keys, [
          'h-20_$dayKey',
        ]);
      });

      test('the records without a screen: each alone, its neighbour '
          'stays', () async {
        for (final (store, id, word) in <(OwnedBox<Map>, String, String)>[
          (OwnedArchiveStores.meals, 'm-1', 'mercimek'),
          (OwnedArchiveStores.vehicles, 'v-1', 'karavan'),
          (OwnedArchiveStores.legacyDaily, dayKey, 'ferahlık'),
        ]) {
          await store.put(scope(), id, {'title': word, 'date': dayKey});
          await store.put(scope(), '$id-2', {'title': 'kalan', 'date': dayKey});
        }
        for (final (store, id, word) in <(OwnedBox<String>, String, String)>[
          (OwnedArchiveStores.events, 'e-1', 'tiyatro'),
          (OwnedArchiveStores.snapshots, 's-1', 'balkon'),
        ]) {
          await store.put(scope(), id, jsonEncode({'title': word}));
          await store.put(scope(), '$id-2', 'kalan');
        }
        for (final (kind, word) in [
          ('routine', 'nefes'),
          ('fitness', 'kürek'),
        ]) {
          await HealthRecordsStore.store.put(scope(), '${kind}_2026_11_8', {
            'note': word,
          });
        }
        // One moment, two lines: they share a ref.
        for (final (id, word) in [('1', 'kızılcık'), ('2', 'kalan')]) {
          await Hive.box<Map>('daily_log_entries').put('${scope()}::$id', {
            'timestamp': '${dayKey}T10:00:00.000',
            'note': word,
          });
        }
        await Hive.box<Map>('daily_log_entries').put('another::9', {
          'timestamp': '${dayKey}T10:00:00.000',
          'note': 'kızılcık',
        });
        for (final (word, ref) in [
          ('mercimek', 'archive:meal:m-1'),
          ('karavan', 'archive:vehicle:v-1'),
          ('ferahlık', 'archive:day:$dayKey'),
          ('tiyatro', 'archive:event:e-1'),
          ('balkon', 'archive:snapshot:s-1'),
          ('nefes', 'archive:routineDay:routine_2026_11_8'),
          ('kürek', 'archive:fitnessDay:fitness_2026_11_8'),
        ]) {
          await findAndDelete(word, ref);
        }
        final line = await open((await search('kızılcık')).single);
        expect(line.ref, 'archive:dayLog:${dayKey}T10:00:00.000');
        expect(
          await deletes().delete(line, owner: owner()),
          FoundDeleteResult.deleted,
        );
        expect(await search('kızılcık'), isEmpty);
        // The other line of the moment is another record than the one shown.
        expect(
          await deletes().delete(line, owner: owner()),
          FoundDeleteResult.notDone,
        );
        expect(await search('kalan'), hasLength(6));
        expect(
          Hive.box<Map>('daily_log_entries').containsKey('another::9'),
          isTrue,
        );
      });

      test('an old goal with or without an id: only the shown one', () async {
        await PersonalMetaBox.write({
          'okrObjectives': [
            {'title': 'ormanda koşmak'},
            {'title': 'keman çalmak'},
            {'id': 'o-1', 'title': 'dağda yürümek'},
          ],
          'okrCycles': {
            'c-1': {'id': 'c-1', 'title': 'bahar dönemi'},
            'c-2': {'id': 'c-2', 'title': 'güz dönemi'},
          },
        }, scope: scope());
        final first = await open((await search('ormanda')).single);
        expect(
          await deletes().delete(first, owner: owner()),
          FoundDeleteResult.deleted,
        );
        // Its place is taken by the next one, which was not shown.
        expect(
          await deletes().delete(first, owner: owner()),
          FoundDeleteResult.notDone,
        );
        expect(await search('keman'), hasLength(1));
        await findAndDelete('dağda', 'archive:okr:okrObjectives:o-1');
        await findAndDelete('bahar', 'archive:okr:okrCycles:c-1');
        final left = PersonalMetaBox.read(scope: scope());
        expect(left['okrObjectives'], [
          {'title': 'keman çalmak'},
        ]);
        expect((left['okrCycles'] as Map).keys, ['c-2']);
      });

      test('an item of the medicine stock', () async {
        await HiveService.addSupplement({
          'name': ' Magnezyum ',
          'currentServings': 12,
        });
        await HiveService.addSupplement({'name': 'Çinko'});
        await findAndDelete('magnezyum', 'stock:Magnezyum');
        expect(await search('çinko'), hasLength(1));
      });

      test('two stock items whose names differ only by spaces: each is found '
          'and the delete takes the chosen one', () async {
        const names = ['Demir', ' Demir ', 'Demir  '];
        for (final (i, name) in names.indexed) {
          await HiveService.addSupplement({
            'name': name,
            'currentServings': 10 + i,
          });
        }
        List<Object?> left() => [
          for (final x in HiveService.readSupplementInventory()) x['name'],
        ];
        final found = await search('demir');
        expect(found.toSet(), hasLength(3));
        final chosen = [
          for (final ref in found)
            if ((await open(ref)).body.contains('11')) ref,
        ].single;
        final hit = await open(chosen);
        expect(
          await deletes().delete(hit, owner: owner()),
          FoundDeleteResult.deleted,
        );
        expect(left(), unorderedEquals(['Demir', 'Demir  ']));
        // Asked once more: the others are not taken for it.
        expect(
          await deletes().delete(hit, owner: owner()),
          FoundDeleteResult.gone,
        );
        expect(left(), hasLength(2));
      });

      test('two stock items with exactly the same name: both are found and '
          'the delete takes the chosen one', () async {
        final box = Hive.box<Map>('health_inventory');
        await HiveService.addSupplement({
          'name': 'Demir',
          'currentServings': 10,
        });
        for (final (id, servings) in [('i-2', 11), ('i-3', 11)]) {
          await box.put('${scope()}::$id', {
            'name': 'Demir',
            'currentServings': servings,
          });
        }
        await box.put('another::i-2', {'name': 'Demir', 'currentServings': 9});
        final found = await search('demir');
        expect(found.toSet(), hasLength(3));
        expect(found, contains('stock:Demir'));
        final chosen = found.singleWhere((ref) => ref.endsWith('i-3'));
        final hit = await open(chosen);
        expect(
          await deletes().delete(hit, owner: owner()),
          FoundDeleteResult.deleted,
        );
        expect(await search('demir'), found.toSet()..remove(chosen));
        // Asked once more: the others, one of them the same in every value,
        // are not taken for it.
        expect(
          await deletes().delete(hit, owner: owner()),
          FoundDeleteResult.gone,
        );
        // The one kept under its name goes alone too.
        expect(
          await deletes().delete(await open('stock:Demir'), owner: owner()),
          FoundDeleteResult.deleted,
        );
        expect(box.keys, unorderedEquals(['${scope()}::i-2', 'another::i-2']));
      });

      test('one number of a day\'s row; the others of the day '
          'stay', () async {
        final own = OwnerAtWrite.now();
        await h.db
            .into(h.db.healthDailyLogs)
            .insert(
              HealthDailyLogsCompanion.insert(
                ownerRef: Value(own.rowOwner),
                id: 'l-1',
                date: dayKey,
                caloriesConsumed: 1800,
                protein: 90,
                carbs: 210,
                fats: 60,
                waterMl: 1500,
                sleepHours: 7.5,
                workoutCompleted: true,
                cardioMinutes: 30,
                stretchCompleted: false,
                createdAt: day,
                updatedAt: day,
              ),
            );
        // Every number the reader shows, taken from its own list.
        final list = RegExp(r'_dayLogMetrics = \[(.*?)\];', dotAll: true)
            .firstMatch(
              File(
                'lib/data/sources/old_entries_search_source.dart',
              ).readAsStringSync(),
            )!
            .group(1)!;
        final metrics = [
          for (final m in RegExp(r"\('\w+', '(\w+)', '\w+'\)").allMatches(list))
            m.group(1)!,
        ];
        expect(metrics, hasLength("('".allMatches(list).length));
        // Written anew while the question stands: not what the person saw.
        final seen = await open('health:log:l-1:water_ml');
        await h.db
            .update(h.db.healthDailyLogs)
            .write(const HealthDailyLogsCompanion(waterMl: Value(2500)));
        index().drop();
        expect(
          await deletes().delete(seen, owner: owner()),
          FoundDeleteResult.notDone,
        );
        expect(
          (await h.db.select(h.db.healthDailyLogs).getSingle()).waterMl,
          2500,
        );
        var left = metrics.length;
        for (final metric in metrics) {
          final ref = 'health:log:l-1:$metric';
          final hit = await open(ref);
          expect(await deletes().offered(hit), isTrue, reason: ref);
          expect(
            await deletes().delete(hit, owner: owner()),
            FoundDeleteResult.deleted,
            reason: ref,
          );
          left--;
          final row = await h.db.select(h.db.healthDailyLogs).getSingle();
          expect(
            [
              row.waterMl,
              row.sleepHours,
              row.caloriesConsumed,
              row.protein,
              row.carbs,
              row.fats,
              row.cardioMinutes,
            ].where((x) => x != 0),
            hasLength(left),
          );
          expect(row.workoutCompleted, isTrue);
        }
      });

      test('an entry of an older form the day\'s list does not '
          'read', () async {
        await container
            .read(healthEntriesProvider(day).notifier)
            .addEntry(
              DailyEntry(
                id: 'old-1',
                date: day,
                trackerType: TrackerTypes.stretchMinutes,
                value: 41,
                unit: 'min',
              ),
            );
        final box = Hive.box<Map>(HealthEntryStore.boxName);
        final key = HealthEntryStore.key(scope(), 'old-1');
        await box.put(key, {...box.get(key)!}..remove('module'));
        final hit = await open('health:old-1');
        expect(await deletes().offered(hit), isTrue);
        expect(
          await deletes().delete(hit, owner: owner()),
          FoundDeleteResult.deleted,
        );
        expect(box.containsKey(key), isFalse);
      });

      test('a told entry of an older form goes with the words it was told '
          'in', () async {
        await tell('250 ml su içtim');
        await tell('300 ml su içtim');
        final box = Hive.box<Map>(HealthEntryStore.boxName);
        final entry = container
            .read(healthEntriesProvider(day))
            .singleWhere((e) => e.value == 250);
        final key = HealthEntryStore.key(scope(), entry.id);
        await box.put(key, {...box.get(key)!}..remove('module'));
        expect(
          await deletes().delete(
            await open('health:${entry.id}'),
            owner: owner(),
          ),
          FoundDeleteResult.deleted,
        );
        expect(await captures(), ['300 ml su içtim']);
      });

      for (final (told, other, word, value) in [
        ('250 ml su içtim', '7 saat uyudum', 'su', 250.0),
        ('7 saat uyudum', '250 ml su içtim', 'uyku', 420.0),
      ]) {
        test('a told entry of an older form is found by "$word" and, deleted, '
            'keeps none of its words', () async {
          Future<List<SearchHit>> ask() => searchRecords(
            index(),
            raw: word,
            now: DateTime(2026, 11, 9),
            owner: owner(),
            enabledMask: _all,
            language: 'tr',
          );
          await tell(told);
          await tell(other);
          final box = Hive.box<Map>(HealthEntryStore.boxName);
          final entry = container
              .read(healthEntriesProvider(day))
              .singleWhere((e) => e.value == value);
          final key = HealthEntryStore.key(scope(), entry.id);
          await box.put(key, {...box.get(key)!}..remove('module'));
          final hit = (await ask()).single;
          expect(hit.ref, 'health:${entry.id}');
          expect(
            await deletes().delete(await open(hit.ref), owner: owner()),
            FoundDeleteResult.deleted,
          );
          expect(await captures(), [other]);
          expect(await ask(), isEmpty);
        });
      }

      test('a run of a program', () async {
        await h.db
            .into(h.db.programs)
            .insert(
              ProgramsCompanion.insert(
                id: 'prog-1',
                name: 'Sabah',
                description: 'x',
                durationDays: 7,
                createdAt: day,
                updatedAt: day,
              ),
            );
        await ProgramWrites(h.db).enroll(
          OwnerAtWrite.now(),
          'prog-1',
          ProgramEnrollmentsCompanion.insert(
            id: 'run-1',
            programId: 'prog-1',
            startDate: dayKey,
            status: const Value('active'),
            createdAt: day,
            updatedAt: day,
          ),
        );
        final hit = await open('table:program_enrollments:run-1');
        expect(await deletes().offered(hit), isTrue);
        expect(
          await deletes().delete(hit, owner: owner()),
          FoundDeleteResult.deleted,
        );
      });

      test('the words of the setup: a word kept twice goes everywhere, also '
          'out of the saved profile; an equal word of another kind '
          'stays', () async {
        final repo = container.read(brainServiceProvider).repo;
        Future<void> put(
          String id,
          CellFamily family,
          String kind,
          String label, {
          LifeDomain domain = LifeDomain.health,
        }) => repo.upsertCell(
          Cell(
            id: id,
            family: family,
            domain: domain,
            kind: kind,
            label: label,
            occurredAt: day,
            recordedAt: day,
            provenance: Provenance.userStated,
          ),
        );
        const fields = {
          'disease': 'conditions',
          'allergy': 'allergies',
          'medication': 'medications',
          'supplement': 'supplements',
        };
        await HiveService.saveUserIdentity({
          ...container.read(identityProvider).toMap(),
          'health': {
            ...HealthProfile().toMap(),
            for (final field in fields.values) field: ['Polen $field', 'Kalan'],
          },
        });
        for (final MapEntry(key: kind, value: field) in fields.entries) {
          await put('onb:$kind:0', CellFamily.entity, kind, 'Polen $field');
          await put('idn:$kind:0', CellFamily.entity, kind, 'polen $field ');
          await put('onb:$kind:1', CellFamily.entity, kind, 'Ortak');
        }
        expect(kBrainHealthKinds, fields.keys.toSet());
        for (final MapEntry(key: kind, value: field) in fields.entries) {
          await findAndDelete('polen $field', 'brain:');
          expect(await repo.cellById('onb:$kind:0'), isNull);
          expect(await repo.cellById('idn:$kind:0'), isNull);
          final saved = HiveService.readUserIdentity()!['health'] as Map;
          expect(saved[field], ['Kalan']);
        }
        expect(await search('ortak'), hasLength(4));

        for (final kind in kBrainSelfKinds) {
          await put('onb:$kind', CellFamily.concept, kind, 'Dingin $kind');
        }
        for (final kind in kBrainGoalKinds) {
          await put('onb:$kind', CellFamily.goal, kind, 'Hedefim $kind');
        }
        await put('ev-1', CellFamily.event, 'trip', 'Bozcaada');
        for (final kind in {...kBrainSelfKinds, ...kBrainGoalKinds}) {
          final hit = await open('brain:onb:$kind');
          expect(await deletes().offered(hit), isTrue, reason: kind);
          expect(
            await deletes().delete(hit, owner: owner()),
            FoundDeleteResult.deleted,
            reason: kind,
          );
        }
        await findAndDelete('bozcaada', 'brainevent:ev-1');
      });

      test('a mood with the person\'s own words goes with them; the mood '
          'before it stands again', () async {
        final repo = container.read(brainServiceProvider).repo;
        const id = 'mood:$dayKey';
        Cell mood(int value, int hour, [String? note, Cell? old]) => Cell(
          id: id,
          family: CellFamily.measurement,
          domain: LifeDomain.life,
          kind: 'mood',
          label: 'Ruh hâli',
          occurredAt: day,
          recordedAt: DateTime(2026, 11, 8, hour),
          provenance: Provenance.userStated,
          data: moodDataReplacing(old, {
            'value': value,
            'source': 'mood_checkin',
            'note': ?note,
          }),
        );
        await repo.upsertCell(mood(4, 9, 'erguvanlar açmış'));
        await findAndDelete('erguvanlar', 'brain:$id');
        expect(await repo.cellById(id), isNull);

        final old = mood(2, 9, 'yağmur vardı');
        await repo.upsertCell(mood(5, 12, 'güneş çıktı', old));
        final hit = await open('brain:$id');
        expect(
          await deletes().delete(hit, owner: owner()),
          FoundDeleteResult.deleted,
        );
        expect((await repo.cellById(id))?.data['note'], 'yağmur vardı');
        expect(await search('güneş'), isEmpty);
        // The one that stands again is not the one the person was shown.
        expect(
          await deletes().delete(hit, owner: owner()),
          FoundDeleteResult.notDone,
        );
        await findAndDelete('yağmur', 'brain:$id');
      });

      test('a told mood with a note added later goes with the told '
          'words', () async {
        await tell('ruh halim 4');
        final repo = container.read(brainServiceProvider).repo;
        final cell = (await repo.cellById('mood:$dayKey'))!;
        await repo.upsertCell(
          cell.copyWith(data: {...cell.data, 'note': 'deniz kıyısında'}),
        );
        expect(await captures(), hasLength(1));
        await findAndDelete('kıyısında', 'brain:mood:');
        expect(await captures(), isEmpty);
      });
    });
  }

  test('an expense of the story, found and deleted while the day is on a '
      'screen: its share of the day\'s spending goes', () async {
    final bridge = CaptureBrainBridge.fromService(
      container.read(brainServiceProvider),
    );
    bindExpensePort(
      h.db,
      brain: BridgeSpendingBrainCell(bridge.ingest, bridge.withdraw),
    );
    final kinds = StoryKinds.forTest([ExpenseKind()]);
    final item = h
        .items(kinds, 'dün markette 250 dolar harcadım', profileCurrency: 'USD')
        .single;
    final saved = await h
        .commit(kinds)
        .choose(item, ownerRefNow: owner(), now: h.now);
    expect(saved.state, StripItemState.saved, reason: '${saved.note}');
    final spent = DateTime(2026, 12, 23);
    final alive = container.listen(financeEntriesProvider(spent), (_, _) {});
    addTearDown(alive.close);
    final cell = container
        .read(captureEraseStoresProvider)
        .spendingCellId(spent);
    final repo = container.read(brainServiceProvider).repo;
    expect((await repo.cellById(cell))?.data['value'], 250);
    final tx = (await h.db.select(h.db.financeTransactions).get()).single;
    final hit = await open('money:${tx.id}');
    expect(
      await deletes().delete(hit, owner: owner()),
      FoundDeleteResult.deleted,
    );
    expect(await repo.cellById(cell), isNull);
  });

  test('a list on a screen is read again after the delete', () async {
    await container
        .read(healthRepoV2Provider)
        .saveWorkout(
          WorkoutRecord(
            id: 'x',
            date: DateTime.now(),
            type: WorkoutType.strength,
            sessionName: 'Güç programı',
            durationMinutes: 30,
          ),
        );
    final list = container.listen(workoutsProvider, (_, _) {});
    addTearDown(list.close);
    expect(await container.read(workoutsProvider.future), hasLength(1));
    await findAndDelete('güç', 'box:workouts:x');
    expect(await container.read(workoutsProvider.future), isEmpty);
  });

  group('what the eraser answers', () {
    for (final (name, run, result)
        in <
          (
            String,
            Future<CaptureEraseOutcome> Function(void Function()),
            FoundDeleteResult,
          )
        >[
          (
            'interrupted',
            (_) async => CaptureEraseOutcome.interrupted,
            FoundDeleteResult.unfinished,
          ),
          (
            'blocked',
            (_) async => CaptureEraseOutcome.blocked,
            FoundDeleteResult.notDone,
          ),
          (
            'not found while it stands',
            (_) async => CaptureEraseOutcome.notFound,
            FoundDeleteResult.notDone,
          ),
          (
            'thrown before it began',
            (_) async => throw StateError('x'),
            FoundDeleteResult.notDone,
          ),
          (
            'thrown after it began',
            (begun) async {
              begun();
              throw StateError('x');
            },
            FoundDeleteResult.unfinished,
          ),
        ]) {
      test(name, () async {
        await tell('250 ml su içtim');
        final entry = container.read(healthEntriesProvider(day)).single;
        container.dispose();
        await start(eraser: _Eraser(run));
        expect(
          await deletes().delete(
            await open('health:${entry.id}'),
            owner: owner(),
          ),
          result,
        );
      });
    }
  });

  test('a half-done erasure of an earlier mood of the day is finished and the '
      'found mood still goes', () async {
    await tell('ruh halim 4');
    final repo = container.read(brainServiceProvider).repo;
    final first = (await repo.cellById('mood:$dayKey'))!;
    // Written with a time of its own.
    await Future<void>.delayed(const Duration(milliseconds: 5));
    await tell('ruh halim 2');
    await const CaptureEraseIntents().begin(
      scope(),
      CaptureEraseIntent(
        kind: 'mood',
        day: dayKey,
        cellRev: first.recordedAt.millisecondsSinceEpoch,
      ),
    );
    // Captures of an earlier version: no row names them.
    await h.db.delete(h.db.captureCandidates).go();
    final hit = await open('brain:mood:$dayKey');
    expect(
      await deletes().delete(hit, owner: owner()),
      FoundDeleteResult.deleted,
    );
    expect(await repo.cellById('mood:$dayKey'), isNull);
  });

  test('the words of one capture go for a delete made elsewhere, never with '
      'another account in front', () async {
    await tell('markete 85 lira verdim');
    await tell('eczaneye 40 lira verdim');
    final id = (await h.db.select(h.db.financeTransactions).get())
        .singleWhere((t) => t.amount == 85)
        .id;
    final a = owner();
    final account = ScopeService.currentUserId();
    ScopeService.setCurrentUserId('user-z');
    expect(await deletes().forgetCapture(id, owner: a), isFalse);
    expect(await captures(), hasLength(2));
    // The id of another account's entry names nothing here.
    expect(await deletes().forgetCapture(id, owner: owner()), isTrue);
    expect(await captures(), hasLength(2));
    ScopeService.setCurrentUserId(account);
    expect(await deletes().forgetCapture(id, owner: a), isTrue);
    expect(await captures(), ['eczaneye 40 lira verdim']);
    expect(await deletes().forgetCapture(id, owner: a), isTrue, reason: 'none');
    // Only the words: the entry itself is the caller's.
    expect(await h.db.select(h.db.financeTransactions).get(), hasLength(2));
  });

  test('told as a guest and moved into the account since: the words go with '
      'the entry and with the mood', () async {
    final account = ScopeService.currentUserId();
    ScopeService.setCurrentUserId(null);
    await tell('250 ml su içtim');
    await tell('ruh halim 4');
    final repo = container.read(brainServiceProvider).repo;
    final mood = (await repo.cellById('mood:$dayKey'))!;
    final box = Hive.box<Map>('health_daily_entries');
    final id = container.read(healthEntriesProvider(day)).single.id;
    final entry = box.get('${scope()}::$id')!;
    // What the first account's claim does.
    await box.delete('${scope()}::$id');
    await repo.removeCell(mood.id);
    ScopeService.setCurrentUserId(account);
    await box.put('${scope()}::$id', entry);
    await container
        .read(brainServiceProvider)
        .repo
        .upsertCell(
          mood.copyWith(
            data: {...mood.data}..remove(BrainCellOwnership.ownerKey),
          ),
        );
    final told = await h.db.select(h.db.captureCandidates).get();
    expect(told, hasLength(2));
    // L2-045: the protected copy is told of each, under the guest.
    final copies = <(String, String)>{};
    final handler = RecordErasureHook.copyHandler;
    addTearDown(() => RecordErasureHook.copyHandler = handler);
    RecordErasureHook.copyHandler = (id, owner) async =>
        copies.add((id, owner));
    for (final ref in ['health:$id', 'brain:mood:$dayKey']) {
      index().drop();
      expect(
        await deletes().delete(await open(ref), owner: owner()),
        FoundDeleteResult.deleted,
      );
    }
    expect(await h.db.select(h.db.captureCandidates).get(), isEmpty);
    expect(copies, containsAll([for (final c in told) (c.id, 'guest')]));
  });

  test('gratitude lines of an older form do not come back', () async {
    await HiveService.writeAppMeta({HealthEntryStore.adoptedByKey: 'user-a'});
    await const GratitudeJournalStore().writeDay(dayKey, ['güneş', '', '']);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('gratitude_${dayKey}_l2', 'eski satır');
    index().drop();
    await findAndDelete('güneş', 'gratitude:$dayKey');
    expect(await const GratitudeJournalStore().readDay(dayKey), ['', '', '']);
  });

  test('a day\'s gratitude lines', () async {
    // The lines have no owner: read for the scope the device's bare values
    // belong to.
    await HiveService.writeAppMeta({HealthEntryStore.adoptedByKey: 'user-a'});
    await const GratitudeJournalStore().writeDay(dayKey, [
      'annemin çorbası',
      'güneş',
      '',
    ]);
    index().drop();
    await findAndDelete('çorbası', 'gratitude:$dayKey');
    expect(await const GratitudeJournalStore().readDay(dayKey), ['', '', '']);
  });

  test('a record of another account, opened before the switch, is not '
      'touched', () async {
    await tell('250 ml su içtim');
    final entry = container.read(healthEntriesProvider(day)).single;
    final hit = await open('health:${entry.id}');
    final was = owner();
    ScopeService.setCurrentUserId('user-b');
    await tell('250 ml su içtim');
    expect(await deletes().delete(hit, owner: was), FoundDeleteResult.gone);
    expect(container.read(healthEntriesProvider(day)), hasLength(1));
    ScopeService.setCurrentUserId('user-a');
    expect(container.read(healthEntriesProvider(day)).map((e) => e.id), [
      entry.id,
    ]);
  });

  test('a half-done erasure of an equal glass is not taken for this '
      'one', () async {
    await tell('250 ml su içtim');
    await tell('250 ml su içtim');
    final entries = container.read(healthEntriesProvider(day)).toList();
    await const CaptureEraseIntents().begin(
      scope(),
      CaptureEraseIntent(kind: 'water', day: dayKey, entryId: entries.first.id),
    );
    final hit = await open('health:${entries.last.id}');
    expect(
      await deletes().delete(hit, owner: owner()),
      FoundDeleteResult.deleted,
    );
    expect(
      await index().open(
        'health:${entries.last.id}',
        owner: owner(),
        enabledMask: _all,
      ),
      isNull,
    );
  });

  /// Every ref prefix the readers know, from their source.
  Set<String> knownPrefixes() => {
    for (final f in Directory('lib').listSync(recursive: true))
      if (f is File && f.path.endsWith('.dart'))
        for (final m in RegExp(
          r"^const String k\w+RefPrefix\s*=\s*'([^']+)'",
          multiLine: true,
        ).allMatches(f.readAsStringSync()))
          m.group(1)!,
  };

  test('every kind the search can show has a way: its delete, or the screen '
      'that lists it; a new kind without one fails here', () async {
    // Made by the app itself (monthly sums), written by nobody any more.
    const withoutAWay = {'table:portfolio_snapshots:'};
    final repo = container.read(brainServiceProvider).repo;
    Future<void> cell(CellFamily family, String kind, String id) =>
        repo.upsertCell(
          Cell(
            id: id,
            family: family,
            domain: LifeDomain.health,
            kind: kind,
            label: 'x $kind',
            occurredAt: day,
            recordedAt: day,
            provenance: Provenance.userStated,
            data: {if (kind == 'mood') 'value': 3},
          ),
        );
    await cell(CellFamily.measurement, 'mood', 'mood:$dayKey');
    for (final k in kBrainHealthKinds) {
      await cell(CellFamily.entity, k, 'k:$k');
    }
    for (final k in kBrainSelfKinds) {
      await cell(CellFamily.concept, k, 'k:$k');
    }
    for (final k in kBrainGoalKinds) {
      await cell(CellFamily.goal, k, 'k:$k');
    }
    final own = OwnerAtWrite.now();
    await h.db
        .into(h.db.healthDailyLogs)
        .insert(
          HealthDailyLogsCompanion.insert(
            ownerRef: Value(own.rowOwner),
            id: 'x-1',
            date: dayKey,
            caloriesConsumed: 0,
            protein: 0,
            carbs: 0,
            fats: 0,
            waterMl: 1,
            sleepHours: 0,
            workoutCompleted: false,
            cardioMinutes: 0,
            stretchCompleted: false,
            createdAt: day,
            updatedAt: day,
          ),
        );
    LifePlanStoryWrite w(String id) => LifePlanStoryWrite(
      gate: JournaledWriters.current!,
      owner: own,
      key: 'k-$id',
      storyRecordId: id,
      source: WriteSource.ui,
      occurredAt: day,
    );
    final plans = LifePlanStoryWrites(h.db);
    await plans.writePlan(
      w('p'),
      type: lifePlanTypes.first,
      title: 'x',
      keyOf: (x) => x,
      horizon: 'year',
      targetDate: '2027-05-01',
      now: day,
    );
    await plans.writeProgress(
      w('s'),
      goalId: lifePlanIdOf('p'),
      percent: 1,
      day: dayKey,
      now: day,
    );
    final routines = container.read(routineRepositoryProvider);
    final routine = await routines.createCustom(
      name: 'x',
      moduleType: 'health',
      frequency: 'daily',
    );
    await routines.markCompleted(routine, day);
    final ids = {
      'long_term_goals': lifePlanIdOf('p'),
      'goal_progress_logs': lifePlanProgressIdOf('s'),
      'routine_logs': (await h.db.select(h.db.routineLogs).get()).single.id,
    };
    await PersonalMetaBox.write({
      'okrCycles': [
        {'id': 'x-1', 'title': 'x'},
      ],
    });
    await Hive.box<Map>(
      'daily_log_entries',
    ).put('${scope()}::x-1', {'id': 'x-1', 'note': 'x'});
    final refs = <String, List<String>>{
      kMemoryRefPrefix: ['x-1'],
      kPeopleRefPrefix: ['x-1'],
      kOldMoneyRefPrefix: ['x-1'],
      kOldMoneyDayRefPrefix: ['x-1'],
      kOldHealthRefPrefix: ['x-1', 'log:x-1:water_ml'],
      kOldJournalRefPrefix: ['x-1'],
      kOldTrackerRefPrefix: ['x-1'],
      kOldTrackerPlanRefPrefix: ['x-1'],
      kReminderRefPrefix: ['x-1'],
      kGratitudeRefPrefix: [dayKey],
      kStockRefPrefix: ['x'],
      kBrainEventRefPrefix: ['x-1'],
      kBrainRefPrefix: [
        'mood:$dayKey',
        for (final k in {
          ...kBrainHealthKinds,
          ...kBrainSelfKinds,
          ...kBrainGoalKinds,
        })
          'k:$k',
      ],
      kOldBoxRefPrefix: [
        for (final p in kOldBoxParts) p == 'medsDay' ? '$p:k:x-1' : '$p:x-1',
      ],
      kOldTableRefPrefix: [
        for (final t in kOldSearchedTables)
          if (!kOldTablesReadElsewhere.contains(t)) '$t:${ids[t] ?? 'x-1'}',
      ],
      kArchiveRefPrefix: [
        for (final p in kArchiveParts)
          p == 'okr' ? '$p:okrCycles:x-1' : '$p:x-1',
      ],
    };
    // Every prefix the readers know stands above.
    expect(refs.keys.toSet(), knownPrefixes());
    // Tasks stand in the record table and are not searched; once they are,
    // they need a delete here.
    expect(kKindRegistry.containsKey(kTaskKind), isFalse);

    for (final MapEntry(key: prefix, value: list) in refs.entries) {
      expect(list, isNotEmpty, reason: prefix);
      for (final rest in list) {
        final ref = '$prefix$rest';
        final hit =
            await index().open(ref, owner: owner(), enabledMask: _all) ??
            SearchHit(ref: ref, kind: 'x', day: 20261108, areas: 0, body: '');
        expect(
          searchHitPlace(ref) != null || await deletes().offered(hit),
          !withoutAWay.any(ref.startsWith),
          reason: ref,
        );
      }
    }
  });

  test('the delete of every kind works: one record of each is found, taken '
      'and not found again', () async {
    // Held by another store: opened on its own screen, no delete here.
    const elsewhere = {kMemoryRefPrefix, kPeopleRefPrefix};
    final own = OwnerAtWrite.now();
    const at = '${dayKey}T10:00:00.000';
    final repo = container.read(brainServiceProvider).repo;
    Future<void> cell(CellFamily family, String kind, String id) =>
        repo.upsertCell(
          Cell(
            id: id,
            family: family,
            domain: LifeDomain.health,
            kind: kind,
            label: 'x $kind',
            occurredAt: day,
            recordedAt: day,
            provenance: Provenance.userStated,
            data: {if (kind == 'mood') 'value': 3},
          ),
        );
    await cell(CellFamily.measurement, 'mood', 'mood:$dayKey');
    for (final (family, kinds) in [
      (CellFamily.entity, kBrainHealthKinds),
      (CellFamily.concept, kBrainSelfKinds),
      (CellFamily.goal, kBrainGoalKinds),
    ]) {
      for (final k in kinds) {
        await cell(family, k, 'k:$k');
      }
    }
    await cell(CellFamily.event, 'trip', 'ev-1');

    // The entries of a day, a journal, a tracker with its plan, a reminder,
    // gratitude lines and the medicine stock.
    await tell('250 ml su içtim');
    await tell('kahve 50 TL');
    await Hive.box<Map>('finance_daily_entries').put('fd-1', {
      'id': 'fd-1',
      'date': at,
      'type': 'expense',
      'amount': 80.0,
      'category': 'x',
      'createdAt': at,
      '_financeOwnerV1': owner(),
    });
    expect(
      await container
          .read(journalProvider.notifier)
          .addEntry(JournalEntry.create(date: day, title: 'x', content: 'x')),
      isTrue,
    );
    final tracker = await TrackerWriter.createTracker(title: 'x');
    await TrackerEntryWriter.addEntryWithId(
      trackerId: tracker,
      occurredAt: day,
      valueNum: 37,
      note: 'x',
    );
    await TrackerPlanWriter.upsertPlan(
      trackerId: tracker,
      cadence: PlanCadence.weekly,
      title: 'x',
    );
    NotificationService.addReminder(
      const ScheduledReminder(
        id: 'rm-1',
        title: 'x',
        category: 'custom',
        hour: 9,
        minute: 0,
      ),
    );
    await NotificationService.settled;
    await HiveService.writeAppMeta({HealthEntryStore.adoptedByKey: scope()});
    await const GratitudeJournalStore().writeDay(dayKey, ['x', '', '']);
    await HiveService.addSupplement({'name': 'x'});

    // The app's tables.
    final finance = container.read(financePlanningRepoProvider);
    await finance.upsertBudget(category: 'x', monthlyLimit: 300);
    await finance.upsertGoal(name: 'x', targetAmount: 90000);
    await finance.upsertAsset(assetName: 'x', assetType: 'metal');
    await finance.upsertSubscription(title: 'x', amount: 199);
    final assets = container.read(assetsRepositoryProvider);
    final asset = await assets.upsertAsset(name: 'x', kind: 'bike');
    await assets.insertRecord(assetId: asset, type: 'service', date: day);
    await assets.upsertReminder(assetId: asset, title: 'x');
    await container
        .read(coursesRepositoryProvider)
        .upsertCourse(name: 'x', type: 'course', startDate: dayKey);
    await container
        .read(studyLogServiceProvider)
        .logStudy(minutes: 25, courseName: 'x', date: day);
    final routines = container.read(routineRepositoryProvider);
    await routines.markCompleted(
      await routines.createCustom(
        name: 'x',
        moduleType: 'health',
        frequency: 'daily',
      ),
      day,
      note: 'x',
    );
    LifePlanStoryWrite w(String id) => LifePlanStoryWrite(
      gate: JournaledWriters.current!,
      owner: own,
      key: 'k-$id',
      storyRecordId: id,
      source: WriteSource.ui,
      occurredAt: day,
    );
    final plans = LifePlanStoryWrites(h.db);
    await plans.writePlan(
      w('p'),
      type: lifePlanTypes.first,
      title: 'x',
      keyOf: (x) => x,
      horizon: 'year',
      targetDate: '2027-05-01',
      now: day,
    );
    await plans.writeProgress(
      w('s'),
      goalId: lifePlanIdOf('p'),
      percent: 1,
      day: dayKey,
      now: day,
    );
    await h.db
        .into(h.db.programs)
        .insert(
          ProgramsCompanion.insert(
            id: 'prog-1',
            name: 'x',
            description: 'x',
            durationDays: 7,
            createdAt: day,
            updatedAt: day,
          ),
        );
    await ProgramWrites(h.db).enroll(
      own,
      'prog-1',
      ProgramEnrollmentsCompanion.insert(
        id: 'run-1',
        programId: 'prog-1',
        startDate: dayKey,
        status: const Value('active'),
        createdAt: day,
        updatedAt: day,
      ),
    );

    // The boxes of the screens.
    const row = {
      'id': 'x',
      'date': at,
      'startDate': at,
      'createdAt': at,
      'name': 'x',
      'title': 'x',
      'programName': 'x',
      'activityName': 'x',
      'mealName': 'x',
      'labName': 'x',
      'notes': 'x',
      'mood': 1,
    };
    for (final key in const [
      'workouts_list',
      'cardio_list',
      'nutrition_list',
      'bloodTests_list',
      'medDocs_list',
      'medications_list',
      'mood_list',
      'health_meds_management',
      'health_training_programs',
      'health_nutrition_plans',
      'health_routines',
      'meds_2026_11_8',
    ]) {
      await HealthRecordsStore.store.put(scope(), key, {
        'list': [row],
      });
    }
    await BloodworkEntryStore.store.put(scope(), 'x', {
      'id': 'x',
      'markerId': 'ldl',
      'value': 131,
      'date': at,
    });
    for (final (store, extra) in <(OwnedBox<Map>, Map<String, Object?>)>[
      (OwnedRecordStores.lifeCenterEntries, {'text': 'x', 'category': 'x'}),
      (OwnedRecordStores.educationTasks, {}),
      (OwnedRecordStores.educationTrackers, {}),
      (OwnedRecordStores.educationAssignments, {}),
      (OwnedRecordStores.routineTemplates, {'days': <String, Object?>{}}),
      (OwnedRecordStores.quarterlyPlans, {}),
      (OwnedRecordStores.habits, {}),
    ]) {
      await store.put(scope(), 'x', {...row, ...extra});
    }
    await OwnedRecordStores.habitLogs.put(scope(), 'x_$dayKey', {
      'habitId': 'x',
      'date': at,
      'count': 1,
      'notes': 'x',
    });
    await OwnedRecordStores.educationPlans.put(scope(), dayKey, {
      'id': 'ep-1',
      'date': dayKey,
      'items': [
        {'id': 'i-1', 'title': 'x', 'status': 'planned'},
      ],
    });
    await Hive.box<Map>('lifeos_lifestyle').put('${scope()}::act-1', {
      'id': 'act-1',
      'category': 'hobby',
      'title': 'x',
      'createdAtEpochMs': day.millisecondsSinceEpoch,
    });

    // The records without a screen.
    for (final store in [
      OwnedArchiveStores.meals,
      OwnedArchiveStores.vehicles,
      OwnedArchiveStores.legacyDaily,
    ]) {
      await store.put(scope(), dayKey, {'title': 'x', 'date': dayKey});
    }
    for (final store in [
      OwnedArchiveStores.events,
      OwnedArchiveStores.snapshots,
    ]) {
      await store.put(scope(), 'x', jsonEncode({'title': 'x'}));
    }
    for (final kind in ['routine', 'fitness']) {
      await HealthRecordsStore.store.put(scope(), '${kind}_2026_11_8', {
        'note': 'x',
      });
    }
    await Hive.box<Map>(
      'daily_log_entries',
    ).put('${scope()}::x', {'timestamp': at, 'note': 'x'});
    await PersonalMetaBox.write({
      'okrCycles': [
        {'id': 'x', 'title': 'x'},
      ],
    }, scope: scope());

    // Every kind the readers know, a part of a store on its own.
    final parts = <String, Set<String>>{
      kOldBoxRefPrefix: kOldBoxParts,
      kArchiveRefPrefix: kArchiveParts,
      kOldTableRefPrefix: {
        for (final t in kOldSearchedTables)
          // Monthly sums, made by the app itself: they offer no delete.
          if (!kOldTablesReadElsewhere.contains(t) &&
              t != 'portfolio_snapshots')
            t,
      },
      kBrainRefPrefix: {
        'mood',
        for (final k in {
          ...kBrainHealthKinds,
          ...kBrainSelfKinds,
          ...kBrainGoalKinds,
        })
          'k:$k',
      },
    };
    final kinds = {
      for (final prefix in knownPrefixes().difference(elsewhere))
        for (final part in parts[prefix] ?? {''}) '$prefix$part',
    };
    String kindOf(String ref) => kinds.firstWhere(
      (k) => ref == k || ref.startsWith(k.endsWith(':') ? k : '$k:'),
      orElse: () => 'unknown: $ref',
    );

    index().drop();
    final refs = await index().search(
      const SearchQuery(fromDay: 0, limit: kSearchMaxLimit),
      owner: owner(),
      enabledMask: _all,
    );
    final found = {for (final r in refs) kindOf(r)};
    expect(kinds.difference(found), isEmpty, reason: 'made and not found');
    expect(found.difference(kinds), isEmpty, reason: 'found and not known');

    // The protected copy of the old store holds all of them.
    final old = BrainPersistenceOwner(brain, BrainStorageMode.encrypted, null);
    LegacyLiveValues.brain = () => old;
    addTearDown(() => LegacyLiveValues.brain = null);
    await LegacyCopier(
      h.db,
      moneyOf: legacyCopyMoney,
    ).run(await legacyCopySources(h.db, brain: () => old));
    final copied = await heldValues(h.db);
    expect(copied, hasLength(greaterThan(refs.length ~/ 2)));

    // A record that takes others with it goes after them.
    const last = [
      'table:long_term_goals:',
      'table:routines:',
      'table:physical_assets:',
      'table:courses:',
      'box:habit:',
    ];
    for (final ref in [
      ...refs.where((r) => !last.any(r.startsWith)),
      ...refs.where((r) => last.any(r.startsWith)),
    ]) {
      final hit = await open(ref);
      expect(await deletes().offered(hit), isTrue, reason: ref);
      expect(
        await deletes().delete(hit, owner: owner()),
        FoundDeleteResult.deleted,
        reason: ref,
      );
      expect(
        await index().open(ref, owner: owner(), enabledMask: _all),
        isNull,
        reason: ref,
      );
    }
    expect(
      await index().search(
        const SearchQuery(fromDay: 0, limit: kSearchMaxLimit),
        owner: owner(),
        enabledMask: _all,
      ),
      isEmpty,
    );

    // Once the undo time is over the copy holds none of them either.
    for (var n = 0; n < 2; n++) {
      await pastBy(h.db, const Duration(days: 31));
      WriteGateRuntime.resetForTest();
      await startWriteGateRuntime(h.db, diag: (_) {});
    }
    expect(await strayCopies(h.db, old), isEmpty);
  });

  test('a ref that names no record offers no delete', () async {
    for (final ref in const [
      'health:log:l-1:water_ml',
      'health:log:l-1',
      'brain:onb:disease:0',
      'table:long_term_goals:g-1',
      'table:goal_progress_logs:g-1',
      'table:routine_logs:r-1',
      'archive:okr:okrCycles:0',
      'archive:nothing:x',
      '8d1f6a3e-uuid-of-a-record',
      'box:workouts:',
      'table:',
    ]) {
      expect(
        await deletes().offered(
          SearchHit(ref: ref, kind: 'x', day: 20261108, areas: 0, body: ''),
        ),
        isFalse,
        reason: ref,
      );
    }
  });
}

class _Eraser implements CaptureRecordEraser {
  _Eraser(this.run);
  final Future<CaptureEraseOutcome> Function(void Function() begun) run;

  @override
  Future<CaptureEraseOutcome> erase(
    CaptureRecordSpec spec, {
    void Function()? onUnfinished,
  }) => run(() => onUnfinished?.call());

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

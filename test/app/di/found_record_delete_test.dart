// L2-093: a record found by the search is deleted where it is opened, by its
// own id, for every kind the search can give: saved the way the app saves it
// (the capture, the screens' repositories, the owner's boxes), found by the
// app's own index after the REAL start, deleted through the same provider the
// opened record uses. As a guest and in an account. An equal record next to it
// stays; a record deleted in the meantime or of another account is "gone" and
// nothing is touched; a kind without a delete of its own offers none.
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
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/category_providers.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/routine_repository.dart';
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

import 'story_binding_harness.dart';

const _all = SearchSensitive.all;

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
  FoundRecordDelete deletes() => container.read(foundRecordDeleteProvider);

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
        'a told mood; one with the person\'s own words is not offered',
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
          final own = await open(ref);
          expect(await deletes().offered(own), isFalse);
          expect(
            await deletes().delete(own, owner: owner()),
            FoundDeleteResult.notDone,
          );
          expect(await search('sahilde'), [ref]);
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

      test('a habit is offered only without days of its own; the day goes '
          'first', () async {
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
        final habit = await open('box:habit:h-1');
        expect(await deletes().offered(habit), isFalse);
        expect(
          await deletes().delete(habit, owner: owner()),
          FoundDeleteResult.notDone,
        );
        await findAndDelete('bele', 'box:habitLog:');
        await findAndDelete('akşam', 'box:habit:');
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

      test('a habit\'s day this version cannot read keeps the habit', () async {
        await OwnedRecordStores.habits.put(scope(), 'h-2', {
          'id': 'h-2',
          'name': 'Su içme',
          'createdAt': '2026-11-01T10:00:00.000',
        });
        await OwnedRecordStores.habitLogs.put(scope(), 'h-2_$dayKey', {
          'habitId': 'h-2',
          'date': 7,
        });
        expect(await deletes().offered(await open('box:habit:h-2')), isFalse);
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

  test('a kind without a delete of its own offers none', () async {
    for (final ref in const [
      'health:log:l-1:water_ml',
      'stock:Magnezyum',
      'archive:day:2025-03-05',
      'brainevent:ev-1',
      'brain:onb:disease:0',
      'table:long_term_goals:g-1',
      'table:goal_progress_logs:g-1',
      'table:routine_logs:r-1', // no such row
      'table:program_enrollments:p-1',
      'table:portfolio_snapshots:p-1',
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

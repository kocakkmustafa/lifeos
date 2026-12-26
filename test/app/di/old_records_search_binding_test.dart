// L2-093: the search finds the money and health entries a person saved in
// the stores the screens read, through the REAL start (its binding line) and
// the app's own search index provider. Only this owner's, only areas that
// are on, never an entry whose erasure began; nothing is written, moved or
// deleted; an entry already filled into the record table is found once.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/old_record_search.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_handover.dart';
import 'package:lifeos/domain/migration/legacy_record_convert.dart';
import 'package:lifeos/data/sources/old_archive_search_source.dart';
import 'package:lifeos/data/sources/old_boxes_search_source.dart';
import 'package:lifeos/data/sources/old_entries_search_source.dart';
import 'package:lifeos/data/sources/old_tables_search_source.dart';
import 'package:lifeos/data/sources/personal_words_search_source.dart';
import 'package:lifeos/features/brain/data/brain_search_source.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';

const _ownerB = 'acct:user-b';
const _all = SearchSensitive.all;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late ProviderContainer container;
  late Box<Map> health;

  setUp(() async {
    await h.setUp();
    SharedPreferences.setMockInitialValues({
      for (final c in MemoryCategoryPreferences.categories)
        MemoryCategoryPreferences.key(c): true,
    });
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(h.db)],
    );
    health = await HealthEntryStore.open();
    // The index drops itself when the category permission is first read;
    // let that happen before the first search, as on a screen already open.
    container.read(searchIndexProvider);
    await container.read(memoryCategoryPreferencesProvider.future);
  });

  tearDown(() async {
    container.dispose();
    await h.tearDown();
  });

  SearchIndex index() => container.read(searchIndexProvider);

  Future<List<String>> find(
    String text, {
    String owner = storyBindingOwnerA,
    int mask = _all,
  }) => index().search(
    SearchQuery(text: text),
    owner: owner,
    enabledMask: mask,
  );

  Future<void> money(
    String id, {
    String owner = storyBindingOwnerA,
    double amount = 250,
    String category = 'Market',
    String note = '',
    DateTime? deletedAt,
  }) => h.db
      .into(h.db.financeTransactions)
      .insert(
        FinanceTransactionsCompanion.insert(
          ownerRef: Value(owner),
          id: id,
          date: '2026-12-01',
          type: 'expense',
          amount: amount,
          category: category,
          note: Value(note),
          createdAt: DateTime(2026, 12, 1, 9),
          updatedAt: DateTime(2026, 12, 1, 9),
          deletedAt: Value(deletedAt),
        ),
      );

  Future<void> entry(String scope, DailyEntry e) =>
      health.put(HealthEntryStore.key(scope, e.id), e.toJson());

  DailyEntry water(String id, double ml) => DailyEntry(
    id: id,
    date: DateTime(2026, 12, 2),
    module: 'health',
    trackerType: TrackerTypes.hydrationMl,
    value: ml,
    unit: 'ml',
    createdAt: DateTime(2026, 12, 2, 8),
  );

  test('the tracker types the data layer names are the app\'s own', () {
    expect(kOldWaterType, TrackerTypes.hydrationMl);
    expect(kOldSleepType, TrackerTypes.sleepTstMin);
  });

  test('the real start binds the reader of the old entries', () {
    expect(
      (OldRecordSearch.of(h.db)! as OldSourcesTogether).parts.map(
        (p) => p.runtimeType,
      ),
      [
        OldEntriesSearchSource,
        OldTablesSearchSource,
        BrainSearchSource,
        PersonalWordsSearchSource,
        OldBoxesSearchSource,
        OldArchiveSearchSource,
      ],
    );
  });

  test('a saved money movement of this owner is found, opened with its '
      'payload; nothing is written', () async {
    await money('tx-a', amount: 250, category: 'Market');
    final before = await h.db.select(h.db.financeTransactions).get();
    expect(await find('250'), ['money:tx-a']);
    expect(await find('market'), ['money:tx-a']);
    final opened = await index().openAll(
      ['money:tx-a'],
      owner: storyBindingOwnerA,
      enabledMask: _all,
    );
    expect(opened, isNotNull);
    expect(opened!.single.hit.day, 20261201);
    expect(opened.single.payload?['amount'], 250);
    expect(await h.db.select(h.db.financeTransactions).get(), before);
    expect(await h.db.select(h.db.records).get(), isEmpty);
  });

  test('without the start\'s binding the old entries are not found', () async {
    await money('tx-a');
    await entry('user-a', water('w-1', 500));
    unbindForTest();
    expect(await find('250'), isEmpty);
    expect(await find('water'), isEmpty);
  });

  test('a saved water and sleep day entry are found by their metric, only '
      'while health is on', () async {
    await entry('user-a', water('w-1', 500));
    await entry(
      'user-a',
      DailyEntry(
        id: 's-1',
        date: DateTime(2026, 12, 3),
        module: 'health',
        trackerType: TrackerTypes.sleepTstMin,
        value: 450,
        unit: 'min',
        createdAt: DateTime(2026, 12, 3, 8),
      ),
    );
    final keys = health.keys.toList();
    expect(await find('water'), ['health:w-1']);
    expect(await find('500'), ['health:w-1']);
    expect(await find('sleep'), ['health:s-1']);
    expect(await find('7.5'), ['health:s-1']);
    // Health off: nothing of it; areas all off: nothing at all.
    expect(await find('water', mask: SearchSensitive.finance), isEmpty);
    expect(await find('water', mask: 0), isEmpty);
    expect(health.keys.toList(), keys);
  });

  test('a stored switch turned off hides the old entries at the next '
      'search', () async {
    await money('tx-a', category: 'expense');
    await entry('user-a', water('w-1', 500));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(MemoryCategoryPreferences.key('finance'), false);
    expect(await find('250'), isEmpty);
    expect(await find('water'), ['health:w-1']);
    await prefs.setBool(MemoryCategoryPreferences.key('health'), false);
    expect(await find('water'), isEmpty);
  });

  test('another owner\'s entries are never found, also after a switch to '
      'that account', () async {
    await money('tx-b', owner: _ownerB, amount: 777);
    await entry('user-b', water('w-b', 333));
    await money('tx-bare', owner: '', amount: 888);
    expect(await find('777'), isEmpty);
    expect(await find('333'), isEmpty);
    expect(await find('888'), isEmpty);
    // A search for another owner than the signed-in one gives nothing.
    expect(await find('777', owner: _ownerB), isEmpty);
    ScopeService.setCurrentUserId('user-b');
    expect(await find('777', owner: _ownerB), ['money:tx-b']);
    expect(await find('333', owner: _ownerB), ['health:w-b']);
    expect(await find('250', owner: _ownerB), isEmpty);
  });

  test('a deleted movement and an entry whose erasure began are not '
      'found; their rows stay', () async {
    await money('tx-gone', amount: 410, deletedAt: DateTime(2026, 12, 2));
    await money('tx-erasing', amount: 420);
    await entry('user-a', water('w-erasing', 430));
    await const CaptureEraseIntents().begin(
      'user-a',
      const CaptureEraseIntent(
        kind: 'water',
        day: '2026-12-02',
        entryId: 'w-erasing',
      ),
    );
    await const CaptureEraseIntents().begin(
      'user-a',
      const CaptureEraseIntent(
        kind: 'expense',
        day: '2026-12-01',
        entryId: 'tx-erasing',
      ),
    );
    expect(await find('410'), isEmpty);
    expect(await find('420'), isEmpty);
    expect(await find('430'), isEmpty);
    expect(await h.db.select(h.db.financeTransactions).get(), hasLength(2));
    expect(
      health.containsKey(HealthEntryStore.key('user-a', 'w-erasing')),
      isTrue,
    );
  });

  test('a movement already filled into the record table is found once, as '
      'its record', () async {
    await money('tx-a', amount: 250, category: 'expense');
    await h.db
        .into(h.db.records)
        .insert(
          RecordsCompanion.insert(
            id: 'rec-1',
            ownerRef: const Value(storyBindingOwnerA),
            sourceRef: oldDriftSourceRef('finance_transactions', 'tx-a'),
            kind: 'movement',
            kindVersion: 2,
            occurredAt: DateTime.utc(2026, 12, 1).millisecondsSinceEpoch,
            recordedAt: DateTime.utc(2026, 12, 1).millisecondsSinceEpoch,
            localDay: '2026-12-01',
            utcOffsetMinutes: 0,
            source: 'deterministic',
            revision: const Value(1),
            payload: '{"amount":250,"txType":"expense","category":"expense"}',
          ),
        );
    expect(await find('250'), ['rec-1']);
  });

  test('a new movement saved after a search is found at the next', () async {
    await money('tx-a', amount: 250);
    expect(await find('250'), ['money:tx-a']);
    await money('tx-2', amount: 251);
    expect(await find('251'), ['money:tx-2']);
  });

  test(
    'the copy of the old store names a movement as this reader does',
    () async {
      await money('tx-a');
      final entry = legacyMappedDriftEntries.firstWhere(
        (e) => legacyColumnOf(e.name) == 'finance_transactions',
      );
      final page = await DriftTableCopySource(
        h.db,
        'finance_transactions',
        entry,
      ).read(after: null, limit: 10);
      expect(
        page.values.single.sourceRef,
        oldDriftSourceRef('finance_transactions', 'tx-a'),
      );
    },
  );

  test('a day log of the health screens is found by its metrics; a broken '
      'amount is left out, the rest is still found', () async {
    await h.db
        .into(h.db.healthDailyLogs)
        .insert(
          HealthDailyLogsCompanion.insert(
            ownerRef: const Value(storyBindingOwnerA),
            id: 'log-1',
            date: '2026-12-04',
            caloriesConsumed: 0,
            protein: 0,
            carbs: 0,
            fats: 0,
            waterMl: 0,
            sleepHours: 6.5,
            workoutCompleted: false,
            cardioMinutes: 0,
            stretchCompleted: false,
            createdAt: DateTime(2026, 12, 4, 8),
            updatedAt: DateTime(2026, 12, 4, 8),
          ),
        );
    await money('tx-inf', amount: double.infinity);
    await money('tx-a', amount: 250);
    expect(await find('sleep'), ['health:log:log-1:sleep_hours']);
    expect(await find('6.5'), ['health:log:log-1:sleep_hours']);
    expect(await find('250'), ['money:tx-a']);
  });

  test('another database is read by its own reader', () async {
    final other = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(other.close);
    await other
        .into(other.financeTransactions)
        .insert(
          FinanceTransactionsCompanion.insert(
            ownerRef: const Value(storyBindingOwnerA),
            id: 'tx-o',
            date: '2026-12-01',
            type: 'expense',
            amount: 99,
            category: 'Market',
            createdAt: DateTime(2026, 12, 1),
            updatedAt: DateTime(2026, 12, 1),
          ),
        );
    final rows = await OldRecordSearch.of(other)!.recordsOf(storyBindingOwnerA);
    expect(rows.map((r) => r.id), ['money:tx-o']);
  });
}

/// Clears what the start bound, as a build without the line would leave it.
void unbindForTest() => WriteGateRuntime.resetForTest();

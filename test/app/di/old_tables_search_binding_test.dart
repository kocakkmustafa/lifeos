// L2-093 r6: the search finds what a person saved in the app's own tables
// (routines, courses, physical and money assets, subscriptions, goals, their
// child rows) and the journal, through the REAL start (its binding line) and
// the app's own search index provider (the screen:
// test/features/search/old_tables_search_screen_test.dart). Only this
// owner's rows, never a deleted one, one of a deleted parent or one whose
// erasure began; nothing is written; a row already filled into the record
// table is found once, as its record.
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_handover.dart';
import 'package:lifeos/data/sources/old_entries_search_source.dart';
import 'package:lifeos/domain/migration/legacy_record_convert.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';

const _a = storyBindingOwnerA;
const _all = SearchSensitive.all;

/// Seconds of 2026-12-01 09:00 UTC, as Drift stores a time.
final int _t = DateTime.utc(2026, 12, 1, 9).millisecondsSinceEpoch ~/ 1000;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late ProviderContainer container;

  void areas({bool health = true, bool relationships = true}) =>
      SharedPreferences.setMockInitialValues({
        MemoryCategoryPreferences.key('health'): health,
        MemoryCategoryPreferences.key('finance'): true,
        MemoryCategoryPreferences.key('relationships'): relationships,
      });

  setUp(() async {
    await h.setUp();
    areas();
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(h.db)],
    );
    container.read(searchIndexProvider);
    await container.read(memoryCategoryPreferencesProvider.future);
  });

  tearDown(() async {
    container.dispose();
    await h.tearDown();
  });

  SearchIndex index() => container.read(searchIndexProvider);

  Future<List<String>> search(String text, {int mask = _all}) => index().search(
    SearchQuery(text: text),
    owner: _a,
    enabledMask: mask,
  );

  Future<void> sql(String table, Map<String, Object?> row) => h.db.customInsert(
    'INSERT INTO $table (${row.keys.join(', ')}) '
    'VALUES (${List.filled(row.length, '?').join(', ')})',
    variables: [
      for (final v in row.values)
        switch (v) {
          final String s => Variable.withString(s),
          final int i => Variable.withInt(i),
          final double d => Variable.withReal(d),
          _ => const Variable<Object>(null),
        },
    ],
    updates: {h.db.allTables.firstWhere((t) => t.actualTableName == table)},
  );

  Map<String, Object?> times({int? deleted}) => {
    'created_at': _t,
    'updated_at': _t,
    'deleted_at': ?deleted,
  };

  Future<void> routine(String id, String name, {String owner = _a, int? del}) =>
      sql('routines', {
        'owner_ref': owner,
        'id': id,
        'module_type': 'health',
        'name': name,
        'frequency': 'daily',
        ...times(deleted: del),
      });

  Future<void> saveAll() async {
    await routine('r-1', 'Sabah koşusu');
    await sql('routine_logs', {
      'id': 'rl-1',
      'routine_id': 'r-1',
      'date': '2026-12-02',
      'completed': 1,
      'note': 'rüzgarlı sahil',
      ...times(),
    });
    await sql('courses', {
      'owner_ref': _a,
      'id': 'c-1',
      'name': 'Fizik 101',
      'type': 'online',
      'start_date': '2026-09-01',
      ...times(),
    });
    await sql('physical_assets', {
      'owner_ref': _a,
      'id': 'p-1',
      'name': 'Mavi bisiklet',
      'kind': 'vehicle',
      'make': 'Bianchi',
      'mileage_km': 1200.0,
      ...times(),
    });
    await sql('asset_maintenance_records', {
      'id': 'm-1',
      'asset_id': 'p-1',
      'date': '2026-12-03',
      'type': 'service',
      'amount': 845.0,
      ...times(),
    });
    await sql('assets', {
      'owner_ref': _a,
      'id': 'f-1',
      'asset_name': 'Çeyrek altın',
      'asset_type': 'gold',
      'quantity': 3.0,
      ...times(),
    });
    await sql('subscriptions', {
      'owner_ref': _a,
      'id': 's-1',
      'title': 'Netflix',
      'amount': 199.0,
      'currency': 'TRY',
      ...times(),
    });
    await sql('long_term_goals', {
      'owner_ref': _a,
      'id': 'g-1',
      'horizon': '1Y',
      'title': 'Maraton',
      'description': '',
      'target_date': '2027-10-01',
      ...times(),
    });
    await HiveService.writeJournalEntries([
      {
        'id': 'j-1',
        'date': '2026-12-05T21:00:00.000',
        'title': 'Deniz',
        'content': 'Kumsalda uzun yürüyüş',
      },
    ], scope: 'user-a');
  }

  test('what a person saved in the app\'s tables and journal is found, each '
      'as its own document; nothing is written', () async {
    await saveAll();
    final before = await h.db
        .customSelect('SELECT COUNT(*) AS n FROM records')
        .getSingle();
    expect(await search('koşusu'), ['table:routines:r-1']);
    expect(await search('rüzgarlı'), ['table:routine_logs:rl-1']);
    expect(await search('fizik'), ['table:courses:c-1']);
    expect(await search('bisiklet'), ['table:physical_assets:p-1']);
    expect(await search('bianchi'), ['table:physical_assets:p-1']);
    expect(await search('845'), ['table:asset_maintenance_records:m-1']);
    expect(await search('altın'), ['table:assets:f-1']);
    expect(await search('netflix'), ['table:subscriptions:s-1']);
    expect(await search('maraton'), ['table:long_term_goals:g-1']);
    expect(await search('kumsalda'), ['journal:j-1']);
    expect(await search('deniz'), ['journal:j-1']);
    final opened = await index().openAll(
      ['table:subscriptions:s-1'],
      owner: _a,
      enabledMask: _all,
    );
    expect(opened!.single.payload!['title'], 'Netflix');
    expect(opened.single.payload!['amount'], 199.0);
    final after = await h.db
        .customSelect('SELECT COUNT(*) AS n FROM records')
        .getSingle();
    expect(after.data['n'], before.data['n']);
  });

  test('another owner\'s rows, deleted rows, rows of a deleted parent and '
      'rows whose erasure began are not found; they stay', () async {
    await routine('r-b', 'Başkasının rutini', owner: 'acct:user-b');
    await routine('r-gone', 'Silinmiş rutin', del: _t + 60);
    await sql('routine_logs', {
      'id': 'rl-orphan',
      'routine_id': 'r-gone',
      'date': '2026-12-02',
      'completed': 1,
      'note': 'yetim günlük',
      ...times(),
    });
    await sql('subscriptions', {
      'owner_ref': _a,
      'id': 's-erasing',
      'title': 'Silinen abonelik',
      'amount': 55.0,
      ...times(),
    });
    await const CaptureEraseIntents().begin(
      'user-a',
      const CaptureEraseIntent(
        kind: 'expense',
        day: '2026-12-01',
        entryId: 's-erasing',
      ),
    );
    expect(await search('başkasının'), isEmpty);
    expect(await search('silinmiş'), isEmpty);
    expect(await search('yetim'), isEmpty);
    expect(await search('abonelik'), isEmpty);
    final rows = await h.db.customSelect('SELECT id FROM routines').get();
    expect(rows, hasLength(2));
  });

  test('a row already filled into the record table is found once, as its '
      'record; the copy names it as the reader does', () async {
    await routine('r-1', 'Sabah koşusu');
    final entry = legacyMappedDriftEntries.firstWhere(
      (e) => legacyColumnOf(e.name) == 'routines',
    );
    final page = await DriftTableCopySource(
      h.db,
      'routines',
      entry,
    ).read(after: null, limit: 10);
    final ref = page.values.single.sourceRef;
    expect(ref, oldDriftSourceRef('routines', 'r-1'));
    await h.db
        .into(h.db.records)
        .insert(
          RecordsCompanion.insert(
            id: 'rec-r1',
            ownerRef: const Value(_a),
            sourceRef: ref,
            kind: 'intent',
            kindVersion: 2,
            occurredAt: _t * 1000,
            recordedAt: _t * 1000,
            localDay: '2026-12-01',
            utcOffsetMinutes: 0,
            source: 'deterministic',
            revision: const Value(1),
            payload: '{"title":"Sabah koşusu","moduleType":"health"}',
          ),
        );
    expect(await search('koşusu'), ['rec-r1']);
  });

  test('a row saved or changed after a search is found at the next', () async {
    await routine('r-1', 'Sabah koşusu');
    expect(await search('koşusu'), ['table:routines:r-1']);
    await h.db.customUpdate(
      "UPDATE routines SET name = 'Akşam yüzmesi' WHERE id = 'r-1'",
      updates: {h.db.routines},
    );
    expect(await search('koşusu'), isEmpty);
    expect(await search('yüzmesi'), ['table:routines:r-1']);
    await routine('r-2', 'Kitap okuma');
    expect(await search('kitap'), ['table:routines:r-2']);
  });

  test('saved money with a category is found with finance alone, without '
      'its typed words; they come in only with every area on', () async {
    await h.db
        .into(h.db.financeTransactions)
        .insert(
          FinanceTransactionsCompanion.insert(
            ownerRef: const Value(_a),
            id: 'tx-1',
            date: '2026-12-01',
            type: 'expense',
            amount: 4321,
            category: 'Eczane',
            createdAt: DateTime.utc(2026, 12, 1, 9),
            updatedAt: DateTime.utc(2026, 12, 1, 9),
          ),
        );
    const finance = SearchSensitive.finance;
    expect(await search('4321', mask: finance), ['money:tx-1']);
    expect(await search('eczane', mask: finance), isEmpty);
    expect(await search('4321', mask: SearchSensitive.health), isEmpty);
    expect(await search('eczane'), ['money:tx-1']);
  });
}

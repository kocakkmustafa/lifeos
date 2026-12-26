// L2-093 r6: the search finds what a person saved in the app's own tables
// (routines, courses, physical and money assets, subscriptions, goals, their
// child rows), the journal and the entries of the person's own trackers,
// through the REAL start (its binding line) and
// the app's own search index provider (the screen:
// test/features/search/old_tables_search_screen_test.dart). Only this
// owner's rows, never a deleted one, one of a deleted parent or one whose
// erasure began; nothing is written; a row already filled into the record
// table is found once, as its record.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/legacy_handover.dart';
import 'package:lifeos/data/sources/old_entries_search_source.dart';
import 'package:lifeos/data/sources/old_tables_search_source.dart';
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

  test('typed words inside a row are found: the steps of a goal, the '
      'sentence of a routine, the platform of a course', () async {
    await sql('long_term_goals', {
      'owner_ref': _a,
      'id': 'g-1',
      'horizon': 'year',
      'target_date': '2027-05-01',
      'description': '',
      'title': 'Maraton',
      'milestones_json': '[{"id":"m-1","title":"ilk 10 km koşusu"}]',
      ...times(),
    });
    await sql('routines', {
      'owner_ref': _a,
      'id': 'r-id',
      'module_type': 'health',
      'name': 'Sabah',
      'frequency': 'daily',
      'metadata_json':
          '{"identityStatement":"Sakin biriyim","reminderTime":"20:15",'
          '"source":"onboarding_v2"}',
      ...times(),
    });
    await sql('courses', {
      'owner_ref': _a,
      'id': 'c-2',
      'name': 'Kimya',
      'type': 'online',
      'platform': 'Komşu dershane',
      'start_date': '2026-09-01',
      ...times(),
    });
    expect(await search('10 km koşusu'), ['table:long_term_goals:g-1']);
    expect(await search('sakin biriyim'), ['table:routines:r-id']);
    expect(await search('onboarding_v2'), isEmpty);
    expect(await search('dershane'), ['table:courses:c-2']);
    final off = _all & ~SearchSensitive.health;
    expect(await search('koşusu', mask: off), isEmpty);
    expect(await search('dershane', mask: off), isEmpty);
    expect(await search('kimya', mask: off), ['table:courses:c-2']);
  });

  test('an education routine or goal a person named is no course: its name '
      'is not found with an area off', () async {
    await sql('routines', {
      'owner_ref': _a,
      'id': 'r-edu',
      'module_type': 'education',
      'name': 'Terapi sonrası okuma',
      'frequency': 'daily',
      ...times(),
    });
    await sql('long_term_goals', {
      'owner_ref': _a,
      'id': 'g-edu',
      'horizon': 'year',
      'target_date': '2027-05-01',
      'description': '',
      'title': 'Terapistlik diploması',
      'linked_module': 'education',
      ...times(),
    });
    expect(await search('terapi sonrası'), ['table:routines:r-edu']);
    expect(await search('diploması'), ['table:long_term_goals:g-edu']);
    for (final area in [
      SearchSensitive.health,
      SearchSensitive.finance,
      SearchSensitive.relationships,
    ]) {
      expect(await search('terapi sonrası', mask: _all & ~area), isEmpty);
      expect(await search('diploması', mask: _all & ~area), isEmpty);
    }
  });

  test('a copied routine or goal is found as its old row is: its inner words, '
      'and no education name with an area off', () async {
    Future<void> copied(String id, String ref, Map<String, Object?> payload) =>
        h.db
            .into(h.db.records)
            .insert(
              RecordsCompanion.insert(
                id: id,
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
                payload: jsonEncode(payload),
              ),
            );
    await copied('rec-g', oldDriftSourceRef('long_term_goals', 'g-1'), {
      'title': 'Maraton',
      'linkedModule': 'health',
      'milestonesJson': '[{"id":"m-1","title":"ilk 10 km koşusu"}]',
    });
    await copied('rec-r', oldDriftSourceRef('routines', 'r-1'), {
      'title': 'Terapi sonrası okuma',
      'moduleType': 'education',
      'metadataJson': '{"identityStatement":"Sakin biriyim"}',
    });
    expect(await search('10 km koşusu'), ['rec-g']);
    expect(await search('sakin biriyim'), ['rec-r']);
    expect(await search('terapi sonrası'), ['rec-r']);
    expect(
      await search('terapi', mask: _all & ~SearchSensitive.health),
      isEmpty,
    );
  });

  test(
    'while the begun erasures cannot be read, no old row is shown',
    () async {
      await routine('r-1', 'Sabah koşusu');
      expect(await search('koşusu'), ['table:routines:r-1']);
      await Hive.box<dynamic>('secure_settings').close();
      expect(await search('koşusu'), isEmpty);
    },
  );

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

  Future<void> tracker(String id, String title, {bool archived = false}) =>
      HiveService.writeTracker(id, {
        'id': id,
        'title': title,
        'valueType': 'numeric',
        'isArchived': archived,
        'createdAtEpochMs': _t * 1000,
        'updatedAtEpochMs': _t * 1000,
      });

  Future<void> entry(
    String id,
    String trackerId, {
    String? note,
    String? text,
    num? value,
    bool deleted = false,
  }) => HiveService.writeTrackerEntry(id, {
    'id': id,
    'trackerId': trackerId,
    'occurredAtEpochMs': _t * 1000,
    'entryDateEpochMs': DateTime(2026, 12, 4).millisecondsSinceEpoch,
    'valueNum': ?value,
    'valueText': ?text,
    'note': ?note,
    'isDeleted': deleted,
    'createdAtEpochMs': _t * 1000,
    'updatedAtEpochMs': _t * 1000,
  });

  test('the entries of the person\'s own trackers are found by their note, '
      'text, number and the tracker\'s name, only with every area on (a '
      'tracker names no area); on the local day of the entry', () async {
    await tracker('t-1', 'Kitap sayfası');
    await entry('e-1', 't-1', note: 'Dostoyevski bitti', value: 37);
    await entry('e-2', 't-1', text: 'tren yolculuğunda');
    expect(await search('dostoyevski'), ['tracker:e-1']);
    expect(await search('yolculuğunda'), ['tracker:e-2']);
    expect(await search('37'), ['tracker:e-1']);
    expect((await search('kitap')).toSet(), {'tracker:e-1', 'tracker:e-2'});
    // Its words may touch any area: one area off and it is not found.
    expect(
      await search('dostoyevski', mask: _all & ~SearchSensitive.health),
      isEmpty,
    );
    final opened = await index().openAll(
      ['tracker:e-1'],
      owner: _a,
      enabledMask: _all,
    );
    expect(opened!.single.payload!['note'], 'Dostoyevski bitti');
    expect(opened.single.hit.day, 20261204);
    // An entry saved or changed after a search is found at the next.
    await entry('e-1', 't-1', note: 'Tolstoy başladı', value: 37);
    await entry('e-3', 't-1', note: 'Gogol paltosu');
    expect(await search('dostoyevski'), isEmpty);
    expect(await search('tolstoy'), ['tracker:e-1']);
    expect(await search('paltosu'), ['tracker:e-3']);
  });

  test('a deleted tracker entry, one of an archived, missing or erased '
      'tracker, one erased for good and one whose erasure began are not '
      'found; another owner\'s are not read; nothing is changed', () async {
    await tracker('t-1', 'Kitap sayfası');
    await tracker('t-old', 'Eski izci', archived: true);
    await tracker('t-gone', 'Silinecek izci');
    await entry('e-del', 't-1', note: 'silindi bir', deleted: true);
    await entry('e-arch', 't-old', note: 'arşivde iki');
    await entry('e-orphan', 't-none', note: 'sahipsiz üç');
    await entry('e-perm', 't-1', note: 'kalıcı dört');
    await entry('e-tperm', 't-gone', note: 'izciyle beş');
    await entry('e-erasing', 't-1', note: 'siliniyor altı');
    await entry('e-live', 't-1', note: 'canlı yedi');
    await HiveService.writePermanentErasures({
      'e-perm': 'entry',
      't-gone': 'tracker',
    });
    await const CaptureEraseIntents().begin(
      'user-a',
      const CaptureEraseIntent(
        kind: 'tracker',
        day: '2026-12-04',
        entryId: 'e-erasing',
      ),
    );
    for (final w in ['bir', 'iki', 'üç', 'dört', 'beş', 'altı']) {
      expect(await search(w), isEmpty, reason: w);
    }
    expect(await search('yedi'), ['tracker:e-live']);
    // Another owner's trackers are never read for this owner.
    final source = OldTablesSearchSource(
      h.db,
      scope: () => 'user-a',
      journal: (_) => null,
      trackers: (box, scope) => fail('read for another owner: $scope'),
    );
    expect(await source.recordsOf('acct:user-b'), isEmpty);
    expect(HiveService.readTrackerEntries(), hasLength(7));
  });

  test('an entry marked erased for good after a search, before its row is '
      'gone, is not found at the next', () async {
    await tracker('t-1', 'Kitap sayfası');
    await entry('e-1', 't-1', note: 'Dostoyevski bitti');
    expect(await search('dostoyevski'), ['tracker:e-1']);
    await HiveService.writePermanentErasures({'e-1': 'entry'});
    expect(await search('dostoyevski'), isEmpty);
  });

  test('a journal entry whose erasure began is not found', () async {
    await HiveService.writeJournalEntries([
      {
        'id': 'j-1',
        'date': '2026-12-05T21:00:00.000',
        'title': 'Deniz',
        'content': 'Kumsalda uzun yürüyüş',
      },
      {
        'id': 'j-2',
        'date': '2026-12-06T21:00:00.000',
        'title': 'Dağ',
        'content': 'Zirvede rüzgar',
      },
    ], scope: 'user-a');
    await const CaptureEraseIntents().begin(
      'user-a',
      const CaptureEraseIntent(
        kind: 'journal',
        day: '2026-12-06',
        entryId: 'j-2',
      ),
    );
    expect(await search('kumsalda'), ['journal:j-1']);
    expect(await search('zirvede'), isEmpty);
  });

  test('a row without a day of its own takes the local day of its '
      'creation', () async {
    // 23:30 UTC: the next day east of Greenwich, the same day at it.
    final late = DateTime.utc(2026, 12, 1, 23, 30);
    await sql('routines', {
      'owner_ref': _a,
      'id': 'r-late',
      'module_type': 'health',
      'name': 'Gece yürüyüşü',
      'frequency': 'daily',
      'created_at': late.millisecondsSinceEpoch ~/ 1000,
      'updated_at': late.millisecondsSinceEpoch ~/ 1000,
    });
    final local = late.toLocal();
    final day = local.year * 10000 + local.month * 100 + local.day;
    final opened = await index().openAll(
      (await search('gece')),
      owner: _a,
      enabledMask: _all,
    );
    expect(opened!.single.hit.day, day);
  });

  test('the count of the old tables\' writes ends with the index', () async {
    await routine('r-1', 'Sabah koşusu');
    expect(await search('koşusu'), ['table:routines:r-1']);
    expect(oldTableChangesOpen(h.db), isTrue);
    container.dispose();
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(h.db)],
    );
    await Future<void>.delayed(Duration.zero);
    expect(oldTableChangesOpen(h.db), isFalse);
  });

  // ---- r7: the plans of the person's trackers.
  Future<void> plan(
    String id,
    String trackerId,
    String title, {
    String? body,
  }) => HiveService.writeTrackerPlan(id, {
    'id': id,
    'trackerId': trackerId,
    'cadence': 'weekly',
    'title': title,
    'body': ?body,
    'createdAtEpochMs': _t * 1000,
    'updatedAtEpochMs': _t * 1000,
  });

  test('r7: the plans of the person\'s trackers are found by their title '
      'and text, only with every area on; a plan of an archived tracker, '
      'one whose deletion began and one of another account are not', () async {
    await tracker('t-1', 'Kitap sayfası');
    await tracker('t-2', 'Eski defter', archived: true);
    await plan('p-1', 't-1', 'Haftada iki roman', body: 'tren yolunda oku');
    await plan('p-2', 't-2', 'Arşivdeki planım');
    await plan('p-3', 't-1', 'Silinen planım');
    expect(await search('roman'), ['plan:p-1']);
    expect(await search('yolunda'), ['plan:p-1']);
    expect(await search('arşivdeki'), isEmpty);
    expect(
      await search('roman', mask: _all & ~SearchSensitive.relationships),
      isEmpty,
    );
    expect(await search('silinen'), ['plan:p-3']);
    await HiveService.writeTombstone(
      id: 'p-3',
      entityType: 'tracker_plan',
      deviceId: 'd',
    );
    expect(await search('silinen'), isEmpty);
    // Another account's plan under the same tracker id.
    ScopeService.setCurrentUserId('user-b');
    await tracker('t-1', 'Kitap sayfası');
    await plan('p-9', 't-1', 'Başkasının romanı');
    ScopeService.setCurrentUserId('user-a');
    expect(await search('başkasının'), isEmpty);
    final opened = await index().open('plan:p-1', owner: _a, enabledMask: _all);
    expect(opened?.parts.map((p) => p.value), contains('tren yolunda oku'));
  });
}

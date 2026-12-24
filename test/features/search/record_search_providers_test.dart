// L2-093 round 1: what the records tab chose and found belongs to one
// account; a switch empties both at once. A chosen area that is turned off
// no longer filters. The date chips count by the calendar. The route exists
// only behind kRecordSearch.
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/search/presentation/search_providers.dart';
import 'package:lifeos/features/search/records/record_search_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

late AppDatabase db;
late ProviderContainer container;

Future<void> put(
  String id,
  String owner,
  String kind,
  Map<String, Object?> payload,
) => db
    .into(db.records)
    .insert(
      RecordsCompanion.insert(
        id: id,
        ownerRef: Value(owner),
        sourceRef: 'new/$id',
        kind: kind,
        kindVersion: kind == 'memory' ? 1 : 2,
        occurredAt: 0,
        recordedAt: 1,
        localDay: '2026-12-16',
        utcOffsetMinutes: 180,
        source: 'test',
        payload: jsonEncode(payload),
      ),
    );

Future<List<String>> hits() async => [
  for (final h in await container.read(recordHitsProvider.future)) h.ref,
];

void main() {
  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    SharedPreferences.setMockInitialValues({
      for (final c in MemoryCategoryPreferences.categories)
        MemoryCategoryPreferences.key(c): true,
    });
    ScopeService.setCurrentUserId('a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await put('a-walk', 'acct:a', 'memory', {
      'text': 'Işıl ile sahil',
      'relatedIds': ['p-isil'],
    });
    await put('a-pulse', 'acct:a', 'measurement', {
      'metric': 'nabız sahil',
      'value': 70,
    });
    await put('b-walk', 'acct:b', 'memory', {'text': 'Işıl sahil'});
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
    );
    // Keep the screen's providers alive as the mounted tab does.
    container.listen(recordHitsProvider, (_, _) {});
    container.listen(recordFiltersProvider, (_, _) {});
  });

  tearDown(() async {
    container.dispose();
    await db.close();
    ScopeService.setCurrentUserId(null);
  });

  test('an account switch empties the chosen entity and the hits', () async {
    container.read(searchQueryProvider.notifier).setQuery('ışıl');
    container.read(recordFiltersProvider.notifier).setEntity('person:p-isil');
    expect(await hits(), ['a-walk']);

    ScopeService.setCurrentUserId('b');
    await Future<void>.delayed(Duration.zero);
    expect(container.read(recordFiltersProvider).entity, isNull);
    expect(container.read(searchOwnerProvider).owner, 'acct:b');
    expect(await hits(), ['b-walk']);
  });

  test('a chosen area turned off no longer filters', () async {
    container.read(searchQueryProvider.notifier).setQuery('sahil');
    container
        .read(recordFiltersProvider.notifier)
        .toggleArea(SearchSensitive.health);
    expect(await hits(), ['a-pulse']);

    await container
        .read(memoryCategoryPreferencesProvider.notifier)
        .setEnabled('health', false);
    // Health off: free text needs every area, so nothing of a-walk either;
    // what is left is not filtered by the hidden health chip any more.
    await put('a-plain', 'acct:a', 'event', {
      'courseId': 'c1',
      'title': 'sahil dersi',
    });
    expect(await hits(), ['a-plain']);
  });

  test('the date chips count by the calendar', () {
    final now = DateTime(2026, 3, 1, 0, 30);
    SearchFilters chips(SearchDatePreset p) => SearchFilters(
      preset: p,
      customStart: null,
      customEnd: null,
      includeArchived: false,
      categoryId: null,
    );
    expect(searchChipDays(chips(SearchDatePreset.all), now), (null, null));
    expect(searchChipDays(chips(SearchDatePreset.last7), now), (
      20260223,
      20260301,
    ));
    expect(searchChipDays(chips(SearchDatePreset.last30), now), (
      20260131,
      20260301,
    ));
    expect(searchChipDays(chips(SearchDatePreset.custom), now), (null, null));
    final custom = chips(SearchDatePreset.custom).copyWith(
      customStart: DateTime(2026, 1, 2),
      customEnd: DateTime(2026, 1, 9),
    );
    expect(searchChipDays(custom, now), (20260102, 20260109));
  });

  test('the record route exists only behind kRecordSearch', () {
    final router = File('lib/app/router.dart').readAsStringSync();
    final at = router.indexOf("'/search/record/:id'");
    expect(at, greaterThan(0));
    final before = router.substring(0, at);
    final gate = before.lastIndexOf('if (kRecordSearch)');
    expect(gate, greaterThan(0));
    // Nothing but the route's own opening between the gate and the path.
    expect(
      before.substring(gate).replaceAll(RegExp(r'\s'), ''),
      'if(kRecordSearch)GoRoute(path:',
    );
  });

  test('a search of the index needs an owner', () async {
    final index = SearchIndex(DatabaseSearchRecordSource(db));
    addTearDown(index.dispose);
    expect(
      () => index.find(
        const SearchQuery(text: 'x'),
        owner: '',
        enabledMask: SearchSensitive.all,
      ),
      throwsA(isA<SearchPlanException>()),
    );
  });

  test('an erasure under the same owner builds the hits again', () async {
    container.read(searchQueryProvider.notifier).setQuery('ışıl');
    container.read(recordFiltersProvider.notifier).setEntity('person:p-isil');
    expect(await hits(), ['a-walk']);
    final opened = container.listen(openedRecordProvider('a-walk'), (_, _) {});
    expect(
      (await container.read(openedRecordProvider('a-walk').future))?.ref,
      'a-walk',
    );

    await BackupLifecycle.wipe(() async {
      await db.customStatement('DELETE FROM records');
    });
    await Future<void>.delayed(Duration.zero);
    expect(container.read(recordFiltersProvider).entity, isNull);
    expect(await hits(), isEmpty);
    expect(await container.read(openedRecordProvider('a-walk').future), isNull);
    opened.close();
  });

  test('turning an area off empties the chosen entity', () async {
    container.read(recordFiltersProvider.notifier).setEntity('person:p-isil');
    await container.read(searchAreasOnProvider.future);
    await container
        .read(memoryCategoryPreferencesProvider.notifier)
        .setEnabled('relationships', false);
    await container.read(searchAreasOnProvider.future);
    await Future<void>.delayed(Duration.zero);
    expect(container.read(recordFiltersProvider).entity, isNull);
  });
}

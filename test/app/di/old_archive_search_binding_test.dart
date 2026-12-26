// L2-093 r7: the search finds the words of stores only earlier versions wrote
// (meals, vehicles, days, the day log, events and snapshots, a day's routine
// and training, objectives) through the REAL start and the app's own index:
// only the signed-in owner's; a bare value only for the scope that owns the
// device's bare values; never one whose erasure began; only while every
// sensitive area is on; ids, types and dates are no words; nothing is
// written. Invented values only.
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/old_records_search_binding.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/old_row_words.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_archive_stores.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/data/sources/old_archive_search_source.dart';
import 'package:lifeos/features/search/records/search_hit_place.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';

const _a = storyBindingOwnerA;
const _all = SearchSensitive.all;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late ProviderContainer container;

  setUp(() async {
    await h.setUp();
    SharedPreferences.setMockInitialValues({
      for (final area in ['health', 'finance', 'relationships'])
        MemoryCategoryPreferences.key(area): true,
    });
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(h.db)],
    );
    container.read(searchIndexProvider);
    await container.read(memoryCategoryPreferencesProvider.future);
    for (final store in OwnedArchiveStores.all) {
      await store.open();
    }
    await HealthRecordsStore.store.open();
  });

  tearDown(() async {
    container.dispose();
    await h.tearDown();
  });

  SearchIndex index() => container.read(searchIndexProvider);

  Future<List<String>> search(
    String text, {
    int mask = _all,
    String owner = _a,
  }) => index().search(
    SearchQuery(text: text),
    owner: owner,
    enabledMask: mask,
  );

  Box<Map> maps(String name) => Hive.box<Map>(name);
  Box<String> texts(String name) => Hive.box<String>(name);

  test('each store of an earlier version is found by its typed words, only '
      'by its owner', () async {
    await maps(OwnedArchiveStores.mealsBox).put('user-a::m-1', {
      'id': 'm-1',
      'date': '2025-03-04T12:30:00.000',
      'type': 'ogle',
      'name': 'Karnıyarık',
    });
    await maps(OwnedArchiveStores.vehiclesBox).put('user-a::v-1', {
      'name': 'Mavi Doblo',
      'expenses': [
        {'note': 'triger kayışı değişti', 'amount': 4200},
      ],
    });
    await maps(
      OwnedArchiveStores.legacyDailyBox,
    ).put('user-a::2025-03-05', {'journal': 'Göl kenarında yürüdüm'});
    await HiveService.addDailyLog({
      'id': 'l-1',
      'timestamp': '2025-03-06T09:00:00.000',
      'title': 'Balkon çiçekleri sulandı',
    });
    await texts(OwnedArchiveStores.eventsBox).put(
      'user-a::e-1',
      jsonEncode({'id': 'e-1', 'type': 'meeting', 'title': 'Veli toplantısı'}),
    );
    await texts(
      OwnedArchiveStores.snapshotsBox,
    ).put('user-a::s-1', 'Taşınma haftası notu');
    await maps(HealthRecordsStore.boxName).put('user-a::routine_2025_3_7', {
      'list': [
        {'id': 'x', 'title': 'Nefes egzersizi'},
      ],
    });
    await maps(HealthRecordsStore.boxName).put('user-a::fitness_2025_3_8', {
      'list': [
        {'id': 'y', 'name': 'Ters mekik'},
      ],
    });
    await PersonalMetaBox.write({
      'okrObjectives': [
        {'id': 'o-1', 'title': 'Portekizce konuşmak', 'status': 'active'},
      ],
    });
    await maps(
      OwnedArchiveStores.mealsBox,
    ).put('user-b::m-9', {'id': 'm-9', 'name': 'Başkasının çorbası'});
    index().drop();

    const found = {
      'karnıyarık': 'archive:meal:m-1',
      'doblo': 'archive:vehicle:v-1',
      'triger': 'archive:vehicle:v-1',
      'göl kenarında': 'archive:day:2025-03-05',
      'balkon': 'archive:dayLog:l-1',
      'veli': 'archive:event:e-1',
      'taşınma': 'archive:snapshot:s-1',
      'nefes': 'archive:routineDay:routine_2025_3_7',
      'mekik': 'archive:fitnessDay:fitness_2025_3_8',
      'portekizce': 'archive:okr:okrObjectives:o-1',
    };
    for (final MapEntry(key: words, value: ref) in found.entries) {
      expect(await search(words), [ref], reason: words);
      // No screen shows it: the opened record is its place.
      expect(searchHitPlace(ref, 20250304), isNull, reason: ref);
    }
    // Every part of the reader is proved here.
    expect({for (final ref in found.values) ref.split(':')[1]}, kArchiveParts);

    // Fields of the app are no words.
    for (final field in ['ogle', 'meeting', 'active']) {
      expect(await search(field), isEmpty, reason: field);
    }
    Future<int?> dayOf(String ref) async =>
        (await index().open(ref, owner: _a, enabledMask: _all))?.day;
    expect(await dayOf('archive:meal:m-1'), 20250304);
    expect(await dayOf('archive:day:2025-03-05'), 20250305);
    expect(await dayOf('archive:routineDay:routine_2025_3_7'), 20250307);

    // Free words: one area off, and none of them is found.
    for (final area in [
      SearchSensitive.health,
      SearchSensitive.finance,
      SearchSensitive.relationships,
    ]) {
      expect(await search('doblo', mask: _all & ~area), isEmpty);
    }

    // Another account.
    expect(await search('başkasının'), isEmpty);
    ScopeService.setCurrentUserId('user-b');
    index().drop();
    expect(await search('doblo'), isEmpty);
    expect(await search('doblo', owner: 'acct:user-b'), isEmpty);
    expect(await search('çorbası', owner: 'acct:user-b'), ['archive:meal:m-9']);

    // Without the binding line nothing of it is found.
    ScopeService.setCurrentUserId('user-a');
    unbindOldRecordSearch();
    index().drop();
    expect(await search('doblo'), isEmpty);
  });

  test('a bare value is found only by the scope that owns the device\'s bare '
      'values, and stays where it is', () async {
    final box = maps(OwnedArchiveStores.vehiclesBox);
    await box.put('v-old', {'name': 'Kırmızı Şahin'});
    index().drop();
    expect(await search('şahin'), isEmpty);
    await HiveService.writeAppMeta({HealthEntryStore.adoptedByKey: 'user-a'});
    index().drop();
    expect(await search('şahin'), ['archive:vehicle:v-old']);
    await HiveService.writeAppMeta({HealthEntryStore.adoptedByKey: 'user-b'});
    index().drop();
    expect(await search('şahin'), isEmpty);
    expect(box.keys, ['v-old']);
  });

  test('a value whose erasure began is not found', () async {
    await maps(
      OwnedArchiveStores.mealsBox,
    ).put('user-a::m-1', {'id': 'm-1', 'name': 'Karnıyarık'});
    index().drop();
    expect(await search('karnıyarık'), ['archive:meal:m-1']);
    await const CaptureEraseIntents().begin(
      'user-a',
      const CaptureEraseIntent(kind: 'meal', day: '2025-03-04', entryId: 'm-1'),
    );
    index().drop();
    expect(await search('karnıyarık'), isEmpty);
  });

  test('a typed title that is a number or a date is a word', () {
    expect(archiveWords({'title': '1984', 'pages': '328'}), ['1984']);
  });

  test('the words of a value: every text once, without ids, types, dates and '
      'numbers', () {
    expect(
      archiveWords({
        'id': 'x-1',
        'habitId': 'h-1',
        'type': 'loan',
        'createdAt': '2025-01-01T10:00:00',
        'when': '2025-01-01',
        'count': '12',
        'title': ' Ev kredisi ',
        'notes': ['Ev kredisi', 'şube müdürü aradı'],
        'kind': {'label': 'nested words stay'},
      }),
      ['Ev kredisi', 'şube müdürü aradı', 'nested words stay'],
    );
  });
}

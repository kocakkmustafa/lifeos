// L2-093 r7: the search finds the words a person typed outside the record
// tables (reminder texts, gratitude lines, the medicine stock, the people
// cards) through the REAL start (its binding line) and the app's own search
// index provider. Only the signed-in owner's values; a value an earlier
// version kept without an owner only for the scope that owns the device's
// bare values, never for a second account; the area decides; nothing is
// written or moved.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/old_records_search_binding.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';

const _a = storyBindingOwnerA;
const _all = SearchSensitive.all;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late ProviderContainer container;

  Map<String, Object> areas({bool health = true, bool relationships = true}) =>
      {
        MemoryCategoryPreferences.key('health'): health,
        MemoryCategoryPreferences.key('finance'): true,
        MemoryCategoryPreferences.key('relationships'): relationships,
      };

  setUp(() async {
    await h.setUp();
    SharedPreferences.setMockInitialValues(areas());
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

  Box<dynamic> main() => HiveService.mainBoxIfOpen!;
  Box<Map> stockBox() => Hive.box<Map>('health_inventory');

  /// The device's bare values belong to user-a (its claim).
  Future<void> bareOwner(String scope) =>
      HiveService.writeAppMeta({HealthEntryStore.adoptedByKey: scope});

  test('reminder texts of the personal meta are found, only the signed-in '
      'owner\'s, by their area', () async {
    await PersonalMetaBox.write({
      'reminders': [
        {
          'id': 'rm-1',
          'title': 'Ventolin iki puf',
          'category': 'medication',
          'hour': 9,
          'minute': 0,
        },
        {
          'id': 'rm-2',
          'title': 'Bitkileri sula',
          'category': 'custom',
          'hour': 18,
          'minute': 0,
        },
      ],
    }, scope: 'user-a');
    await PersonalMetaBox.write({
      'reminders': [
        {'id': 'rm-9', 'title': 'Başkasının ilacı', 'hour': 9, 'minute': 0},
      ],
    }, scope: 'user-b');
    expect(await search('ventolin'), ['reminder:rm-1']);
    expect(await search('bitkileri'), ['reminder:rm-2']);
    expect(await search('başkasının'), isEmpty);
    // A typed text needs every area.
    expect(
      await search('ventolin', mask: _all & ~SearchSensitive.finance),
      isEmpty,
    );
    // Without the binding line nothing of it is found.
    unbindOldRecordSearch();
    index().drop();
    expect(await search('ventolin'), isEmpty);
  });

  test('gratitude lines (key store and old preferences) are found by the '
      'scope that owns the device\'s bare values, never by another', () async {
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_device_id': 'fixture-device',
      'gratitude_2026-12-03_l1': 'annemin çorbası',
      'gratitude_2026-12-03_l2': 'sabah güneşi',
      'gratitude_aside1_2026-12-03_l1': 'kenara alınmış satır',
    });
    SharedPreferences.setMockInitialValues({
      ...areas(),
      'gratitude_2026-12-04_l1': 'eski tercihteki satır',
    });
    index().drop();
    expect(await search('çorbası'), isEmpty);
    await bareOwner('user-a');
    index().drop();
    expect(await search('çorbası'), ['gratitude:2026-12-03']);
    expect(await search('güneşi'), ['gratitude:2026-12-03']);
    expect(await search('tercihteki'), ['gratitude:2026-12-04']);
    expect(await search('kenara'), isEmpty);
    final opened = await index().open(
      'gratitude:2026-12-03',
      owner: _a,
      enabledMask: _all,
    );
    expect(opened?.day, 20261203);
    // Another account signed in: nothing of it.
    ScopeService.setCurrentUserId('user-b');
    index().drop();
    expect(await search('çorbası'), isEmpty);
    expect(
      await index().search(
        SearchQuery(text: 'çorbası'),
        owner: 'acct:user-b',
        enabledMask: _all,
      ),
      isEmpty,
    );
    ScopeService.setCurrentUserId('user-a');
    // Read only: the old line was not moved.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('gratitude_2026-12-04_l1'), isNotNull);
  });

  test('the medicine stock is found in the health area; a bare item of an '
      'earlier version only for the owner of the bare values', () async {
    await stockBox().put('user-a::Magnezyum', {
      'name': 'Magnezyum',
      'currentServings': 28,
    });
    await stockBox().put('user-b::Melatonin', {
      'name': 'Melatonin',
      'currentServings': 5,
    });
    await stockBox().put('Omega 3', {'name': 'Omega 3', 'currentServings': 2});
    expect(await search('magnezyum'), ['stock:Magnezyum']);
    expect(await search('28', mask: SearchSensitive.health), [
      'stock:Magnezyum',
    ]);
    expect(await search('28', mask: SearchSensitive.finance), isEmpty);
    expect(await search('melatonin'), isEmpty);
    expect(await search('omega'), isEmpty);
    await bareOwner('user-a');
    index().drop();
    expect(await search('omega'), ['stock:Omega 3']);
    await bareOwner('user-b');
    index().drop();
    expect(await search('omega'), isEmpty);
  });

  test('people cards are found by name and mention as relationships, only '
      'the signed-in owner\'s', () async {
    final card = {
      'id': 'pc-1',
      'name': 'Işıl',
      'isRole': false,
      'createdAt': '2026-12-02T10:00:00.000Z',
      'mentions': [
        {'date': '2026-12-02', 'snippet': 'Işıl ile kahve içtik'},
      ],
    };
    await main().put(PeopleCardKeys.keyOf('user-a'), [card]);
    await main().put(PeopleCardKeys.keyOf('user-b'), [
      {...card, 'id': 'pc-9', 'name': 'Başkası', 'mentions': const []},
    ]);
    expect(await search('ışıl'), ['people:pc-1']);
    expect(await search('kahve'), ['people:pc-1']);
    expect(await search('başkası'), isEmpty);
    expect(
      await search('kahve', mask: _all & ~SearchSensitive.relationships),
      isEmpty,
    );
    final opened = await index().open(
      'people:pc-1',
      owner: _a,
      enabledMask: _all,
    );
    expect(opened?.entities, contains('person:pc-1'));
  });

  test(
    'a reminder still kept in app_meta by an earlier version is found by '
    'the owner of the bare values only (read through the personal meta)',
    () async {
      const old = {
        'reminders': [
          {
            'id': 'rm-old',
            'title': 'Eski sürüm hatırlatması',
            'hour': 8,
            'minute': 0,
          },
        ],
      };
      // The meta is written whole: the claim goes with the old key.
      Future<void> meta([String? owner]) => HiveService.writeAppMeta({
        ...old,
        HealthEntryStore.adoptedByKey: ?owner,
      });
      await meta();
      index().drop();
      expect(await search('hatırlatması'), isEmpty);
      await meta('user-a');
      index().drop();
      expect(await search('hatırlatması'), ['reminder:rm-old']);
      await meta('user-b');
      index().drop();
      expect(await search('hatırlatması'), isEmpty);
    },
  );
}

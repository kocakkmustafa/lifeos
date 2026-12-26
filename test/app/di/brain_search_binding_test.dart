// L2-093 r7: the search finds the words a person typed that live only in the
// brain database (the day's mood note and gratitude line, the illnesses,
// allergies and medicines typed at setup, who they are and want to be, the
// goals they stated) through the REAL start (its binding line) and the app's
// own search index provider. Only the signed-in owner's cells; an unstamped
// cell of an earlier version only for the owner the claim names; a mood whose
// erasure began is not found; a word typed twice at setup is found once;
// nothing is written.
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/old_records_search_binding.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/search/records/search_hit_place.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'story_binding_harness.dart';

const _a = storyBindingOwnerA;
const _all = SearchSensitive.all;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  late ProviderContainer container;
  late BrainDatabase brain;
  late DriftBrainRepository raw;
  String? claimant;

  void areas({bool health = true, bool relationships = true}) =>
      SharedPreferences.setMockInitialValues({
        MemoryCategoryPreferences.key('health'): health,
        MemoryCategoryPreferences.key('finance'): true,
        MemoryCategoryPreferences.key('relationships'): relationships,
      });

  setUp(() async {
    await h.setUp();
    areas();
    claimant = null;
    brain = BrainDatabase(NativeDatabase.memory());
    raw = DriftBrainRepository(brain);
    BrainStore.bound = BrainStore(
      repository: raw,
      index: DriftSemanticIndex(brain),
      erase: brain.eraseAll,
      legacyClaimant: (_) => claimant,
    );
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(h.db)],
    );
    container.read(searchIndexProvider);
    await container.read(memoryCategoryPreferencesProvider.future);
  });

  tearDown(() async {
    container.dispose();
    BrainStore.bound = null;
    await brain.close();
    await h.tearDown();
  });

  SearchIndex index() => container.read(searchIndexProvider);

  Future<List<String>> search(String text, {int mask = _all}) => index().search(
    SearchQuery(text: text),
    owner: _a,
    enabledMask: mask,
  );

  final day = DateTime(2026, 12, 2);

  Cell cell(
    String id,
    CellFamily family,
    String kind,
    String label, {
    LifeDomain domain = LifeDomain.health,
    Map<String, Object?> data = const {},
    DateTime? recorded,
  }) => Cell(
    id: id,
    family: family,
    domain: domain,
    kind: kind,
    label: label,
    occurredAt: day,
    recordedAt: recorded ?? day,
    provenance: Provenance.userStated,
    data: data,
  );

  /// Written through the signed-in owner's own session (stamped).
  Future<void> put(Cell c) =>
      BrainStore.bound!.session.repository.upsertCell(c);

  Future<void> saveAll() async {
    await put(
      cell(
        'mood:2026-12-02',
        CellFamily.measurement,
        'mood',
        'Ruh hali',
        data: {
          'value': 4,
          'note': 'sahilde uzun yürüyüş',
          'gratitude': 'annemin çorbası',
        },
      ),
    );
    await put(cell('onb:disease:0', CellFamily.entity, 'disease', 'Astım'));
    await put(cell('idn:disease:0', CellFamily.entity, 'disease', 'astım'));
    await put(cell('onb:allergy:0', CellFamily.entity, 'allergy', 'Polen'));
    await put(
      cell('onb:medication:0', CellFamily.entity, 'medication', 'Ventolin'),
    );
    await put(
      cell(
        'onb:dream_self',
        CellFamily.concept,
        'dream_self',
        'sakin ve meraklı biri',
        domain: LifeDomain.life,
      ),
    );
    await put(
      cell(
        'onb:goal:0',
        CellFamily.goal,
        'stated_goal',
        'İspanyolca öğrenmek',
        domain: LifeDomain.life,
      ),
    );
  }

  test('the typed words of the brain are found, through the start\'s '
      'binding line', () async {
    await saveAll();
    expect(await search('yürüyüş'), ['brain:mood:2026-12-02']);
    expect(await search('çorbası'), ['brain:mood:2026-12-02']);
    expect(await search('ventolin'), ['brain:onb:medication:0']);
    expect(await search('polen'), ['brain:onb:allergy:0']);
    expect(await search('meraklı'), ['brain:onb:dream_self']);
    expect(await search('ispanyolca'), ['brain:onb:goal:0']);
    // Typed twice at setup (the first questions and the identity ones):
    // found once.
    expect(await search('astım'), hasLength(1));
    // Opened again for the owner: the hit leads to its words.
    final opened = await index().open(
      'brain:mood:2026-12-02',
      owner: _a,
      enabledMask: _all,
    );
    expect(opened?.parts.map((p) => p.value), contains('annemin çorbası'));
    // Without the binding line nothing of the brain is found.
    unbindOldRecordSearch();
    index().drop();
    expect(await search('yürüyüş'), isEmpty);
    expect(await search('ventolin'), isEmpty);
  });

  test('an event cell of an earlier version is found by every word it holds, '
      'without a screen to lead to', () async {
    await put(
      cell(
        'ev-1',
        CellFamily.event,
        'note',
        'Diş hekimi',
        data: {'note': 'dolgu yapıldı', 'source': 'manual'},
      ),
    );
    expect(await search('dolgu'), ['brainevent:ev-1']);
    expect(await search('hekimi'), ['brainevent:ev-1']);
    expect(await search('manual'), isEmpty);
    expect(await search('acct'), isEmpty);
    expect(
      await search('dolgu', mask: _all & ~SearchSensitive.health),
      isEmpty,
    );
    expect(searchHitPlace('brainevent:ev-1', 20261202), isNull);
  });

  test('the area decides: free words only with every area on, a mood by '
      'its own area', () async {
    await saveAll();
    final healthOff = _all & ~SearchSensitive.health;
    expect(await search('yürüyüş', mask: healthOff), isEmpty);
    expect(await search('ventolin', mask: healthOff), isEmpty);
    expect(await search('meraklı', mask: SearchSensitive.health), isEmpty);
  });

  test('another owner\'s cells are never found; an unstamped cell only by '
      'the owner the claim names', () async {
    ScopeService.setCurrentUserId('user-b');
    await put(
      cell(
        'mood:2026-12-02',
        CellFamily.measurement,
        'mood',
        'Ruh hali',
        data: {'value': 2, 'note': 'başkasının notu'},
      ),
    );
    await put(cell('onb:disease:0', CellFamily.entity, 'disease', 'Migren'));
    ScopeService.setCurrentUserId('user-a');
    // A cell of an earlier version: no owner stamp.
    await raw.upsertCell(
      cell('onb:allergy:7', CellFamily.entity, 'allergy', 'Fıstık'),
    );
    index().drop();
    expect(await search('başkasının'), isEmpty);
    expect(await search('migren'), isEmpty);
    expect(await search('fıstık'), isEmpty);
    claimant = _a;
    index().drop();
    expect(await search('fıstık'), ['brain:onb:allergy:7']);
    expect(await search('başkasının'), isEmpty);
    // While another account is signed in, nothing of A is read.
    ScopeService.setCurrentUserId('user-b');
    index().drop();
    expect(await search('fıstık'), isEmpty);
    ScopeService.setCurrentUserId('user-a');
  });

  test(
    'a mood whose erasure began is not found; rewritten after it, it is',
    () async {
      await saveAll();
      expect(await search('yürüyüş'), hasLength(1));
      await const CaptureEraseIntents().begin(
        'user-a',
        CaptureEraseIntent(
          kind: 'mood',
          day: '2026-12-02',
          cellRev: day.millisecondsSinceEpoch,
        ),
      );
      expect(await search('yürüyüş'), isEmpty);
      // The day's cell written again after the intent: it is a new value.
      await put(
        cell(
          'mood:2026-12-02',
          CellFamily.measurement,
          'mood',
          'Ruh hali',
          data: {'value': 3, 'note': 'yeniden yazılan yürüyüş'},
          recorded: day.add(const Duration(hours: 5)),
        ),
      );
      expect(await search('yürüyüş'), ['brain:mood:2026-12-02']);
    },
  );

  test('cells the app seeds, numbers and inferences are not found', () async {
    await put(
      cell(
        'idn:value:0',
        CellFamily.concept,
        'value',
        'dürüstlük',
        domain: LifeDomain.life,
      ),
    );
    await put(
      cell('cycle:profile', CellFamily.entity, 'menstrual_cycle', 'Döngü'),
    );
    await put(cell('inf:1', CellFamily.inference, 'pattern', 'uyku düşüyor'));
    expect(await search('dürüstlük'), isEmpty);
    expect(await search('döngü'), isEmpty);
    expect(await search('uyku'), isEmpty);
    expect(await brain.select(brain.cells).get(), hasLength(3));
  });
}

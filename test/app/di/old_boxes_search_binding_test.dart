// L2-093 r7: the search finds the words a person typed into the screens'
// per-owner boxes (health detail lists, lab rows, habits and their days, the
// lifestyle journal, life centre notes, study tasks, the money rows of the
// finance day box) through the REAL start (its binding line) and the app's
// own search index provider. Only the signed-in owner's values; a value an
// earlier version kept under a bare key only for the scope that owns the
// device's bare values, never for a second account; the area decides; a
// removed value or one whose erasure began is not found; a hit leads to the
// screen that shows it; nothing is written or moved.
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/old_records_search_binding.dart';
import 'package:lifeos/app/di/search_index_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/search/old_record_search.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/bloodwork_entry_store.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/sources/old_boxes_search_source.dart';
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
      MemoryCategoryPreferences.key('health'): true,
      MemoryCategoryPreferences.key('finance'): true,
      MemoryCategoryPreferences.key('relationships'): true,
    });
    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(h.db)],
    );
    container.read(searchIndexProvider);
    await container.read(memoryCategoryPreferencesProvider.future);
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

  Box<Map> health() => Hive.box<Map>(HealthRecordsStore.boxName);

  /// The device's bare values belong to [scope] (its claim).
  Future<void> bareOwner(String scope) =>
      HiveService.writeAppMeta({HealthEntryStore.adoptedByKey: scope});

  Map<String, Object?> workout(String id, String program, String note) => {
    'id': id,
    'date': '2026-12-03T18:30:00.000',
    'type': 1,
    'programName': program,
    'sessionName': 'Bacak günü',
    'durationMinutes': 55,
    'sets': [
      {'exerciseName': 'Bulgarian split squat', 'reps': 8, 'weight': 20},
    ],
    'notes': note,
    'injuryNotes': null,
  };

  test('the real start binds the box reader', () {
    expect(
      (OldRecordSearch.of(h.db)! as OldSourcesTogether).parts,
      contains(isA<OldBoxesSearchSource>()),
    );
  });

  test(
    'the health detail lists are found by their typed words, only the '
    'signed-in owner\'s, by the health area, and lead to their screens',
    () async {
      await health().put('user-a::workouts_list', {
        'list': [workout('w-1', 'Güç programı', 'diz biraz ağrıdı')],
      });
      await health().put('user-a::cardio_list', {
        'list': [
          {
            'id': 'c-1',
            'date': '2026-12-04T07:00:00.000',
            'activityName': 'Sahil koşusu',
            'durationMinutes': 30,
          },
        ],
      });
      await health().put('user-a::nutrition_list', {
        'list': [
          {
            'id': 'n-1',
            'date': '2026-12-04T13:00:00.000',
            'mealName': 'Mercimek',
          },
        ],
      });
      await health().put('user-a::bloodTests_list', {
        'list': [
          {
            'id': 'b-1',
            'date': '2026-12-01T09:00:00.000',
            'labName': 'Acıbadem lab',
            'markers': [
              {'name': 'Ferritin', 'value': 12, 'unit': 'ng/mL'},
            ],
            'notes': 'aç karnına',
          },
        ],
      });
      await health().put('user-a::medDocs_list', {
        'list': [
          {
            'id': 'd-1',
            'date': '2026-11-20T10:00:00.000',
            'title': 'Kardiyoloji raporu',
            'description': 'efor testi sonucu',
            'encryptedFilePath': '/x',
          },
        ],
      });
      await health().put('user-a::medications_list', {
        'list': [
          {
            'id': 'm-1',
            'name': 'Levotiron',
            'dosage': '50 mcg',
            'startDate': '2026-10-01T00:00:00.000',
            'notes': 'kahvaltıdan önce',
          },
        ],
      });
      await health().put('user-a::mood_list', {
        'list': [
          {
            'id': 'mo-1',
            'date': '2026-12-05T21:00:00.000',
            'mood': 1,
            'notes': 'toplantı sonrası yorgun',
          },
        ],
      });
      await health().put('user-b::workouts_list', {
        'list': [workout('w-9', 'Başkasının programı', 'gizli not')],
      });

      expect(await search('güç programı'), ['box:workouts:w-1']);
      expect(await search('split squat'), ['box:workouts:w-1']);
      expect(await search('diz'), ['box:workouts:w-1']);
      expect(await search('sahil'), ['box:cardio:c-1']);
      expect(await search('mercimek'), ['box:nutrition:n-1']);
      expect(await search('ferritin'), ['box:bloodTests:b-1']);
      expect(await search('kardiyoloji'), ['box:medDocs:d-1']);
      expect(await search('efor'), ['box:medDocs:d-1']);
      expect(await search('levotiron'), ['box:medications:m-1']);
      expect(await search('kahvaltıdan'), ['box:medications:m-1']);
      expect(await search('toplantı'), ['box:mood:mo-1']);
      expect(await search('başkasının'), isEmpty);
      expect(await search('gizli'), isEmpty);
      // The health area off: nothing of it.
      expect(
        await search('ferritin', mask: _all & ~SearchSensitive.health),
        isEmpty,
      );

      final opened = await index().open(
        'box:workouts:w-1',
        owner: _a,
        enabledMask: _all,
      );
      expect(opened?.day, 20261203);
      expect(searchHitPlace('box:workouts:w-1', 20261203), '/health/workout');
      expect(
        searchHitPlace('box:nutrition:n-1', 20261204),
        '/health/nutrition',
      );
      expect(
        searchHitPlace('box:bloodTests:b-1', 20261201),
        '/health/timeline',
      );
      expect(
        searchHitPlace('box:mood:mo-1', 20261205),
        '/health/stress-analytics',
      );

      // A record removed from its list is gone from the search.
      await health().put('user-a::cardio_list', {'list': <Object>[]});
      expect(await search('sahil'), isEmpty);

      // Another account signed in: nothing of user-a's.
      ScopeService.setCurrentUserId('user-b');
      index().drop();
      expect(await search('güç'), isEmpty);
      // Nor is user-b's list read as user-a's.
      expect(await search('başkasının'), isEmpty);
      expect(
        await index().search(
          const SearchQuery(text: 'başkasının'),
          owner: 'acct:user-b',
          enabledMask: _all,
        ),
        ['box:workouts:w-9'],
      );

      // Without the binding line nothing of it is found.
      ScopeService.setCurrentUserId('user-a');
      unbindOldRecordSearch();
      index().drop();
      expect(await search('güç programı'), isEmpty);
    },
  );

  test('the plans, weekly templates and day plans a person named are found by '
      'their typed words and lead to their screens', () async {
    Map<String, Object?> plan(String id, String name, String notes) => {
      'id': id,
      'name': name,
      'type': 'custom',
      'notes': notes,
      'createdAt': '2026-11-02T10:00:00.000',
    };
    await health().put('user-a::health_training_programs', {
      'list': [plan('tp-1', 'Bel fıtığı programı', 'ağırlık yok')],
    });
    await health().put('user-a::health_nutrition_plans', {
      'list': [plan('np-1', 'Ramazan düzeni', 'sahurda yulaf')],
    });
    await health().put('user-a::health_routines', {
      'list': [plan('hr-1', 'Uyku öncesi esneme', '')],
    });
    await Hive.box<Map>(OwnedRecordStores.routineTemplatesBox).putAll({
      'user-a::wt-1': {
        'id': 'wt-1',
        'name': 'Final haftası',
        'days': {
          '1': [
            {'trackerId': 'x', 'title': 'Tez yazımı', 'blockType': 'study'},
          ],
        },
      },
      'user-a::_activeTemplateId': {'id': 'wt-1'},
    });
    await Hive.box<Map>(OwnedRecordStores.educationPlansBox).put(
      'user-a::ep-1',
      {
        'id': 'ep-1',
        'date': '2026-11-05',
        'items': [
          {'id': 'i-1', 'title': 'Osmanlıca okuma', 'status': 'planned'},
        ],
      },
    );
    await Hive.box<Map>(OwnedRecordStores.educationTrackersBox).put(
      'user-a::tr-2',
      {
        'id': 'tr-2',
        'title': 'Gitar kursu',
        'metadata': {
          'provider': 'Mahalle konservatuvarı',
          'startDate': '2026-10-01T00:00:00.000',
        },
      },
    );
    index().drop();
    const found = {
      'fıtığı': ('box:trainingPlan:tp-1', '/health/training/manage'),
      'yulaf': ('box:eatingPlan:np-1', '/health/nutrition/manage'),
      'uyku öncesi': ('box:healthRoutine:hr-1', '/health/routines/manage'),
      'tez yazımı': ('box:eduTemplate:wt-1', '/education/routines'),
      'final haftası': ('box:eduTemplate:wt-1', '/education/routines'),
      'osmanlıca': ('box:eduPlan:ep-1', null),
      'gitar': ('box:eduTracker:tr-2', '/education'),
      'konservatuvarı': ('box:eduTracker:tr-2', '/education'),
    };
    for (final MapEntry(key: words, value: (ref, place)) in found.entries) {
      expect(await search(words), [ref], reason: words);
      expect(searchHitPlace(ref, 20261102), place, reason: ref);
      // Free words: not with an area off.
      expect(
        await search(words, mask: _all & ~SearchSensitive.finance),
        isEmpty,
        reason: words,
      );
    }
  });

  test('a bare health list of an earlier version is found only by the scope '
      'that owns the device\'s bare values', () async {
    await health().put('workouts_list', {
      'list': [workout('w-old', 'Eski sürüm programı', '')],
    });
    expect(await search('eski sürüm'), isEmpty);
    await bareOwner('user-a');
    index().drop();
    expect(await search('eski sürüm'), ['box:workouts:w-old']);
    await bareOwner('user-b');
    index().drop();
    expect(await search('eski sürüm'), isEmpty);
  });

  test('lab rows, habits with the notes of their days, the lifestyle '
      'journal, life centre notes and study tasks are found; a removed one '
      'and one whose erasure began are not', () async {
    final labs = Hive.box<Map>(BloodworkEntryStore.boxName);
    await labs.put('user-a::lab-1', {
      'id': 'lab-1',
      'markerId': 'ldl',
      'value': 131,
      'date': '2026-12-02T08:00:00.000',
      'note': 'kontrol tahlili',
    });
    await labs.put('user-a::lab-2', {
      'id': 'lab-2',
      'markerId': 'hdl',
      'value': 40,
      'date': '2026-12-02T08:00:00.000',
      'note': 'silinmekte olan',
    });
    await const CaptureEraseIntents().begin(
      'user-a',
      const CaptureEraseIntent(
        kind: 'lab',
        day: '2026-12-02',
        entryId: 'lab-2',
      ),
    );
    final habits = Hive.box<Map>(OwnedRecordStores.habitsBox);
    await habits.put('user-a::h-1', {
      'id': 'h-1',
      'name': 'Akşam esneme',
      'createdAt': '2026-11-01T10:00:00.000',
    });
    final logs = Hive.box<Map>(OwnedRecordStores.habitLogsBox);
    await logs.put('user-a::h-1_2026-12-06', {
      'habitId': 'h-1',
      'date': '2026-12-06T00:00:00.000',
      'count': 1,
      'notes': 'bel tutulmasına iyi geldi',
    });
    await logs.put('user-a::h-gone_2026-12-06', {
      'habitId': 'h-gone',
      'date': '2026-12-06T00:00:00.000',
      'notes': 'silinmiş alışkanlığın notu',
    });
    final lifestyle = Hive.box<Map>('lifeos_lifestyle');
    await lifestyle.put('user-a::act-1', {
      'id': 'act-1',
      'category': 'hobby',
      'title': 'Seramik atölyesi',
      'notes': 'ilk çanak',
      'createdAtEpochMs': DateTime(2026, 12, 7, 15).millisecondsSinceEpoch,
    });
    await lifestyle.put('user-a::lf_2026-12-08', {
      'date': '2026-12-08T00:00:00.000',
      'caffeineCups': 3,
      'notes': 'gece geç yattım',
    });
    await Hive.box<Map>(
      OwnedRecordStores.lifeCenterEntriesBox,
    ).put('user-a::lc-1', {
      'id': 'lc-1',
      'date': '2026-12-09T00:00:00.000',
      'text': 'babamla uzun yürüyüş',
      'category': 'aile',
      'createdAt': '2026-12-09T19:00:00.000',
    });
    await Hive.box<Map>(
      OwnedRecordStores.educationTasksBox,
    ).put('user-a::t-1', {
      'id': 't-1',
      'title': 'Lineer cebir ödevi',
      'description': 'özdeğer soruları',
      'createdAt': '2026-12-10T09:00:00.000',
    });
    await Hive.box<Map>(OwnedRecordStores.educationTrackersBox).put(
      'user-a::tr-1',
      {'id': 'tr-1', 'title': 'Almanca B1', 'type': 'language'},
    );

    expect(await search('kontrol'), ['box:bloodwork:lab-1']);
    expect(await search('silinmekte'), isEmpty);
    // A day's note carries its habit's name.
    expect(await search('esneme'), [
      'box:habit:h-1',
      'box:habitLog:h-1_2026-12-06',
    ]);
    expect(await search('tutulmasına'), ['box:habitLog:h-1_2026-12-06']);
    expect(await search('alışkanlığın'), isEmpty);
    expect(await search('seramik'), ['box:lifestyle:act-1']);
    expect(await search('geç yattım'), ['box:lifestyle:lf_2026-12-08']);
    expect(await search('yürüyüş'), ['box:lifecenter:lc-1']);
    expect(await search('özdeğer'), ['box:eduTask:t-1']);
    expect(await search('lineer'), ['box:eduTask:t-1']);
    // A typed study title is free words: with a sensitive area off it is
    // not found (only a course name is found so).
    for (final off in const [
      SearchSensitive.health,
      SearchSensitive.finance,
      SearchSensitive.relationships,
    ]) {
      expect(await search('lineer', mask: _all & ~off), isEmpty);
      expect(await search('esneme', mask: _all & ~off), isEmpty);
      expect(await search('seramik', mask: _all & ~off), isEmpty);
      expect(await search('yürüyüş', mask: _all & ~off), isEmpty);
    }
    // A tracker without a creation time has no day: it is left out, never
    // put on a made-up day.
    expect(await search('almanca'), isEmpty);

    final day = await index().open(
      'box:habitLog:h-1_2026-12-06',
      owner: _a,
      enabledMask: _all,
    );
    expect(day?.day, 20261206);
    expect(
      searchHitPlace('box:habitLog:h-1_2026-12-06', 20261206),
      '/life/habits',
    );
    expect(searchHitPlace('box:lifestyle:act-1', 20261207), '/life/lifestyle');
    expect(
      searchHitPlace('box:lifestyle:lf_2026-12-08', 20261208),
      '/life/lifestyle-journal',
    );
    expect(
      searchHitPlace('box:lifecenter:lc-1', 20261209),
      '/today/lifecenter',
    );
    expect(searchHitPlace('box:eduTask:t-1', 20261210), '/education');
    expect(
      searchHitPlace('box:bloodwork:lab-1', 20261202),
      '/health/bloodwork',
    );

    // The habit deleted (with its days, as the screen does): both gone.
    await habits.delete('user-a::h-1');
    expect(await search('esneme'), isEmpty);
    expect(await search('tutulmasına'), isEmpty);
  });

  test('money rows of the finance day box: the owner\'s are found, a copy of '
      'a movement once, an unclaimed, another owner\'s, a pending or '
      'cancelled one never', () async {
    Future<void> movement(String id, {DateTime? deletedAt}) => h.db
        .into(h.db.financeTransactions)
        .insert(
          FinanceTransactionsCompanion.insert(
            ownerRef: const Value(_a),
            id: id,
            date: '2026-12-01',
            type: 'expense',
            amount: 80,
            category: 'Kitap',
            note: const Value('sahaf'),
            createdAt: DateTime(2026, 12, 1, 9),
            updatedAt: DateTime(2026, 12, 1, 9),
            deletedAt: Value(deletedAt),
          ),
        );
    final days = Hive.box<Map>('finance_daily_entries');
    Map<String, Object?> row(
      String id,
      String note, {
      String? owner = _a,
      Map<String, Object?>? manual,
    }) => {
      'id': id,
      'date': '2026-12-01T00:00:00.000',
      'type': 'expense',
      'amount': 80,
      'category': 'Kitap',
      'note': note,
      'createdAt': '2026-12-01T09:00:00.000',
      '_financeOwnerV1': ?owner,
      '_manualFinanceV1': ?manual,
    };
    await movement('tx-1');
    await days.put('tx-1', row('tx-1', 'sahaf'));
    await movement('tx-del', deletedAt: DateTime(2026, 12, 2));
    await days.put('tx-del', row('tx-del', 'silinen hareketin kopyası'));
    await days.put('fd-1', row('fd-1', 'kırtasiye defter'));
    await days.put('fd-old', row('fd-old', 'sahipsiz eski satır', owner: null));
    await days.put(
      'fd-b',
      row('fd-b', 'başkasının harcaması', owner: 'acct:user-b'),
    );
    await days.put(
      'fd-pend',
      row('fd-pend', 'onaylanmamış harcama', manual: {'state': 'pending'}),
    );
    await days.put(
      'fd-canc',
      row('fd-canc', 'iptal edilen harcama', manual: {'state': 'cancelled'}),
    );

    expect(await search('sahaf'), ['money:tx-1']);
    expect(await search('kırtasiye'), ['moneyday:fd-1']);
    expect(await search('kopyası'), isEmpty);
    expect(await search('sahipsiz'), isEmpty);
    expect(await search('başkasının'), isEmpty);
    expect(await search('onaylanmamış'), isEmpty);
    expect(await search('iptal'), isEmpty);
    // No screen lists such a row: the opened record is its place.
    expect(searchHitPlace('moneyday:fd-1', 20261201), isNull);
    // The finance area off: the row is not found by its amount.
    expect(await search('80', mask: _all & ~SearchSensitive.finance), isEmpty);
    // A changed word of a row is found at the next search.
    await days.put('fd-1', row('fd-1', 'kırtasiye kalem'));
    expect(await search('kalem'), ['moneyday:fd-1']);
    expect(await h.db.select(h.db.records).get(), isEmpty);
  });

  test('the medicines the person keeps, a day\'s medicine schedule and '
      'quarterly plans are found and lead to their screens', () async {
    await health().put('user-a::health_meds_management', {
      'list': [
        {
          'id': 'mm-1',
          'name': 'Lustral',
          'dose': '50 mg',
          'goal': 'kaygı',
          'notes': 'akşam',
          'createdAt': '2026-11-02T10:00:00.000',
        },
      ],
    });
    await health().put('user-a::meds_2026_12_9', {
      'list': [
        {
          'id': 'md-1',
          'name': 'Coraspin',
          'dosage': '100 mg',
          'scheduledTime': '2026-12-09T08:00:00.000',
          'isTaken': true,
        },
      ],
    });
    await health().put('user-b::health_meds_management', {
      'list': [
        {
          'id': 'mm-9',
          'name': 'Başkasının ilacı',
          'createdAt': '2026-11-02T10:00:00.000',
        },
      ],
    });
    await Hive.box<Map>(
      OwnedRecordStores.quarterlyPlansBox,
    ).put('user-a::q-1', {
      'id': 'q-1',
      'title': 'Kış çeyreği',
      'startDate': '2026-12-01T00:00:00.000',
      'endDate': '2027-02-28T00:00:00.000',
      'vision': 'daha sakin bir tempo',
      'goals': [
        {'id': 'g-1', 'title': 'Almanca B1', 'description': 'haftada üç ders'},
      ],
    });

    expect(await search('lustral'), ['box:medsPlan:mm-1']);
    expect(await search('kaygı'), ['box:medsPlan:mm-1']);
    expect(await search('coraspin'), ['box:medsDay:meds_2026_12_9:md-1']);
    expect(await search('başkasının'), isEmpty);
    expect(await search('almanca'), ['box:quarterlyPlan:q-1']);
    expect(await search('sakin'), ['box:quarterlyPlan:q-1']);
    expect(
      await search('lustral', mask: _all & ~SearchSensitive.health),
      isEmpty,
    );
    expect(
      await search('almanca', mask: _all & ~SearchSensitive.health),
      isEmpty,
    );
    final opened = await index().open(
      'box:medsDay:meds_2026_12_9:md-1',
      owner: _a,
      enabledMask: _all,
    );
    expect(opened?.day, 20261209);
    expect(
      searchHitPlace('box:medsPlan:mm-1', 20261102),
      '/health/meds/manage',
    );
    expect(
      searchHitPlace('box:medsDay:meds_2026_12_9:md-1', 20261209),
      '/health/medications',
    );
    expect(
      searchHitPlace('box:quarterlyPlan:q-1', 20261201),
      '/life/quarterly-plan',
    );
  });
}

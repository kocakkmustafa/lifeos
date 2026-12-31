// L2-018: health records keep their owner.
import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_boxes.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/data/models/med_management_model.dart';
import 'package:lifeos/features/health/data/models/nutrition_plan_model.dart';
import 'package:lifeos/features/health/data/models/routine_model.dart';
import 'package:lifeos/features/health/data/models/training_program_model.dart';
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';

import '../../helpers/health_value_gate_fake.dart';

const _box = 'health_v2_cache';
const _meds = 'health_meds_management';
final _day = DateTime(2026, 11, 8);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final key = List<int>.generate(32, (i) => (i * 7 + 5) % 256);
  late Directory dir;
  late ProviderContainer c;

  Future<void> boot() =>
      HiveService.initForTesting(dir.path, cipher: HiveAesCipher(key));

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_l2_018_h_');
    EncryptedBoxOpener.debugCipherProvider = () async => HiveAesCipher(key);
    ScopeService.setCurrentUserId(null);
    await boot();
    c = ProviderContainer();
  });

  tearDown(() async {
    c.dispose();
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  Box<Map> box() => Hive.box<Map>(_box);

  /// What the app does on an account change (`LifeOSApp`).
  Future<void> use(String? user) async {
    ScopeService.setCurrentUserId(user);
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
  }

  Future<void> restart(String? user) async {
    await boot();
    await use(user);
  }

  MedManagementModel med(String id, {String dose = '1'}) => MedManagementModel(
    id: id,
    name: 'med-$id',
    type: 'med',
    dose: dose,
    createdAt: _day,
    updatedAt: _day,
  );

  Map<String, dynamic> list(List<MedManagementModel> items) => {
    'list': [for (final m in items) m.toJson()],
  };

  /// One record of every kind, written the way the app writes it.
  Future<void> saveAll(String id) async {
    await c.read(medsManagementProvider.notifier).add(med(id));
    await c
        .read(routineManagementProvider.notifier)
        .add(
          RoutineModel(
            id: id,
            name: 'routine-$id',
            type: 'daily',
            createdAt: _day,
            updatedAt: _day,
          ),
        );
    await c
        .read(nutritionManagementProvider.notifier)
        .add(
          NutritionPlanModel(
            id: id,
            name: 'plan-$id',
            type: 'daily',
            createdAt: _day,
            updatedAt: _day,
          ),
        );
    await c
        .read(trainingManagementProvider.notifier)
        .add(
          TrainingProgramModel(
            id: id,
            name: 'program-$id',
            type: 'strength',
            createdAt: _day,
            updatedAt: _day,
          ),
        );
    await c
        .read(pss10RepoProvider)
        .save(
          PSS10Result(
            id: id,
            date: _day,
            responses: List.filled(10, 2),
            totalScore: 20,
          ),
        );
    c.invalidate(pss10ResultsProvider);
    final repo = c.read(healthRepoV2Provider);
    await repo.saveMedication(
      MedicationRecord(id: id, name: 'r-$id', dosage: '1', startDate: _day),
    );
    await repo.saveRoutineCompletion(
      RoutineCompletionRecord(
        date: _day,
        dailyItems: [
          RoutineItem(
            id: id,
            name: 'day-$id',
            frequency: RoutineFrequency.daily,
          ),
        ],
      ),
    );
    await repo.saveBiometric(
      BiometricReading(
        id: id,
        timestamp: _day,
        metricKey: 'weight',
        value: 70,
        unit: 'kg',
      ),
    );
  }

  /// The ids shown, per kind.
  Future<Map<String, List<String>>> seen() async {
    final repo = c.read(healthRepoV2Provider);
    return {
      'meds': [for (final e in c.read(medsManagementProvider).items) e.id],
      'routines': [
        for (final e in c.read(routineManagementProvider).routines) e.id,
      ],
      'plans': [
        for (final e in c.read(nutritionManagementProvider).plans) e.id,
      ],
      'programs': [
        for (final e in c.read(trainingManagementProvider).programs) e.id,
      ],
      'stress': [
        for (final e in await c.read(pss10ResultsProvider.future)) e.id,
      ],
      'medications': [for (final e in await repo.getMedications()) e.id],
      'day': [
        ...?(await repo.getRoutineCompletion(
          _day,
        ))?.dailyItems.map((e) => e.id),
      ],
      'readings': [
        for (final e in await repo.getBiometrics('weight', _day, _day)) e.id,
      ],
    };
  }

  Matcher only(List<String> ids) => equals({
    for (final k in [
      'meds',
      'routines',
      'plans',
      'programs',
      'stress',
      'medications',
      'day',
      'readings',
    ])
      k: ids,
  });

  List<String> meds() => [
    for (final e in c.read(medsManagementProvider).items) e.id,
  ];

  test('L2-173: without the consent no kind of health record is kept; what '
      'is there can still be deleted', () async {
    await saveAll('a');
    final before = await seen();
    final asked = bindFakeHealthGate();
    final repo = c.read(healthRepoV2Provider);
    final refused = throwsA(isA<HealthValueNotAllowed>());
    for (final save in <Future<void> Function()>[
      () => c.read(medsManagementProvider.notifier).add(med('b')),
      () => c
          .read(routineManagementProvider.notifier)
          .add(
            RoutineModel(
              id: 'b',
              name: 'b',
              type: 'daily',
              createdAt: _day,
              updatedAt: _day,
            ),
          ),
      () => c
          .read(nutritionManagementProvider.notifier)
          .add(
            NutritionPlanModel(
              id: 'b',
              name: 'b',
              type: 'daily',
              createdAt: _day,
              updatedAt: _day,
            ),
          ),
      () => c
          .read(trainingManagementProvider.notifier)
          .add(
            TrainingProgramModel(
              id: 'b',
              name: 'b',
              type: 'strength',
              createdAt: _day,
              updatedAt: _day,
            ),
          ),
      () => c
          .read(pss10RepoProvider)
          .save(
            PSS10Result(
              id: 'b',
              date: _day,
              responses: List.filled(10, 2),
              totalScore: 20,
            ),
          ),
      () => repo.saveMedication(
        MedicationRecord(id: 'b', name: 'b', dosage: '1', startDate: _day),
      ),
      () => repo.saveBiometric(
        BiometricReading(
          id: 'b',
          timestamp: _day,
          metricKey: 'weight',
          value: 71,
          unit: 'kg',
        ),
      ),
    ]) {
      await expectLater(save(), refused);
    }
    expect(asked.asked, hasLength(7));
    c.invalidate(pss10ResultsProvider);
    expect(await seen(), before, reason: 'neither kept nor shown as saved');
    await c.read(medsManagementProvider.notifier).delete('a');
    expect((await seen())['meds'], isEmpty);
    expect(asked.asked, hasLength(7));
  });

  test('each account and the guest see their own records', () async {
    await use('acct-a');
    await saveAll('a');
    expect(await seen(), only(['a']));
    await use(null);
    expect(await seen(), only([]));
    await saveAll('g');
    await use('acct-b');
    expect(await seen(), only([]));
    await saveAll('b');
    expect(await seen(), only(['b']));
    await use('acct-a');
    expect(await seen(), only(['a']));
    await use(null);
    expect(await seen(), only(['g']));
    await restart('acct-b');
    expect(await seen(), only(['b']));
  });

  test('every store with an owner is on the shared list', () {
    expect(OwnedBoxes.all.map((b) => b.name).toSet(), OwnedBoxes.names);
    expect(
      OwnedBoxes.all.map((b) => b.claimUnit).toSet(),
      hasLength(OwnedBoxes.names.length),
    );
    expect(HiveService.allAccountScopedBoxNames, containsAll(OwnedBoxes.names));
  });

  test('in-memory values start empty for each account', () async {
    await use('acct-a');
    c.read(dailyStressValuesProvider.notifier).state = [4];
    c.read(breathworkSessionsWeekProvider.notifier).state = 3;
    await use('acct-b');
    expect(c.read(dailyStressValuesProvider), isEmpty);
    expect(c.read(breathworkSessionsWeekProvider), 0);
  });

  test('a list opened before the change is stored for its owner', () async {
    await use('acct-a');
    final open = c.read(medsManagementRepoProvider);
    ScopeService.setCurrentUserId('acct-b');
    await open.saveAll([med('a')]);
    await use('acct-b');
    expect(meds(), isEmpty);
    await use('acct-a');
    expect(meds(), ['a']);
  });

  group('records with a bare key', () {
    /// The box with keys that name no owner.
    Future<void> bare() async {
      await box().putAll({
        _meds: list([med('bare')]),
        'meds_2026_11_8': {
          'list': [
            {
              'id': 'bare',
              'name': 'bare',
              'dosage': '1',
              'scheduledTime': _day.toIso8601String(),
            },
          ],
        },
      });
    }

    test('without a known owner stay with the guest, then move once', () async {
      await bare();
      await use(null);
      expect(meds(), ['bare']);
      await restart(null);
      c.invalidate(medsManagementRepoProvider);
      expect(meds(), ['bare']);
      await use('acct-a');
      expect(meds(), ['bare']);
      expect(await c.read(medicationProvider(_day).future), hasLength(1));
      expect(box().keys, everyElement(startsWith('acct-a::')));
      expect(box().length, 2);
      await restart('acct-a');
      expect(meds(), ['bare']);
      await use('acct-b');
      expect(meds(), isEmpty);
      expect(await c.read(medicationProvider(_day).future), isEmpty);
      await use(null);
      expect(meds(), isEmpty);
    });

    test('go to the known owner, whoever is signed in', () async {
      await use('acct-a');
      await bare();
      ScopeService.setCurrentUserId('acct-b');
      expect(meds(), isEmpty, reason: 'before the move');
      await restart('acct-b');
      expect(meds(), isEmpty);
      expect(box().keys, everyElement(startsWith('acct-a::')));
      await use('acct-a');
      expect(meds(), ['bare']);
    });

    test('a change by the owner replaces the bare record', () async {
      await bare();
      await use(null);
      await c.read(medsManagementProvider.notifier).delete('bare');
      expect(box().containsKey(_meds), isFalse);
      await use('acct-a');
      expect(meds(), isEmpty);
    });

    test('an open list includes them after the move', () async {
      await bare();
      ScopeService.setCurrentUserId('acct-a'); // the move has not run yet
      expect(meds(), isEmpty);
      await c.read(medsManagementProvider.notifier).add(med('new'));
      await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
      expect(meds(), unorderedEquals(['new', 'bare']));
      expect(box().containsKey(_meds), isFalse);
      await c.read(medsManagementProvider.notifier).add(med('next'));
      await restart('acct-a');
      c.invalidate(medsManagementRepoProvider);
      expect(meds(), unorderedEquals(['new', 'bare', 'next']));
    });

    test('of two versions the newer is shown, the other kept once', () async {
      await use('acct-a');
      await c.read(medsManagementProvider.notifier).add(med('two', dose: '2'));
      await box().put(_meds, list([med('two'), med('bare')]));
      await restart('acct-a');
      expect(meds(), ['two', 'bare']);
      expect(c.read(medsManagementProvider).items.first.dose, '2');
      expect(
        box().keys,
        unorderedEquals(['acct-a::$_meds', 'acct-a::$_meds::aside']),
      );
      expect(box().get('acct-a::$_meds::aside')!['list'], hasLength(2));

      await c.read(medsManagementProvider.notifier).delete('two');
      await restart('acct-a');
      c.invalidate(medsManagementRepoProvider);
      expect(meds(), ['bare']);
      await use('acct-b');
      expect(meds(), isEmpty);
      await HiveService.clearScopeData('acct-a');
      expect(box().keys, isEmpty);
    });

    test('an interrupted move resumes and keeps each record once', () async {
      await use('acct-a');
      await bare();
      await box().put('acct-a::$_meds', box().get(_meds)!); // copied only
      await restart('acct-b');
      await use('acct-a');
      expect(meds(), ['bare']);
      expect(box().length, 2);
      expect(box().keys, everyElement(startsWith('acct-a::')));
    });
  });

  test('guest records follow the first account once', () async {
    await use(null);
    await saveAll('g');
    await use('acct-a');
    expect(await seen(), only(['g']));
    await use(null);
    expect(await seen(), only([]));
    await saveAll('later');
    await restart('acct-a');
    expect(await seen(), only(['g']));
    await use(null);
    expect(await seen(), only(['later']));
  });

  test('a write during the guest move replaces its source', () async {
    await use('acct-a');
    await use(null);
    await c.read(medsManagementProvider.notifier).add(med('g'));
    await box().put('acct-a::$_meds', box().get('guest::$_meds')!); // copied
    final meta = HiveService.readAppMeta()!;
    await HiveService.writeAppMeta({
      ...meta,
      'guestDataClaim': {
        ...meta['guestDataClaim'] as Map,
        'healthRecords': 'moving',
      },
    });
    ScopeService.setCurrentUserId('acct-a');
    await c.read(medsManagementProvider.notifier).add(med('new'));
    expect(box().keys, ['acct-a::$_meds']);
    await use('acct-a');
    expect(meds(), ['g', 'new']);
    await use(null);
    expect(meds(), isEmpty);
  });

  test('equal records of guest and account stay apart', () async {
    await use('acct-a');
    await c.read(medsManagementRepoProvider).saveAll([med('same')]);
    await use(null);
    await c.read(medsManagementRepoProvider).saveAll([med('same')]);
    await use('acct-a');
    await c.read(medsManagementProvider.notifier).delete('same');
    await use(null);
    expect(meds(), ['same']);
  });

  group('account deletion', () {
    test('takes only the records of that account', () async {
      for (final (user, id) in [
        ('acct-a', 'a'),
        ('acct-b', 'b'),
        (null, 'g'),
      ]) {
        await use(user);
        await saveAll(id);
      }
      expect(await HiveService.clearScopeData('acct-b'), greaterThan(0));
      expect(box().length, 16);
      expect(box().keys.where((k) => '$k'.startsWith('acct-b::')), isEmpty);
      await use('acct-a');
      expect(await seen(), only(['a']));
      await use(null);
      expect(await seen(), only(['g']));
    });

    test('takes both copies of a move that was cut', () async {
      await use('acct-a');
      await box().putAll({
        _meds: list([med('bare')]),
        'acct-a::$_meds': list([med('bare')]),
      });
      await HiveService.clearScopeData('acct-a');
      expect(box().keys, isEmpty);
    });

    test('bare records go only with their owner', () async {
      await use('acct-a');
      await box().put(_meds, list([med('bare')]));
      await HiveService.clearScopeData('acct-b');
      expect(box().keys, [_meds]);
      await HiveService.clearScopeData('acct-a');
      expect(box().keys, isEmpty);
      expect(File('${dir.path}/$_box.hive').lengthSync(), 0);
    });
  });

  group('export', () {
    Future<(String, Map<String, dynamic>)> exported() async {
      final zip = ZipDecoder().decodeBytes(
        await FullExportService(
          databases: const {},
          appVersion: '9.9.9',
        ).buildZip(),
      );
      String text(String name) {
        final f = zip.findFile(name);
        return f == null ? '' : utf8.decode(f.content as List<int>);
      }

      return (
        text('boxes/$_box.json'),
        jsonDecode(text('manifest.json')) as Map<String, dynamic>,
      );
    }

    test('holds the records of the current account', () async {
      const users = [('acct-a', 'a'), ('acct-b', 'b'), (null, 'g')];
      for (final (user, id) in users) {
        await use(user);
        await saveAll('own-$id');
      }
      const kinds = ['med', 'routine', 'plan', 'program', 'r', 'day'];
      for (final (user, id) in users) {
        await use(user);
        final (json, manifest) = await exported();
        for (final (_, other) in users) {
          for (final kind in kinds) {
            expect(
              json.contains('"$kind-own-$other"'),
              id == other,
              reason: '$kind of $other for $id',
            );
          }
        }
        expect(json, contains('"responses"'));
        final entry =
            (manifest['files'] as List).firstWhere(
                  (f) => (f as Map)['path'] == 'boxes/$_box.json',
                )
                as Map;
        expect(entry['rows'], 8);
        expect(entry['scope_excluded_rows'], 16);
        expect(
          (manifest['out_of_scope'] as List).map((e) => (e as Map)['name']),
          isNot(contains(_box)),
        );
      }
    });

    test('holds bare records only for the guest or the owner', () async {
      await box().put(_meds, list([med('bare')]));
      await use(null);
      expect((await exported()).$1, contains('med-bare'));
      ScopeService.setCurrentUserId('acct-b');
      expect((await exported()).$1, isNot(contains('med-bare')));
      await use('acct-a');
      expect((await exported()).$1, contains('med-bare'));
      await use(null);
      expect((await exported()).$1, isNot(contains('med-bare')));
    });
  });
}

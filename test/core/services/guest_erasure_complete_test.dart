// L2-225 — what an erase (a guest's, an account's) leaves on the phone, over the real stores:
// every table, every box, the settings, the secure storage, the brain, the
// app's own backups. A store added later is found by the inventory below.
// Invented data only.
import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart'
    show DriftSqlType, Value, Variable, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// Only a fake of the phone's own storage, one test.
// ignore: depend_on_referenced_packages
import 'package:flutter_secure_storage_platform_interface/flutter_secure_storage_platform_interface.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/app/di/legacy_copy_runtime.dart';
import 'package:lifeos/app/di/legacy_hold_erasure_binding.dart';
import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/app/di/write_gate_runtime.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/finance_rollback_point.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/privacy/pending_withdrawal.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/core/services/mentor_persona_service.dart';
import 'package:lifeos/core/services/owner_traces.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/health_entry_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/journal_store.dart';
import 'package:lifeos/core/storage/one_per_person_boxes.dart';
import 'package:lifeos/core/storage/own_marks.dart';
import 'package:lifeos/core/storage/owned_boxes.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/storage/today_focus_box.dart';
import 'package:lifeos/core/storage/resync_backup_store.dart';
import 'package:lifeos/core/storage/user_profile_store.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/onboarding_repository.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_store.dart';
import 'package:lifeos/domain/capture/surface_key.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_id_scope.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/finance/data/finance_bridge_journal.dart';
import 'package:lifeos/features/finance/data/finance_prefs_store.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/today/domain/models/daily_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/account_deletion_safety_fakes.dart';
import '../../helpers/consent_fixtures.dart';
import '../../helpers/provider_credential_test_fakes.dart';

const _mark = 'zqx-invented';
const _line = 'gratitude_2026-01-01_l1';
const _oldLine = 'gratitude_2026-01-02_l1';

const _financeBoxes = {
  FinanceRepository.entriesBoxName,
  FinanceRepository.assetsBoxName,
  FinanceRepository.snapshotsBoxName,
  'finance_rules',
  FinanceBridgeJournal.boxName,
};

const _entryPerPerson = OnePerPersonBoxes.names;

/// Boxes no guest record stands in, each with the reason it is left alone.
const _notErased = {
  'app_health_logs': 'error codes of the app, no content',
  'app_meta': 'marks of the phone; the setup marks are checked',
  'secure_settings': 'settings of the phone; the personal keys are checked',
  'onboarding_flags': 'marks of the setup',
  'box_cipher_registry': 'which boxes are encrypted',
  'hive_encryption_migration': 'a mark of the storage',
};

DailySummary _summary() => DailySummary(
  health: const DailyHealthData(
    fitnessProgramName: '',
    fitnessProgress: 0,
    isFitnessCompleted: false,
    caloriesConsumed: TrackedValue(),
    caloriesGoal: 0,
    waterIntakeMl: TrackedValue(),
    nextMeal: '',
    dietProgress: 0,
    sleepDuration: TrackedValue(),
    sleepEfficiency: TrackedValue(),
    sleepTargetMet: false,
    stress: ComputedStress(score: 0, label: '', breakdown: []),
    meds: [],
  ),
  education: const DailyEducationData(
    focusedMinutes: 1,
    goalMinutes: 60,
    activeTasks: [],
    completedTasks: [],
  ),
  finance: const DailyFinanceData(
    todayNetChange: 0,
    todayIncome: 0,
    todayExpense: 0,
    todaySavings: 0,
    intradayTrend: [],
  ),
  life: const DailyLifeData(alignmentScore: 0, aiComment: ''),
  date: DateTime(2026, 1, 2),
);

/// The app's own list of programs, the same on every phone.
const _catalogue = {'programs', 'program_days'};

class _Reminders extends Fake implements RoutineNotificationService {
  final planned = <String>[_mark];
  bool failing = false;
  void Function()? onCancel;

  @override
  Future<void> cancelAll() async {
    onCancel?.call();
    if (failing) throw StateError('synthetic');
    planned.clear();
  }
}

class _Server implements ConsentDecisions {
  final told = <Map<String, Object>>[];
  @override
  Future<void> record(
    List<Map<String, Object>> decisions, {
    required String account,
  }) async => told.addAll(decisions);
}

class _Resource implements PrivateDataResource {
  int invalidated = 0;
  @override
  Future<void> closeForErasure() async {}
  @override
  Future<void> reopenAfterErasure() async {}
  @override
  void invalidatePrivateState() => invalidated++;
}

/// Reads as the phone does and refuses to write.
class _OneLine extends FlutterSecureStorage {
  const _OneLine({required this.failWrite});
  final bool failWrite;
  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (failWrite) throw PlatformException(code: 'synthetic');
  }
}

/// The phone's secure storage with one entry that does not open.
class _Unreadable extends FlutterSecureStoragePlatform {
  _Unreadable(this._real, this._key);
  final FlutterSecureStoragePlatform _real;
  final String _key;
  @override
  Future<String?> read({
    required String key,
    required Map<String, String> options,
  }) async => key == _key
      ? throw PlatformException(code: 'synthetic')
      : _real.read(key: key, options: options);
  @override
  Future<void> write({
    required String key,
    required String value,
    required Map<String, String> options,
  }) => _real.write(key: key, value: value, options: options);
  @override
  Future<void> delete({
    required String key,
    required Map<String, String> options,
  }) => _real.delete(key: key, options: options);
  @override
  Future<bool> containsKey({
    required String key,
    required Map<String, String> options,
  }) => _real.containsKey(key: key, options: options);
  @override
  Future<Map<String, String>> readAll({required Map<String, String> options}) =>
      _real.readAll(options: options);
  @override
  Future<void> deleteAll({required Map<String, String> options}) =>
      _real.deleteAll(options: options);
}

class _AfterRead implements LegacyCopySource {
  _AfterRead(this._s, this._then);
  final LegacyCopySource _s;
  Future<void> Function()? _then;
  @override
  String get store => _s.store;
  @override
  String get name => _s.name;
  @override
  Future<LegacyCopyPage> read({String? after, required int limit}) async {
    final page = await _s.read(after: after, limit: limit);
    final then = _then;
    _then = null;
    if (then != null) await then();
    return page;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const widgetChannel = MethodChannel('home_widget');
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 11 + 3) % 256));
  late Directory dir;

  setUpAll(() {
    // Every test opens the brain of its own folder anew.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    void register<T>(TypeAdapter<T> adapter) {
      if (!Hive.isAdapterRegistered(adapter.typeId)) {
        Hive.registerAdapter<T>(adapter);
      }
    }

    register(DailySummaryAdapter());
    register(DailyHealthDataAdapter());
    register(DailyEducationDataAdapter());
    register(DailyFinanceDataAdapter());
    register(DailyLifeDataAdapter());
    register(TrackedValueAdapter());
    register(ComputedStressAdapter());
  });

  late ProviderContainer container;
  late CredentialFixture keys;
  late _Reminders reminders;
  late Map<String, Object?> widget;
  late _Resource resource;
  late SafetyTraceAuth auth;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('guest_erasure_');
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting(dir.path, cipher: cipher);
    widget = {'summary': _mark, 'date': _mark, 'owner': _mark};
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(widgetChannel, (call) async {
          if (call.method == 'saveWidgetData') {
            final args = call.arguments as Map;
            widget[args['id'] as String] = args['data'];
          }
          return true;
        });
    keys = CredentialFixture.onlineAccepted();
    reminders = _Reminders();
    auth = SafetyTraceAuth([], userId: null);
    resource = _Resource();
    PrivateDataResources.register(resource);
    Future<BrainOpenResult> brain() async => BrainOpenResult(
      BrainDatabase(NativeDatabase(File('${dir.path}/brain.sqlite'))),
      BrainStorageMode.inMemoryFallback, // plain test file
    );
    container = ProviderContainer(
      overrides: [
        ...persistentBrainOverrides((await brain()).db, reopen: brain),
        authServiceProvider.overrideWithValue(auth),
        providerCredentialServiceProvider.overrideWithValue(keys.service),
        routineNotificationServiceProvider.overrideWithValue(reminders),
        appDatabaseProvider.overrideWith((ref) {
          final db = AppDatabase.forTesting(
            NativeDatabase(File('${dir.path}/lifeos_encrypted.sqlite')),
          );
          ref.onDispose(db.close);
          return db;
        }),
        accountDeletionServiceProvider.overrideWith(
          (ref) => AccountDeletionService(
            ref,
            supportDir: dir,
            tempDir: Directory('${dir.path}/cache'),
          ),
        ),
      ],
    );
    container.read(privateDataErasureProvider);
  });

  tearDown(() async {
    PrivateDataResources.unregister(resource);
    container.dispose();
    ScopeService.setCurrentUserId(null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(widgetChannel, null);
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    await dir.delete(recursive: true);
  });

  AppDatabase db() => container.read(appDatabaseProvider);

  /// One row in every table, of the guest where the table names an owner.
  Future<void> seedTables([String owner = 'guest']) async {
    await db().customStatement('PRAGMA foreign_keys = OFF');
    await db().customStatement('PRAGMA ignore_check_constraints = ON');
    for (final table in db().allTables) {
      final columns = table.$columns.toList();
      final values = <Object>[
        for (final c in columns)
          if (c.name == 'owner_ref')
            owner
          else
            switch (c.type) {
              DriftSqlType.string => _mark,
              DriftSqlType.double => 1.0,
              _ => 1,
            },
      ];
      await db().customInsert(
        'INSERT OR REPLACE INTO "${table.actualTableName}" '
        '(${columns.map((c) => '"${c.name}"').join(', ')}) '
        'VALUES (${columns.map((_) => '?').join(', ')})',
        variables: [for (final v in values) Variable(v)],
      );
    }
    await db().customStatement('PRAGMA ignore_check_constraints = OFF');
  }

  Future<List<String>> tablesWithRows() async {
    final found = <String>[];
    for (final table in db().allTables) {
      final name = table.actualTableName;
      final rows = await db()
          .customSelect('SELECT 1 FROM "$name" LIMIT 1')
          .get();
      if (rows.isNotEmpty) found.add(name);
    }
    return found;
  }

  Future<Box<dynamic>> mapBox(String name) async => Hive.isBoxOpen(name)
      ? Hive.box<Map>(name)
      : await EncryptedBoxOpener.open<Map>(name);

  Iterable<dynamic> keysOf(String name) =>
      OwnedBoxes.byName(name)?.openKeys ??
      (name == UserProfileStore.boxName
              ? Hive.box<dynamic>(name)
              : Hive.box<Map>(name))
          .keys;

  Iterable<dynamic> keysOfPerson(String name) => !Hive.isBoxOpen(name)
      ? const []
      : name == HiveService.restoreIntentBoxName
      ? Hive.box<Map>(name).keys
      : Hive.box<dynamic>(name).keys;

  Future<void> seedBoxes(String scope) async {
    final key = '$scope::$_mark';
    for (final name in HiveService.allAccountScopedBoxNames) {
      final owned = OwnedBoxes.byName(name);
      if (owned == null) {
        if (name == UserProfileStore.boxName) {
          await Hive.box<dynamic>(
            name,
          ).put(UserProfileStore.scopedKey(scope), {'name': _mark});
        } else {
          await (await mapBox(name)).put(key, {'name': _mark});
        }
        continue;
      }
      final box = await owned.open();
      var seeded = false;
      for (final value in <Object>[
        {'name': _mark},
        _mark,
        _summary(),
      ]) {
        if (seeded) break;
        try {
          await box.put(key, value);
          seeded = true;
        } on Object {
          continue; // the box holds another type
        }
      }
      expect(seeded, isTrue, reason: '$name was not seeded');
    }
    final owner = FinanceOwnerRefs.forScope(scope);
    for (final name in _financeBoxes) {
      await (await mapBox(name)).put(
        FinanceOwnerEnvelope.qualifiedKey(owner, _mark),
        {'id': _mark, FinanceOwnerEnvelope.key: owner},
      );
    }
    final prefs = Hive.isBoxOpen(financePrefsBoxName)
        ? Hive.box<dynamic>(financePrefsBoxName)
        : await EncryptedBoxOpener.open<dynamic>(financePrefsBoxName);
    await prefs.put(FinanceOwnerEnvelope.qualifiedKey(owner, _mark), _mark);
    for (final name in _entryPerPerson) {
      final box = name == HiveService.restoreIntentBoxName
          ? await mapBox(name)
          : Hive.isBoxOpen(name)
          ? Hive.box<dynamic>(name)
          : await EncryptedBoxOpener.open<dynamic>(name);
      await box.put(
        scope,
        name == TodayFocusBox.boxName ? [_mark] : {'name': _mark},
      );
    }
    await HiveService.conflictAudits!.add({
      'id': '$_mark-$scope',
      'scope': scope,
      'entityId': _mark,
    }, now: DateTime.now().millisecondsSinceEpoch);
    final main = Hive.box<dynamic>('lifeos');
    await main.put(JournalStore.key(scope), '[{"text":"$_mark"}]');
    await main.put(PeopleCardKeys.keyOf(scope), [
      {'id': _mark, 'name': _mark},
    ]);
    final settings = Hive.box<dynamic>('secure_settings');
    await settings.put(HiveService.chatPendingNotesKeyFor(scope), _mark);
    await settings.put(HiveService.chatRawDraftsKeyFor(scope), _mark);
  }

  Future<void> seedWithoutOwner() async {
    final settings = Hive.box<dynamic>('secure_settings');
    for (final key in ['user.persona', 'user.persona.dashboards']) {
      await settings.put(key, _mark);
    }
    await settings.put('mentor_persona_id', _mark);
    await settings.put('health_connected', true);
    final prefs = await SharedPreferences.getInstance();
    for (final key in [
      'user.persona',
      'streak.pausedSince',
      'streak.pausedRanges',
      'brain.storyShareFrom',
      'notice.told',
      _oldLine,
    ]) {
      await prefs.setString(key, _mark);
    }
    await prefs.setBool('memory.learning', false);
    await prefs.setBool('memory.sensitive.health', true);
    await prefs.setString('appearance', 'dark');
    await prefs.setBool('notice.off', true);
    await const FlutterSecureStorage().write(key: _line, value: _mark);
    await HiveService.writeAgeDeclaration('adult');
    await HiveService.writeMedicalDisclaimerAccepted(true);
  }

  Future<void> addCell(String scope) async {
    ScopeService.setCurrentUserId(
      scope == ScopeService.guestScope ? null : scope,
    );
    final now = DateTime(2026, 1, 2);
    await container
        .read(brainRepositoryProvider)
        .upsertCell(
          Cell(
            id: '$_mark-$scope',
            family: CellFamily.values.first,
            domain: LifeDomain.values.first,
            kind: 'note',
            label: _mark,
            occurredAt: now,
            recordedAt: now,
            provenance: Provenance.userStated,
          ),
        );
    ScopeService.setCurrentUserId(null);
  }

  Future<int> guestCells() =>
      container.read(brainRepositoryProvider).cellCount();

  Future<LocalWipeReceipt> erase() => container
      .read(accountDeletionServiceProvider)
      .wipeLocalDevice(documentsDir: dir);

  File seedBackup() {
    final folder = BackupLifecycle.managedDirectory(dir)..createSync();
    return File('${folder.path}/b.json')..writeAsStringSync(_mark);
  }

  /// Every box that still holds the invented mark in a key or a value.
  List<String> marked() => [
    for (final name in HiveService.allAccountScopedBoxNames)
      if (keysOf(name).any((k) => '$k'.startsWith('guest::'))) name,
    for (final name in _financeBoxes)
      if ('${Hive.box<Map>(name).toMap()}'.contains(_mark)) name,
    for (final name in _entryPerPerson)
      if (keysOfPerson(name).contains(ScopeService.guestScope)) name,
    if ('${HiveService.conflictAudits?.read()}'.contains(_mark))
      'conflict_audits',
    for (final name in [financePrefsBoxName, 'lifeos', 'secure_settings'])
      if ('${Hive.box<dynamic>(name).toMap()}'.contains(_mark)) name,
    for (final name in ['app_meta', 'onboarding_flags'])
      if ('${Hive.box<Map>(name).toMap()}'.contains(_mark)) name,
  ];

  test(
    'the boxes with one entry per person go by the names of their owners',
    () {
      expect(OnePerPersonBoxes.names, {
        TodayFocusBox.boxName,
        ResyncBackupStore.boxName,
        HiveService.restoreIntentBoxName,
      });
    },
  );

  test('every box the app has is either erased or named here', () {
    final known = {
      ...HiveService.allAccountScopedBoxNames,
      ..._financeBoxes,
      ..._entryPerPerson,
      'conflict_audits',
      financePrefsBoxName,
      'lifeos',
      ..._notErased.keys,
    };
    final boxes = {
      for (final e in kLegacyKindMap)
        if (e.store == LegacyStore.box && !e.name.contains('#')) e.name,
    };
    expect(boxes.difference(known), isEmpty);
  });

  test('a guest alone on the phone: nothing of them is left', () async {
    await seedTables();
    await seedBoxes(ScopeService.guestScope);
    await seedWithoutOwner();
    await addCell(ScopeService.guestScope);
    await keys.activate(ProviderId.coinGecko, ['nonsense', 'only'].join('-'));
    expect(keys.driver.values, isNotEmpty);
    await OnboardingRepository(db()).complete();
    final backup = seedBackup();
    expect(HiveService.readOnboardingCompleted(), isTrue);
    expect(
      marked(),
      containsAll([
        ...HiveService.allAccountScopedBoxNames,
        ..._financeBoxes,
        ..._entryPerPerson,
        'conflict_audits',
        financePrefsBoxName,
        'lifeos',
        'secure_settings',
      ]),
    );
    expect(await guestCells(), 1);
    expect(await tablesWithRows(), hasLength(db().allTables.length));
    final before = resource.invalidated;

    await erase();

    expect((await tablesWithRows()).toSet(), _catalogue);
    expect(marked(), isEmpty);
    expect(
      Hive.box<dynamic>('secure_settings').containsKey('health_connected'),
      isFalse,
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    expect(prefs.getKeys(), {'appearance', 'notice.off'});
    // Only the marks that a key is no longer in use, one per provider.
    expect(
      (await const FlutterSecureStorage().readAll()).keys,
      everyElement(endsWith('.runtime_revoked')),
    );
    expect(keys.driver.values.keys, everyElement(endsWith('.runtime_revoked')));
    expect(reminders.planned, isEmpty);
    expect(widget.values, everyElement(isNull));
    expect(await guestCells(), 0);
    expect(backup.existsSync(), isFalse);
    expect(resource.invalidated, greaterThan(before), reason: 'search index');
  });

  test('the app begins as on its first start', () async {
    await seedWithoutOwner();
    await OnboardingRepository(db()).complete();
    await erase();
    expect(HiveService.readOnboardingCompleted(), isFalse);
    expect(HiveService.readOnboardingExitMode(), 'none');
    // The next start reads the database and must come to the same.
    await OnboardingRepository(db()).normalize();
    expect(HiveService.readOnboardingCompleted(), isFalse);
    expect(HiveService.readOnboardingExitMode(), 'none');
    expect(HiveService.readAgeDeclaration(), 'adult');
  });

  test('erasing does not open the age lock', () async {
    await HiveService.writeAgeDeclaration('under18');
    await erase();
    expect(HiveService.readAgeDeclaration(), 'under18');
  });

  test('new records can be written at once', () async {
    await seedTables();
    await erase();
    await addCell(ScopeService.guestScope);
    expect(await guestCells(), 1);
    await OnboardingRepository(db()).complete();
    expect(HiveService.readOnboardingCompleted(), isTrue);
  });

  test('an account has records here too: they stay, and so does what '
      'names no owner', () async {
    await seedBoxes(ScopeService.guestScope);
    await seedBoxes('user-b');
    await seedWithoutOwner();
    await addCell(ScopeService.guestScope);
    await addCell('user-b');
    await OnboardingRepository(db()).complete();
    final backup = seedBackup();

    await erase();

    for (final name in HiveService.allAccountScopedBoxNames) {
      expect(keysOf(name), hasLength(1), reason: name);
      expect(keysOf(name).single, startsWith('user-b::'), reason: name);
    }
    for (final name in _entryPerPerson) {
      expect(keysOfPerson(name), ['user-b'], reason: name);
    }
    expect(
      [for (final a in HiveService.conflictAudits!.read()) a['scope']],
      ['user-b'],
    );
    final main = Hive.box<dynamic>('lifeos');
    expect(main.containsKey(JournalStore.key('user-b')), isTrue);
    expect(
      main.containsKey(JournalStore.key(ScopeService.guestScope)),
      isFalse,
    );
    expect(
      await container
          .read(brainStoreProvider)
          .hasOtherOwners(FinanceOwnerRefs.guest),
      isTrue,
    );
    expect(await guestCells(), 0);
    expect(backup.existsSync(), isTrue);
    expect(HiveService.readOnboardingCompleted(), isTrue);
    expect(
      (await const FlutterSecureStorage().readAll()).keys,
      contains(_line),
    );
    expect(HiveService.readSecureSetting('mentor_persona_id'), _mark);
    // They show what the guest's records said.
    expect(reminders.planned, isEmpty);
    expect(widget.values, everyElement(isNull));
  });

  test('an erase that stops half way says so, forgets what was in memory, '
      'and a second one finishes it', () async {
    await seedBoxes(ScopeService.guestScope);
    await seedWithoutOwner();
    await Hive.box<Map>('app_meta').close();
    final before = resource.invalidated;
    await expectLater(erase(), throwsA(anything));
    expect(resource.invalidated, greaterThan(before));
    await Hive.close();
    await HiveService.initForTesting(dir.path, cipher: cipher);
    await erase();
    expect(await const FlutterSecureStorage().readAll(), isEmpty);
    expect(HiveService.readOnboardingCompleted(), isFalse);
  });

  test('the sentence a water or sleep record was made from goes, alone and '
      'beside an account', () async {
    Future<void> say(String owner) async {
      for (final kind in [CandidateKind.water, CandidateKind.sleep]) {
        final written = await container
            .read(captureCandidateStoreProvider)
            .write(
              CaptureCandidate(
                kind: kind,
                raw: '$_mark ${kind.name}',
                amount: kind == CandidateKind.water ? 250 : 7,
                unit: kind == CandidateKind.water ? 'ml' : 'hours',
                date: DateTime(2026, 1, 2),
                provenance: SourceProvenance(
                  source: CaptureSource.userManual,
                  sourceRef: '$owner-${kind.name}',
                  createdAt: DateTime(2026, 1, 2),
                  confidence: 1,
                ),
              ).confirm(DateTime(2026, 1, 2)),
              ownerRef: owner,
            );
        expect(written.outcome, CandidateWriteOutcome.written);
      }
    }

    // Read again through the provider: the erase renews the database.
    Future<int> said(String owner) async =>
        (await container
                .read(captureCandidateStoreProvider)
                .confirmedFor(owner))
            .length;

    const other = 'acct:user-b';
    await say(FinanceOwnerRefs.guest);
    expect(await said(FinanceOwnerRefs.guest), 2);
    await erase();
    expect(await said(FinanceOwnerRefs.guest), 0);

    await say(FinanceOwnerRefs.guest);
    await say(other);
    await erase();
    expect(await said(FinanceOwnerRefs.guest), 0);
    expect(await said(other), 2);
  });

  test('an entry in a box that is not open goes too', () async {
    await seedBoxes(ScopeService.guestScope);
    for (final name in _entryPerPerson) {
      await (name == HiveService.restoreIntentBoxName
              ? Hive.box<Map>(name)
              : Hive.box<dynamic>(name))
          .close();
    }
    await erase();
    for (final name in _entryPerPerson) {
      expect(Hive.isBoxOpen(name), isTrue, reason: name);
      expect(keysOfPerson(name), isEmpty, reason: name);
    }
  });

  test('a phone that refuses to cancel does not stop the erase', () async {
    reminders.failing = true;
    await seedBoxes(ScopeService.guestScope);
    await erase();
    expect(marked(), isEmpty);
  });

  group('L2-173: the health consent of a guest goes with their records', () {
    const store = SecureSettingsConsentStore();
    setUp(resetConsentProcessState);
    tearDown(resetConsentProcessState);

    Future<void> agreed(List<String?> accounts) async {
      var s = store.read();
      for (final account in accounts) {
        s = s.withGrant(
          ConsentPurpose.health,
          at: DateTime.utc(2026, 1, 2),
          source: 'test',
          accountId: account,
        );
      }
      expect(await store.write(s), isTrue);
    }

    bool open(String? account) =>
        store.read().isGranted(ConsentPurpose.health, accountId: account);

    test('taken back, both decisions stay as proof', () async {
      await agreed([null]);
      await seedBoxes(ScopeService.guestScope);
      expect(
        container
            .read(consentSnapshotProvider)
            .isGranted(ConsentPurpose.health),
        isTrue,
      );
      await erase();
      expect(open(null), isFalse);
      expect(
        [for (final e in store.read().log) (e.granted, e.source)],
        [(true, 'test'), (false, 'guest.erase')],
      );
      expect(
        container
            .read(consentSnapshotProvider)
            .isGranted(ConsentPurpose.health),
        isFalse,
        reason: 'the screens see it at once',
      );
      await erase();
      expect(store.read().log, hasLength(2), reason: 'taken back once');
    });

    test('the consent of an account on this phone stays', () async {
      await agreed([null, 'user-b']);
      await seedBoxes('user-b');
      await erase();
      expect((open(null), open('user-b')), (false, true));
    });

    test('never asked: no decision is made up', () async {
      await agreed(['user-b']);
      await erase();
      expect(store.read().log.single.accountId, 'user-b');
    });

    test('it can not be kept: closed, no record is erased, and it says so; '
        'the next erase finishes both', () async {
      await agreed([null]);
      await seedBoxes(ScopeService.guestScope);
      final real = SecureSettingsConsentStore.secureWriter;
      SecureSettingsConsentStore.secureWriter = (_, _) async =>
          throw StateError('synthetic');
      await expectLater(erase(), throwsA(anything));
      expect(open(null), isFalse);
      expect(marked(), containsAll(HiveService.allAccountScopedBoxNames));
      SecureSettingsConsentStore.secureWriter = real;
      await erase();
      expect(marked(), isEmpty);
      resetConsentProcessState(); // what the phone itself holds
      expect(open(null), isFalse);
    });

    /// The app is opened anew: memory is gone, the phone keeps what it has,
    /// and a record that can not be written still can not.
    Future<void> restart() async {
      final writer = SecureSettingsConsentStore.secureWriter;
      resetConsentProcessState();
      SecureSettingsConsentStore.secureWriter = writer;
      ConsentService.debugResetQueues();
      await PendingWithdrawalFlag.load();
    }

    Future<void> tried(Future<void> Function() way) async {
      try {
        await way();
      } on StateError {
        // The erase says that it did not finish.
      }
    }

    void recordFails() =>
        SecureSettingsConsentStore.secureWriter = (_, _) async =>
            throw StateError('synthetic');
    void recordWorks() => SecureSettingsConsentStore.secureWriter =
        HiveService.writeSecureSetting;

    const byMark = 'only the mark is left';
    final ways = <String, Future<void> Function()>{
      'erase': () => erase(),
      'Settings': () => container
          .read(consentServiceProvider)
          .withdraw(ConsentPurpose.health, source: 'test'),
    };
    // What fails at the first try, and what happens before the next one.
    final steps =
        <String, Future<void> Function(Future<void> Function() again)>{
          'the record fails, tried again': (again) async {
            recordWorks();
            await again();
          },
          'the record fails twice, tried again': (again) async {
            await tried(again);
            expect((open(null), open('user-b')), (false, true));
            recordWorks();
            await again();
          },
          'the record fails, another decision is stored first': (again) async {
            recordWorks();
            await store.write(
              store.read().withGrant(
                ConsentPurpose.crashReport,
                at: DateTime.utc(2026, 1, 3),
                source: 'test',
                accountId: 'user-c',
              ),
            );
          },
          '$byMark, the app starts anew': (again) async {
            recordWorks();
            await restart();
            expect((open(null), open('user-b')), (false, true));
            expect(
              await SecureSettingsConsentStore.persistBootClosure(),
              isTrue,
            );
          },
          '$byMark, the record fails at the next start too': (again) async {
            await restart();
            expect(
              await SecureSettingsConsentStore.persistBootClosure(),
              isFalse,
            );
            expect((open(null), open('user-b')), (false, true));
            recordWorks();
            await restart();
            expect(
              await SecureSettingsConsentStore.persistBootClosure(),
              isTrue,
            );
          },
          'the record fails, tried again after a start that fails':
              (again) async {
                await restart();
                await tried(again);
                await restart();
                recordWorks();
                await again();
              },
        };
    for (final MapEntry(key: way, value: go) in ways.entries) {
      for (final MapEntry(key: step, value: then) in steps.entries) {
        // Without the mark nothing is left to a new start; the next try counts.
        for (final markFails in [false, if (!step.startsWith(byMark)) true]) {
          test(
            '$way: $step${markFails ? ', no mark either' : ''}: only the '
            'guest\'s is closed, and nothing is told of the account',
            () async {
              await agreed([null, 'user-b']);
              if (markFails) {
                PendingWithdrawalFlag.prefs = () async =>
                    throw StateError('synthetic');
              }
              recordFails();
              await tried(go);
              expect((open(null), open('user-b')), (false, true));
              await then(go);
              await restart();
              expect((open(null), open('user-b')), (false, true));
              expect(
                [
                  for (final e in store.read().log)
                    if (e.accountId == 'user-b') e.granted,
                ],
                [true],
              );
              final server = _Server();
              final service = ConsentService(
                store: store,
                remote: const DisabledConsentRemote(),
                effects: const NoConsentEffects(),
                accountId: () => 'user-b',
                onSnapshot: (_) {},
                decisions: server,
              );
              addTearDown(service.dispose);
              await service.sendDecisions();
              expect([for (final d in server.told) d['granted']], [true]);
            },
          );
        }
      }
    }

    test('an account\'s withdrawal that waits, also over a new start, leaves '
        'the guest\'s', () async {
      await agreed([null, 'user-b']);
      recordFails();
      await store.holdPendingWithdrawal(
        store.read().withWithdrawal(
          ConsentPurpose.health,
          at: DateTime.utc(2026, 1, 3),
          source: 'test',
          accountId: 'user-b',
        ),
      );
      expect((open(null), open('user-b')), (true, false));
      await restart();
      expect((open(null), open('user-b')), (true, false));
      recordWorks();
      expect(await SecureSettingsConsentStore.persistBootClosure(), isTrue);
      await restart();
      expect((open(null), open('user-b')), (true, false));
    });

    test('both wait, one after the other: both stay closed at the next '
        'start', () async {
      await agreed([null, 'user-b']);
      recordFails();
      for (final account in [null, 'user-b']) {
        await store.holdPendingWithdrawal(
          store.read().withWithdrawal(
            ConsentPurpose.health,
            at: DateTime.utc(2026, 1, 3),
            source: 'test',
            accountId: account,
          ),
        );
      }
      await restart();
      expect((open(null), open('user-b')), (false, false));
    });
  });

  test('somebody signs in after the word, before the first record goes: '
      'nothing is erased, and the app follows them', () async {
    await seedBoxes(ScopeService.guestScope);
    reminders.onCancel = () => auth.userId = 'user-b';
    await expectLater(erase(), throwsA(isA<AccountOwnerPurgeUnavailable>()));
    expect(ScopeService.currentUserId(), 'user-b');
    expect(marked(), containsAll(HiveService.allAccountScopedBoxNames));
    expect(marked(), contains('lifeos'));
  });

  for (final (what, seed) in <(String, Future<void> Function())>[
    (
      'an asset',
      () async => (await EncryptedBoxOpener.open<Map>(
        FinanceRepository.assetsBoxName,
      )).put(_mark, {'id': _mark, FinanceOwnerEnvelope.key: 'acct:user-b'}),
    ),
    (
      'copies of a new sync',
      () async => (await EncryptedBoxOpener.open<dynamic>(
        ResyncBackupStore.boxName,
      )).put('user-b', {'1': _mark}),
    ),
  ]) {
    test('an account that has only $what here counts: backups and what names '
        'no owner stay', () async {
      await seed();
      await seedWithoutOwner();
      final backup = seedBackup();
      await erase();
      expect(backup.existsSync(), isTrue);
      expect(HiveService.readSecureSetting('mentor_persona_id'), _mark);
    });
  }

  group('money records that name no owner', () {
    const old = 'zqx-old';
    const people = 'user_profiles';

    Future<Box<dynamic>> open(String name) async => name == financePrefsBoxName
        ? await EncryptedBoxOpener.open<dynamic>(name)
        : await mapBox(name);

    /// One record in every finance table and box, one spending cell. The
    /// profile hangs on a row of `user_profiles`, as the app wrote it.
    Future<void> seedOld() async {
      // Every phone has its marks from the first start on.
      await HiveService.writeAppMeta({'schemaVersion': 1});
      await db().customStatement('PRAGMA foreign_keys = OFF');
      for (final table in [...financeRollbackTables, people]) {
        final columns = db().allTables
            .firstWhere((t) => t.actualTableName == table)
            .$columns;
        await db().customInsert(
          'INSERT INTO "$table" '
          '(${columns.map((c) => '"${c.name}"').join(', ')}) '
          'VALUES (${columns.map((_) => '?').join(', ')})',
          variables: [
            for (final c in columns)
              Variable(switch (c.type) {
                _ when c.name == 'owner_ref' => FinanceOwnerRefs.unclaimed,
                DriftSqlType.string => old,
                DriftSqlType.double => 1.0,
                _ => 1,
              }),
          ],
        );
      }
      await db().customStatement('PRAGMA foreign_keys = ON');
      for (final name in _financeBoxes) {
        await (await open(name)).put(old, {'id': old});
      }
      await (await open(financePrefsBoxName)).put(old, old);
      final now = DateTime(2026, 1, 2);
      await DriftBrainRepository(
        container.read(brainPersistenceOwnerProvider)!.database,
      ).upsertCell(
        Cell(
          id: 'spending:$old',
          family: CellFamily.values.first,
          domain: LifeDomain.values.first,
          kind: 'spending',
          label: old,
          occurredAt: now,
          recordedAt: now,
          provenance: Provenance.userStated,
        ),
      );
    }

    /// Where one still stands.
    Future<Set<String>> left() async => {
      for (final table in [...financeRollbackTables, people])
        if ((await db()
                .customSelect(
                  'SELECT 1 FROM "$table" WHERE '
                  '${table == people ? 'id' : 'owner_ref'} = ?',
                  variables: [
                    Variable.withString(
                      table == people ? old : FinanceOwnerRefs.unclaimed,
                    ),
                  ],
                )
                .get())
            .isNotEmpty)
          table,
      for (final name in [..._financeBoxes, financePrefsBoxName])
        if ((await open(name)).containsKey(old)) name,
      if (await DriftBrainRepository(
            container.read(brainPersistenceOwnerProvider)!.database,
          ).cellById('spending:$old') !=
          null)
        'brain',
    };

    final everywhere = {
      ...financeRollbackTables,
      people,
      ..._financeBoxes,
      financePrefsBoxName,
      'brain',
    };

    // L2-045: whatever the erase took, the protected copy lets go of too.
    group('the protected copy', () {
      BrainPersistenceOwner? brainNow() {
        final o = container.read(brainPersistenceOwnerProvider)!;
        return BrainPersistenceOwner(
          o.database,
          BrainStorageMode.encrypted,
          null,
        );
      }

      Future<void> start([Duration later = Duration.zero]) async {
        WriteGateRuntime.resetForTest();
        BrainStore.bound = container.read(brainStoreProvider);
        LegacyLiveValues.brain = brainNow;
        await startWriteGateRuntime(
          db(),
          diag: (_) {},
          clock: () => DateTime.now().add(later),
        );
      }

      tearDown(() {
        LegacyLiveValues.brain = null;
        BrainStore.bound = null;
        WriteGateRuntime.resetForTest();
      });

      Future<Object?> copy([String? at, Future<void> Function()? then]) async {
        final sources = await legacyCopySources(db(), brain: brainNow);
        if (at != null) {
          expect(sources.map((s) => '${s.store}/${s.name}'), contains(at));
        }
        return startLegacyCopyRuntime(
          db(),
          enabled: true,
          brain: brainNow,
          sources: [
            for (final s in sources)
              '${s.store}/${s.name}' == at ? _AfterRead(s, then) : s,
          ],
        );
      }

      Future<List<String>> holds() async => [
        for (final r
            in await db()
                .customSelect(
                  'SELECT owner_ref, source_ref, payload FROM legacy_holds '
                  "WHERE source_ref || payload LIKE '%$old%' "
                  "OR source_ref || payload LIKE '%$_mark%' ORDER BY 1, 2",
                )
                .get())
          "'${r.read<String>('owner_ref')}' ${r.read<String>('source_ref')}",
      ];

      /// Copies of nothing that stands, or of something it is no more.
      Future<List<String>> strays() async {
        final live = LegacyLiveValues(db(), closed: {});
        final out = <String>[];
        for (final r
            in await db()
                .customSelect(
                  'SELECT owner_ref, source_ref, payload FROM legacy_holds',
                )
                .get()) {
          final ref = r.read<String>('source_ref');
          final now = (await live.read(ref))?.value;
          if (now == null ||
              LegacyCopyPlan.holdOf(now).payload != r.read<String>('payload')) {
            out.add("'${r.read<String>('owner_ref')}' $ref");
          }
        }
        return out..sort();
      }

      Future<void> seedAll(String? scope) async {
        if (scope == null) await seedOld();
        final who = scope ?? ScopeService.guestScope;
        await seedBoxes(who);
        await addCell(who);
        await seedWithoutOwner();
      }

      Future<void> eraseOf(String? scope) async {
        if (scope == null) {
          await erase();
          return;
        }
        auth.userId = scope;
        ScopeService.setCurrentUserId(scope);
        await container
            .read(accountDeletionServiceProvider)
            .wipeLocalDevice(userId: scope, documentsDir: dir);
        auth.userId = null;
        ScopeService.setCurrentUserId(null);
      }

      Future<int> open() async =>
          (await db()
                  .customSelect(
                    "SELECT 1 FROM legacy_copy_runs WHERE run_id = 'wipe'",
                  )
                  .get())
              .length;

      for (final who in [null, 'user-a']) {
        for (final shared in [false, true]) {
          final name = '${who ?? 'guest'}${shared ? ', with others' : ''}';
          Future<void> seed() async {
            await seedAll(who);
            if (shared) {
              await seedAll('user-b');
              if (who != null) await seedAll(null);
            }
            await start();
          }

          test('$name: nothing of an erase stays in the copy', () async {
            await seed();
            await copy();
            final all = await strays();
            expect(all, isEmpty, reason: 'before');
            final before = await holds();
            await eraseOf(who);
            expect(await strays(), isEmpty);
            expect(await open(), 0);
            final after = await holds();
            printOnFailure('$before');
            expect(after.length, lessThan(before.length));
            final others = [
              for (final h in before)
                if (h.contains('user-b')) h,
            ];
            expect([
              for (final h in after)
                if (h.contains('user-b')) h,
            ], others);
            if (!shared && who == null) expect(after, isEmpty);
            for (final later in [1, 40]) {
              await start(Duration(days: later));
              await copy();
              expect(await strays(), isEmpty);
            }
          });

          for (final at in [
            'drift/assets',
            'drift/subscriptions',
            'hive/${FinanceRepository.entriesBoxName}',
            'hive/today_focus',
            'hive/lifeos',
            'setting/preferences',
          ]) {
            test('$name: erased while the copy reads $at', () async {
              await seed();
              var ran = false;
              await copy(at, () async {
                await eraseOf(who);
                ran = true;
              });
              expect(ran, isTrue);
              expect(await strays(), isEmpty);
            });
          }
        }
      }

      test('a copy of something already missing stays when it names nobody, '
          'and goes when it names the person', () async {
        await seedAll('user-a');
        await seedOld();
        await start();
        await copy();
        await db().customStatement('DELETE FROM finance_goals');
        await Hive.box<dynamic>(TodayFocusBox.boxName).delete('user-a');
        final lost = await strays();
        expect(lost, hasLength(2));
        await eraseOf('user-a');
        expect(await strays(), [contains('drift/finance_goals/')]);
        await erase();
        expect(await strays(), [contains('drift/finance_goals/')]);
      });

      test('only a guest: what was already missing goes too', () async {
        await seedAll(null);
        await start();
        await copy();
        await db().customStatement('DELETE FROM finance_goals');
        expect(await strays(), hasLength(1));
        await erase();
        expect(await strays(), isEmpty);
      });

      test('the app stops before the copy is settled: the next start does '
          'it', () async {
        await seedAll('user-a');
        await start();
        await copy();
        final bound = OwnerTraces.copiesOfErase!;
        OwnerTraces.copiesOfErase = (scope) async {
          await bound(scope);
          return ({required whole}) async {};
        };
        await eraseOf('user-a');
        expect(await strays(), isNotEmpty);
        expect(await open(), 1);
        await start();
        expect(await strays(), isEmpty);
        expect(await open(), 0);
      });

      test('a store that cannot be read is asked again', () async {
        await seedAll(null);
        await start();
        await copy();
        LegacyLiveValues.brain = () => null;
        await erase();
        expect(await open(), 1);
        expect(await strays(), ["'' brain/cells/spending:$old"]);
        await start();
        expect(await strays(), isEmpty);
        expect(await open(), 0);
      });
    });

    test('only a guest ever used the phone: they go', () async {
      await seedOld();
      await seedBoxes(ScopeService.guestScope);
      await addCell(ScopeService.guestScope);
      expect(await left(), everywhere);
      final receipt = await erase();
      expect(await left(), isEmpty);
      expect(marked(), isEmpty);
      expect(receipt.ownerRecordsDeleted, greaterThan(everywhere.length));
    });

    final somebody = <String, Future<void> Function()>{
      'has records here': () => seedBoxes('user-b'),
      'has one money record in a table': () => db().customStatement(
        'UPDATE finance_goals SET owner_ref = ?',
        ['acct:user-b'],
      ),
      'has one money record in a box': () async => (await open(
        FinanceRepository.entriesBoxName,
      )).put(_mark, {'id': _mark, FinanceOwnerEnvelope.key: 'acct:user-b'}),
      'has one cell': () => addCell('user-b'),
      'was the first account and has nothing here now': () =>
          HiveService.writeAppMeta({
            ...?HiveService.readAppMeta(),
            GuestDataClaim.metaKey: {GuestDataClaim.ownerField: 'user-b'},
          }),
      'was one of several here': () => HiveService.writeAppMeta({
        ...?HiveService.readAppMeta(),
        GuestDataClaim.brainLegacyMetaKey: {'owner': ''},
      }),
      for (final key in [JournalStore.adoptedByKey, 'entitlementAdoptedBy'])
        'stands under $key': () => HiveService.writeAppMeta({
          ...?HiveService.readAppMeta(),
          key: 'user-b',
        }),
      'may see the old memory facts': () => HiveService.writeAppMeta({
        ...?HiveService.readAppMeta(),
        GuestDataClaim.memoryLegacyMetaKey: {'owner': 'user-b'},
      }),
      'was told to the server': () => HiveService.writeSecureSetting(
        SecureSettingsConsentStore.syncedKey,
        '{"user-b":""}',
      ),
      'decided about a permission here': () async => expect(
        await const SecureSettingsConsentStore().write(
          ConsentSnapshot.empty.withGrant(
            ConsentPurpose.crashReport,
            at: DateTime.utc(2026, 1, 2),
            source: 'test',
            accountId: 'user-b',
          ),
        ),
        isTrue,
      ),
    };
    for (final MapEntry(key: what, value: seed) in somebody.entries) {
      test('an account $what: they stay', () async {
        await seedOld();
        await seed();
        final before = await left();
        await seedBoxes(ScopeService.guestScope);
        await erase();
        expect(await left(), before);
      });
    }

    Future<void> mark(String key, Object? value) =>
        HiveService.writeAppMeta({...?HiveService.readAppMeta(), key: value});
    Future<void> addRaw(String id, {String data = '{}'}) =>
        container.read(brainPersistenceOwnerProvider)!.database.customStatement(
          'INSERT INTO cells (id, family, domain, kind, label, occurred_at, '
          'recorded_at, provenance, confidence, data_json) '
          "VALUES (?, ?, ?, 'note', 'x', 1, 1, ?, 1, ?)",
          [
            id,
            CellFamily.values.first.name,
            LifeDomain.values.first.name,
            Provenance.userStated.name,
            data,
          ],
        );
    const event =
        '{"p":"crash_report","granted":true,"text":"1","scope":1,'
        '"at":"2026-01-02T00:00:00.000Z","src":"test"}';

    test('a phone with every mark a guest leaves: they go', () async {
      await seedOld();
      for (final key in [
        ...GuestDataClaim.legacyOwnerKeys,
        JournalStore.adoptedByKey,
        'entitlementAdoptedBy',
      ]) {
        await mark(key, ScopeService.guestScope);
      }
      await mark(GuestDataClaim.metaKey, {
        GuestDataClaim.journalLegacyField: true,
      });
      await mark('scopes', {
        ScopeService.guestScope: {'x': 1},
      });
      await HiveService.writeSecureSetting(
        SecureSettingsConsentStore.syncedKey,
        '{}',
      );
      expect(
        await const SecureSettingsConsentStore().write(
          ConsentSnapshot.empty.withGrant(
            ConsentPurpose.crashReport,
            at: DateTime.utc(2026, 1, 2),
            source: 'test',
          ),
        ),
        isTrue,
      );
      await erase();
      expect(await left(), isEmpty);
    });

    // Per trace of the proof the forms this version cannot read.
    final unread = <String, Map<String, Future<void> Function()>>{
      'version of the marks': {
        'is no number': () => mark('schemaVersion', 'x'),
        'went with all marks': () => Hive.box<Map>('app_meta').delete('meta'),
      },
      'first account': {
        'is no map': () => mark(GuestDataClaim.metaKey, 'x'),
        'names something else': () =>
            mark(GuestDataClaim.metaKey, {GuestDataClaim.ownerField: 7}),
        'is decided without a name': () => mark(GuestDataClaim.metaKey, {
          GuestDataClaim.decisionField: GuestDataClaim.keep,
        }),
      },
      'time of the first account': {
        'is no map': () => mark(GuestDataClaim.claimedAtKey, 7),
      },
      'account behind the lock': {
        'is no yes': () => mark(GuestDataClaim.behindLockKey, 'x'),
      },
      for (final key in [
        ...GuestDataClaim.legacyOwnerKeys,
        JournalStore.adoptedByKey,
        'entitlementAdoptedBy',
      ])
        key: {'is no text': () => mark(key, 7)},
      for (final key in [
        GuestDataClaim.brainLegacyMetaKey,
        GuestDataClaim.memoryLegacyMetaKey,
      ])
        key: {
          'is no map': () => mark(key, 7),
          'names nobody': () => mark(key, <String, Object?>{}),
          'names something else': () => mark(key, {'owner': 7}),
        },
      'account slices': {'are no map': () => mark('scopes', 'x')},
      'consent events': {
        for (final MapEntry(key: what, value: raw) in <String, Object>{
          'are broken': '{broken',
          'are of an unknown version': '{"v":99,"events":[{"acct":"user-b"}]}',
          'are no map': '[1]',
          'have no list': '{"v":2}',
          'hold a row that does not read': '{"v":2,"log":[$event,{"p":"?"}]}',
          'hold such a row in the old version':
              '{"v":1,"entries":[$event,{"p":"?"}]}',
          'are no text': 7,
        }.entries)
          what: () => HiveService.writeSecureSetting(
            SecureSettingsConsentStore.recordsKey,
            raw,
          ),
      },
      'consent events set aside': {
        for (final raw in ['{broken', '{"v":99}'])
          'hold $raw': () => HiveService.writeSecureSetting(
            SecureSettingsConsentStore.unreadableKey,
            raw,
          ),
      },
      'consent told to the server': {
        for (final raw in <Object>['{broken', '[1]', '{"user-b":1}', 7])
          'holds $raw': () => HiveService.writeSecureSetting(
            SecureSettingsConsentStore.syncedKey,
            raw,
          ),
      },
      'accounts of the consent store': {
        'lie in a closed box': () =>
            Hive.box<dynamic>('secure_settings').close(),
      },
      'boxes with one entry per person': {
        'have one half written': () async => File(
          '${dir.path}/${_entryPerPerson.first}__enc.hive',
        ).writeAsBytesSync([1, 2, 3]),
      },
      'owners in the finance boxes': {
        'are no text': () async => (await open(
          FinanceRepository.entriesBoxName,
        )).put(_mark, {'id': _mark, FinanceOwnerEnvelope.key: 7}),
        'stand only in the day total': () async => (await open(
          FinanceRepository.snapshotsBoxName,
        )).put('2026-01-02', {FinanceOwnerEnvelope.key: 'acct:user-b'}),
      },
      'owners of the brain cells': {
        'are no text': () => addRaw('a', data: '{"ownerRef":7}'),
        'stand only in the id': () =>
            addRaw(BrainIdScope.scoped('acct:user-b', 'a')),
        'are two': () => addRaw(
          'a',
          data: '{"financeOwnerRef":"guest","ownerRef":"acct:user-b"}',
        ),
        'have no data that reads': () => addRaw('a', data: '[1]'),
      },
    };
    test('every trace of the proof has an unreadable form here', () {
      expect(
        unread.keys.toSet(),
        container
            .read(accountDeletionServiceProvider)
            .guestOnlyTraces
            .keys
            .toSet(),
      );
    });
    for (final MapEntry(key: trace, value: forms) in unread.entries) {
      for (final MapEntry(key: what, value: seed) in forms.entries) {
        test('$trace $what: they stay', () async {
          await seedOld();
          await seed();
          // Twice: the first erase must not take away what the second one
          // has to find.
          for (var i = 0; i < 2; i++) {
            try {
              await erase();
            } on Object {
              // A refusal is as good: what counts is that nothing went.
            }
            expect(await left(), everywhere);
          }
        });
      }
    }

    // The functions the start of the app and a sign-in run.
    Future<void> settle(String? userId) async {
      ScopeService.setCurrentUserId(userId);
      await PremiumService.adoptLegacyEntitlementForCurrentScope();
      await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    }

    for (final (declared, later) in [
      ('under18', null),
      ('under18', 'adult'),
      ('adult', null),
    ]) {
      test('declared $declared, an account signs in and out again'
          '${later == null ? '' : ', then $later'}: they stay', () async {
        await seedOld();
        await settle(null);
        await HiveService.writeAgeDeclaration(declared);
        await settle('user-b');
        await settle(null);
        if (later != null) await HiveService.writeAgeDeclaration(later);
        for (var i = 0; i < 2; i++) {
          await erase();
          expect(await left(), everywhere);
        }
        expect(
          '${HiveService.readAppMeta()}'.contains('user-b'),
          !(declared == 'under18'),
        );
      });
    }

    test('behind the lock, no account ever signed in: they go', () async {
      await seedOld();
      await settle(null);
      await HiveService.writeAgeDeclaration('under18');
      await settle(null);
      await erase();
      expect(await left(), isEmpty);
      expect(HiveService.readAgeDeclaration(), 'under18');
    });

    test('a box with records is closed: they stay', () async {
      await seedOld();
      await seedBoxes('user-b');
      await (await mapBox(HealthEntryStore.boxName)).close();
      try {
        await erase();
      } on Object {
        // As above.
      }
      expect(await left(), everywhere);
    });

    test('a money box that does not open: they stay, and go once it '
        'opens', () async {
      await seedOld();
      const name = FinanceRepository.assetsBoxName;
      await Hive.box<Map>(name).close();
      final file = File('${dir.path}/$name.hive');
      final whole = file.readAsBytesSync();
      file.writeAsBytesSync(List.generate(64, (i) => (i * 37 + 5) % 256));
      await expectLater(erase(), throwsA(anything));
      file.writeAsBytesSync(whole);
      expect(await left(), everywhere);
      await erase();
      expect(await left(), isEmpty);
    });

    for (final table in ['finance_profiles', 'subscriptions']) {
      test('an erase cut at $table is finished by the next one', () async {
        await seedOld();
        await db().customStatement(
          'CREATE TRIGGER cut BEFORE DELETE ON $table '
          "BEGIN SELECT RAISE(ABORT, 'synthetic'); END",
        );
        await expectLater(erase(), throwsA(anything));
        expect(await left(), everywhere);
        await db().customStatement('DROP TRIGGER cut');
        await erase();
        expect(await left(), isEmpty);
      });
    }

    test('an erase cut between the tables and the profile they hang on is '
        'finished by the next one', () async {
      await seedOld();
      await db().customStatement(
        'CREATE TRIGGER cut BEFORE DELETE ON $people '
        "BEGIN SELECT RAISE(ABORT, 'synthetic'); END",
      );
      await expectLater(erase(), throwsA(anything));
      expect(await left(), contains(people));
      await db().customStatement('DROP TRIGGER cut');
      await erase();
      expect(await left(), isEmpty);
    });

    test('an account that is signed in erases its own: they stay', () async {
      await seedOld();
      auth.userId = 'user-a';
      ScopeService.setCurrentUserId('user-a');
      await container
          .read(accountDeletionServiceProvider)
          .wipeLocalDevice(userId: 'user-a', documentsDir: dir);
      expect(await left(), containsAll({...financeRollbackTables, 'brain'}));
      expect(await left(), containsAll(_financeBoxes));
    });
  });

  group('an account on a phone it shares', () {
    const own = 'user-a';
    const other = 'acct:user-b';
    const theirs = 'zqx-second';
    final otherKey = FinanceOwnerEnvelope.qualifiedKey(other, theirs);

    /// The boxes with money records, and how one of the other account stands
    /// in them.
    final oldRecords = <String, (Object, Object)>{
      for (final name in _financeBoxes)
        name: name == FinanceRepository.snapshotsBoxName
            ? (otherKey, {'total': theirs})
            : (theirs, {'id': theirs, FinanceOwnerEnvelope.key: other}),
      financePrefsBoxName: (otherKey, theirs),
    };

    Future<Box<dynamic>> open(String name) async => name == financePrefsBoxName
        ? await EncryptedBoxOpener.open<dynamic>(name)
        : await mapBox(name);

    Future<void> seedOwn() async {
      await seedTables('acct:$own');
      await seedBoxes(own);
      await addCell(own);
    }

    Future<void> signIn() async {
      auth.userId = own;
      ScopeService.setCurrentUserId(own);
    }

    setUp(() => AccountDeletionService.resetPendingForTesting());
    tearDown(AccountErasureUi.resetForTesting);

    Future<void> delete() async {
      await signIn();
      await container
          .read(accountDeletionServiceProvider)
          .deleteAccountAndWipe(documentsDir: dir);
    }

    Future<void> expectOnlyOwnGone(Set<String> boxes) async {
      for (final name in boxes) {
        final (key, value) = oldRecords[name]!;
        final box = await open(name);
        expect(box.toMap(), {key: value}, reason: name);
      }
      for (final name in HiveService.allAccountScopedBoxNames) {
        expect(
          keysOf(name).where((k) => '$k'.startsWith('$own::')),
          isEmpty,
          reason: name,
        );
      }
      for (final name in oldRecords.keys) {
        expect('${(await open(name)).toMap()}', isNot(contains(_mark)));
      }
      for (final name in _entryPerPerson) {
        expect(keysOfPerson(name), isEmpty, reason: name);
      }
      expect('${HiveService.conflictAudits?.read()}', isNot(contains(_mark)));
      expect('${Hive.box<dynamic>('lifeos').toMap()}', isNot(contains(_mark)));
      expect(
        '${Hive.box<dynamic>('secure_settings').toMap()}',
        isNot(contains(_mark)),
      );
      for (final table in db().allTables) {
        if (!table.$columns.any((c) => c.name == 'owner_ref')) continue;
        final rows = await db()
            .customSelect(
              'SELECT 1 FROM "${table.actualTableName}" WHERE owner_ref = ?',
              variables: [const Variable('acct:$own')],
            )
            .get();
        expect(rows, isEmpty, reason: table.actualTableName);
      }
    }

    void expectWholePhoneErased() {
      expect([
        for (final f in dir.listSync(recursive: true).whereType<File>())
          if (RegExp(r'\.(hivec?|json)$').hasMatch(f.path)) f.path,
      ], isEmpty);
      expect(File('${dir.path}/lifeos_encrypted.sqlite').existsSync(), isFalse);
    }

    for (final name in oldRecords.keys) {
      for (final closed in [false, true]) {
        test('the other one has only an old record in $name '
            '(${closed ? 'closed' : 'open'}): it stays, and so do the '
            'backups', () async {
          await seedOwn();
          final (key, value) = oldRecords[name]!;
          await (await open(name)).put(key, value);
          if (closed) await (await open(name)).close();
          final backup = seedBackup();
          await delete();
          expect(backup.existsSync(), isTrue);
          await expectOnlyOwnGone({name});
          expect(auth.userId, isNull);
        });
      }
    }

    test('the other one has only a choice of the day or copies of a new '
        'sync: that stays', () async {
      for (final name in [TodayFocusBox.boxName, ResyncBackupStore.boxName]) {
        await seedOwn();
        await Hive.box<dynamic>(name).put('user-b', [theirs]);
        final backup = seedBackup();
        await Hive.box<dynamic>(name).close();
        await delete();
        expect(backup.existsSync(), isTrue, reason: name);
        final box = await EncryptedBoxOpener.open<dynamic>(name);
        expect(box.toMap(), {
          'user-b': [theirs],
        });
        await box.clear();
      }
    });

    test('a list of the restore that does not open: the deletion does not '
        'count as done', () async {
      await seedOwn();
      const name = HiveService.restoreIntentBoxName;
      await Hive.box<Map>(name).close();
      final file = File('${dir.path}/$name.hive');
      final whole = file.readAsBytesSync();
      file.writeAsBytesSync(List.generate(64, (i) => (i * 37 + 5) % 256));
      final backup = seedBackup();
      await expectLater(delete(), throwsA(isA<HiveWipeIncomplete>()));
      expect(backup.existsSync(), isTrue);
      expect(await FailureJournal.getWipeState(), isNot('completed'));
      // Readable again: the retry erases the rest.
      file.writeAsBytesSync(whole);
      await AccountErasureUi.state.value.retry!();
      expect(AccountErasureUi.state.value.failed, isFalse);
      expect(File('${dir.path}/$name.hive').existsSync(), isFalse);
    });

    test('the guest area has only an old record: it stays', () async {
      await seedOwn();
      final box = await open(FinanceRepository.assetsBoxName);
      final row = {'id': theirs, FinanceOwnerEnvelope.key: 'guest'};
      await box.put(theirs, row);
      final backup = seedBackup();
      await delete();
      expect(backup.existsSync(), isTrue);
      expect((await open(FinanceRepository.assetsBoxName)).toMap(), {
        theirs: row,
      });
    });

    test('a choice made as a guest is nobody else: the whole phone is '
        'erased', () async {
      await seedOwn();
      await (await open(financePrefsBoxName)).put(
        FinanceOwnerEnvelope.qualifiedKey(
          FinanceOwnerRefs.guest,
          'budget_methodology',
        ),
        'flat',
      );
      seedBackup();
      await delete();
      expectWholePhoneErased();
    });

    for (final closed in [false, true]) {
      test(
        'the day total the app noted for the guest is nobody else: the '
        'whole phone is erased (${closed ? 'closed' : 'open'} box)',
        () async {
          await FinanceRepository().ensureYesterdaySnapshot();
          final box = await open(FinanceRepository.snapshotsBoxName);
          expect(box.keys.single, startsWith('o:guest|'));
          await seedOwn();
          if (closed) await box.close();
          seedBackup();
          await delete();
          expectWholePhoneErased();
        },
      );
    }

    for (final name in [
      FinanceRepository.assetsBoxName,
      FinanceRepository.entriesBoxName,
    ]) {
      test('a day total beside a record of the guest in $name: both stay, and '
          'so do the backups', () async {
        await FinanceRepository().ensureYesterdaySnapshot();
        final totals = await open(FinanceRepository.snapshotsBoxName);
        final before = totals.toMap();
        await seedOwn();
        final row = {'id': theirs, FinanceOwnerEnvelope.key: 'guest'};
        await (await open(name)).put(theirs, row);
        final backup = seedBackup();
        await delete();
        expect(backup.existsSync(), isTrue);
        expect((await open(name)).toMap(), {theirs: row});
        expect(totals.toMap(), before);
      });
    }

    test('a deletion that is cut and tried again keeps them', () async {
      await seedOwn();
      const name = FinanceRepository.assetsBoxName;
      final (key, value) = oldRecords[name]!;
      await (await open(name)).put(key, value);
      final backup = seedBackup();
      await db().customStatement(
        'CREATE TRIGGER cut BEFORE DELETE ON records '
        "BEGIN SELECT RAISE(ABORT, 'synthetic'); END",
      );
      await expectLater(delete(), throwsA(anything));
      expect(AccountErasureUi.state.value.failed, isTrue);
      await db().customStatement('DROP TRIGGER cut');
      await AccountErasureUi.state.value.retry!();
      expect(backup.existsSync(), isTrue);
      await expectOnlyOwnGone({name});
    });

    test('a deletion finished at the next start keeps them', () async {
      await seedOwn();
      const name = FinanceRepository.assetsBoxName;
      final (key, value) = oldRecords[name]!;
      await (await open(name)).put(key, value);
      await (await open(name)).close();
      final backup = seedBackup();
      await FailureJournal.setWipeState('$accountDeletionGonePrefix$own');
      await signIn();
      await container
          .read(accountDeletionServiceProvider)
          .resolvePendingDeletion(documentsDir: dir);
      expect(await FailureJournal.getWipeState(), 'completed');
      expect(backup.existsSync(), isTrue);
      await expectOnlyOwnGone({name});
    });

    for (final account in [true, false]) {
      test('a box that does not open counts as somebody else '
          '(${account ? 'account' : 'guest'})', () async {
        const name = FinanceRepository.assetsBoxName;
        await seedBoxes(account ? own : ScopeService.guestScope);
        await (await open(name)).close();
        final file = File('${dir.path}/$name.hive');
        final damaged = List.generate(64, (i) => (i * 37 + 5) % 256);
        file.writeAsBytesSync(damaged);
        final backup = seedBackup();
        await expectLater(account ? delete() : erase(), throwsA(anything));
        expect(file.readAsBytesSync(), damaged);
        expect(backup.existsSync(), isTrue);
      });
    }

    for (final closed in [false, true]) {
      test('nobody else: the whole phone is erased '
          '(${closed ? 'closed' : 'open'} boxes)', () async {
        await seedOwn();
        // Of nobody known: goes with the last person, as before.
        await (await open(
          FinanceRepository.assetsBoxName,
        )).put('old', {'id': 'old'});
        if (closed) {
          for (final name in [
            FinanceRepository.assetsBoxName,
            FinanceRepository.snapshotsBoxName,
            FinanceBridgeJournal.boxName,
            financePrefsBoxName,
          ]) {
            await (await open(name)).close();
          }
          for (final name in _entryPerPerson) {
            await (name == HiveService.restoreIntentBoxName
                    ? Hive.box<Map>(name)
                    : Hive.box<dynamic>(name))
                .close();
          }
        }
        seedBackup();
        await delete();
        expectWholePhoneErased();
      });
    }

    group('what stands under another name or none', () {
      const store = GratitudeJournalStore();
      const day = '2026-02-01';
      const plain = FlutterSecureStorage();
      String line(int n) => 'gratitude_${day}_l$n';
      String recordKey(String ref) => surfaceKey(FinanceOwnerRefs.guest, ref);

      /// A sentence told as a guest, by its [ref].
      Future<void> tellAsGuest(String ref) async {
        final written = await container
            .read(captureCandidateStoreProvider)
            .write(
              CaptureCandidate(
                kind: CandidateKind.water,
                raw: ref,
                amount: 250,
                unit: 'ml',
                date: DateTime(2026, 1, 2),
                provenance: SourceProvenance(
                  source: CaptureSource.userManual,
                  sourceRef: ref,
                  createdAt: DateTime(2026, 1, 2),
                  confidence: 1,
                ),
              ).confirm(DateTime(2026, 1, 2)),
              ownerRef: FinanceOwnerRefs.guest,
            );
        expect(written.outcome, CandidateWriteOutcome.written);
      }

      Future<Set<String>> told() async => {
        for (final c
            in await container
                .read(captureCandidateStoreProvider)
                .confirmedFor(FinanceOwnerRefs.guest))
          c.raw,
      };

      Future<void> putEntry(String scope, String ref) async {
        final id = '${recordKey(ref)}-hydration_ml';
        await (await mapBox(
          HealthEntryStore.boxName,
        )).put('$scope::$id', {'id': id});
      }

      /// A mood, coffee, workout or step count carries the key in its data.
      Future<void> putCell(String scope, String ref) async {
        ScopeService.setCurrentUserId(
          scope == ScopeService.guestScope ? null : scope,
        );
        await container
            .read(brainRepositoryProvider)
            .upsertCell(
              Cell(
                id: 'cell-$scope-$ref',
                family: CellFamily.values.first,
                domain: LifeDomain.values.first,
                kind: 'note',
                label: ref,
                data: {
                  'refs': [recordKey(ref)],
                },
                occurredAt: DateTime(2026, 1, 2),
                recordedAt: DateTime(2026, 1, 2),
                provenance: Provenance.userStated,
              ),
            );
        ScopeService.setCurrentUserId(null);
      }

      Future<void> putMovement(
        String owner,
        String ref, {
        bool deleted = false,
      }) => db()
          .into(db().financeTransactions)
          .insert(
            FinanceTransactionsCompanion.insert(
              id: recordKey(ref),
              ownerRef: Value(owner),
              date: '2026-01-02',
              type: 'expense',
              amount: 1,
              category: 'food',
              createdAt: DateTime(2026),
              updatedAt: DateTime(2026),
              deletedAt: Value(deleted ? DateTime(2026, 1, 3) : null),
            ),
          );

      /// Records that moved into the account, each told as a guest.
      Future<void> tellClaimed() async {
        await tellAsGuest('entry');
        await putEntry(own, 'entry');
        await tellAsGuest('cell');
        await putCell(own, 'cell');
        await tellAsGuest('deleted');
        await putMovement('acct:$own', 'deleted', deleted: true);
      }

      /// Told by whoever uses the phone without an account.
      Future<void> tellGuests() async {
        await tellAsGuest('guest entry');
        await putEntry(ScopeService.guestScope, 'guest entry');
        await tellAsGuest('guest cell');
        await putCell(ScopeService.guestScope, 'guest cell');
        await tellAsGuest('guest movement');
        await putMovement(FinanceOwnerRefs.guest, 'guest movement');
        // Both hold the record: a move that kept the guest's copy.
        await tellAsGuest('both');
        await putEntry(own, 'both');
        await putEntry(ScopeService.guestScope, 'both');
        await tellAsGuest('both, a cell');
        await putEntry(own, 'both, a cell');
        await putCell(ScopeService.guestScope, 'both, a cell');
        await tellAsGuest('both, a movement');
        await putEntry(own, 'both, a movement');
        await putMovement(FinanceOwnerRefs.guest, 'both, a movement');
        await tellAsGuest('no record');
      }

      const guests = {
        'guest entry',
        'guest cell',
        'guest movement',
        'both',
        'both, a cell',
        'both, a movement',
        'no record',
      };

      test('the sentences of records that moved into the account go with it; '
          'the ones of the guest stay', () async {
        await seedOwn();
        await db().delete(db().captureCandidates).go();
        await tellClaimed();
        await tellGuests();
        expect(await told(), {'entry', 'cell', 'deleted', ...guests});
        await delete();
        expect(await told(), guests);
      });

      test('day records that cannot be read: nothing is taken and the '
          'deletion does not count as done', () async {
        await seedOwn();
        await tellAsGuest('no record');
        await (await mapBox(HealthEntryStore.boxName)).close();
        await expectLater(delete(), throwsA(anything));
        expect(await told(), {'no record'});
        expect(
          keysOf(HiveService.allAccountScopedBoxNames.first),
          contains('$own::$_mark'),
        );
      });

      test('they are nobody else: the whole phone is erased', () async {
        await seedOwn();
        await tellClaimed();
        final backup = seedBackup();
        await delete();
        expect(backup.existsSync(), isFalse);
        expectWholePhoneErased();
      });

      test('a sentence of the guest alone keeps the phone', () async {
        await seedOwn();
        await tellClaimed();
        await tellAsGuest('no record');
        final backup = seedBackup();
        await delete();
        expect(backup.existsSync(), isTrue);
        expect(await told(), {'no record'});
      });

      test('a deletion that is cut takes them the second time', () async {
        await seedOwn();
        await tellClaimed();
        await tellGuests();
        await db().customStatement(
          'CREATE TRIGGER cut BEFORE DELETE ON capture_candidates '
          "WHEN OLD.owner_ref = 'guest' "
          "BEGIN SELECT RAISE(ABORT, 'synthetic'); END",
        );
        await expectLater(delete(), throwsA(anything));
        // What tells whose they are is still there.
        expect(
          (await mapBox(HealthEntryStore.boxName)).keys,
          contains('$own::${recordKey('entry')}-hydration_ml'),
        );
        await db().customStatement('DROP TRIGGER cut');
        await AccountErasureUi.state.value.retry!();
        expect(AccountErasureUi.state.value.failed, isFalse);
        expect(await told(), guests);
      });

      Future<void> write(String? user, List<String> lines) async {
        ScopeService.setCurrentUserId(user);
        await store.writeDay(day, lines);
        ScopeService.setCurrentUserId(null);
      }

      for (final guest in [true, false]) {
        final (me, them) = guest ? (null, 'user-b') : (own, null);
        Future<void> eraseMe() async => guest ? await erase() : await delete();

        test('gratitude lines (${guest ? 'guest' : 'account'}): the own ones '
            'go, the ones of others, of nobody known and the ones somebody '
            'changed stay', () async {
          await seedBoxes(ScopeService.guestScope);
          await seedBoxes('user-b');
          await seedBoxes(own);
          await plain.write(key: line(3), value: 'of before');
          await write(me, ['mine', '', 'of before']);
          await write(them, ['mine', 'theirs', 'of before']);
          await store.writeDay('2026-02-02', ['', '', '']);
          ScopeService.setCurrentUserId(me);
          await store.writeDay('2026-02-03', ['begun by me', '', '']);
          ScopeService.setCurrentUserId(them);
          await store.writeDay('2026-02-03', ['changed by them', '', '']);
          ScopeService.setCurrentUserId(null);

          ScopeService.setCurrentUserId(them);
          await store.writeDay('2026-02-04', ['begun by them', '', '']);
          ScopeService.setCurrentUserId(me);
          await store.writeDay('2026-02-04', ['changed by me', '', '']);
          ScopeService.setCurrentUserId(null);

          await eraseMe();

          expect((await store.readDay('2026-02-04')).first, 'changed by me');
          expect(await store.readDay(day), ['', 'theirs', 'of before']);
          expect((await store.readDay('2026-02-03')).first, 'changed by them');
        });

        test("a line of others put back by an undo stays theirs "
            '(${guest ? 'guest' : 'account'} erased)', () async {
          await seedBoxes(ScopeService.guestScope);
          await seedBoxes('user-b');
          await seedBoxes(own);
          // One of somebody known, one written before owners were noted.
          await plain.write(key: line(2), value: 'of before');
          await write(them, ['theirs', 'of before', '']);
          await write(me, ['', '', '']);
          await write(me, ['theirs', 'of before', '']);
          await eraseMe();
          expect(await store.readDay(day), ['theirs', 'of before', '']);
        });

        test(
          'words written after the same ones of others were deleted stay '
          'when those are erased (${guest ? 'guest' : 'account'} erased)',
          () async {
            await seedBoxes(ScopeService.guestScope);
            await seedBoxes('user-b');
            await seedBoxes(own);
            await write(me, ['same', '', '']);
            await write(them, ['', '', '']);
            await write(them, ['same', '', '']);
            await eraseMe();
            expect((await store.readDay(day)).first, 'same');
          },
        );

        test('a correction that could not be saved leaves the line the own '
            '(${guest ? 'guest' : 'account'} erased)', () async {
          await seedBoxes(ScopeService.guestScope);
          await seedBoxes('user-b');
          await seedBoxes(own);
          await write(me, ['mine', '', '']);
          ScopeService.setCurrentUserId(me);
          await expectLater(
            const GratitudeJournalStore(
              secure: _OneLine(failWrite: true),
            ).writeDay(day, ['corrected', '', '']),
            throwsA(anything),
          );
          ScopeService.setCurrentUserId(null);
          await eraseMe();
          expect((await store.readDay(day)).first, '');
        });

        test('the same words written by both, one after the other, stay '
            '(${guest ? 'guest' : 'account'} erased)', () async {
          await seedBoxes(ScopeService.guestScope);
          await seedBoxes('user-b');
          await seedBoxes(own);
          await write(me, ['same', '', '']);
          await write(them, ['', '', '']);
          GratitudeJournalStore.resetSimMemory(); // the app starts again
          await write(them, ['same', '', '']);
          await eraseMe();
          expect((await store.readDay(day)).first, 'same');
        });

        test(
          'a line corrected by one and written again in the same words by '
          'the other stays (${guest ? 'guest' : 'account'} erased)',
          () async {
            for (final restarted in [false, true]) {
              AccountDeletionService.resetPendingForTesting();
              await seedBoxes(ScopeService.guestScope);
              await seedBoxes('user-b');
              await seedBoxes(own);
              await write(me, ['first', 'mine', '']);
              await write(me, ['same', 'mine, corrected', '']);
              await write(them, ['', 'mine, corrected', '']);
              if (restarted) GratitudeJournalStore.resetSimMemory();
              await write(them, ['same', 'mine, corrected', '']);
              await eraseMe();
              expect(await store.readDay(day), ['same', '', '']);
            }
          },
        );

        test('a manner chosen while an erase begins goes with it '
            '(${guest ? 'guest' : 'account'})', () async {
          final scope = me ?? ScopeService.guestScope;
          await seedBoxes('user-b');
          ScopeService.setCurrentUserId(me);
          // Earlier marks still being written: the choice waits for them.
          for (var i = 0; i < 40; i++) {
            unawaited(OwnMarks.note('user-b', {'place$i': 'x'}));
          }
          final choice = MentorPersonaService.setPersona(MentorPersona.tough);
          final erased = BackupLifecycle.wipe(
            () => OwnerTraces.erasePlaces(
              scope,
              () => HiveService.clearScopeData(scope),
            ),
          );
          await choice;
          await erased;
          expect(OwnMarks.of(scope), isEmpty);
          expect(MentorPersonaService.currentSync(), MentorPersona.calm);
          expect(OwnMarks.of('user-b'), hasLength(40));
        });

        test("the mentor's manner (${guest ? 'guest' : 'account'}): the own "
            'choice goes, the one of others stays', () async {
          Future<void> choose(String? user, MentorPersona persona) async {
            ScopeService.setCurrentUserId(user);
            await MentorPersonaService.setPersona(persona);
            ScopeService.setCurrentUserId(null);
          }

          final (tough, stoic) = (MentorPersona.tough, MentorPersona.stoic);
          for (final (mine, theirs, left) in [
            ([tough], null, MentorPersona.calm),
            ([tough], stoic, stoic),
            ([tough], tough, tough),
            ([tough, stoic], null, MentorPersona.calm),
            ([tough, stoic], stoic, stoic),
            ([tough, stoic], tough, tough),
          ]) {
            AccountDeletionService.resetPendingForTesting();
            await seedBoxes(ScopeService.guestScope);
            await seedBoxes('user-b');
            await seedBoxes(own);
            await HiveService.deleteSecureSetting('mentor_persona_id');
            for (final persona in mine) {
              await choose(me, persona);
            }
            if (theirs != null) await choose(them, theirs);
            await eraseMe();
            expect(MentorPersonaService.currentSync(), left);
          }
        });
      }

      test('a line that cannot be read holds back only itself, and the '
          'deletion does not count as done until it went', () async {
        await seedBoxes('user-b');
        await seedBoxes(own);
        await write(own, ['mine', '', '']);
        final real = FlutterSecureStoragePlatform.instance;
        FlutterSecureStoragePlatform.instance = _Unreadable(real, line(1));
        await expectLater(delete(), throwsA(anything));
        for (final name in HiveService.allAccountScopedBoxNames) {
          if (name == PersonalMetaBox.boxName) continue;
          expect(
            keysOf(name).where((k) => '$k'.startsWith('$own::')),
            isEmpty,
            reason: name,
          );
        }
        FlutterSecureStoragePlatform.instance = real;
        expect(await plain.read(key: line(1)), 'mine');
        await AccountErasureUi.state.value.retry!();
        expect(AccountErasureUi.state.value.failed, isFalse);
        expect(await plain.read(key: line(1)), isNull);
        expect(OwnMarks.of(own), isEmpty);
      });

      test('a line written and deleted leaves nothing that counts as a '
          'person', () async {
        await write(null, ['mine', '', '']);
        await write(null, ['', '', '']);
        expect(OwnedBoxes.holdsOthers(PersonalMetaBox.boxName, own), isFalse);
      });

      Future<void> journal(String id, String owner, String recordId) => db()
          .into(db().writeJournals)
          .insert(
            WriteJournalsCompanion.insert(
              journalId: id,
              ts: 1,
              source: 'user',
              origin: 'manual',
              kind: 'health_entry',
              op: 'update',
              recordId: recordId,
              occurredAt: 1,
              status: 'applied',
              stepCount: 1,
              schemaVersion: 1,
              inverseEnc: Uint8List.fromList([1, 2, 3]),
              ownerRef: Value(owner),
            ),
          );

      Future<Map<String, bool>> kept() async => {
        for (final r in await db().select(db().writeJournals).get())
          r.journalId: r.inverseEnc.isNotEmpty,
      };

      test(
        'undo data that names no owner goes with the record it names',
        () async {
          await putEntry(ScopeService.guestScope, 'mine');
          await putEntry('user-b', 'theirs');
          await putEntry(ScopeService.guestScope, 'both');
          await putEntry('user-b', 'both');
          await putMovement(FinanceOwnerRefs.guest, 'money');
          await putMovement(other, 'their money');
          String id(String ref) => '${recordKey(ref)}-hydration_ml';
          await journal('mine', '', id('mine'));
          await journal('theirs', '', id('theirs'));
          await journal('both', '', id('both'));
          await journal('money', '', recordKey('money'));
          await journal('their money', '', recordKey('their money'));
          await journal('unknown', '', 'gone');
          await erase();
          expect(await kept(), {
            'mine': false,
            'theirs': true,
            'both': true,
            'money': false,
            'their money': true,
            'unknown': true,
          });
        },
      );

      test('undo data the guest left of a record that moved goes with the '
          'account', () async {
        await seedBoxes('user-b');
        await putEntry(own, 'moved');
        await putEntry(ScopeService.guestScope, 'guest');
        String id(String ref) => '${recordKey(ref)}-hydration_ml';
        await journal('moved', 'guest', id('moved'));
        await journal('guest', 'guest', id('guest'));
        await journal('theirs', other, id('theirs'));
        await delete();
        expect(await kept(), {'moved': false, 'guest': true, 'theirs': true});
      });

      for (final key in [
        HiveService.chatPendingNotesKeyFor('user-b'),
        HiveService.chatRawDraftsKeyFor('user-b'),
      ]) {
        test('the other one has only unsent chat text here '
            '(${key.split('::').first}): it stays', () async {
          await seedOwn();
          await Hive.box<dynamic>('secure_settings').put(key, theirs);
          final backup = seedBackup();
          await delete();
          expect(backup.existsSync(), isTrue);
          expect(HiveService.readSecureSetting(key), theirs);
        });
      }

      test('a "yes" of before the first deletion holds: what was closed then '
          'and turns out to be the own does not take the backups', () async {
        await seedOwn();
        await OwnedBoxes.byName(HealthEntryStore.boxName)?.openBox.close();
        if (Hive.isBoxOpen(PersonalMetaBox.boxName)) {
          await PersonalMetaBox.store.openBox.close();
        }
        final backup = seedBackup();
        await delete();
        expect(backup.existsSync(), isTrue);
      });

      test('a box that has only its staging file is not read', () async {
        for (final name in _entryPerPerson) {
          await (name == HiveService.restoreIntentBoxName &&
                  Hive.isBoxOpen(name)
              ? Hive.box<Map>(name).deleteFromDisk()
              : Hive.deleteBoxFromDisk(name));
        }
        expect(await OnePerPersonBoxes.anyUnread(), isFalse);
        File(
          '${dir.path}/${TodayFocusBox.boxName}__enc.hive',
        ).writeAsBytesSync([1]);
        expect(await OnePerPersonBoxes.anyUnread(), isTrue);
      });
    });
  });
}

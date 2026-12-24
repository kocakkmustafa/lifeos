@Timeout(Duration(minutes: 3))
library;

import 'dart:io';
import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lifeos/app/private_data_boundary.dart';
import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/database_file_wipe.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/app_health_logger.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/finance_rules_service.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/finance/finance_rule.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/models/education/education_task_item.dart';
import 'package:lifeos/features/education/data/repositories/education_task_repository.dart';
import 'package:lifeos/features/education/data/repositories/education_task_entity_repository.dart';
import 'package:lifeos/features/education/data/repositories/education_tracker_repository.dart';
import 'package:lifeos/features/education/data/repositories/education_plan_repository.dart';
import 'package:lifeos/features/education/data/repositories/education_settings_repository.dart';
import 'package:lifeos/features/education/data/repositories/routine_template_repository.dart';
import 'package:lifeos/features/education/data/repositories/daily_task_progress_repository.dart';
import 'package:lifeos/features/education/domain/entities/education_task_entity.dart';
import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/entities/education_plan.dart';
import 'package:lifeos/features/education/domain/entities/education_settings.dart';
import 'package:lifeos/features/education/domain/entities/routine_template.dart';
import 'package:lifeos/domain/models/education/daily_task_progress.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/lifecenter/data/models/lifecenter_models.dart';
import 'package:lifeos/features/lifecenter/data/repositories/lifecenter_repository.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/health/data/models/med_management_model.dart';
import 'package:lifeos/features/health/data/models/health_timeseries_models.dart';
import 'package:lifeos/features/health/data/repositories/health_repository_v2.dart';
import 'package:lifeos/features/life/data/repositories/quarterly_plan_repository.dart';
import 'package:lifeos/features/life/domain/models/quarterly_plan_models.dart';
import 'package:lifeos/features/health/data/models/nutrition_plan_model.dart';
import 'package:lifeos/features/health/data/models/routine_model.dart';
import 'package:lifeos/features/health/data/models/training_program_model.dart';
import 'package:lifeos/features/health/providers/health_management_providers.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/capture_event_store.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/data/repositories/lifestyle_repository.dart';
import 'package:lifeos/features/today/domain/models/lifestyle_factor_model.dart';
import 'package:lifeos/features/today/presentation/screens/lifestyle_journal_screen.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/features/chat/chat_page.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import '../../helpers/consent_fixtures.dart';

// Yük altında (tam test koşusu) gerçek-zaman korumaları ve test zaman aşımı
// gevşektir; sahte saat davranışı değişmez. LIFE-QA-10.
const _loadSafeGuard = Duration(seconds: 30);

class _DeletionAuth extends Fake implements AuthService {
  String? userId = 'erasure-owner';
  int deleteCalls = 0;
  Object? deleteFailure;
  final signOutEntered = Completer<void>();
  Completer<void>? signOutRelease;
  @override
  AuthUser? get currentUser => userId == null
      ? null
      : AuthUser(id: userId!, email: 'fixture@example.test');
  @override
  Future<void> deleteAccount({String? idempotencyKey}) async {
    deleteCalls++;
    if (deleteFailure case final failure?) throw failure;
  }

  @override
  Future<void> signOut() async {
    if (!signOutEntered.isCompleted) signOutEntered.complete();
    await signOutRelease?.future;
    userId = null;
  }
}

class _DelayedMedicationRead extends HealthRepositoryV2Impl {
  final entered = Completer<void>();
  final release = Completer<void>();
  @override
  Future<List<MedicationRecord>> getMedications() async {
    final snapshot = await super.getMedications();
    entered.complete();
    await release.future;
    return snapshot;
  }
}

class _UnusedCaptureSinks extends Fake implements QuickCaptureSinks {}

class _DelayedHealthPlatform extends HealthPlatformServiceStub {
  Completer<void>? permissionEntered;
  Completer<void>? permissionRelease;
  Completer<void>? stepsEntered;
  Completer<void>? stepsRelease;
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> requestPermissions(
    List<HealthDataType> types,
  ) async {
    if (permissionEntered != null && !permissionEntered!.isCompleted) {
      permissionEntered!.complete();
      await permissionRelease!.future;
    }
    return {for (final type in types) type: HealthPermissionStatus.authorized};
  }

  @override
  Future<Map<HealthDataType, HealthPermissionStatus>> checkPermissions(
    List<HealthDataType> types,
  ) async => {
    for (final type in types) type: HealthPermissionStatus.authorized,
  };

  @override
  Future<int> fetchSteps(DateTime from, DateTime to) async {
    if (stepsEntered != null && !stepsEntered!.isCompleted) {
      stepsEntered!.complete();
      await stepsRelease!.future;
    }
    return 1234;
  }
}

class _DelayedCaptureApply extends QuickCaptureApplyService {
  _DelayedCaptureApply() : super(_UnusedCaptureSinks());
  final entered = Completer<void>();
  final release = Completer<int>();
  @override
  Future<int> apply(
    List<CapturedEntry> entries,
    DateTime date, {
    String? currencyCode,
  }) {
    entered.complete();
    return release.future;
  }

  // L2-040: the capture commit writes each capture once per key.
  @override
  Future<bool> applyOnce(
    CapturedEntry e,
    DateTime date, {
    required String key,
    String? currencyCode,
  }) async {
    entered.complete();
    return await release.future > 0;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late ProviderContainer container;
  late BrainDatabase brain;
  late _DeletionAuth auth;
  late _DelayedCaptureApply capture;
  late _DelayedHealthPlatform healthPlatform;
  bool failDelete = false;
  bool failHive = false;
  bool failProviderCredential = false;
  bool incompleteProviderCredential = false;
  int providerCredentialCalls = 0;
  int databaseDeleteCalls = 0;
  final now = DateTime(2026, 9, 13);
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 17 + 9) % 256));

  MedManagementModel med(String id) => MedManagementModel(
    id: id,
    name: 'private-med-$id',
    type: 'med',
    dose: 'private-dose',
    createdAt: now,
    updatedAt: now,
  );
  NutritionPlanModel nutrition(String id) => NutritionPlanModel(
    id: id,
    name: 'private-food-$id',
    type: 'daily',
    notes: 'private-note',
    createdAt: now,
    updatedAt: now,
  );
  TrainingProgramModel training(String id) => TrainingProgramModel(
    id: id,
    name: 'private-program-$id',
    type: 'strength',
    notes: 'private-note',
    createdAt: now,
    updatedAt: now,
  );
  RoutineModel routine(String id) => RoutineModel(
    id: id,
    name: 'private-routine-$id',
    type: 'daily',
    notes: 'private-note',
    createdAt: now,
    updatedAt: now,
  );

  ProviderContainer createContainer({
    bool fileBacked = false,
  }) => ProviderContainer(
    overrides: [
      ...consentOverrides(granted: {ConsentPurpose.health}),
      ...persistentBrainOverrides(
        brain,
        reopen: fileBacked
            ? () async => BrainOpenResult(
                BrainDatabase(
                  NativeDatabase(File('${directory.path}/brain.sqlite')),
                ),
                BrainStorageMode
                    .inMemoryFallback, // Test-only plain SQLite, not native cipher proof.
              )
            : null,
      ),
      authServiceProvider.overrideWithValue(auth),
      healthPlatformServiceProvider.overrideWithValue(healthPlatform),
      quickCaptureApplyProvider.overrideWith((ref) => capture),
      aiAvailableProvider.overrideWith((ref) async => false),
      appDatabaseProvider.overrideWith((ref) {
        final db = AppDatabase.forTesting(
          fileBacked
              ? NativeDatabase(
                  File('${directory.path}/lifeos_encrypted.sqlite'),
                )
              : NativeDatabase.memory(),
        );
        ref.onDispose(db.close);
        return db;
      }),
      accountDeletionServiceProvider.overrideWith(
        (ref) => AccountDeletionService(
          ref,
          deleteProviderCredentials: () async {
            providerCredentialCalls++;
            if (failProviderCredential) {
              throw StateError('private-provider-credential');
            }
            if (incompleteProviderCredential) {
              return [
                const ProviderDeletionReceipt(
                  provider: ProviderId.coinGecko,
                  localDenyDurable: true,
                  runtimeDenied: true,
                  secureBytesRemoved: false,
                  bindingRemoved: false,
                  retryFrom: ProviderDeletionPhase.secureRemoval,
                ),
              ];
            }
            return [
              for (final provider in ProviderId.values)
                ProviderDeletionReceipt(
                  provider: provider,
                  localDenyDurable: true,
                  runtimeDenied: true,
                  secureBytesRemoved: true,
                  bindingRemoved: true,
                  retryFrom: ProviderDeletionPhase.complete,
                ),
            ];
          },
          resetEncryptionKeys: () async {},
          deleteSyncKeys: (_) async {},
          clearWidget: () async {},
          cancelNotifications: () async {},
          deleteDatabaseFiles: (dir) async {
            databaseDeleteCalls++;
            if (failDelete) throw StateError('fixture-file-delete-failure');
            return DatabaseFileWipe.deleteAll(documentsDir: dir);
          },
          wipeHiveScope: (id) async {
            if (failHive) throw StateError('fixture-Hive-delete-failure');
            ScopeService.setCurrentUserId(id);
            await HiveService.clearAllUserData();
          },
        ),
      ),
    ],
  );

  setUp(() async {
    AccountErasureUi.resetForTesting();
    failDelete = false;
    failHive = false;
    failProviderCredential = false;
    incompleteProviderCredential = false;
    providerCredentialCalls = 0;
    databaseDeleteCalls = 0;
    auth = _DeletionAuth();
    capture = _DelayedCaptureApply();
    healthPlatform = _DelayedHealthPlatform();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    directory = await Directory.systemTemp.createTemp('lifeos_private_erase_');
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting(directory.path, cipher: cipher);
    ScopeService.setCurrentUserId('erasure-owner');
    brain = BrainDatabase(NativeDatabase.memory());
    container = createContainer();
  });

  tearDown(() async {
    container.dispose();
    await brain.close();
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    await directory.delete(recursive: true);
  });

  // INTERNAL BARRIER FIXTURE: the production recovery command does not own
  // AccountErasureUi. This explicit fixture supplies its shell and registers the
  // real composition-root resource. It proves these internal pieces together,
  // not a full-device recovery UI entry point or account-purge authorization.
  Future<void> fullDeviceWipeFixture() async {
    container.read(privateDataErasureProvider);
    AccountErasureUi.hold();
    AccountErasureUi.begin(fullDeviceWipeFixture);
    var completed = false;
    try {
      await SecureWipeService.wipeAllData(
        documentsDir: directory,
        tempDir: Directory('${directory.path}/cache'),
        supportDir: directory,
      );
      // A synthetic post-recovery boot, after the real wipe, makes positive
      // fresh-write controls possible. All paths remain under systemTemp.
      await HiveService.initForTesting(directory.path, cipher: cipher);
      ScopeService.setCurrentUserId('erasure-owner');
      await container.pump();
      completed = true;
    } finally {
      AccountErasureUi.finish(completed);
      AccountErasureUi.release();
    }
  }

  test(
    'late native health permission cannot reconnect an erased profile',
    () async {
      healthPlatform.permissionEntered = Completer<void>();
      healthPlatform.permissionRelease = Completer<void>();
      final old = container.read(healthSyncProvider.notifier);
      final pending = old.connect().then<Object?>(
        (value) => value,
        onError: (Object error) => error,
      );
      await healthPlatform.permissionEntered!.future;
      await fullDeviceWipeFixture();
      healthPlatform.permissionRelease!.complete();
      final result = await pending;
      expect(HiveService.readSecureSetting('health_connected'), isNot(true));
      expect(result, isFalse);
      final fresh = container.read(healthSyncProvider.notifier);
      expect(await fresh.connect(), isTrue);
      expect(container.read(healthSyncProvider).dailyData?.steps, 1234);
    },
  );

  test(
    'late native health snapshot is dropped without touching a disposed notifier',
    () async {
      final old = container.read(healthSyncProvider.notifier);
      expect(await old.connect(), isTrue);
      healthPlatform.stepsEntered = Completer<void>();
      healthPlatform.stepsRelease = Completer<void>();
      final pending = old.syncNow().then<Object?>(
        (_) => null,
        onError: (Object error) => error,
      );
      await healthPlatform.stepsEntered!.future;
      await fullDeviceWipeFixture();
      healthPlatform.stepsRelease!.complete();
      expect(await pending, isNull);
      expect(await old.getLastSyncData(now), isNull);
      final fresh = container.read(healthSyncProvider.notifier);
      expect(container.read(healthSyncProvider).dailyData, isNull);
      expect(await fresh.connect(), isTrue);
      expect(container.read(healthSyncProvider).dailyData?.steps, 1234);
    },
  );

  test(
    'full-device recovery removes legacy private and unrelated preferences',
    () async {
      // Full-device recovery is not account erasure: every preference except
      // the wipe-state marker goes (PrivatePreferencesErasure fullDevice). The
      // real theme lives in the erased Hive app-meta box, not in preferences.
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user.persona', 'parent');
      await prefs.setStringList('user.persona.dashboards', ['Health']);
      await prefs.setInt('user.persona.selectedAt', 1);
      await prefs.setString(
        'sb-fixture-auth-token',
        'synthetic-obsolete-session',
      );
      await prefs.setString(
        'integrity_last_failure_type',
        'private-legacy-error',
      );
      await prefs.setString('appearance', 'dark');
      await fullDeviceWipeFixture();
      await prefs.reload();
      expect(
        prefs.getKeys().difference({FailureJournal.wipeStatePreferenceKey}),
        isEmpty,
      );
      expect(
        prefs.getString(FailureJournal.wipeStatePreferenceKey),
        'completed',
      );
    },
  );

  for (final fullAccount in [false, true]) {
    test(
      'both duplicate untrusted account commands reject before effects (account=$fullAccount)',
      () async {
        auth.userId = 'untrusted-other-account';
        await container.read(memoryFactsProvider.notifier).add('retained-fact');
        final beforeFacts = container.read(memoryFactsProvider);
        final beforeUi = AccountErasureUi.state.value;
        final beforeRevision = BackupLifecycle.erasureRevision;
        final service = container.read(accountDeletionServiceProvider);
        Future<Object> start() => fullAccount
            ? service.deleteAccountAndWipe(documentsDir: directory)
            : service.wipeLocalDevice(
                userId: 'erasure-owner',
                documentsDir: directory,
              );
        await Future.wait([
          expectLater(start(), throwsA(isA<AccountOwnerPurgeUnavailable>())),
          expectLater(start(), throwsA(isA<AccountOwnerPurgeUnavailable>())),
        ]);
        expect(identical(AccountErasureUi.state.value, beforeUi), isTrue);
        expect(BackupLifecycle.erasureRevision, beforeRevision);
        expect(container.read(memoryFactsProvider), same(beforeFacts));
        expect(auth.currentUser?.id, 'untrusted-other-account');
        expect(auth.deleteCalls, 0);
        expect(auth.signOutEntered.isCompleted, isFalse);
        expect(providerCredentialCalls, 0);
        expect(databaseDeleteCalls, 0);
        expect(AccountErasureUi.state.value.busy, isFalse);
        expect(AccountErasureUi.state.value.failed, isFalse);
      },
    );
  }

  MedicationRecord medication(String id) => MedicationRecord(
    id: id,
    name: 'private-medication-$id',
    dosage: 'private-dose',
    startDate: now,
  );

  test(
    'old health-v2 whole-list writer cannot repopulate medication',
    () async {
      final old = HealthRepositoryV2Impl();
      await old.saveMedication(medication('seed'));
      await fullDeviceWipeFixture();
      await expectLater(
        old.saveMedication(medication('stale')),
        throwsA(isA<BackupOperationCancelled>()),
      );
      final fresh = HealthRepositoryV2Impl();
      expect(await fresh.getMedications(), isEmpty);
      await fresh.saveMedication(medication('fresh'));
      expect((await fresh.getMedications()).map((e) => e.id), ['fresh']);
    },
  );

  test('delayed health-v2 read cannot restore its pre-erasure list', () async {
    await HealthRepositoryV2Impl().saveMedication(medication('seed'));
    final old = _DelayedMedicationRead();
    final rejected = expectLater(
      old.saveMedication(medication('late')),
      throwsA(isA<BackupOperationCancelled>()),
    );
    await old.entered.future;
    await fullDeviceWipeFixture();
    old.release.complete();
    await rejected;
    expect(await HealthRepositoryV2Impl().getMedications(), isEmpty);
  });

  test('old quarterly repository cannot reacquire a clean box', () async {
    final old = QuarterlyPlanRepository();
    final plan = QuarterlyPlan(
      id: 'private-plan',
      title: 'private-title',
      startDate: now,
      endDate: now.add(const Duration(days: 84)),
    );
    await fullDeviceWipeFixture();
    await expectLater(
      old.savePlan(plan),
      throwsA(isA<BackupOperationCancelled>()),
    );
    final fresh = QuarterlyPlanRepository();
    expect(await fresh.getAllPlans(), isEmpty);
    await fresh.savePlan(plan.copyWith(id: 'fresh', title: 'new-plan'));
    expect((await fresh.getAllPlans()).map((p) => p.id), ['fresh']);
  });

  test(
    'global logger handle loses old private entries and cannot persist late errors',
    () async {
      final old = container.read(appHealthLoggerProvider);
      old.logError('fixture', 'private-old-error', null, null);
      await Future<void>.delayed(Duration.zero);
      expect(old.entries, isNotEmpty);
      await fullDeviceWipeFixture();
      old.logError('fixture', 'private-late-error', null, null);
      await Future<void>.delayed(Duration.zero);
      expect(old.entries, isEmpty);
      expect(
        HiveService.getRecentLogs(200).toString(),
        isNot(contains('private-')),
      );
      final fresh = container.read(appHealthLoggerProvider);
      fresh.logError('fixture', 'fresh-diagnostic', null, null);
      await Future<void>.delayed(Duration.zero);
      expect(fresh.entries.single.message, 'fresh-diagnostic');
      expect(
        HiveService.getRecentLogs(200).toString(),
        contains('fresh-diagnostic'),
      );
    },
  );

  test(
    'internal full-device barrier: real Hive unlink failure and explicit retry',
    () async {
      await Hive.box<Map>(
        'vehicles_data',
      ).put('private', {'plate': 'private-plate'});
      final permission = await Process.run('chmod', ['0555', directory.path]);
      expect(permission.exitCode, 0);
      try {
        await expectLater(
          fullDeviceWipeFixture(),
          throwsA(isA<HiveWipeIncomplete>()),
        );
        expect(AccountErasureUi.state.value.failed, isTrue);
      } finally {
        final restored = await Process.run('chmod', ['0755', directory.path]);
        expect(restored.exitCode, 0);
      }
      await fullDeviceWipeFixture();
      expect(Hive.box<Map>('vehicles_data').get('private'), isNull);
      expect(AccountErasureUi.state.value.failed, isFalse);
    },
  );

  Future<void> drive(
    WidgetTester tester,
    Future<void> Function() action,
  ) async {
    var done = false;
    Object? failure;
    StackTrace? stack;
    await tester.runAsync(() async {
      unawaited(
        action().then(
          (_) {
            done = true;
          },
          onError: (Object e, StackTrace s) {
            failure = e;
            stack = s;
            done = true;
          },
        ),
      );
    });
    for (var i = 0; i < 150 && !done; i++) {
      await tester.pump();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
    }
    expect(
      done,
      isTrue,
      reason: 'the real IO and UI-detachment barrier must finish',
    );
    if (failure != null) Error.throwWithStackTrace(failure!, stack!);
  }

  for (final locale in ['en', 'tr']) {
    testWidgets(
      'internal full-device barrier: $locale sohbet (LIFE-UI-12): silme sonrası geç kayıt sonucu düşer',
      (tester) async {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: PrivateDataBoundary(
              locale: Locale(locale),
              child: MaterialApp(
                locale: Locale(locale),
                theme: buildAppTheme(),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: const ChatPage(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(ChatPage)),
        )!;
        expect(l10n.localeName, locale);
        await tester.enterText(
          find.byKey(const ValueKey('chat-input')),
          locale == 'tr' ? 'su 500 ml' : 'water 500 ml',
        );
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('chat-send')));
        await tester.pumpAndSettle();
        // L2-056: the note is stored before its card comes, a real write.
        final approve = find.text(l10n.chatApprove);
        for (var i = 0; i < 300 && approve.evaluate().isEmpty; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 10)),
          );
          await tester.pumpAndSettle();
        }
        expect(approve, findsOneWidget);
        await tester.runAsync(() => tester.tap(approve));
        await drive(tester, () => capture.entered.future);
        await drive(tester, fullDeviceWipeFixture);
        await tester.pumpAndSettle();
        // Keep this UI-callback test independent of Hive's fake-async lazy-open
        // queue. Production logging has an already-open path as well.
        await tester.runAsync(
          () => EncryptedBoxOpener.open(captureEventsBoxName),
        );
        await tester.runAsync(() async {
          capture.release.complete(1);
        });
        // The post-apply callback was registered before the confirmation sheet;
        // flush both that fake-async turn and the real encrypted file open.
        for (var i = 0; i < 8; i++) {
          await tester.pump();
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
        }
        await tester.pumpAndSettle();
        expect(
          Hive.isBoxOpen(captureEventsBoxName)
              ? Hive.box(captureEventsBoxName).length
              : 0,
          0,
          reason:
              'a removed private screen must not append to the fresh event log',
        );
        await drive(
          tester,
          () => logCaptureEvent(
            parsed: 1,
            unknownCount: 0,
            lowConfidence: 0,
            removedByUser: 0,
            written: 1,
          ),
        );
        expect(
          Hive.isBoxOpen(captureEventsBoxName),
          isTrue,
          reason: 'positive control: real event persistence must be working',
        );
        expect(Hive.box(captureEventsBoxName).length, 1);
        expect(
          tester
              .widget<TextField>(find.byKey(const ValueKey('chat-input')))
              .controller!
              .text,
          isEmpty,
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  for (final language in ['en', 'tr']) {
    for (final failureMode in ['file', 'partial-Hive']) {
      testWidgets(
        'internal full-device barrier: $language $failureMode IO failure and retry',
        (tester) async {
          await tester.runAsync(
            () => container
                .read(memoryFactsProvider.notifier)
                .add('private-before-failure'),
          );
          final screen = Consumer(
            builder: (context, ref, _) => Scaffold(
              body: Text(
                ref.watch(memoryFactsProvider).isEmpty
                    ? 'fresh-private-state'
                    : 'private-before-failure',
              ),
            ),
          );
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: PrivateDataBoundary(
                locale: Locale(language),
                child: MaterialApp(home: screen),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(find.text('private-before-failure'), findsOneWidget);
          if (failureMode == 'file') {
            await tester.runAsync(
              () => File(
                '${directory.path}/lifeos_drift.sqlite.backup',
              ).writeAsString('synthetic-private-database'),
            );
          }
          final permission = await tester.runAsync(
            () => Process.run('chmod', ['0555', directory.path]),
          );
          expect(permission!.exitCode, 0);
          try {
            await drive(tester, () async {
              await expectLater(
                fullDeviceWipeFixture(),
                throwsA(
                  failureMode == 'file'
                      ? isA<FileSystemException>()
                      : isA<HiveWipeIncomplete>(),
                ),
              );
            });
          } finally {
            final restored = await tester.runAsync(
              () => Process.run('chmod', ['0755', directory.path]),
            );
            expect(restored!.exitCode, 0);
          }
          await tester.pumpAndSettle();
          expect(AccountErasureUi.state.value.failed, isTrue);
          expect(find.text('private-before-failure'), findsNothing);
          expect(find.text('fresh-private-state'), findsNothing);
          final retry = find.byType(FilledButton);
          final l10n = AppLocalizations.of(tester.element(retry))!;
          expect(l10n.localeName, language);
          expect(
            find.text(l10n.settingsAccountDeleteFailedSnack(l10n.genericError)),
            findsOneWidget,
          );
          await tester.runAsync(() => tester.tap(retry));
          await drive(tester, () async {
            while (AccountErasureUi.state.value.busy ||
                AccountErasureUi.state.value.failed) {
              await Future<void>.delayed(const Duration(milliseconds: 1));
            }
          });
          await tester.pumpAndSettle();
          expect(AccountErasureUi.state.value.failed, isFalse);
          expect(find.text('fresh-private-state'), findsOneWidget);
          expect(container.read(memoryFactsProvider), isEmpty);
          expect(tester.takeException(), isNull);
          await tester.pumpWidget(const SizedBox.shrink());
        },
      );
    }
  }

  // ACCOUNT CONTRACT: an untrusted target (the authenticated user is not the
  // current scope) is rejected before remote/provider/local work. These
  // scenarios preserve the mounted tree and unsaved draft. The successful
  // account-only path is covered in account_deletion_service_test.dart.
  Future<void> expectAccountRejected() async {
    auth.userId = 'untrusted-other-account';
    final beforeUi = AccountErasureUi.state.value;
    final beforeRevision = BackupLifecycle.erasureRevision;
    final beforeFacts = container.read(memoryFactsProvider);
    await expectLater(
      container
          .read(accountDeletionServiceProvider)
          .deleteAccountAndWipe(documentsDir: directory),
      throwsA(isA<AccountOwnerPurgeUnavailable>()),
    );
    expect(AccountErasureUi.state.value, same(beforeUi));
    expect(BackupLifecycle.erasureRevision, beforeRevision);
    expect(container.read(memoryFactsProvider), same(beforeFacts));
    expect(auth.currentUser?.id, 'untrusted-other-account');
    expect(auth.deleteCalls, 0);
    expect(auth.signOutEntered.isCompleted, isFalse);
    expect(providerCredentialCalls, 0);
    expect(databaseDeleteCalls, 0);
    auth.userId = 'erasure-owner';
  }

  Future<BuildContext> mountAccountDraft(
    WidgetTester tester,
    String locale,
  ) async {
    BuildContext? oldContext;
    // Real Hive IO: outside runAsync its completion waits on a fake-async pump
    // that the awaiting body never issues.
    await tester.runAsync(
      () => container
          .read(memoryFactsProvider.notifier)
          .add('private-before-delete'),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: PrivateDataBoundary(
          locale: Locale(locale),
          child: MaterialApp(
            locale: Locale(locale),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) {
                oldContext ??= context;
                return const Scaffold(
                  body: Column(
                    children: [Text('private-before-delete'), TextField()],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'unsaved-private-draft');
    return oldContext!;
  }

  void expectAccountDraft(WidgetTester tester, BuildContext oldContext) {
    expect(oldContext.mounted, isTrue);
    expect(find.text('private-before-delete'), findsOneWidget);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'unsaved-private-draft',
    );
    expect(AccountErasureUi.state.value.busy, isFalse);
    expect(AccountErasureUi.state.value.failed, isFalse);
    expect(AccountErasureUi.state.value.remoteDeletionUnconfirmed, isFalse);
    expect(find.byType(FilledButton), findsNothing);
    expect(find.textContaining('fixture@example.test'), findsNothing);
    expect(find.textContaining('private-token'), findsNothing);
    expect(tester.takeException(), isNull);
  }

  for (final locale in ['en', 'tr']) {
    testWidgets(
      '$locale unavailable owner purge preserves draft before remote failure',
      (tester) async {
        auth.deleteFailure = StateError('fixture@example.test private-token');
        final oldContext = await mountAccountDraft(tester, locale);
        await drive(tester, expectAccountRejected);
        await tester.pumpAndSettle();
        expectAccountDraft(tester, oldContext);
        final l10n = AppLocalizations.of(
          tester.element(find.byType(TextField)),
        )!;
        expect(l10n.localeName, locale);
        expect(
          find.text(l10n.settingsRemoteDeletionUnconfirmedTitle),
          findsNothing,
        );
        // Clearing a remote fault does not grant an owner purge on a new attempt.
        auth.deleteFailure = null;
        await drive(tester, expectAccountRejected);
        await tester.pumpAndSettle();
        expectAccountDraft(tester, oldContext);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  for (final locale in ['en', 'tr']) {
    for (final preflight in ['throws', 'incomplete']) {
      for (final remoteFails in [false, true]) {
        testWidgets(
          '$locale owner purge rejects before provider $preflight and remote '
          '${remoteFails ? 'failure' : 'success'}; draft survives repeated attempt',
          (tester) async {
            auth.deleteFailure = remoteFails
                ? StateError('fixture@example.test private-remote-token')
                : null;
            failProviderCredential = preflight == 'throws';
            incompleteProviderCredential = preflight == 'incomplete';
            final oldContext = await mountAccountDraft(tester, locale);
            await drive(tester, expectAccountRejected);
            await tester.pumpAndSettle();
            expectAccountDraft(tester, oldContext);
            final l10n = AppLocalizations.of(
              tester.element(find.byType(TextField)),
            )!;
            expect(l10n.localeName, locale);
            expect(find.textContaining('private-remote-token'), findsNothing);
            expect(
              find.textContaining('private-provider-credential'),
              findsNothing,
            );
            failProviderCredential = false;
            incompleteProviderCredential = false;
            await drive(tester, expectAccountRejected);
            await tester.pumpAndSettle();
            expectAccountDraft(tester, oldContext);
            await tester.pumpWidget(const SizedBox.shrink());
          },
        );
      }
    }
  }

  testWidgets(
    'owner preflight rejection has no destructive local retry or remote notice',
    (tester) async {
      auth.deleteFailure = StateError('private-remote-error');
      failDelete = true;
      failHive = true;
      final oldContext = await mountAccountDraft(tester, 'en');
      await drive(tester, expectAccountRejected);
      await tester.pumpAndSettle();
      expectAccountDraft(tester, oldContext);
      expect(find.text('Online account deletion not confirmed'), findsNothing);
      expect(find.textContaining('private-remote-error'), findsNothing);
      failDelete = false;
      failHive = false;
      await drive(tester, expectAccountRejected);
      await tester.pumpAndSettle();
      expectAccountDraft(tester, oldContext);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets(
    'owner preflight rejection never enters sign-out or detaches the private UI',
    (tester) async {
      auth.signOutRelease = Completer<void>();
      final oldContext = await mountAccountDraft(tester, 'en');
      await drive(tester, expectAccountRejected);
      await tester.pumpAndSettle();
      expectAccountDraft(tester, oldContext);
      expect(auth.signOutEntered.isCompleted, isFalse);
      expect(find.text('Online account deletion not confirmed'), findsNothing);
      auth.signOutRelease!.complete();
      expect(auth.currentUser?.id, 'erasure-owner');
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  test(
    'real main/Brain database files close, erase and reopen with new persistent data',
    () async {
      container.dispose();
      await brain.close();
      brain = BrainDatabase(
        NativeDatabase(File('${directory.path}/brain.sqlite')),
      );
      container = createContainer(fileBacked: true);
      final oldMain = container.read(appDatabaseProvider);
      await oldMain.customStatement(
        "INSERT INTO onboarding_states (id, module_statuses) VALUES (1, 'private-config')",
      );
      final oldBrain = container.read(brainRepositoryProvider);
      final cell = Cell(
        id: 'old',
        family: CellFamily.entity,
        domain: LifeDomain.health,
        kind: 'allergy',
        label: 'private-allergy',
        provenance: Provenance.userStated,
        occurredAt: now,
        recordedAt: now,
      );
      await oldBrain.upsertCell(cell);
      expect(await oldBrain.cellCount(), 1);
      expect(
        await (oldMain.select(oldMain.onboardingStates)).get(),
        hasLength(1),
      );
      final beforeDatabaseFiles = [
        for (final name in DatabaseFileWipe.fileNames)
          if (await File('${directory.path}/$name').exists())
            File('${directory.path}/$name'),
      ];
      expect(beforeDatabaseFiles.length, greaterThanOrEqualTo(2));
      await fullDeviceWipeFixture();
      // The real resource reopens Brain before returning. File absence at this
      // point is not a truthful deletion oracle; retain empty-row, stale-handle
      // and persistent fresh-write readbacks below. The retired deletion-count
      // receipt is an explicit gap, not manufactured by this fixture.
      final freshMain = container.read(appDatabaseProvider);
      final freshBrain = container.read(brainRepositoryProvider);
      expect(
        await (freshMain.select(freshMain.onboardingStates)).get(),
        isEmpty,
      );
      expect(await freshBrain.cellCount(), 0);
      await expectLater(oldBrain.cellCount(), throwsA(isA<Exception>()));
      await expectLater(
        oldMain.customSelect('SELECT 1').get(),
        throwsA(anything),
      );
      await freshMain.customStatement(
        "INSERT INTO onboarding_states (id, module_statuses) VALUES (1, 'fresh-config')",
      );
      await freshBrain.upsertCell(
        Cell(
          id: 'new',
          family: cell.family,
          domain: cell.domain,
          kind: cell.kind,
          label: 'fresh-allergy',
          provenance: cell.provenance,
          occurredAt: now,
          recordedAt: now,
        ),
      );
      container.dispose();
      await freshMain.close();
      await Future<void>.delayed(Duration.zero);
      final reopenedBrain = BrainDatabase(
        NativeDatabase(File('${directory.path}/brain.sqlite')),
      );
      final reopenedMain = AppDatabase.forTesting(
        NativeDatabase(File('${directory.path}/lifeos_encrypted.sqlite')),
      );
      try {
        expect(
          (await reopenedBrain.select(reopenedBrain.cells).get()).single.id,
          'new',
        );
        expect(
          (await reopenedMain.select(reopenedMain.onboardingStates).get())
              .single
              .moduleStatuses,
          'fresh-config',
        );
      } finally {
        await reopenedBrain.close();
        await reopenedMain.close();
      }
      container = ProviderContainer();
    },
  );

  for (final language in ['en', 'tr']) {
    testWidgets(
      'internal full-device barrier: $language lifestyle screen erases',
      (tester) async {
        await tester.runAsync(
          () => LifestyleRepository().save(
            LifestyleFactor(
              date: DateTime.now(),
              caffeineCups: 9,
              notes: 'private-lifestyle-note',
            ),
          ),
        );
        await tester.binding.setSurfaceSize(const Size(430, 1000));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: PrivateDataBoundary(
              child: MaterialApp(
                locale: Locale(language),
                theme: buildAppTheme(),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                home: const LifestyleJournalScreen(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final note = find.byKey(const ValueKey('lifestyle-note'));
        await tester.scrollUntilVisible(
          note,
          450,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('private-lifestyle-note'), findsOneWidget);
        late Future<void> wiping;
        await tester.runAsync(() async {
          wiping = fullDeviceWipeFixture();
          // Fixture orchestration has marked busy; the real resource waits for a frame.
          while (!AccountErasureUi.state.value.busy) {
            await Future<void>.delayed(Duration.zero);
          }
        });
        await tester.pump();
        await tester.runAsync(() => wiping);
        await tester.pumpAndSettle();
        // LIFE-UI-04: read-only screen; erased entry is gone from the screen.
        expect(find.text('private-lifestyle-note'), findsNothing);
        expect(find.byKey(const ValueKey('lifestyle-note')), findsNothing);
        expect(LifestyleRepository().getToday(), isNull);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  test(
    'wipe drains a real daily-entry box opening and rejects its late payload',
    () async {
      // Simulate a feature reopening its closed, encrypted box after a pause.
      await Hive.box<Map>('health_daily_entries').close();
      final repo = container.read(dailyEntryRepositoryProvider);
      final entered = Completer<void>();
      final release = Completer<void>();
      EncryptedBoxOpener.debugCipherProvider = () async {
        if (!entered.isCompleted) {
          entered.complete();
          await release.future;
        }
        return cipher;
      };
      final saved = repo.addEntry(
        DailyEntry(date: now, trackerType: 'water_ml', value: 123),
      );
      final rejected = expectLater(
        saved,
        throwsA(isA<BackupOperationCancelled>()),
      );
      await entered.future.timeout(_loadSafeGuard);
      var completed = false;
      final wiping = fullDeviceWipeFixture().then((_) {
        completed = true;
      });
      await Future<void>.delayed(Duration.zero);
      expect(completed, isFalse);
      release.complete();
      await rejected;
      await wiping;
      final fresh = container.read(dailyEntryRepositoryProvider);
      await fresh.ensureBoxOpen();
      expect(fresh.listEntriesByDate(now), isEmpty);
      await fresh.addEntry(
        DailyEntry(date: now, trackerType: 'water_ml', value: 250),
      );
      expect(fresh.listEntriesByDate(now).single.value, 250);
    },
  );

  ({
    String box,
    Future<void> Function(String) write,
    Future<List<String>> Function() read,
  })
  featureHandle(String kind) {
    switch (kind) {
      case 'education-entity':
        final repo = EducationTaskEntityRepository();
        return (
          box: EducationTaskEntityRepository.boxName,
          write: (id) async {
            await repo.add(
              EducationTaskEntity(id: id, title: 'private-$id', createdAt: now),
            );
          },
          read: () async {
            await repo.ensureBoxOpen();
            return repo.listAll().map((e) => e.id).toList();
          },
        );
      case 'education-tracker':
        final repo = EducationTrackerRepository();
        return (
          box: EducationTrackerRepository.boxName,
          write: (id) async {
            await repo.add(
              EducationTracker(
                id: id,
                title: 'private-$id',
                type: EducationTrackerType.reading,
                goal: const TrackerGoal(),
                metadata: TrackerMetadata(startDate: now),
              ),
            );
          },
          read: () async {
            await repo.ensureBoxOpen();
            return repo.listAll().map((e) => e.id).toList();
          },
        );
      case 'education-plan':
        final repo = EducationPlanRepository();
        return (
          box: EducationPlanRepository.boxName,
          write: (id) async {
            await repo.save(EducationPlan(id: id, date: now));
          },
          read: () async {
            await repo.ensureBoxOpen();
            return repo.listAll().map((e) => e.id).toList();
          },
        );
      case 'education-template':
        final repo = RoutineTemplateRepository();
        return (
          box: RoutineTemplateRepository.boxName,
          write: (id) async {
            await repo.save(WeeklyRoutineTemplate(id: id, name: 'private-$id'));
          },
          read: () async {
            await repo.ensureBoxOpen();
            return repo.listAll().map((e) => e.id).toList();
          },
        );
      case 'education-settings':
        final repo = EducationSettingsRepository();
        return (
          box: EducationSettingsRepository.boxName,
          write: (id) async {
            await repo.save(
              EducationSettings(typicalSessionMinutes: id == 'fresh' ? 42 : 99),
            );
          },
          read: () async {
            final value = (await repo.get()).typicalSessionMinutes;
            return value == null ? [] : [value == 42 ? 'fresh' : 'old'];
          },
        );
      case 'education-progress':
        final repo = DailyTaskProgressRepository();
        return (
          box: DailyTaskProgressRepository.boxName,
          write: (id) async {
            await repo.addProgress(
              DailyTaskProgress(
                id: id,
                taskId: 'private-task',
                date: now,
                updatedAt: now,
              ),
            );
          },
          read: () async {
            await repo.ensureBoxOpen();
            return repo.listByDate(now).map((e) => e.id).toList();
          },
        );
      case 'education':
        final repo = EducationTaskRepository(FixedClock(now));
        return (
          box: EducationTaskRepository.boxName,
          write: (id) async {
            await repo.addTask(
              EducationTaskItem(
                id: id,
                title: 'private-task-$id',
                createdAt: now,
              ),
            );
          },
          read: () async {
            await repo.ensureBoxOpen();
            return repo.listAllTasks().map((e) => e.id).toList();
          },
        );
      case 'finance-entry':
        final repo = FinanceRepository();
        return (
          box: FinanceRepository.entriesBoxName,
          write: (id) async {
            await repo.addEntry(
              DailyFinanceEntry(
                id: id,
                date: now,
                type: FinanceEntryType.expense,
                amount: 42,
                note: 'private-finance-$id',
              ),
            );
          },
          read: () async {
            await repo.ensureBoxOpen();
            return repo.listEntriesByDate(now).map((e) => e.id).toList();
          },
        );
      case 'habit':
        final repo = HabitRepository();
        return (
          box: HabitRepository.habitsBoxName,
          write: (id) async {
            await repo.addHabit(Habit(id: id, name: 'private-habit-$id'));
          },
          read: () async => (await repo.getHabits()).map((e) => e.id).toList(),
        );
      default:
        final repo = LifeCenterRepository();
        return (
          box: LifeCenterRepository.entriesBoxName,
          write: (id) async {
            await repo.addEntry(
              LifeCenterEntry(id: id, date: now, text: 'private-center-$id'),
            );
          },
          read: () async {
            await repo.ensureBoxOpen();
            return repo.listEntriesByDate(now).map((e) => e.id).toList();
          },
        );
    }
  }

  for (final kind in [
    'education',
    'finance-entry',
    'habit',
    'lifecenter',
    'education-entity',
    'education-tracker',
    'education-plan',
    'education-template',
    'education-settings',
    'education-progress',
  ]) {
    for (final warmed in [false, true]) {
      test(
        'old $kind handle (warm=$warmed) cannot reopen erased storage',
        () async {
          final old = featureHandle(kind);
          if (warmed) await old.write('seed');
          await fullDeviceWipeFixture();
          await expectLater(
            Future.sync(() => old.write('stale')),
            throwsA(isA<BackupOperationCancelled>()),
          );
          final fresh = featureHandle(kind);
          expect(await fresh.read(), isEmpty);
          await fresh.write('fresh');
          expect(await fresh.read(), ['fresh']);
        },
      );
    }
    test('real delayed $kind encrypted open drains before erasure', () async {
      final old = featureHandle(kind);
      if (Hive.isBoxOpen(old.box)) await Hive.box<Map>(old.box).close();
      final entered = Completer<void>();
      final release = Completer<void>();
      EncryptedBoxOpener.debugCipherProvider = () async {
        if (!entered.isCompleted) {
          entered.complete();
          await release.future;
        }
        return cipher;
      };
      final rejected = expectLater(
        old.write('late'),
        throwsA(isA<BackupOperationCancelled>()),
      );
      await entered.future.timeout(_loadSafeGuard);
      var completed = false;
      final wiping = fullDeviceWipeFixture().then((_) {
        completed = true;
      });
      await (() async {
        while (!BackupLifecycle.isWiping) {
          await Future<void>.delayed(Duration.zero);
        }
      })().timeout(_loadSafeGuard);
      expect(completed, isFalse);
      release.complete();
      await rejected;
      await wiping;
      final fresh = featureHandle(kind);
      expect(await fresh.read(), isEmpty);
      await fresh.write('fresh');
      expect(await fresh.read(), ['fresh']);
    });
  }

  for (final kind in [
    'meds',
    'nutrition',
    'training',
    'routine',
    'daily',
    'finance',
    'memory',
  ]) {
    test(
      'captured $kind repository cannot write erased payload after wipe',
      () async {
        late Future<Object?> Function() oldWrite;
        switch (kind) {
          case 'meds':
            final repo = container.read(medsManagementRepoProvider);
            oldWrite = () async {
              await repo.saveAll([med('stale')]);
              return null;
            };
          case 'nutrition':
            final repo = container.read(nutritionManagementRepoProvider);
            oldWrite = () async {
              await repo.saveAll([nutrition('stale')]);
              return null;
            };
          case 'training':
            final repo = container.read(trainingManagementRepoProvider);
            oldWrite = () async {
              await repo.saveAll([training('stale')]);
              return null;
            };
          case 'routine':
            final repo = container.read(routineManagementRepoProvider);
            oldWrite = () async {
              await repo.saveAll([routine('stale')]);
              return null;
            };
          case 'daily':
            final repo = container.read(dailyEntryRepositoryProvider);
            await repo.ensureBoxOpen();
            oldWrite = () => repo.addEntry(
              DailyEntry(date: now, trackerType: 'sleep_tst_min', value: 431),
            );
          case 'finance':
            final service = container.read(financeRulesServiceProvider);
            oldWrite = () => service.add(
              name: 'stale',
              field: FinanceRuleField.merchant,
              op: FinanceRuleOp.equals,
              value: 'private-merchant',
            );
          case 'memory':
            final service = container.read(memoryFactsServiceProvider);
            oldWrite = () => service.add(content: 'private-stale-medical-fact');
        }
        await fullDeviceWipeFixture();
        await expectLater(
          Future.sync(oldWrite),
          throwsA(isA<BackupOperationCancelled>()),
        );
      },
    );
  }

  for (final kind in ['meds', 'nutrition', 'training', 'routine']) {
    test(
      'same-container $kind cache erased and fresh add never restores old list',
      () async {
        switch (kind) {
          case 'meds':
            await container
                .read(medsManagementProvider.notifier)
                .add(med('old'));
            expect(container.read(medsManagementProvider).items, hasLength(1));
          case 'nutrition':
            await container
                .read(nutritionManagementProvider.notifier)
                .add(nutrition('old'));
            expect(
              container.read(nutritionManagementProvider).plans,
              hasLength(1),
            );
          case 'training':
            await container
                .read(trainingManagementProvider.notifier)
                .add(training('old'));
            expect(
              container.read(trainingManagementProvider).programs,
              hasLength(1),
            );
          case 'routine':
            await container
                .read(routineManagementProvider.notifier)
                .add(routine('old'));
            expect(
              container.read(routineManagementProvider).routines,
              hasLength(1),
            );
        }
        await fullDeviceWipeFixture();
        switch (kind) {
          case 'meds':
            expect(container.read(medsManagementProvider).items, isEmpty);
            await container
                .read(medsManagementProvider.notifier)
                .add(med('new'));
            expect(
              container
                  .read(medsManagementRepoProvider)
                  .load()
                  .map((e) => e.id),
              ['new'],
            );
          case 'nutrition':
            expect(container.read(nutritionManagementProvider).plans, isEmpty);
            await container
                .read(nutritionManagementProvider.notifier)
                .add(nutrition('new'));
            expect(
              container
                  .read(nutritionManagementRepoProvider)
                  .load()
                  .map((e) => e.id),
              ['new'],
            );
          case 'training':
            expect(
              container.read(trainingManagementProvider).programs,
              isEmpty,
            );
            await container
                .read(trainingManagementProvider.notifier)
                .add(training('new'));
            expect(
              container
                  .read(trainingManagementRepoProvider)
                  .load()
                  .map((e) => e.id),
              ['new'],
            );
          case 'routine':
            expect(container.read(routineManagementProvider).routines, isEmpty);
            await container
                .read(routineManagementProvider.notifier)
                .add(routine('new'));
            expect(
              container
                  .read(routineManagementRepoProvider)
                  .load()
                  .map((e) => e.id),
              ['new'],
            );
        }
      },
    );
  }

  test(
    'finance rule cache empty without manual refresh after actual wipe',
    () async {
      await container
          .read(financeRulesProvider.notifier)
          .add(
            name: 'private-rule',
            field: FinanceRuleField.merchant,
            op: FinanceRuleOp.equals,
            value: 'private-merchant',
          );
      expect(container.read(financeRulesProvider), hasLength(1));
      await fullDeviceWipeFixture();
      expect(container.read(financeRulesProvider), isEmpty);
    },
  );

  test(
    'memory facts and unconfirmed delete snapshot cannot survive wipe',
    () async {
      final old = container.read(memoryFactsProvider.notifier);
      await old.add('private-medical-fact');
      final id = container.read(memoryFactsProvider).single.id;
      await fullDeviceWipeFixture();
      // A stale screen can still hold the old notifier across its await.
      var deleteCompleted = false;
      late final bool removed;
      try {
        removed = await old.delete(id);
        deleteCompleted = true;
      } catch (_) {}
      if (deleteCompleted) expect(removed, isFalse);
      await container.read(memoryFactsProvider.notifier).refresh();
      expect(container.read(memoryFactsProvider), isEmpty);
    },
  );

  test(
    'all loaded health date families are erased without onboarding water refresh',
    () async {
      final repo = container.read(dailyEntryRepositoryProvider);
      await repo.ensureBoxOpen();
      for (final date in [now, now.subtract(const Duration(days: 1))]) {
        await repo.addEntry(
          DailyEntry(date: date, trackerType: 'sleep_tst_min', value: 431),
        );
        expect(container.read(healthEntriesProvider(date)), hasLength(1));
      }
      await fullDeviceWipeFixture();
      for (final date in [now, now.subtract(const Duration(days: 1))]) {
        expect(container.read(healthEntriesProvider(date)), isEmpty);
      }
    },
  );

  test(
    'boot-owned persistent Brain is erased and fresh repository remains usable',
    () async {
      final repo = container.read(brainRepositoryProvider);
      await repo.upsertCell(
        Cell(
          id: 'private-cell',
          family: CellFamily.entity,
          domain: LifeDomain.health,
          kind: 'allergy',
          label: 'private-allergy',
          provenance: Provenance.userStated,
          occurredAt: now,
          recordedAt: now,
        ),
      );
      expect(await repo.cellCount(), 1);
      await fullDeviceWipeFixture();
      expect(await container.read(brainRepositoryProvider).cellCount(), 0);
      await expectLater(repo.cellCount(), throwsA(isA<Exception>()));
    },
  );
}

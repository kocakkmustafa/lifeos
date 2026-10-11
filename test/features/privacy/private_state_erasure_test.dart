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
import 'package:lifeos/features/today/widgets/capture_bar.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/data/repositories/lifestyle_repository.dart';
import 'package:lifeos/features/today/domain/models/lifestyle_factor_model.dart';
import 'package:lifeos/features/today/presentation/screens/lifestyle_journal_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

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
  Future<int> apply(List<CapturedEntry> entries, DateTime date, {
    String? currencyCode,
  }) {
    entered.complete();
    return release.future;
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

  Future<void> wipe() async {
    final receipt = await container
        .read(accountDeletionServiceProvider)
        .wipeLocalDevice(userId: 'erasure-owner', documentsDir: directory);
    expect(receipt.hiveWipeFailed, isFalse);
    await container.pump();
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
      await wipe();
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
      await wipe();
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
    'account wipe removes legacy private preferences without dropping unrelated preferences',
    () async {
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
      await wipe();
      await prefs.reload();
      expect(prefs.getKeys(), {'appearance'});
    },
  );

  for (final fullAccount in [false, true]) {
    test(
      'duplicate deletion is one logical request (account=$fullAccount)',
      () async {
        final service = container.read(accountDeletionServiceProvider);
        Future<Object> start() => fullAccount
            ? service.deleteAccountAndWipe(documentsDir: directory)
            : service.wipeLocalDevice(
                userId: 'erasure-owner',
                documentsDir: directory,
              );
        final first = start();
        final second = start();
        await Future.wait([first, second]);
        expect(identical(first, second), isTrue);
        expect(AccountErasureUi.state.value.generation, 1);
        if (fullAccount) expect(auth.deleteCalls, 1);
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
      await wipe();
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
    await wipe();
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
    await wipe();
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
      await wipe();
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
    'actual Hive filesystem failure is incomplete, then retry clears it',
    () async {
      await Hive.box<Map>(
        'vehicles_data',
      ).put('private', {'plate': 'private-plate'});
      final permission = await Process.run('chmod', ['0555', directory.path]);
      expect(permission.exitCode, 0);
      try {
        final receipt = await container
            .read(accountDeletionServiceProvider)
            .wipeLocalDevice(userId: 'erasure-owner', documentsDir: directory);
        expect(
          receipt.hiveWipeFailed,
          isTrue,
          reason: 'a denied on-disk erasure cannot be reported as complete',
        );
        expect(AccountErasureUi.state.value.failed, isTrue);
      } finally {
        final restored = await Process.run('chmod', ['0755', directory.path]);
        expect(restored.exitCode, 0);
      }
      await wipe();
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
      '$locale disposed CaptureBar cannot log a late result after wipe',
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
                home: const Scaffold(body: CaptureBar()),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final l10n = AppLocalizations.of(
          tester.element(find.byType(CaptureBar)),
        )!;
        expect(l10n.localeName, locale);
        await tester.enterText(find.byType(TextField), 'su 500');
        await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
        await tester.pumpAndSettle();
        await tester.runAsync(
          () => tester.tap(find.text(l10n.captureSheetApply(1))),
        );
        await drive(tester, () => capture.entered.future);
        await drive(tester, wipe);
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
          tester.widget<TextField>(find.byType(TextField)).controller!.text,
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
        '$language $failureMode failure hides private UI and retry completes',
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
          final service = container.read(accountDeletionServiceProvider);
          failDelete = failureMode == 'file';
          failHive = failureMode == 'partial-Hive';
          await drive(tester, () async {
            final operation = service.wipeLocalDevice(
              userId: 'erasure-owner',
              documentsDir: directory,
            );
            if (failDelete) {
              await expectLater(operation, throwsStateError);
            } else {
              expect((await operation).hiveWipeFailed, isTrue);
            }
          });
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
          failDelete = false;
          failHive = false;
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

  for (final locale in ['en', 'tr']) {
    testWidgets(
      '$locale remote deletion notice survives private UI detachment',
      (tester) async {
        auth.deleteFailure = StateError('fixture@example.test private-token');
        BuildContext? oldContext;
        final title = locale == 'tr'
            ? 'Hesabının silindiği doğrulanamadı'
            : 'Online account deletion not confirmed';
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: PrivateDataBoundary(
              locale: Locale(locale),
              child: MaterialApp(
                home: Builder(
                  builder: (context) {
                    oldContext ??= context;
                    return const Text('fresh-setup');
                  },
                ),
              ),
            ),
          ),
        );
        await drive(tester, () async {
          final receipt = await container
              .read(accountDeletionServiceProvider)
              .deleteAccountAndWipe(documentsDir: directory);
          expect(receipt.remoteSucceeded, isFalse);
          expect(receipt.localWipe.hiveWipeFailed, isFalse);
        });
        await tester.pumpAndSettle();
        expect(oldContext!.mounted, isFalse);
        expect(auth.currentUser, isNull);
        expect(AccountErasureUi.state.value.failed, isFalse);
        expect(find.text(title), findsOneWidget);
        expect(find.textContaining('fixture@example.test'), findsNothing);
        expect(find.textContaining('private-token'), findsNothing);
        expect(find.text('fresh-setup'), findsNothing);
        expect(auth.deleteCalls, 1);
        final close = find.byType(FilledButton);
        final l10n = AppLocalizations.of(tester.element(close))!;
        expect(l10n.localeName, locale);
        await tester.tap(close);
        await tester.pumpAndSettle();
        expect(find.text(title), findsNothing);
        expect(find.text('fresh-setup'), findsOneWidget);
        expect(
          auth.deleteCalls,
          1,
          reason: 'acknowledgement never retries remote deletion',
        );
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox.shrink());
      },
    );
  }

  for (final locale in ['en', 'tr']) {
    for (final preflight in ['throws', 'incomplete']) {
      for (final remoteFails in [false, true]) {
        testWidgets(
          '$locale provider preflight $preflight and remote '
          '${remoteFails ? 'failure' : 'success'} stays private until retry',
          (tester) async {
            auth.deleteFailure = remoteFails
                ? StateError('fixture@example.test private-remote-token')
                : null;
            failProviderCredential = preflight == 'throws';
            incompleteProviderCredential = preflight == 'incomplete';
            await tester.pumpWidget(
              UncontrolledProviderScope(
                container: container,
                child: PrivateDataBoundary(
                  locale: Locale(locale),
                  child: const MaterialApp(home: Text('private-before-delete')),
                ),
              ),
            );
            await drive(tester, () async {
              await expectLater(
                container
                    .read(accountDeletionServiceProvider)
                    .deleteAccountAndWipe(documentsDir: directory),
                throwsA(anything),
              );
            });
            await tester.pumpAndSettle();

            expect(auth.deleteCalls, 1);
            expect(providerCredentialCalls, 1);
            expect(databaseDeleteCalls, 0);
            expect(AccountErasureUi.state.value.failed, isTrue);
            expect(find.text('private-before-delete'), findsNothing);
            final retryButton = find.byType(FilledButton);
            final l10n = AppLocalizations.of(tester.element(retryButton))!;
            expect(l10n.localeName, locale);
            expect(
              find.text(
                l10n.settingsAccountDeleteFailedSnack(l10n.genericError),
              ),
              findsOneWidget,
            );
            expect(find.textContaining('private-remote-token'), findsNothing);
            expect(
              find.textContaining('private-provider-credential'),
              findsNothing,
            );

            failProviderCredential = false;
            incompleteProviderCredential = false;
            await tester.runAsync(() => tester.tap(retryButton));
            await drive(tester, () async {
              while (AccountErasureUi.state.value.busy ||
                  AccountErasureUi.state.value.failed) {
                await Future<void>.delayed(const Duration(milliseconds: 1));
              }
            });
            await tester.pumpAndSettle();
            expect(auth.deleteCalls, 1);
            expect(providerCredentialCalls, 2);
            expect(databaseDeleteCalls, 1);
            expect(AccountErasureUi.state.value.failed, isFalse);
            expect(
              AccountErasureUi.state.value.remoteDeletionUnconfirmed,
              remoteFails,
            );
            if (remoteFails) {
              expect(
                find.text(l10n.settingsRemoteDeletionUnconfirmedTitle),
                findsOneWidget,
              );
              expect(find.text('private-before-delete'), findsNothing);
              await tester.tap(find.text(l10n.close));
              await tester.pumpAndSettle();
            }
            expect(find.text('private-before-delete'), findsOneWidget);
            expect(tester.takeException(), isNull);
            await tester.pumpWidget(const SizedBox.shrink());
          },
        );
      }
    }
  }

  testWidgets('remote deletion notice waits for a failed local wipe retry', (
    tester,
  ) async {
    auth.deleteFailure = StateError('private-remote-error');
    failDelete = true;
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const PrivateDataBoundary(
          child: MaterialApp(home: Text('fresh-setup')),
        ),
      ),
    );
    await drive(tester, () async {
      await expectLater(
        container
            .read(accountDeletionServiceProvider)
            .deleteAccountAndWipe(documentsDir: directory),
        throwsStateError,
      );
    });
    await tester.pumpAndSettle();
    expect(AccountErasureUi.state.value.failed, isTrue);
    expect(find.text('Online account deletion not confirmed'), findsNothing);
    expect(find.text('fresh-setup'), findsNothing);
    final retry = find.byType(FilledButton);
    final l10n = AppLocalizations.of(tester.element(retry))!;
    expect(find.text(l10n.retry), findsOneWidget);
    failDelete = false;
    await tester.runAsync(() => tester.tap(retry));
    await drive(tester, () async {
      while (AccountErasureUi.state.value.busy ||
          AccountErasureUi.state.value.failed) {
        await Future<void>.delayed(const Duration(milliseconds: 1));
      }
    });
    await tester.pumpAndSettle();
    expect(find.text('Online account deletion not confirmed'), findsOneWidget);
    expect(find.textContaining('private-remote-error'), findsNothing);
    expect(find.text('fresh-setup'), findsNothing);
    expect(
      auth.deleteCalls,
      1,
      reason: 'local retry never repeats remote deletion',
    );
    await tester.tap(find.text(l10n.close));
    await tester.pumpAndSettle();
    expect(find.text('fresh-setup'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'account erasure keeps private UI detached until sign-out finishes',
    (tester) async {
      auth.signOutRelease = Completer<void>();
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const PrivateDataBoundary(
            child: MaterialApp(home: Text('normal-ui')),
          ),
        ),
      );
      late Future<AccountDeletionReceipt> deleting;
      await drive(tester, () async {
        deleting = container
            .read(accountDeletionServiceProvider)
            .deleteAccountAndWipe(documentsDir: directory);
        await auth.signOutEntered.future;
      });
      expect(AccountErasureUi.state.value.busy, isTrue);
      expect(find.text('normal-ui'), findsNothing);
      auth.signOutRelease!.complete();
      await drive(tester, () async {
        expect((await deleting).remoteSucceeded, isTrue);
      });
      await tester.pumpAndSettle();
      expect(AccountErasureUi.state.value.busy, isFalse);
      expect(find.text('normal-ui'), findsOneWidget);
      expect(find.text('Online account deletion not confirmed'), findsNothing);
      expect(auth.currentUser, isNull);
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
      final receipt = await container
          .read(accountDeletionServiceProvider)
          .wipeLocalDevice(userId: 'erasure-owner', documentsDir: directory);
      expect(receipt.databaseFilesDeleted, greaterThanOrEqualTo(2));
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
      '$language live lifestyle controller and hidden draft are erased',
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
        final field = find.byType(TextField);
        await tester.scrollUntilVisible(
          field,
          450,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          tester.widget<TextField>(field).controller!.text,
          'private-lifestyle-note',
        );
        late Future<void> wiping;
        await tester.runAsync(() async {
          wiping = wipe();
          // Let credential verification reach the UI-detachment barrier.
          while (!AccountErasureUi.state.value.busy) {
            await Future<void>.delayed(Duration.zero);
          }
        });
        await tester.pump();
        await tester.runAsync(() => wiping);
        await tester.pumpAndSettle();
        await tester.scrollUntilVisible(
          field,
          450,
          scrollable: find.byType(Scrollable).first,
        );
        expect(tester.widget<TextField>(field).controller!.text, isEmpty);
        expect(LifestyleRepository().getToday(), isNull);
        final l10n = AppLocalizations.of(tester.element(field))!;
        await tester.scrollUntilVisible(
          find.text(l10n.todayLifestyleSave),
          300,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.runAsync(
          () => tester.tap(find.text(l10n.todayLifestyleSave)),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pumpAndSettle();
        expect(LifestyleRepository().getToday()!.notes, isNull);
        expect(LifestyleRepository().getToday()!.caffeineCups, 0);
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
      await entered.future.timeout(const Duration(seconds: 5));
      var completed = false;
      final wiping = wipe().then((_) {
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
          await wipe();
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
      await entered.future.timeout(const Duration(seconds: 5));
      var completed = false;
      final wiping = wipe().then((_) {
        completed = true;
      });
      await (() async {
        while (!BackupLifecycle.isWiping) {
          await Future<void>.delayed(Duration.zero);
        }
      })().timeout(const Duration(seconds: 5));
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
        await wipe();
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
        await wipe();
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
      await wipe();
      expect(container.read(financeRulesProvider), isEmpty);
    },
  );

  test(
    'memory facts and unconfirmed delete snapshot cannot survive wipe',
    () async {
      final old = container.read(memoryFactsProvider.notifier);
      await old.add('private-medical-fact');
      final id = container.read(memoryFactsProvider).single.id;
      await wipe();
      // A stale screen can still hold the old notifier across its await.
      try {
        final removed = await old.delete(id);
        expect(removed, isFalse);
      } catch (_) {}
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
      await wipe();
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
      await wipe();
      expect(await container.read(brainRepositoryProvider).cellCount(), 0);
      await expectLater(repo.cellCount(), throwsA(isA<Exception>()));
    },
  );
}

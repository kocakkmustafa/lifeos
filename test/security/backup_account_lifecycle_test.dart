import 'dart:async';
import 'dart:io';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_models.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/drift_capture_candidate_store.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/features/finance/data/finance_owner_purge.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/backup_restore/backup_restore_screen.dart';
import 'package:lifeos/features/backup_restore/presentation/backup_restore_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

// R69: every file and account below is synthetic. Recovery filesystem paths
// are injected under systemTemp; secure storage is mocked. Account callbacks
// remain traps for the unavailable owner-purge preflight.
class _BackupPaths extends PathProviderPlatform {
  _BackupPaths(this.documents);

  final String documents;
  Completer<void>? entered;
  Completer<void>? release;

  @override
  Future<String?> getApplicationDocumentsPath() async {
    final gate = release;
    if (gate != null) {
      if (!entered!.isCompleted) entered!.complete();
      await gate.future;
    }
    return documents;
  }
}

// This fixture probe observes the real resource-close point after drain.
class _CloseProbe implements PrivateDataResource {
  _CloseProbe(this.onClose);
  final void Function() onClose;
  @override
  Future<void> closeForErasure() async => onClose();
  @override
  Future<void> reopenAfterErasure() async {}
  @override
  void invalidatePrivateState() {}
}

// LIFE-P0-06: oturumu açık hesap; remote silme sayılır, çıkış sayılır.
class _SignedInAuth implements AuthService {
  _SignedInAuth(String id) : _user = AuthUser(id: id, email: 'a@example.com');
  final AuthUser _user;
  int deleteCalls = 0;
  int signOutCalls = 0;
  @override
  AuthUser? get currentUser => _user;
  @override
  Stream<AuthUser?> get onAuthStateChange => const Stream.empty();
  @override
  Stream<void> get onPasswordRecovery => const Stream.empty();
  @override
  Future<AuthUser?> signInWithPassword({
    required String email,
    required String password,
    String? captchaToken,
  }) async => null;
  @override
  Future<AuthUser?> signUp({
    required String email,
    required String password,
    String? captchaToken,
  }) async => null;
  @override
  Future<void> resendSignupConfirmation({
    required String email,
    String? captchaToken,
  }) async {}
  @override
  Future<void> sendPasswordReset({
    required String email,
    String? captchaToken,
  }) async {}
  @override
  Future<void> updatePassword({required String newPassword}) async {}
  @override
  Future<void> signOut() async => signOutCalls++;
  @override
  Future<void> deleteAccount({String? idempotencyKey}) async => deleteCalls++;
}

List<ProviderDeletionReceipt> _credentialReceipts() => [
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory fixture;
  late Directory documents;
  late Directory cache;
  late PathProviderPlatform previousPaths;
  late _BackupPaths paths;
  late ProviderContainer container;
  late _CloseProbe closeProbe;
  var localEffectsStarted = false;
  final cipher = HiveAesCipher(List<int>.generate(32, (i) => i + 1));

  setUp(() async {
    AccountErasureUi.resetForTesting();
    fixture = await Directory.systemTemp.createTemp('lifeos_r69_backup_');
    documents = await Directory('${fixture.path}/documents').create();
    cache = await Directory('${fixture.path}/cache').create();
    previousPaths = PathProviderPlatform.instance;
    paths = _BackupPaths(documents.path);
    PathProviderPlatform.instance = paths;
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
    await HiveService.initForTesting('${fixture.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId('user-a');
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = 'ios';
    HiveService.debugBackupHomeDirectory = '${fixture.path}/external-home';
    await Directory(HiveService.debugBackupHomeDirectory!).create();
    await HiveService.writeSchemaVersion(4);
    await HiveService.writeTracker('owner-secret', {
      'id': 'owner-secret',
      'title': 'R69 synthetic private note',
      'sortOrder': 0,
    });
    localEffectsStarted = false;
    closeProbe = _CloseProbe(() => localEffectsStarted = true);
    PrivateDataResources.register(closeProbe);
    container = ProviderContainer(
      overrides: [
        accountDeletionServiceProvider.overrideWith(
          (ref) => AccountDeletionService(
            ref,
            deleteProviderCredentials: () async => _credentialReceipts(),
            closeDatabase: () async {
              localEffectsStarted = true;
            },
            resetEncryptionKeys: () async {},
            deleteSyncKeys: (_) async {},
            clearWidget: () async {},
            cancelNotifications: () async {},
            // Finance purge is covered with real storage elsewhere.
            purgeFinanceOwner: (_) async => 0,
          ),
        ),
      ],
    );
    await container.read(backupRestoreControllerProvider.future);
  });

  tearDown(() async {
    container.dispose();
    PrivateDataResources.unregister(closeProbe);
    ScopeService.setCurrentUserId(null);
    HiveService.debugBackupExportDirectory = null;
    HiveService.debugBackupOperatingSystem = null;
    HiveService.debugBackupHomeDirectory = null;
    EncryptedBoxOpener.debugCipherProvider = null;
    PathProviderPlatform.instance = previousPaths;
    await Hive.close();
    await fixture.delete(recursive: true);
  });

  BackupRestoreController controller() =>
      container.read(backupRestoreControllerProvider.notifier);

  BackupRestoreState state() =>
      container.read(backupRestoreControllerProvider).requireValue;

  // Explicit recovery of the complete synthetic device, followed by fixture
  // boot. This is the real production wipe, with no account authorization claim.
  Future<void> fullDeviceWipeFixture({String? scopeAfter = 'user-a'}) async {
    await SecureWipeService.wipeAllData(
      documentsDir: documents,
      tempDir: cache,
      supportDir: Directory('${fixture.path}/hive'),
    );
    await HiveService.initForTesting('${fixture.path}/hive', cipher: cipher);
    ScopeService.setCurrentUserId(scopeAfter);
    await container.pump();
  }

  Future<String> loadOwnedExport() async {
    await controller().exportBackup();
    final path = state().lastExportPath!;
    await controller().loadPreviewFromPath(path);
    expect(state().importJson, contains('R69 synthetic private note'));
    expect(state().preview, isNotNull);
    return path;
  }

  void expectNoCachedBackup() {
    final current = state();
    expect(current.importJson, isNull, reason: 'the old JSON must be revoked');
    expect(current.importPath, isNull);
    expect(current.preview, isNull);
    expect(current.lastExportPath, isNull);
    expect(current.lastExportAtEpochMs, isNull);
    expect(current.isBusy, isFalse);
  }

  for (final os in ['ios', 'android']) {
    test(
      '$os full-device recovery removes managed backup bytes and cached JSON',
      () async {
        HiveService.debugBackupOperatingSystem = os;
        final exported = await loadOwnedExport();
        // A restore creates a second, otherwise unreferenced safety export.
        await HiveService.restoreBackupFromJson(
          state().importJson!,
          mode: RestoreMode.replace,
        );
        final root = Directory('${documents.path}/lifeos_backups');
        expect((await root.list().toList()).length, greaterThanOrEqualTo(2));
        final interrupted = await Directory(
          '${root.path}/export_interrupted',
        ).create();
        await File(
          '${interrupted.path}/backup.json.partial',
        ).writeAsString('R69 partial secret');
        final external = File('${documents.path}/user-saved-backup.json');
        await external.writeAsString('keep-user-file');

        // Backup JSON is outside the database inventory; the real production
        // command returns void, so observe the filesystem directly.
        await fullDeviceWipeFixture();
        expect(
          await File('${documents.path}/lifeos_encrypted.sqlite').exists(),
          isFalse,
        );
        expect(await File(exported).exists(), isFalse);
        expect(await root.exists(), isFalse);
        expect(await external.readAsString(), 'keep-user-file');
        expectNoCachedBackup();
        await controller().restore();
        expect(HiveService.readTrackers(), isEmpty);
      },
    );
  }

  // No authenticated session in this fixture: an account target is never
  // trusted, so these reject before any effect.
  for (final (owner, accountCommand) in <(String?, bool)>[
    ('user-a', false),
    ('user-a', true),
    (null, true),
  ]) {
    {
      test('unavailable owner purge preserves backup files and preview '
          '(owner=$owner, account=$accountCommand)', () async {
        ScopeService.setCurrentUserId(owner);
        await container.read(backupRestoreControllerProvider.future);
        await HiveService.writeTracker('preserved-$owner', {
          'id': 'preserved-$owner',
          'title': 'owner-unknown-legacy',
        });
        await controller().exportBackup();
        final path = state().lastExportPath!;
        await controller().loadPreviewFromPath(path);
        final bytes = await File(path).readAsBytes();
        final before = state();
        final beforeUi = AccountErasureUi.state.value;
        final revision = BackupLifecycle.erasureRevision;
        final service = container.read(accountDeletionServiceProvider);
        await expectLater(
          accountCommand
              ? service.deleteAccountAndWipe(documentsDir: documents)
              : service.wipeLocalDevice(userId: owner, documentsDir: documents),
          throwsA(isA<AccountOwnerPurgeUnavailable>()),
        );
        expect(state(), same(before));
        expect(await File(path).readAsBytes(), bytes);
        expect(
          HiveService.readTrackers().map((row) => row['id']),
          contains('preserved-$owner'),
        );
        expect(AccountErasureUi.state.value, same(beforeUi));
        expect(BackupLifecycle.erasureRevision, revision);
        expect(localEffectsStarted, isFalse);
      });
    }
  }

  // LIFE-DEL-02: hesap silme artık tüm cihaz verisini siler (SecureWipeService).
  // Eski senaryo (FinanceOwnerPurge aday aşaması SQLite hatası) bu yolda
  // çalışmaz; eşdeğeri: veritabanı dosyası silinemezse (adının üstünde klasör
  // var) akış başarı dönmemeli, çıkış yapılmamalı, yeniden deneme sunulmalı,
  // Hive verisi (silme sırasında henüz dokunulmamış) yerinde kalmalı. Engel
  // kalkınca aynı yeniden deneme uzaktan silmeyi TEKRARLAMADAN tamamlanmalı.
  test('remote account deleted, device wipe fails at the database stage: '
      'error surfaces, retry offered, then completes without a 2nd remote '
      'call', () async {
    final auth = _SignedInAuth('user-a');
    final squatter = Directory('${documents.path}/lifeos_encrypted.sqlite');
    await squatter.create();
    await File('${squatter.path}/x').writeAsString('1');
    final failing = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        accountDeletionServiceProvider.overrideWith(
          (ref) => AccountDeletionService(
            ref,
            deleteProviderCredentials: () async => _credentialReceipts(),
            deleteSyncKeys: (_) async {},
            supportDir: Directory('${fixture.path}/hive'),
            tempDir: cache,
          ),
        ),
      ],
    );
    addTearDown(failing.dispose);

    await expectLater(
      failing
          .read(accountDeletionServiceProvider)
          .deleteAccountAndWipe(documentsDir: documents),
      throwsA(isA<FileSystemException>()),
    );

    expect(auth.deleteCalls, 1, reason: 'remote deletion preceded the wipe');
    expect(auth.signOutCalls, 0, reason: 'no sign-out after a failed wipe');
    // The wipe already left the account scope before the failing stage.
    ScopeService.setCurrentUserId('user-a');
    expect(
      HiveService.readTrackers().map((row) => row['id']),
      contains('owner-secret'),
      reason: 'Hive stage never ran; nothing half-reported as deleted',
    );
    final ui = AccountErasureUi.state.value;
    expect(ui.failed, isTrue, reason: 'UI reports the failed erasure');
    expect(ui.retry, isNotNull, reason: 'retry offered');

    await squatter.delete(recursive: true);
    await ui.retry!();
    expect(auth.deleteCalls, 1, reason: 'remote deletion is never repeated');
    expect(auth.signOutCalls, 1);
    expect(AccountErasureUi.state.value.failed, isFalse);
    expect(HiveService.isInitialized, isFalse, reason: 'Hive wiped and closed');
    expect(
      Directory(
        '${fixture.path}/hive',
      ).listSync().whereType<File>().where((f) => f.path.endsWith('.hive')),
      isEmpty,
      reason: 'every Hive box file removed',
    );
  });

  // Gerçek FinanceOwnerPurge, aday aşamasında patlatılır (SQLite tetikleyicisi
  // capture_candidates silmesini iptal eder). Hesap silme başarı dönmemeli,
  // yedek ve yerel veri yerinde kalmalı, çıkış yapılmamalı.
  // LIFE-DEL-02: hesap silme artık tüm cihazı siliyor; bu aday-aşaması geri
  // alma testi, owner-hedefli yerel temizlik (wipeLocalDevice) için geçerli
  // kalır ve oraya taşındı.
  test('local-only owner purge fails at the candidate stage: raw SQLite '
      'error surfaces, transaction rolled back, local data stays', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final refA = FinanceOwnerRefs.forScope('user-a');
    final t0 = DateTime(2026, 11, 8, 10);
    final store = DriftCaptureCandidateStore(db);
    await store.write(
      CaptureCandidate(
        kind: CandidateKind.receipt,
        raw: 'a-dekont',
        amount: 450,
        unit: 'tl',
        date: DateTime(2026, 11, 3),
        provenance: SourceProvenance(
          source: CaptureSource.photoOcr,
          createdAt: t0,
          confidence: 1,
        ),
      ).confirm(t0),
      ownerRef: refA,
    );
    // A-owned finance row in a table FinanceOwnerPurge deletes BEFORE the
    // candidate stage: its survival proves the transaction rolled back.
    await db.customStatement(
      'INSERT INTO user_profiles (id, created_at, updated_at, name, age, '
      "gender, height_cm, weight_kg) VALUES ('u', 0, 0, 'n', 30, 'x', 1.0, 1.0)",
    );
    await db.customStatement(
      'INSERT INTO finance_profiles (owner_ref, user_id, monthly_income, '
      "monthly_fixed_expense, risk_profile, created_at, updated_at) VALUES (?, "
      "'u', 1.0, 1.0, 'balanced', 0, 0)",
      [refA],
    );
    Future<int> profileRows() async =>
        (await db
                .customSelect(
                  'SELECT COUNT(*) AS n FROM finance_profiles WHERE owner_ref = ?',
                  variables: [Variable.withString(refA)],
                )
                .getSingle())
            .read<int>('n');
    expect(await profileRows(), 1);
    await db.customStatement(
      'CREATE TRIGGER fail_candidate_delete BEFORE DELETE ON capture_candidates '
      "BEGIN SELECT RAISE(ABORT, 'synthetic candidate purge failure'); END",
    );
    expect(await store.confirmedFor(refA), hasLength(1));

    await controller().exportBackup();
    final path = state().lastExportPath!;
    final bytes = await File(path).readAsBytes();
    final auth = _SignedInAuth('user-a');
    var scopePurged = false;
    final failing = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        accountDeletionServiceProvider.overrideWith(
          (ref) => AccountDeletionService(
            ref,
            deleteProviderCredentials: () async => _credentialReceipts(),
            deleteSyncKeys: (_) async {},
            purgeFinanceOwner: (owner) => FinanceOwnerPurge(db).purge(owner),
            purgeScopeData: (scope) async {
              scopePurged = true;
              return HiveService.clearScopeData(scope);
            },
          ),
        ),
      ],
    );
    addTearDown(failing.dispose);

    await expectLater(
      failing
          .read(accountDeletionServiceProvider)
          .wipeLocalDevice(userId: 'user-a', documentsDir: documents),
      throwsA(
        isA<Object>().having(
          (e) => e.toString(),
          'text',
          contains('synthetic candidate purge failure'),
        ),
      ),
    );

    expect(auth.deleteCalls, 0, reason: 'local-only: no remote call');
    expect(auth.signOutCalls, 0, reason: 'no sign-out after a failed purge');
    expect(scopePurged, isFalse, reason: 'scope purge never ran');
    // Managed backup files are not touched by the owner purge (success or
    // failure), so this is a boundary pin, not a failure signal.
    expect(await File(path).readAsBytes(), bytes);
    expect(
      HiveService.readTrackers().map((row) => row['id']),
      contains('owner-secret'),
    );
    expect(
      await profileRows(),
      1,
      reason: 'earlier-stage finance row restored by transaction rollback',
    );
    expect(
      await store.confirmedFor(refA),
      hasLength(1),
      reason: 'failed candidate purge rolled back, nothing half-deleted',
    );
  });

  test(
    'guest-area purge removes only guest-scoped data and keeps backup files',
    () async {
      ScopeService.setCurrentUserId(null);
      await container.read(backupRestoreControllerProvider.future);
      await HiveService.writeTracker('guest-tracker', {
        'id': 'guest-tracker',
        'title': 'guest-scoped synthetic',
      });
      await controller().exportBackup();
      final path = state().lastExportPath!;
      final bytes = await File(path).readAsBytes();
      final external = File('${documents.path}/user-saved-backup.json');
      await external.writeAsString('keep-user-file');
      final receipt = await container
          .read(accountDeletionServiceProvider)
          .wipeLocalDevice(documentsDir: documents);
      expect(receipt.databaseFilesDeleted, 0);
      expect(receipt.secureKeysCleared, isFalse);
      expect(HiveService.readTrackers(), isEmpty, reason: 'guest scope');
      // Device-level backup files are not attributable to one owner and are
      // kept; full-device recovery is the explicit way to remove them.
      expect(await File(path).readAsBytes(), bytes);
      expect(await external.readAsString(), 'keep-user-file');
      ScopeService.setCurrentUserId('user-a');
      expect(
        HiveService.readTrackers().map((row) => row['id']),
        contains('owner-secret'),
        reason: 'another scope is untouched',
      );
      expect(localEffectsStarted, isFalse);
    },
  );

  test(
    'corruption recovery removes managed JSON and revokes retained preview',
    () async {
      final path = await loadOwnedExport();
      final external = File('${documents.path}/user-saved.json');
      await external.writeAsString('external copy');
      await SecureWipeService.wipeAllData(
        documentsDir: documents,
        tempDir: cache,
        supportDir: Directory('${fixture.path}/hive'),
      );
      expect(await File(path).exists(), isFalse);
      expectNoCachedBackup();
      expect(await external.readAsString(), 'external copy');
    },
  );

  test(
    'scope A to B to A immediately revokes every retained representation',
    () async {
      await loadOwnedExport();
      ScopeService.setCurrentUserId('user-b');
      ScopeService.setCurrentUserId('user-a');
      expectNoCachedBackup();
    },
  );

  test(
    'guest full-device recovery invalidates preview without an auth event',
    () async {
      ScopeService.setCurrentUserId(null);
      await container.read(backupRestoreControllerProvider.future);
      await HiveService.writeTracker('guest-secret', {
        'id': 'guest-secret',
        'title': 'guest',
      });
      await controller().exportBackup();
      await controller().loadPreviewFromPath(state().lastExportPath!);
      expect(state().importJson, contains('guest-secret'));
      await fullDeviceWipeFixture(scopeAfter: null);
      expectNoCachedBackup();
    },
  );

  test(
    'wipe waits for an already started export before local effects',
    () async {
      paths.entered = Completer<void>();
      paths.release = Completer<void>();
      final exporting = controller().exportBackup();
      await paths.entered!.future;
      final wiping = fullDeviceWipeFixture();
      try {
        await Future<void>.delayed(Duration.zero);
        expect(
          localEffectsStarted,
          isFalse,
          reason: 'no physical wipe may race the old writer',
        );
        await expectLater(
          HiveService.exportBackupToFile(),
          throwsA(isA<BackupOperationCancelled>()),
        );
        paths.release!.complete();
        await exporting;
        await wiping;
        expect(localEffectsStarted, isTrue);
        expect(
          await Directory('${documents.path}/lifeos_backups').exists(),
          isFalse,
        );
        expect(HiveService.readScopedMeta()['lastBackupPath'], isNull);
        expectNoCachedBackup();
      } finally {
        if (!paths.release!.isCompleted) paths.release!.complete();
        await exporting;
        await wiping;
      }
    },
  );

  test(
    'scope change during restore safety export cannot overwrite the next scope',
    () async {
      final json = await HiveService.exportBackupJson();
      ScopeService.setCurrentUserId('user-b');
      await HiveService.writeTracker('b-kept', {
        'id': 'b-kept',
        'title': 'B untouched',
      });
      ScopeService.setCurrentUserId('user-a');
      paths.entered = Completer<void>();
      paths.release = Completer<void>();
      Object? failure;
      final restoring =
          HiveService.restoreBackupFromJson(
            json,
            mode: RestoreMode.replace,
          ).catchError((Object error) {
            failure = error;
          });
      await paths.entered!.future;
      ScopeService.setCurrentUserId('user-b');
      paths.release!.complete();
      await restoring;
      expect(
        failure,
        isNotNull,
        reason: 'cancellation must escape the safety-export catch',
      );
      expect(HiveService.readTrackers().map((row) => row['id']), ['b-kept']);
    },
  );

  test(
    'a pending real file preview cannot publish across an account transition',
    () async {
      final path = await HiveService.exportBackupToFile();
      final previewing = controller().loadPreviewFromPath(path);
      // readAsString has started and cannot complete before this synchronous
      // scope transition; no mocked JSON parser or timing-dependent sleep.
      ScopeService.setCurrentUserId('user-b');
      await previewing;
      expectNoCachedBackup();
    },
  );

  test(
    'provider disposal revokes a pending file preview without early drain',
    () async {
      final path = await HiveService.exportBackupToFile();
      final previewing = controller().loadPreviewFromPath(path);
      container.dispose();
      // Replace only the test handle; tearDown still disposes a live container.
      container = ProviderContainer();
      await previewing;
      await container.read(backupRestoreControllerProvider.future);
      expect(state().importJson, isNull);
      expect(state().preview, isNull);
    },
  );

  test(
    'full-device recovery drains a restore stopped inside its safety export',
    () async {
      final json = await HiveService.exportBackupJson();
      paths.entered = Completer<void>();
      paths.release = Completer<void>();
      Object? failure;
      final restoring =
          HiveService.restoreBackupFromJson(
            json,
            mode: RestoreMode.replace,
          ).catchError((Object error) {
            failure = error;
          });
      await paths.entered!.future;
      final wiping = fullDeviceWipeFixture();
      try {
        await Future<void>.delayed(Duration.zero);
        expect(localEffectsStarted, isFalse);
      } finally {
        paths.release!.complete();
        await restoring;
        await wiping;
      }
      expect(failure, isA<BackupOperationCancelled>());
      expect(HiveService.readTrackers(), isEmpty);
      expect(
        await Directory('${documents.path}/lifeos_backups').exists(),
        isFalse,
      );
    },
  );

  test('a new explicit external import remains usable after wipe', () async {
    final external = File('${fixture.path}/deliberately-saved.json');
    await external.writeAsString(await HiveService.exportBackupJson());
    await fullDeviceWipeFixture();
    await controller().loadPreviewFromPath(external.path);
    await controller().restore();
    expect(state().error, isNull);
    expect(HiveService.readTrackers().map((row) => row['id']), [
      'owner-secret',
    ]);
    expect(await external.exists(), isTrue);
  });

  test('macOS external output is preserved by full-device recovery', () async {
    HiveService.debugBackupOperatingSystem = 'macos';
    final path = await HiveService.exportBackupToFile();
    final original = await File(path).readAsString();
    await fullDeviceWipeFixture();
    expect(await File(path).readAsString(), original);
  });

  testWidgets(
    'a mounted backup screen clears its pasted path on scope change',
    (tester) async {
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BackupRestoreScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField),
        '/old-private-backup.json',
      );
      ScopeService.setCurrentUserId('user-b');
      await tester.pump();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        isEmpty,
      );
    },
  );
}

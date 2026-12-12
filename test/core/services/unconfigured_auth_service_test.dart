import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/config/supabase_config.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';

ProviderDeletionReceipt _deletedCredential(ProviderId provider) =>
    ProviderDeletionReceipt(
      provider: provider,
      localDenyDurable: true,
      runtimeDenied: true,
      secureBytesRemoved: true,
      bindingRemoved: true,
      retryFrom: ProviderDeletionPhase.complete,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory storage;
  late File offlineDatabase;
  late List<String> wipeSteps;
  late List<String?> wipedScopes;

  setUp(() async {
    if (!kE2E) {
      expect(
        SupabaseConfig.isConfigured,
        isFalse,
        reason: 'This regression uses the ordinary empty build-time defaults.',
      );
    }
    AccountErasureUi.resetForTesting();
    ScopeService.setCurrentUserId(null);
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    storage = await Directory.systemTemp.createTemp(
      'lifeos_unconfigured_auth_',
    );
    await HiveService.initForTesting(
      storage.path,
      cipher: HiveAesCipher(List<int>.filled(32, 7)),
    );
    // Reset the intentional E2E singleton between cases; the auth provider
    // itself is never overridden in this file.
    await FakeAuthService.instance.signOut();
    await Hive.box<Map>(
      'lifeos_categories',
    ).put('guest::offline-note', {'body': 'device-local guest fixture'});
    offlineDatabase = File('${storage.path}/offline-fixture.sqlite');
    await offlineDatabase.writeAsString('device-local database fixture');
    wipeSteps = [];
    wipedScopes = [];
  });

  tearDown(() async {
    await FakeAuthService.instance.signOut();
    AccountErasureUi.resetForTesting();
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    HiveService.debugResetInitializedForTesting();
    await storage.delete(recursive: true);
  });

  ProviderContainer containerWithLocalWipe() => ProviderContainer(
    overrides: [
      privateDataErasureProvider.overrideWith((ref) {
        wipeSteps.add('private-resource-access');
        throw StateError('The rejection fixture forbids private resources');
      }),
      accountDeletionServiceProvider.overrideWith(
        (ref) => AccountDeletionService(
          ref,
          deleteProviderCredentials: () async {
            wipeSteps.add('provider-credentials');
            return [
              for (final provider in ProviderId.values)
                _deletedCredential(provider),
            ];
          },
          closeDatabase: () async => wipeSteps.add('close-database'),
          deleteDatabaseFiles: (_) async {
            wipeSteps.add('delete-database');
            await offlineDatabase.delete();
            return 1;
          },
          resetEncryptionKeys: () async => wipeSteps.add('reset-keys'),
          deleteSyncKeys: (userId) async => wipeSteps.add('sync-keys:$userId'),
          clearWidget: () async => wipeSteps.add('clear-widget'),
          cancelNotifications: () async =>
              wipeSteps.add('cancel-notifications'),
          wipeHiveScope: (userId) async {
            wipedScopes.add(userId);
            ScopeService.setCurrentUserId(userId);
            await HiveService.clearAllUserData();
          },
        ),
      ),
    ],
  );

  if (kE2E) {
    test(
      'explicit E2E default provider retains the intentional Fake flow',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final auth = container.read(authServiceProvider);
        expect(auth, same(FakeAuthService.instance));

        final user = await auth.signUp(
          email: 'e2e-fixture@example.invalid',
          password: 'Fixture-password-123!',
        );
        expect(user?.id, startsWith('e2e_'));
        expect(auth.currentUser?.id, user?.id);
        await auth.sendPasswordReset(email: 'e2e-fixture@example.invalid');
        await auth.updatePassword(newPassword: 'Changed-fixture-123!');
        await auth.deleteAccount(idempotencyKey: 'explicit-e2e-fixture');
        expect(auth.currentUser, isNull);
      },
    );
    return;
  }

  test(
    'normal missing-config provider does not select the E2E auth double',
    () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final auth = container.read(authServiceProvider);
      expect(auth, isNot(isA<FakeAuthService>()));
      expect(auth.currentUser, isNull);
    },
  );

  final operations = <String, Future<void> Function(AuthService)>{
    'sign in': (auth) async {
      await auth.signInWithPassword(
        email: 'ordinary-fixture@example.invalid',
        password: 'Fixture-password-123!',
      );
    },
    'sign up': (auth) async {
      await auth.signUp(
        email: 'ordinary-fixture@example.invalid',
        password: 'Fixture-password-123!',
      );
    },
    'password reset request': (auth) =>
        auth.sendPasswordReset(email: 'ordinary-fixture@example.invalid'),
    'password update': (auth) =>
        auth.updatePassword(newPassword: 'Changed-fixture-123!'),
    'remote account deletion': (auth) =>
        auth.deleteAccount(idempotencyKey: 'missing-config-fixture'),
  };
  // Account deletion keeps the generic kind on purpose; every other account
  // operation reports the dedicated "not in this version" kind.
  const keepsGenericKind = {'remote account deletion'};
  for (final operation in operations.entries) {
    final expectedKind = keepsGenericKind.contains(operation.key)
        ? AuthFailureKind.unavailable
        : AuthFailureKind.notInThisVersion;
    test(
      'normal missing-config ${operation.key} reports typed $expectedKind',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final auth = container.read(authServiceProvider);
        await expectLater(
          operation.value(auth),
          throwsA(
            isA<AuthFailure>().having(
              (failure) => failure.kind,
              'kind',
              expectedKind,
            ),
          ),
        );
        expect(auth.currentUser, isNull);
        expect(HiveService.readAppMeta()?['e2eAuthUser'], isNull);
        expect(
          Hive.box<Map>('lifeos_categories').get('guest::offline-note'),
          isNotNull,
        );
        expect(await offlineDatabase.exists(), isTrue);
      },
    );
  }

  test(
    'normal missing-config guest streams and local signout stay usable',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final auth = container.read(authServiceProvider);
      final authEvents = <AuthUser?>[];
      var recoveryEvents = 0;
      final errors = <Object>[];
      final authSubscription = auth.onAuthStateChange.listen(
        authEvents.add,
        onError: (Object error) => errors.add(error),
      );
      final recoverySubscription = auth.onPasswordRecovery.listen(
        (_) => recoveryEvents++,
        onError: (Object error) => errors.add(error),
      );
      await auth.signOut();
      await Future<void>.delayed(Duration.zero);
      await authSubscription.cancel();
      await recoverySubscription.cancel();

      expect(auth.currentUser, isNull);
      expect(authEvents, <AuthUser?>[null]);
      expect(recoveryEvents, 0);
      expect(errors, isEmpty);
      expect(ScopeService.currentScope(), ScopeService.guestScope);
      expect(
        Hive.box<Map>('lifeos_categories').get('guest::offline-note'),
        isNotNull,
      );
      expect(await offlineDatabase.exists(), isTrue);
    },
  );

  // AccountOwnerPurgeUnavailable is supplied by the separate, unapplied
  // account-deletion-safety-candidate. These are compatibility candidates.
  Future<void> expectOwnerPurgeRejected(
    Future<Object?> Function(AccountDeletionService) operation,
  ) async {
    final categories = Hive.box<Map>('lifeos_categories');
    await categories.put('user-b::offline-note', {'body': 'foreign fixture'});
    await categories.put('legacy-unclaimed', {'body': 'unknown owner fixture'});
    await categories.flush();
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_db_key_v1': 'synthetic-database-key',
      'lifeos_hive_encryption_key': 'synthetic-shared-hive-key',
      'lifeos_sync_key_v1_user-b': 'synthetic-foreign-key',
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user.persona', 'synthetic-persona');
    await prefs.setString('old-private-extension', 'synthetic-unknown-owner');
    final preferencesBefore = {
      for (final key in prefs.getKeys()) key: prefs.get(key),
    };
    final keysBefore = await const FlutterSecureStorage().readAll();
    final rowsBefore = categories.toMap();
    final fileBefore = await offlineDatabase.readAsBytes();
    final scopeBefore = ScopeService.currentScope();
    final uiBefore = AccountErasureUi.state.value;
    final lifecycleBefore = (
      BackupLifecycle.revision,
      BackupLifecycle.erasureRevision,
      BackupLifecycle.isWiping,
    );
    var uiChanges = 0;
    void onUiChange() => uiChanges++;
    AccountErasureUi.state.addListener(onUiChange);
    addTearDown(() => AccountErasureUi.state.removeListener(onUiChange));
    final container = containerWithLocalWipe();
    addTearDown(container.dispose);
    final authBefore = container.read(authServiceProvider);

    await expectLater(
      operation(container.read(accountDeletionServiceProvider)),
      throwsA(
        isA<AccountOwnerPurgeUnavailable>().having(
          (error) => error.toString(),
          'content-free rejection',
          'AccountOwnerPurgeUnavailable',
        ),
      ),
    );

    expect(wipeSteps, isEmpty);
    expect(wipedScopes, isEmpty);
    expect(await offlineDatabase.readAsBytes(), fileBefore);
    expect(categories.toMap(), rowsBefore);
    expect(categories.get('guest::offline-note'), {
      'body': 'device-local guest fixture',
    });
    expect(categories.get('user-b::offline-note'), {'body': 'foreign fixture'});
    expect(categories.get('legacy-unclaimed'), {
      'body': 'unknown owner fixture',
    });
    expect(await const FlutterSecureStorage().readAll(), keysBefore);
    await prefs.reload();
    expect({
      for (final key in prefs.getKeys()) key: prefs.get(key),
    }, preferencesBefore);
    expect(container.read(authServiceProvider), same(authBefore));
    expect(authBefore.currentUser, isNull);
    expect(HiveService.readAppMeta()?['e2eAuthUser'], isNull);
    expect(ScopeService.currentScope(), scopeBefore);
    expect(uiChanges, 0);
    expect(AccountErasureUi.state.value, same(uiBefore));
    expect(AccountErasureUi.state.value.retry, isNull);
    expect((
      BackupLifecycle.revision,
      BackupLifecycle.erasureRevision,
      BackupLifecycle.isWiping,
    ), lifecycleBefore);

    // Probe after observing rejection: a leaked private hold would keep busy.
    AccountErasureUi.state.removeListener(onUiChange);
    AccountErasureUi.begin(() async => fail('No erasure retry may be invoked'));
    AccountErasureUi.finish(true);
    expect(AccountErasureUi.state.value.busy, isFalse);
    expect(AccountErasureUi.state.value.failed, isFalse);
    expect(AccountErasureUi.state.value.remoteDeletionUnconfirmed, isFalse);
    expect(AccountErasureUi.state.value.retry, isNull);
  }

  test(
    'normal missing-config account deletion rejects before local or remote work',
    () async {
      await expectOwnerPurgeRejected(
        (service) => service.deleteAccountAndWipe(
          idempotencyKeyOverride: 'missing-config-local-wipe',
          documentsDir: storage,
        ),
      );
    },
  );

  test(
    'normal missing-config local entry for a non-current account rejects',
    () async {
      // Without a configured session no account is a trusted target; a
      // guest-area purge of the current guest scope is covered separately.
      await expectOwnerPurgeRejected(
        (service) => service.wipeLocalDevice(
          userId: 'not-the-current-scope',
          documentsDir: storage,
        ),
      );
    },
  );

  test(
    'normal missing-config signout clears BYOK but cannot confirm remote revocation',
    () async {
      final deletedProviders = <ProviderId>[];
      final container = ProviderContainer(
        overrides: [
          providerSignOutServiceProvider.overrideWith(
            (ref) => ProviderSignOutService(
              ref,
              deleteProviderCredential: (provider) async {
                deletedProviders.add(provider);
                return _deletedCredential(provider);
              },
            ),
          ),
        ],
      );
      addTearDown(container.dispose);
      final receipt = await container
          .read(providerSignOutServiceProvider)
          .signOutPreservingLocalData();

      expect(deletedProviders, ProviderId.values);
      expect(
        receipt.providerCredentials.every((entry) => entry.complete),
        isTrue,
      );
      expect(receipt.sessionSignedOut, isTrue);
      expect(container.read(authServiceProvider).currentUser, isNull);
      expect(
        Hive.box<Map>('lifeos_categories').get('guest::offline-note'),
        isNotNull,
      );
      expect(await offlineDatabase.exists(), isTrue);
      expect(receipt.remoteRevocationConfirmed, isFalse);
    },
  );
}

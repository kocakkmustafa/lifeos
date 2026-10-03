import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/config/supabase_config.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_failure.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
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
  for (final operation in operations.entries) {
    test(
      'normal missing-config ${operation.key} reports typed unavailable',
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
              AuthFailureKind.unavailable,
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

  test(
    'normal missing-config deletion remains remotely unconfirmed after a complete local wipe',
    () async {
      final container = containerWithLocalWipe();
      addTearDown(container.dispose);
      final receipt = await container
          .read(accountDeletionServiceProvider)
          .deleteAccountAndWipe(
            idempotencyKeyOverride: 'missing-config-local-wipe',
            documentsDir: storage,
          );

      // Local privacy work is independent of whether any backend exists.
      expect(await offlineDatabase.exists(), isFalse);
      expect(
        Hive.box<Map>('lifeos_categories').get('guest::offline-note'),
        isNull,
      );
      expect(wipedScopes, <String?>[null]);
      expect(wipeSteps, [
        'provider-credentials',
        'close-database',
        'delete-database',
        'reset-keys',
        'clear-widget',
        'cancel-notifications',
      ]);
      expect(receipt.localWipe.databaseFilesDeleted, 1);
      expect(receipt.localWipe.secureKeysCleared, isTrue);
      expect(receipt.localWipe.hiveWipeFailed, isFalse);
      expect(
        receipt.localWipe.providerCredentials.every((entry) => entry.complete),
        isTrue,
      );
      expect(container.read(authServiceProvider).currentUser, isNull);
      expect(AccountErasureUi.state.value.busy, isFalse);
      expect(AccountErasureUi.state.value.failed, isFalse);

      expect(
        receipt.remoteSucceeded,
        isFalse,
        reason: 'No backend request or owner-bound deletion receipt exists.',
      );
      expect(receipt.remoteError, 'AuthFailure(unavailable)');
      expect(AccountErasureUi.state.value.remoteDeletionUnconfirmed, isTrue);
    },
  );

  test(
    'normal missing-config guest can explicitly wipe local data without a remote operation',
    () async {
      final container = containerWithLocalWipe();
      addTearDown(container.dispose);
      final receipt = await container
          .read(accountDeletionServiceProvider)
          .wipeLocalDevice(documentsDir: storage);

      expect(await offlineDatabase.exists(), isFalse);
      expect(
        Hive.box<Map>('lifeos_categories').get('guest::offline-note'),
        isNull,
      );
      expect(wipedScopes, <String?>[null]);
      expect(receipt.databaseFilesDeleted, 1);
      expect(receipt.secureKeysCleared, isTrue);
      expect(receipt.hiveWipeFailed, isFalse);
      expect(AccountErasureUi.state.value.remoteDeletionUnconfirmed, isFalse);
      expect(AccountErasureUi.state.value.failed, isFalse);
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

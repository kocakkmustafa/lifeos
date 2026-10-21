// Prepared compatibility candidate: account-only erasure rejects before work.
// Original global-wipe contracts and unresolved recovery gaps are mapped in
// README.tr.md; provider sign-out tests below are byte-for-byte preserved.
import 'dart:convert';
import 'dart:io';

import 'package:awesome_notifications/awesome_notifications_platform_interface.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/data/database/app_database.dart';

/// Same fake-storage pattern as encryption_test.dart / sync_key_service_test
/// — an in-memory stand-in for FlutterSecureStorage's platform channel.
class FakeSecureStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> data = {};
  final List<Symbol> calls = [];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    calls.add(invocation.memberName);
    if (invocation.memberName == #read) {
      return Future.value(data[invocation.namedArguments[#key]]);
    }
    if (invocation.memberName == #write) {
      data[invocation.namedArguments[#key]] = invocation.namedArguments[#value];
      return Future.value();
    }
    if (invocation.memberName == #delete) {
      data.remove(invocation.namedArguments[#key]);
      return Future.value();
    }
    if (invocation.memberName == #readAll) {
      return Future.value(Map<String, String>.from(data));
    }
    if (invocation.memberName == #deleteAll) {
      data.clear();
      return Future.value();
    }
    return super.noSuchMethod(invocation);
  }
}

/// Full test-double control over deleteAccount()'s outcome — the real
/// SupabaseAuthService needs a live Supabase client, and FakeAuthService
/// (the E2E double) can't be told to throw, so this is purpose-built.
class FakeDeletableAuthService implements AuthService {
  FakeDeletableAuthService({
    this.currentUserId,
    this.throwOnDelete,
    this.signOutFailuresRemaining = 0,
  });

  final String? currentUserId;
  final Object? throwOnDelete;

  String? capturedIdempotencyKey;
  bool signOutCalled = false;
  int deleteCalls = 0;
  int signOutCalls = 0;
  int currentUserReads = 0;
  int signOutFailuresRemaining;

  @override
  AuthUser? get currentUser {
    currentUserReads++;
    return currentUserId == null
        ? null
        : AuthUser(id: currentUserId!, email: 'fake@example.com');
  }

  @override
  Stream<AuthUser?> get onAuthStateChange => const Stream.empty();

  @override
  Stream<void> get onPasswordRecovery => const Stream.empty();

  @override
  Future<AuthUser?> signInWithPassword({
    required String email,
    required String password,
  }) async => null;

  @override
  Future<AuthUser?> signUp({
    required String email,
    required String password,
  }) async => null;

  @override
  Future<void> sendPasswordReset({required String email}) async {}

  @override
  Future<void> updatePassword({required String newPassword}) async {}

  @override
  Future<void> signOut() async {
    signOutCalled = true;
    signOutCalls++;
    if (signOutFailuresRemaining > 0) {
      signOutFailuresRemaining--;
      throw StateError('session sign-out failed');
    }
  }

  @override
  Future<void> deleteAccount({String? idempotencyKey}) async {
    deleteCalls++;
    capturedIdempotencyKey = idempotencyKey;
    if (throwOnDelete != null) throw throwOnDelete!;
  }
}

final class EventAuthService extends FakeDeletableAuthService {
  EventAuthService(this.events) : super(currentUserId: 'user-a');

  final List<String> events;

  @override
  Future<void> signOut() async {
    events.add('auth-sign-out');
    await super.signOut();
  }
}

List<ProviderDeletionReceipt> completeProviderReceipts() => [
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

  const widgetChannel = MethodChannel('home_widget');
  const notifChannel = MethodChannel('awesome_notifications');
  final realOperatingSystem = AwesomeNotificationsPlatform.operatingSystem;

  late Directory tempDir;
  late Directory dbDir;
  late FakeSecureStorage dbStorage;
  late FakeSecureStorage syncStorage;

  test(
    'BYOK-RED-09 normal sign out removes every provider before auth',
    () async {
      final events = <String>[];
      final auth = EventAuthService(events);
      late ProviderSignOutService service;
      final container = ProviderContainer(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
          providerSignOutServiceProvider.overrideWith((ref) {
            service = ProviderSignOutService(
              ref,
              deleteProviderCredential: (provider) async {
                events.add('provider-delete-${provider.name}');
                return completeProviderReceipts().singleWhere(
                  (receipt) => receipt.provider == provider,
                );
              },
            );
            return service;
          }),
        ],
      );
      addTearDown(container.dispose);

      final receipt = await container
          .read(providerSignOutServiceProvider)
          .signOutPreservingLocalData();

      expect(receipt.sessionSignedOut, isTrue);
      expect(receipt.providerCredentials.length, ProviderId.values.length);
      expect(events.last, 'auth-sign-out');
      for (final provider in ProviderId.values) {
        expect(
          events.indexOf('provider-delete-${provider.name}'),
          lessThan(events.indexOf('auth-sign-out')),
        );
      }
    },
  );

  test(
    'thrown mismatched and incomplete deletion block sign out redacted',
    () async {
      for (final mode in <String>['thrown', 'mismatched', 'incomplete']) {
        final events = <String>[];
        final auth = EventAuthService(events);
        final container = ProviderContainer(
          overrides: [
            authServiceProvider.overrideWithValue(auth),
            providerSignOutServiceProvider.overrideWith(
              (ref) => ProviderSignOutService(
                ref,
                deleteProviderCredential: (provider) async {
                  events.add('provider-delete-${provider.name}');
                  if (provider != ProviderId.coinGecko) {
                    return completeProviderReceipts().singleWhere(
                      (receipt) => receipt.provider == provider,
                    );
                  }
                  if (mode == 'thrown') {
                    throw StateError('hf_SeededSecret123456789');
                  }
                  if (mode == 'mismatched') {
                    return completeProviderReceipts().first;
                  }
                  return ProviderDeletionReceipt(
                    provider: provider,
                    localDenyDurable: true,
                    runtimeDenied: true,
                    secureBytesRemoved: false,
                    bindingRemoved: false,
                    retryFrom: ProviderDeletionPhase.secureRemoval,
                  );
                },
              ),
            ),
          ],
        );
        addTearDown(container.dispose);

        Object? failure;
        try {
          await container
              .read(providerSignOutServiceProvider)
              .signOutPreservingLocalData();
        } catch (error) {
          failure = error;
        }

        expect(failure, isA<ProviderSignOutBlocked>(), reason: mode);
        expect(
          (failure! as ProviderSignOutBlocked).blockedProvider,
          ProviderId.coinGecko,
          reason: mode,
        );
        expect(failure.toString(), 'ProviderSignOutBlocked(coinGecko)');
        expect(failure.toString(), isNot(contains('SeededSecret')));
        expect(events, isNot(contains('auth-sign-out')), reason: mode);
      }
    },
  );

  setUp(() async {
    AccountErasureUi.resetForTesting();
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
    tempDir = await Directory.systemTemp.createTemp('lifeos_p0_03_account_');
    dbDir = await tempDir.createTemp('db_');
    Hive.init(tempDir.path);

    dbStorage = FakeSecureStorage();
    EncryptionKeyManager.setStorage(dbStorage);
    syncStorage = FakeSecureStorage();
    SyncKeyService.setStorage(syncStorage);

    // Seed both key services so the test can prove they're actually
    // cleared, not just "already empty".
    await EncryptionKeyManager.getOrGenerateKeyFromStorage();
    await SyncKeyService.getOrCreateActiveKey('user-a');

    // clearAllUserData() unconditionally touches every one of HiveService's
    // own scoped boxes (see complete_wipe_test.dart for the full list) plus
    // onboarding_flags/app_meta — all must be open or it throws HiveError,
    // not just the one box this test actually seeds data into.
    // Derived, NOT duplicated — see HiveService.scopedBoxNamesForTesting.
    final scopedBoxNames = HiveService.scopedBoxNamesForTesting.toList();
    for (final name in scopedBoxNames) {
      await Hive.openBox<Map>(name);
    }
    await Hive.openBox<Map>('onboarding_flags');
    await Hive.openBox<Map>('app_meta');

    final categories = Hive.box<Map>('lifeos_categories');
    await categories.put('user-a::row-1', {'v': 'a1'});
    // All account/guest/foreign/unknown rows must survive blocked deletion.
    await categories.put('guest::row-1', {'v': 'g1'});
    await categories.put('user-b::row-1', {'v': 'b1'});
    await categories.put('legacy-unclaimed', {'v': 'unknown-owner'});
    await (await Hive.openBox<Map>(
      'legacy_private_unknown',
    )).put('unclaimed', {'v': 'legacy-private'});
    await Hive.box<Map>('app_meta').put('legacy-profile', {'v': 'unclaimed'});
    await Hive.box<Map>('onboarding_flags').put('completed', {'v': true});
    await SyncKeyService.getOrCreateActiveKey('user-b');
    dbStorage.data['lifeos_hive_encryption_key'] = 'synthetic-shared-hive-key';
    ScopeService.setCurrentUserId('user-a');

    AwesomeNotificationsPlatform.operatingSystem = 'ios';
    AwesomeNotificationsPlatform.resetInstance();
  });

  tearDown(() async {
    AccountErasureUi.resetForTesting();
    EncryptionKeyManager.setStorage(const FlutterSecureStorage());
    SyncKeyService.setStorage(const FlutterSecureStorage());
    ScopeService.setCurrentUserId(null);
    await Hive.close();
    await tempDir.delete(recursive: true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(widgetChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(notifChannel, null);
    AwesomeNotificationsPlatform.operatingSystem = realOperatingSystem;
    AwesomeNotificationsPlatform.resetInstance();
  });

  Future<void> expectOwnerPurgeRejected({
    required Future<Object?> Function(AccountDeletionService) operation,
    FakeDeletableAuthService? auth,
    bool closedHive = false,
    String providerMode = 'complete',
    bool failHive = false,
  }) async {
    final fixtureAuth =
        auth ?? FakeDeletableAuthService(currentUserId: 'user-a');
    final signOutFailuresBefore = fixtureAuth.signOutFailuresRemaining;
    final callbacks = <String>[];
    final platformCalls = <MethodCall>[];
    for (final channel in [widgetChannel, notifChannel]) {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            platformCalls.add(call);
            return true;
          });
    }
    final dbFile = File('${dbDir.path}/lifeos_encrypted.sqlite');
    var databaseBuilds = 0;
    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(fixtureAuth),
        privateDataErasureProvider.overrideWith((ref) {
          callbacks.add('private-resource-access');
          throw StateError('The rejection fixture forbids private resources');
        }),
        appDatabaseProvider.overrideWith((ref) {
          databaseBuilds++;
          final db = AppDatabase.forTesting(NativeDatabase(dbFile));
          ref.onDispose(db.close);
          return db;
        }),
        accountDeletionServiceProvider.overrideWith(
          (ref) => AccountDeletionService(
            ref,
            deleteProviderCredentials: () async {
              callbacks.add('provider-credentials');
              if (providerMode == 'throws') {
                throw StateError('synthetic-private-provider-error');
              }
              if (providerMode == 'incomplete') {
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
              return completeProviderReceipts();
            },
            closeDatabase: () async => callbacks.add('close-database'),
            deleteDatabaseFiles: (_) async {
              callbacks.add('delete-database');
              return 0;
            },
            resetEncryptionKeys: () async => callbacks.add('reset-keys'),
            deleteSyncKeys: (userId) async =>
                callbacks.add('sync-keys:$userId'),
            clearWidget: () async => callbacks.add('clear-widget'),
            cancelNotifications: () async =>
                callbacks.add('cancel-notifications'),
            wipeHiveScope: (userId) async {
              callbacks.add('hive-scope:$userId');
              if (failHive) throw StateError('synthetic-private-Hive-error');
            },
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    final database = container.read(appDatabaseProvider);
    for (final id in ['user-a', 'user-b', 'legacy-unclaimed']) {
      await database
          .into(database.userProfiles)
          .insert(
            UserProfilesCompanion.insert(
              id: id,
              createdAt: DateTime(2026),
              updatedAt: DateTime(2026),
              name: 'Fixture-$id',
              age: 30,
              gender: 'x',
              heightCm: 170,
              weightKg: 70,
            ),
          );
    }
    final rowsBefore = await database.select(database.userProfiles).get();
    expect(rowsBefore, hasLength(3), reason: 'non-empty multi-owner fixture');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user.persona', 'synthetic-owner-persona');
    await prefs.setString('old-private-extension', 'synthetic-unknown-owner');
    final preferencesBefore = {
      for (final key in prefs.getKeys()) key: prefs.get(key),
    };
    final hiveNames = [
      ...HiveService.scopedBoxNamesForTesting,
      'onboarding_flags',
      'app_meta',
      'legacy_private_unknown',
    ];
    final hiveBefore = {
      for (final name in hiveNames)
        name: jsonDecode(jsonEncode(Hive.box<Map>(name).toMap())),
    };
    for (final name in hiveNames) {
      await Hive.box<Map>(name).flush();
    }
    if (closedHive) await Hive.close();
    Future<Map<String, List<int>>> fileBytes() async => {
      for (final file in tempDir.listSync(recursive: true).whereType<File>())
        file.path.substring(tempDir.path.length): await file.readAsBytes(),
    };
    final filesBefore = await fileBytes();
    expect(filesBefore, isNotEmpty);
    final dbKeysBefore = Map<String, String>.from(dbStorage.data);
    final syncKeysBefore = Map<String, String>.from(syncStorage.data);
    final dbKeyCallsBefore = List<Symbol>.from(dbStorage.calls);
    final syncKeyCallsBefore = List<Symbol>.from(syncStorage.calls);
    final uiBefore = AccountErasureUi.state.value;
    final scopeBefore = ScopeService.currentScope();
    final lifecycleBefore = (
      BackupLifecycle.revision,
      BackupLifecycle.erasureRevision,
      BackupLifecycle.isWiping,
    );
    var uiChanges = 0;
    void onUiChange() => uiChanges++;
    AccountErasureUi.state.addListener(onUiChange);
    addTearDown(() => AccountErasureUi.state.removeListener(onUiChange));
    final service = container.read(accountDeletionServiceProvider);

    await expectLater(
      operation(service),
      throwsA(
        isA<AccountOwnerPurgeUnavailable>().having(
          (error) => error.toString(),
          'content-free rejection',
          'AccountOwnerPurgeUnavailable',
        ),
      ),
    );

    expect(fixtureAuth.currentUserReads, 0);
    expect(fixtureAuth.deleteCalls, 0);
    expect(fixtureAuth.capturedIdempotencyKey, isNull);
    expect(fixtureAuth.signOutCalls, 0);
    expect(fixtureAuth.signOutCalled, isFalse);
    expect(fixtureAuth.signOutFailuresRemaining, signOutFailuresBefore);
    expect(callbacks, isEmpty);
    expect(platformCalls, isEmpty);
    expect(dbStorage.calls, dbKeyCallsBefore);
    expect(syncStorage.calls, syncKeyCallsBefore);
    expect(dbStorage.data, dbKeysBefore);
    expect(syncStorage.data, syncKeysBefore);
    expect(await fileBytes(), filesBefore);
    expect(container.read(appDatabaseProvider), same(database));
    expect(databaseBuilds, 1);
    expect(await database.select(database.userProfiles).get(), rowsBefore);
    expect(Hive.isBoxOpen('lifeos_categories'), !closedHive);
    if (closedHive) {
      for (final name in hiveNames) {
        await Hive.openBox<Map>(name);
      }
    }
    for (final name in hiveNames) {
      expect(Hive.box<Map>(name).toMap(), hiveBefore[name], reason: name);
    }
    await prefs.reload();
    expect({
      for (final key in prefs.getKeys()) key: prefs.get(key),
    }, preferencesBefore);
    expect(ScopeService.currentScope(), scopeBefore);
    expect(uiChanges, 0);
    expect(AccountErasureUi.state.value, same(uiBefore));
    expect(AccountErasureUi.state.value.retry, isNull);
    expect((
      BackupLifecycle.revision,
      BackupLifecycle.erasureRevision,
      BackupLifecycle.isWiping,
    ), lifecycleBefore);

    // Post-observation probe, not part of the rejected operation.
    AccountErasureUi.state.removeListener(onUiChange);
    AccountErasureUi.begin(() async => fail('No erasure retry may be invoked'));
    AccountErasureUi.finish(true);
    expect(AccountErasureUi.state.value.busy, isFalse);
    expect(AccountErasureUi.state.value.failed, isFalse);
    expect(AccountErasureUi.state.value.remoteDeletionUnconfirmed, isFalse);
    expect(AccountErasureUi.state.value.retry, isNull);
  }

  test(
    'wipeLocalDevice rejects before accessing a closed Hive store',
    () async {
      await expectOwnerPurgeRejected(
        closedHive: true,
        operation: (service) =>
            service.wipeLocalDevice(userId: 'user-a', documentsDir: dbDir),
      );
    },
  );

  test(
    'BYOK-RED-20 account-local entry cannot authorize a device-global wipe',
    () async {
      await expectOwnerPurgeRejected(
        operation: (service) =>
            service.wipeLocalDevice(userId: 'user-a', documentsDir: dbDir),
      );
    },
  );

  test('wipeLocalDevice without userId preserves every device scope', () async {
    await expectOwnerPurgeRejected(
      operation: (service) => service.wipeLocalDevice(documentsDir: dbDir),
    );
  });

  test(
    'deleteAccountAndWipe rejects before an available remote delete',
    () async {
      await expectOwnerPurgeRejected(
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
      );
    },
  );

  test('deleteAccountAndWipe rejects before a failing remote delete', () async {
    await expectOwnerPurgeRejected(
      auth: FakeDeletableAuthService(
        currentUserId: 'user-a',
        throwOnDelete: Exception('synthetic-private-network-error'),
      ),
      operation: (service) => service.deleteAccountAndWipe(documentsDir: dbDir),
    );
  });

  for (final remoteFails in <bool>[false, true]) {
    for (final preflightMode in <String>['throws', 'incomplete']) {
      test('owner authority is required before provider $preflightMode and '
          'remote ${remoteFails ? 'failure' : 'success'}', () async {
        await expectOwnerPurgeRejected(
          auth: FakeDeletableAuthService(
            currentUserId: 'user-a',
            throwOnDelete: remoteFails
                ? StateError('remote unavailable')
                : null,
          ),
          providerMode: preflightMode,
          operation: (service) =>
              service.deleteAccountAndWipe(documentsDir: dbDir),
        );
      });
    }
  }

  test('account deletion rejects before a failing session sign-out', () async {
    await expectOwnerPurgeRejected(
      auth: FakeDeletableAuthService(
        currentUserId: 'user-a',
        signOutFailuresRemaining: 1,
      ),
      operation: (service) => service.deleteAccountAndWipe(documentsDir: dbDir),
    );
  });

  test(
    'account deletion rejects before a partial Hive pass or retry',
    () async {
      await expectOwnerPurgeRejected(
        failHive: true,
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
      );
    },
  );
}

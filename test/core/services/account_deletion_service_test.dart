// LIFEOS-P0-03 — AccountDeletionService.wipeLocalDevice() is the single
// place that ties together every wipe primitive built across this task
// (Hive boxes, Drift DB file, secure-storage keys, widget cache,
// notifications). Each primitive already has its own isolated unit tests;
// this file proves they actually get CALLED TOGETHER by one orchestrator,
// against real files/boxes/fakes — not that each works in isolation.
import 'dart:io';

import 'package:awesome_notifications/awesome_notifications_platform_interface.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
import 'package:lifeos/data/database/app_database.dart';

/// Same fake-storage pattern as encryption_test.dart / sync_key_service_test
/// — an in-memory stand-in for FlutterSecureStorage's platform channel.
class FakeSecureStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> data = {};

  @override
  dynamic noSuchMethod(Invocation invocation) {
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
  int signOutFailuresRemaining;

  @override
  AuthUser? get currentUser => currentUserId == null
      ? null
      : AuthUser(id: currentUserId!, email: 'fake@example.com');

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
    // Pre-login/guest-scope leftovers — must ALSO be gone after a wipe for
    // 'user-a', not just user-a's own rows (settings_screen.dart's
    // replaced flow always cleared both; wipeLocalDevice must too).
    await categories.put('guest::row-1', {'v': 'g1'});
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

  test('wipeLocalDevice — a Hive failure does not cost the user the secure-key '
      'resets, widget clear or notification cancel (R2 review)', () async {
    final dbFile = File('${dbDir.path}/lifeos_encrypted.sqlite');
    final container = ProviderContainer(
      overrides: [
        accountDeletionServiceProvider.overrideWith(
          (ref) => AccountDeletionService(
            ref,
            deleteProviderCredentials: () async => completeProviderReceipts(),
          ),
        ),
        appDatabaseProvider.overrideWith((ref) {
          final db = AppDatabase.forTesting(NativeDatabase(dbFile));
          ref.onDispose(db.close);
          return db;
        }),
      ],
    );
    addTearDown(container.dispose);

    final widgetCalls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(widgetChannel, (call) async {
          widgetCalls.add(call);
          return true;
        });

    final service = container.read(accountDeletionServiceProvider);

    // Closing Hive makes clearAllUserData throw at its HEAD — Hive.box<Map>()
    // on a closed box — which is the one part of it that is still unguarded
    // and the realistic shape of a corrupt/locked store in the field.
    await Hive.close();

    final receipt = await service.wipeLocalDevice(
      userId: 'user-a',
      documentsDir: dbDir,
    );

    expect(
      receipt.hiveWipeFailed,
      isTrue,
      reason:
          'the receipt must say the local wipe was partial rather than '
          'claiming more than it knows',
    );
    expect(receipt.secureKeysCleared, isTrue);
    expect(
      dbStorage.data,
      isEmpty,
      reason:
          'encryption keys must be reset even when Hive fails — they '
          'do not depend on Hive working',
    );
    expect(syncStorage.data, isEmpty);
    expect(
      widgetCalls.map((c) => c.method),
      contains('updateWidget'),
      reason: 'widget cache clear must still run',
    );
  });

  test(
    'BYOK-RED-20 wipeLocalDevice — closes+recreates the Drift DB, deletes its file, '
    'clears Hive, resets both secure-storage key services, and clears '
    'the widget + notifications, all in one call',
    () async {
      final dbFile = File('${dbDir.path}/lifeos_encrypted.sqlite');
      final container = ProviderContainer(
        overrides: [
          accountDeletionServiceProvider.overrideWith(
            (ref) => AccountDeletionService(
              ref,
              deleteProviderCredentials: () async => completeProviderReceipts(),
            ),
          ),
          appDatabaseProvider.overrideWith((ref) {
            final db = AppDatabase.forTesting(NativeDatabase(dbFile));
            ref.onDispose(db.close);
            return db;
          }),
        ],
      );
      addTearDown(container.dispose);

      // Seed a real row through the (overridden) live Drift connection.
      await container
          .read(appDatabaseProvider)
          .into(container.read(appDatabaseProvider).userProfiles)
          .insert(
            UserProfilesCompanion.insert(
              id: 'user-a',
              createdAt: DateTime(2026),
              updatedAt: DateTime(2026),
              name: 'Test',
              age: 30,
              gender: 'x',
              heightCm: 170,
              weightKg: 70,
            ),
          );
      expect(await dbFile.exists(), isTrue, reason: 'fixture sanity check');

      final widgetCalls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(widgetChannel, (call) async {
            widgetCalls.add(call);
            return true;
          });
      final notifCalls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(notifChannel, (call) async {
            notifCalls.add(call);
            return true;
          });

      final service = container.read(accountDeletionServiceProvider);
      final receipt = await service.wipeLocalDevice(
        userId: 'user-a',
        documentsDir: dbDir,
      );

      // 1. Drift DB file gone, and a FRESH connection at the same path sees
      // an empty schema — not the old row, not a crash.
      expect(receipt.databaseFilesDeleted, greaterThanOrEqualTo(1));
      expect(await dbFile.exists(), isFalse);
      final reopened = AppDatabase.forTesting(NativeDatabase(dbFile));
      expect(await reopened.select(reopened.userProfiles).get(), isEmpty);
      await reopened.close();

      // 2. appDatabaseProvider was actually invalidated — the next read
      // inside the SAME container gets a different instance, not the
      // closed one (which would throw on any query).
      final freshFromProvider = container.read(appDatabaseProvider);
      await freshFromProvider
          .select(freshFromProvider.userProfiles)
          .get(); // must not throw "database closed"

      // 3. Hive cleared — BOTH the owner's scope AND the guest (pre-login)
      // scope, not just whichever scope happened to be active at call time.
      final categories = Hive.box<Map>('lifeos_categories');
      expect(categories.get('user-a::row-1'), isNull);
      expect(
        categories.get('guest::row-1'),
        isNull,
        reason:
            'wipeLocalDevice must clear the guest scope too, not only '
            'the userId it was given',
      );

      // 4. Both secure-storage key services reset.
      expect(receipt.secureKeysCleared, isTrue);
      expect(
        dbStorage.data,
        isEmpty,
        reason: 'EncryptionKeyManager.resetAllKeys should have run',
      );
      expect(
        syncStorage.data,
        isEmpty,
        reason: 'SyncKeyService.deleteAllKeys should have run for user-a',
      );

      // 5. Widget nulled + redrawn.
      final saveSummary = widgetCalls.firstWhere(
        (c) => c.method == 'saveWidgetData' && c.arguments['id'] == 'summary',
      );
      expect(saveSummary.arguments['data'], isNull);
      expect(widgetCalls.map((c) => c.method), contains('updateWidget'));

      // 6. Every scheduled notification cancelled.
      expect(
        notifCalls.map((c) => c.method),
        contains('cancelAllNotifications'),
      );
    },
  );

  test('wipeLocalDevice — userId omitted skips SyncKeyService (nothing to '
      'scope the delete to) but still clears everything else', () async {
    final dbFile = File('${dbDir.path}/lifeos_encrypted.sqlite');
    final container = ProviderContainer(
      overrides: [
        accountDeletionServiceProvider.overrideWith(
          (ref) => AccountDeletionService(
            ref,
            deleteProviderCredentials: () async => completeProviderReceipts(),
          ),
        ),
        appDatabaseProvider.overrideWith((ref) {
          final db = AppDatabase.forTesting(NativeDatabase(dbFile));
          ref.onDispose(db.close);
          return db;
        }),
      ],
    );
    addTearDown(container.dispose);

    final service = container.read(accountDeletionServiceProvider);
    final receipt = await service.wipeLocalDevice(documentsDir: dbDir);

    expect(receipt.secureKeysCleared, isTrue);
    expect(dbStorage.data, isEmpty);
    // SyncKeyService was seeded for 'user-a' in setUp and NOT targeted —
    // its data must survive since no userId was given to scope the delete.
    expect(
      syncStorage.data,
      isNotEmpty,
      reason:
          'no userId means SyncKeyService.deleteAllKeys must not run '
          'for an arbitrary/wrong user',
    );
  });

  test('deleteAccountAndWipe — remote succeeds: passes an idempotency key '
      'through, signs out, and still runs the full local wipe', () async {
    final dbFile = File('${dbDir.path}/lifeos_encrypted.sqlite');
    final fakeAuth = FakeDeletableAuthService(currentUserId: 'user-a');
    final container = ProviderContainer(
      overrides: [
        accountDeletionServiceProvider.overrideWith(
          (ref) => AccountDeletionService(
            ref,
            deleteProviderCredentials: () async => completeProviderReceipts(),
          ),
        ),
        appDatabaseProvider.overrideWith((ref) {
          final db = AppDatabase.forTesting(NativeDatabase(dbFile));
          ref.onDispose(db.close);
          return db;
        }),
        authServiceProvider.overrideWithValue(fakeAuth),
      ],
    );
    addTearDown(container.dispose);

    final service = container.read(accountDeletionServiceProvider);
    final receipt = await service.deleteAccountAndWipe(documentsDir: dbDir);

    expect(receipt.remoteSucceeded, isTrue);
    expect(receipt.remoteError, isNull);
    expect(receipt.idempotencyKey, isNotEmpty);
    expect(fakeAuth.capturedIdempotencyKey, receipt.idempotencyKey);
    expect(fakeAuth.signOutCalled, isTrue);
    expect(receipt.localWipe.secureKeysCleared, isTrue);
    expect(dbStorage.data, isEmpty);
    expect(
      syncStorage.data,
      isEmpty,
      reason:
          'currentUser.id was read before the remote call cleared '
          'the session, so SyncKeyService.deleteAllKeys(user-a) ran',
    );
  });

  test('deleteAccountAndWipe — remote call throws: still signs out locally '
      'and still runs the full local wipe (local privacy must not depend '
      'on the network call succeeding)', () async {
    final dbFile = File('${dbDir.path}/lifeos_encrypted.sqlite');
    final fakeAuth = FakeDeletableAuthService(
      currentUserId: 'user-a',
      throwOnDelete: Exception('network unreachable'),
    );
    final container = ProviderContainer(
      overrides: [
        accountDeletionServiceProvider.overrideWith(
          (ref) => AccountDeletionService(
            ref,
            deleteProviderCredentials: () async => completeProviderReceipts(),
          ),
        ),
        appDatabaseProvider.overrideWith((ref) {
          final db = AppDatabase.forTesting(NativeDatabase(dbFile));
          ref.onDispose(db.close);
          return db;
        }),
        authServiceProvider.overrideWithValue(fakeAuth),
      ],
    );
    addTearDown(container.dispose);

    final service = container.read(accountDeletionServiceProvider);
    final receipt = await service.deleteAccountAndWipe(documentsDir: dbDir);

    expect(receipt.remoteSucceeded, isFalse);
    expect(receipt.remoteError, contains('network unreachable'));
    expect(
      fakeAuth.signOutCalled,
      isTrue,
      reason: 'must sign out locally even when the remote call failed',
    );
    expect(receipt.localWipe.secureKeysCleared, isTrue);
    expect(dbStorage.data, isEmpty);
    expect(await dbFile.exists(), isFalse);
  });

  for (final remoteFails in <bool>[false, true]) {
    for (final preflightMode in <String>['throws', 'incomplete']) {
      test('provider preflight $preflightMode exposes retry after '
          'remote ${remoteFails ? 'failure' : 'success'}', () async {
        final auth = FakeDeletableAuthService(
          currentUserId: 'user-a',
          throwOnDelete: remoteFails ? StateError('remote unavailable') : null,
        );
        var providerCalls = 0;
        var dbDeletes = 0;
        final container = ProviderContainer(
          overrides: [
            authServiceProvider.overrideWithValue(auth),
            accountDeletionServiceProvider.overrideWith(
              (ref) => AccountDeletionService(
                ref,
                deleteProviderCredentials: () async {
                  providerCalls++;
                  if (providerCalls == 1) {
                    if (preflightMode == 'throws') {
                      throw StateError('provider preflight unavailable');
                    }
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
                deleteDatabaseFiles: (_) async {
                  dbDeletes++;
                  return 0;
                },
                clearWidget: () async {},
                cancelNotifications: () async {},
              ),
            ),
          ],
        );
        addTearDown(container.dispose);

        final service = container.read(accountDeletionServiceProvider);
        await expectLater(
          service.deleteAccountAndWipe(documentsDir: dbDir),
          throwsA(anything),
        );
        expect(auth.deleteCalls, 1);
        expect(auth.signOutCalls, 1);
        expect(providerCalls, 1);
        expect(dbDeletes, 0, reason: 'no local wipe before credentials');
        expect(dbStorage.data, isNotEmpty);
        expect(AccountErasureUi.state.value.failed, isTrue);
        expect(AccountErasureUi.state.value.retry, isNotNull);
        expect(
          AccountErasureUi.state.value.remoteDeletionUnconfirmed,
          remoteFails,
        );

        await AccountErasureUi.state.value.retry!();
        expect(AccountErasureUi.state.value.failed, isFalse);
        expect(
          AccountErasureUi.state.value.remoteDeletionUnconfirmed,
          remoteFails,
        );
        expect(
          auth.deleteCalls,
          1,
          reason: 'local retry must not delete remotely again',
        );
        expect(auth.signOutCalls, 1, reason: 'session already signed out');
        expect(providerCalls, 2);
        expect(dbDeletes, 1);
        expect(dbStorage.data, isEmpty);
      });
    }
  }

  test('sign-out failure never reports completed erasure and retries only '
      'session invalidation', () async {
    final auth = FakeDeletableAuthService(
      currentUserId: 'user-a',
      signOutFailuresRemaining: 1,
    );
    var dbDeletes = 0;
    var providerCalls = 0;
    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        accountDeletionServiceProvider.overrideWith(
          (ref) => AccountDeletionService(
            ref,
            deleteProviderCredentials: () async {
              providerCalls++;
              return completeProviderReceipts();
            },
            deleteDatabaseFiles: (_) async {
              dbDeletes++;
              return 0;
            },
            clearWidget: () async {},
            cancelNotifications: () async {},
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await expectLater(
      container
          .read(accountDeletionServiceProvider)
          .deleteAccountAndWipe(documentsDir: dbDir),
      throwsA(isA<StateError>()),
    );
    expect(AccountErasureUi.state.value.failed, isTrue);
    expect(AccountErasureUi.state.value.retry, isNotNull);
    expect(auth.deleteCalls, 1);
    expect(auth.signOutCalls, 1);
    expect(dbDeletes, 1);
    final retry = AccountErasureUi.state.value.retry!;
    await Future.wait([retry(), retry()]);
    expect(AccountErasureUi.state.value.failed, isFalse);
    expect(auth.deleteCalls, 1);
    expect(auth.signOutCalls, 2);
    expect(dbDeletes, 1, reason: 'completed local wipe is not repeated');
    expect(providerCalls, 1);
  });

  test(
    'partial Hive erasure blocks full account success until local retry',
    () async {
      final auth = FakeDeletableAuthService(currentUserId: 'user-a');
      var hiveCalls = 0;
      var dbDeletes = 0;
      final container = ProviderContainer(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
          accountDeletionServiceProvider.overrideWith(
            (ref) => AccountDeletionService(
              ref,
              deleteProviderCredentials: () async => completeProviderReceipts(),
              deleteDatabaseFiles: (_) async {
                dbDeletes++;
                return 0;
              },
              clearWidget: () async {},
              cancelNotifications: () async {},
              wipeHiveScope: (_) async {
                hiveCalls++;
                if (hiveCalls == 1) throw StateError('Hive wipe incomplete');
              },
            ),
          ),
        ],
      );
      addTearDown(container.dispose);

      await expectLater(
        container
            .read(accountDeletionServiceProvider)
            .deleteAccountAndWipe(documentsDir: dbDir),
        throwsA(isA<StateError>()),
      );
      expect(AccountErasureUi.state.value.failed, isTrue);
      expect(auth.deleteCalls, 1);
      expect(auth.signOutCalls, 1);
      expect(dbDeletes, 1);
      await AccountErasureUi.state.value.retry!();
      expect(AccountErasureUi.state.value.failed, isFalse);
      expect(auth.deleteCalls, 1);
      expect(auth.signOutCalls, 1);
      expect(dbDeletes, 2);
    },
  );
}

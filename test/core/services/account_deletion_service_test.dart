// lifeos-02 account-only erasure on a shared device: real DB file, real
// HiveService scoped boxes, finance boxes and fake secure storages. Only the
// target account's records change; the shared DB file/keys, other accounts,
// the guest area and the unclaimed archive are verified unchanged.
// Provider sign-out tests below are byte-for-byte preserved.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:awesome_notifications/awesome_notifications_platform_interface.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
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
import 'package:lifeos/core/storage/account_purge_marker.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/transfer/set_aside_folders.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/finance/data/finance_prefs_store.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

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

/// A session that really ends with sign-out.
final class _SessionAuth extends FakeDeletableAuthService {
  _SessionAuth(String user) : _user = user, super(currentUserId: user);
  String? _user;

  @override
  AuthUser? get currentUser => _user == null ? null : super.currentUser;

  @override
  Future<void> signOut() async {
    await super.signOut();
    _user = null;
  }
}

/// The stored session appears only after the client has loaded it.
final class _LoadingAuth extends _SessionAuth {
  _LoadingAuth(super.user);

  bool loaded = false;

  @override
  AuthUser? get currentUser => loaded ? super.currentUser : null;
}

final class _RemoteProbeAuth extends FakeDeletableAuthService {
  _RemoteProbeAuth(this.probe) : super(currentUserId: 'user-a');
  final void Function() probe;

  @override
  Future<void> deleteAccount({String? idempotencyKey}) {
    probe();
    return super.deleteAccount(idempotencyKey: idempotencyKey);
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
    // Finance boxes, each holding user-a, user-b, guest and archive rows.
    for (final name in [
      FinanceRepository.entriesBoxName,
      FinanceRepository.assetsBoxName,
      FinanceRepository.snapshotsBoxName,
      'finance_rules',
    ]) {
      final box = await Hive.openBox<Map>(name);
      for (final owner in ['acct:user-a', 'acct:user-b', 'guest']) {
        if (name == FinanceRepository.snapshotsBoxName) {
          await box.put(FinanceOwnerEnvelope.qualifiedKey(owner, 'd1'), {
            'date': 'd1',
            FinanceOwnerEnvelope.key: owner,
          });
        } else {
          await box.put('$name-$owner', {
            'id': '$name-$owner',
            FinanceOwnerEnvelope.key: owner,
          });
        }
      }
      await box.put('$name-archive', {'id': '$name-archive'});
    }
    final financePrefs = await Hive.openBox<dynamic>(financePrefsBoxName);
    for (final owner in ['acct:user-a', 'acct:user-b', 'guest']) {
      await financePrefs.put(
        FinanceOwnerEnvelope.qualifiedKey(owner, 'budget_methodology'),
        'zero_based',
      );
    }
    await financePrefs.put('budget_methodology', 'flat');

    final categories = Hive.box<Map>('lifeos_categories');
    await categories.put('user-a::row-1', {'v': 'a1'});
    // All account/guest/foreign/unknown rows must survive blocked deletion.
    await categories.put('guest::row-1', {'v': 'g1'});
    await categories.put('user-b::row-1', {'v': 'b1'});
    await categories.put('legacy-unclaimed', {'v': 'unknown-owner'});
    await Hive.box<Map>(
      'lifeos_category_entries',
    ).put('user-a::e-1', {'v': 'a-entry'});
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

  /// One account-erasure attempt against the real fixture world. Returns what
  /// a test needs to check that ONLY the erased owner's records changed.
  Future<_Observation> runAccountOperation({
    required Future<Object?> Function(AccountDeletionService) operation,
    FakeDeletableAuthService? auth,
    bool closedHive = false,
    String providerMode = 'complete',
    int failScopePurges = 0,
    void Function()? duringProviderRemoval,
    BrainStorageMode brainMode = BrainStorageMode.encrypted,
    void Function()? atScopePurge,
    bool Function()? sessionReady,
  }) async {
    final fixtureAuth =
        auth ?? FakeDeletableAuthService(currentUserId: 'user-a');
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
    var scopeFailuresLeft = failScopePurges;
    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(fixtureAuth),
        brainStorageModeProvider.overrideWithValue(brainMode),
        privateDataErasureProvider.overrideWith((ref) {
          callbacks.add('private-resource-access');
          throw StateError('Account-only erasure must not close resources');
        }),
        appDatabaseProvider.overrideWith((ref) {
          final db = AppDatabase.forTesting(NativeDatabase(dbFile));
          ref.onDispose(db.close);
          return db;
        }),
        accountDeletionServiceProvider.overrideWith(
          (ref) => AccountDeletionService(
            ref,
            sessionReady: sessionReady ?? () => true,
            sessionWait: const Duration(milliseconds: 300),
            deleteProviderCredentials: () async {
              callbacks.add('provider-credentials');
              duringProviderRemoval?.call();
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
            // Former device-global seams: must never be invoked.
            closeDatabase: () async => callbacks.add('close-database'),
            deleteDatabaseFiles: (_) async {
              callbacks.add('delete-database');
              return 0;
            },
            resetEncryptionKeys: () async => callbacks.add('reset-keys'),
            clearWidget: () async => callbacks.add('clear-widget'),
            cancelNotifications: () async =>
                callbacks.add('cancel-notifications'),
            wipeHiveScope: (userId) async => callbacks.add('hive-scope'),
            // Real owner-targeted purges, with an optional injected failure.
            purgeScopeData: (scope) async {
              callbacks.add('scope-purge:$scope');
              atScopePurge?.call();
              if (scopeFailuresLeft > 0) {
                scopeFailuresLeft--;
                throw StateError('synthetic-private-scope-purge-error');
              }
              return HiveService.clearScopeData(scope);
            },
            supportDir: tempDir,
            tempDir: Directory('${tempDir.path}/purge_cache'),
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
            mode: InsertMode.insertOrIgnore,
          );
    }
    for (final owner in ['acct:user-a', 'acct:user-b', 'guest', '']) {
      await database
          .into(database.financeTransactions)
          .insert(
            FinanceTransactionsCompanion.insert(
              id: 'tx-${owner.isEmpty ? 'archive' : owner}',
              ownerRef: Value(owner),
              date: '2026-10-21',
              type: 'expense',
              amount: 12.5,
              category: 'food',
              createdAt: DateTime(2026),
              updatedAt: DateTime(2026),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user.persona', 'synthetic-owner-persona');
    await prefs.setString('old-private-extension', 'synthetic-unknown-owner');
    final hiveNames = [
      ...HiveService.scopedBoxNamesForTesting,
      'onboarding_flags',
      'app_meta',
      'legacy_private_unknown',
      FinanceRepository.entriesBoxName,
      FinanceRepository.assetsBoxName,
      FinanceRepository.snapshotsBoxName,
      'finance_rules',
    ];
    Map<String, Object?> hiveState() => {
      for (final name in hiveNames)
        name: jsonDecode(jsonEncode(Hive.box<Map>(name).toMap())),
      financePrefsBoxName: jsonDecode(
        jsonEncode(Hive.box<dynamic>(financePrefsBoxName).toMap()),
      ),
    };
    if (closedHive) await Hive.close();
    final before = _Snapshot(
      sql: await _sqlRows(database),
      hive: closedHive ? const {} : hiveState(),
      dbKeys: Map<String, String>.from(dbStorage.data),
      syncKeys: Map<String, String>.from(syncStorage.data),
      prefs: {for (final key in prefs.getKeys()) key: prefs.get(key)},
      dbFileExists: dbFile.existsSync(),
    );
    final lifecycleBefore = BackupLifecycle.erasureRevision;
    final service = container.read(accountDeletionServiceProvider);
    Object? outcome;
    try {
      outcome = await operation(service);
    } catch (error) {
      outcome = error;
    }
    if (closedHive) {
      for (final name in hiveNames) {
        await Hive.openBox<Map>(name);
      }
      await Hive.openBox<dynamic>(financePrefsBoxName);
    }
    await prefs.reload();
    return _Observation(
      database: database,
      outcome: outcome,
      service: service,
      auth: fixtureAuth,
      callbacks: callbacks,
      platformCalls: platformCalls,
      before: before,
      after: _Snapshot(
        sql: await _sqlRows(database),
        hive: hiveState(),
        dbKeys: Map<String, String>.from(dbStorage.data),
        syncKeys: Map<String, String>.from(syncStorage.data),
        prefs: {for (final key in prefs.getKeys()) key: prefs.get(key)},
        dbFileExists: dbFile.existsSync(),
      ),
      erasureRevisionChanged:
          BackupLifecycle.erasureRevision != lifecycleBefore,
    );
  }

  /// Nothing changed anywhere: a rejection before any work.
  void expectUntouched(_Observation run, {bool providerCalled = false}) {
    expect(run.auth.deleteCalls, 0);
    expect(run.auth.signOutCalls, 0);
    expect(run.callbacks, providerCalled ? ['provider-credentials'] : isEmpty);
    expect(run.platformCalls, isEmpty);
    expect(run.after.sql, run.before.sql);
    if (run.before.hive.isNotEmpty) expect(run.after.hive, run.before.hive);
    expect(run.after.dbKeys, run.before.dbKeys);
    expect(run.after.syncKeys, run.before.syncKeys);
    expect(run.after.prefs, run.before.prefs);
    expect(run.after.dbFileExists, isTrue);
    expect(run.erasureRevisionChanged, isFalse);
    expect(AccountErasureUi.state.value.retry, isNull);
    expect(AccountErasureUi.state.value.busy, isFalse);
  }

  /// Exactly [ownerRef]/[scope]'s records are gone; everything else is equal.
  void expectOnlyOwnerErased(
    _Observation run, {
    required String ownerRef,
    required String scope,
  }) {
    // Shared database file and every shared key survive.
    expect(run.after.dbFileExists, isTrue);
    expect(run.after.dbKeys, run.before.dbKeys);
    for (final legacy in [
      'close-database',
      'delete-database',
      'reset-keys',
      'clear-widget',
      'cancel-notifications',
      'hive-scope',
      'private-resource-access',
    ]) {
      expect(run.callbacks, isNot(contains(legacy)));
    }
    expect(run.platformCalls, isEmpty);
    // SQL: only the owner's finance row is removed.
    final expectedSql = Map<String, Object?>.from(run.before.sql)
      ..remove('finance_transactions:tx-$ownerRef');
    expect(run.after.sql, expectedSql);
    // Hive: only the owner's finance rows/keys and the scope's keys.
    final expectedHive = jsonDecode(jsonEncode(run.before.hive)) as Map;
    for (final entry in expectedHive.entries) {
      final box = entry.value as Map;
      box.removeWhere((key, value) {
        final k = key.toString();
        return (value is Map && value[FinanceOwnerEnvelope.key] == ownerRef) ||
            k.startsWith(FinanceOwnerEnvelope.qualifiedKey(ownerRef, '')) ||
            k.startsWith('$scope::');
      });
    }
    expect(run.after.hive, expectedHive);
    // Sync keys: only the erased account's.
    final expectedSync = Map<String, String>.from(run.before.syncKeys);
    if (scope != ScopeService.guestScope) {
      expectedSync.removeWhere((key, _) => key.contains(scope));
    }
    expect(run.after.syncKeys, expectedSync);
    expect(
      run.after.syncKeys.keys.where((key) => key.contains('user-b')),
      isNotEmpty,
    );
    expect(run.after.prefs, run.before.prefs);
  }

  test(
    'account deletion erases only the signed-in account on this device',
    () async {
      final run = await runAccountOperation(
        operation: (service) => service.deleteAccountAndWipe(
          idempotencyKeyOverride: 'synthetic-idempotency-key',
        ),
      );
      expect(run.outcome, isA<AccountDeletionReceipt>());
      final receipt = run.outcome! as AccountDeletionReceipt;
      expect(receipt.remoteSucceeded, isTrue);
      expect(receipt.idempotencyKey, 'synthetic-idempotency-key');
      expect(receipt.localWipe.databaseFilesDeleted, 0);
      expect(receipt.localWipe.secureKeysCleared, isFalse);
      expect(receipt.localWipe.ownerRecordsDeleted, greaterThan(0));
      expect(run.auth.deleteCalls, 1);
      expect(run.auth.capturedIdempotencyKey, 'synthetic-idempotency-key');
      expect(run.auth.signOutCalls, 1);
      expect(run.callbacks, ['provider-credentials', 'scope-purge:user-a']);
      expectOnlyOwnerErased(run, ownerRef: 'acct:user-a', scope: 'user-a');
      expect(AccountErasureUi.state.value.failed, isFalse);
      expect(AccountErasureUi.state.value.busy, isFalse);
      expect(AccountErasureUi.state.value.remoteDeletionUnconfirmed, isFalse);
    },
  );

  test('local-only purge of the current account erases only it', () async {
    final run = await runAccountOperation(
      operation: (service) =>
          service.wipeLocalDevice(userId: 'user-a', documentsDir: dbDir),
    );
    expect(run.outcome, isA<LocalWipeReceipt>());
    expect(run.auth.deleteCalls, 0);
    expect(run.auth.signOutCalls, 0);
    expectOnlyOwnerErased(run, ownerRef: 'acct:user-a', scope: 'user-a');
  });

  test(
    'local-only purge of the guest area erases only the guest area',
    () async {
      ScopeService.setCurrentUserId(null);
      final run = await runAccountOperation(
        auth: FakeDeletableAuthService(),
        operation: (service) => service.wipeLocalDevice(documentsDir: dbDir),
      );
      expect(run.outcome, isA<LocalWipeReceipt>());
      expectOnlyOwnerErased(
        run,
        ownerRef: FinanceOwnerRefs.guest,
        scope: ScopeService.guestScope,
      );
    },
  );

  for (final mismatch in [
    ('another account', 'user-b', 'user-a'),
    ('guest target while signed in', null, 'user-a'),
  ]) {
    test('local-only purge rejects ${mismatch.$1} before any work', () async {
      final run = await runAccountOperation(
        auth: FakeDeletableAuthService(currentUserId: mismatch.$3),
        closedHive: true,
        operation: (service) =>
            service.wipeLocalDevice(userId: mismatch.$2, documentsDir: dbDir),
      );
      expect(run.outcome, isA<AccountOwnerPurgeUnavailable>());
      expectUntouched(run);
    });
  }

  for (final auth in [
    ('no session', null),
    ('auth/scope mismatch', 'user-b'),
  ]) {
    test('account deletion rejects ${auth.$1} before any work', () async {
      final run = await runAccountOperation(
        auth: FakeDeletableAuthService(currentUserId: auth.$2),
        operation: (service) => service.deleteAccountAndWipe(),
      );
      expect(run.outcome, isA<AccountOwnerPurgeUnavailable>());
      expectUntouched(run);
    });
  }

  test('a failed remote deletion erases nothing local', () async {
    final run = await runAccountOperation(
      auth: FakeDeletableAuthService(
        currentUserId: 'user-a',
        throwOnDelete: Exception('synthetic-private-network-error'),
      ),
      operation: (service) => service.deleteAccountAndWipe(),
    );
    expect(run.outcome, isA<AccountRemoteDeletionFailed>());
    expect(run.outcome.toString(), isNot(contains('synthetic-private')));
    expect(run.auth.deleteCalls, 1);
    expect(run.auth.signOutCalls, 0);
    expect(run.callbacks, ['provider-credentials']);
    expect(run.after.sql, run.before.sql);
    expect(run.after.hive, run.before.hive);
    expect(run.after.syncKeys, run.before.syncKeys);
    expect(run.after.dbKeys, run.before.dbKeys);
    expect(run.erasureRevisionChanged, isFalse);
  });

  for (final mode in ['throws', 'incomplete']) {
    test('provider credential removal $mode blocks before remote', () async {
      final run = await runAccountOperation(
        providerMode: mode,
        operation: (service) => service.deleteAccountAndWipe(),
      );
      expect(
        run.outcome,
        mode == 'throws' ? isA<StateError>() : isA<AccountDeletionBlocked>(),
      );
      expectUntouched(run, providerCalled: true);
    });
  }

  test(
    'a failed sign-out keeps the erasure detached and retries only it',
    () async {
      final run = await runAccountOperation(
        auth: FakeDeletableAuthService(
          currentUserId: 'user-a',
          signOutFailuresRemaining: 1,
        ),
        operation: (service) => service.deleteAccountAndWipe(),
      );
      expect(run.outcome, isA<StateError>());
      expect(run.auth.deleteCalls, 1);
      // The target stays stored until the last step is done.
      expect(run.after.prefs.remove(AccountPurgeMarker.key), 'user-a');
      expectOnlyOwnerErased(run, ownerRef: 'acct:user-a', scope: 'user-a');
      final state = AccountErasureUi.state.value;
      expect(state.failed, isTrue);
      expect(state.retry, isNotNull);
      await state.retry!();
      expect(run.auth.deleteCalls, 1, reason: 'remote is never repeated');
      expect(run.auth.signOutCalls, 2);
      expect(run.callbacks.where((c) => c.startsWith('scope-purge')), [
        'scope-purge:user-a',
      ]);
      expect(await AccountPurgeMarker.readAll(), isEmpty);
      expect(AccountErasureUi.state.value.failed, isFalse);
      expect(AccountErasureUi.state.value.retry, isNull);
    },
  );

  test(
    'a failed local purge after remote success retries the SAME target',
    () async {
      final run = await runAccountOperation(
        failScopePurges: 1,
        operation: (service) => service.deleteAccountAndWipe(),
      );
      expect(run.outcome, isA<StateError>());
      expect(run.auth.deleteCalls, 1);
      expect(run.auth.signOutCalls, 0);
      final state = AccountErasureUi.state.value;
      expect(state.failed, isTrue);
      // Another account signs in before the retry: the retry still erases
      // only user-a (explicit target), never the new current scope.
      ScopeService.setCurrentUserId('user-b');
      await state.retry!();
      expect(run.auth.deleteCalls, 1);
      expect(run.auth.signOutCalls, 1);
      expect(run.callbacks.where((c) => c.startsWith('scope-purge')), [
        'scope-purge:user-a',
        'scope-purge:user-a',
      ]);
      final after = await _sqlRows(run.database);
      expect(
        after.keys,
        isNot(contains('finance_transactions:tx-acct:user-a')),
      );
      expect(after.keys, contains('finance_transactions:tx-acct:user-b'));
      expect(
        Hive.box<Map>('lifeos_categories').containsKey('user-b::row-1'),
        isTrue,
      );
      expect(
        Hive.box<Map>('lifeos_categories').containsKey('user-a::row-1'),
        isFalse,
      );
    },
  );

  for (final transition in ['A-B', 'A-guest', 'A-B-A']) {
    test('$transition before the remote call cannot retarget it', () async {
      final run = await runAccountOperation(
        duringProviderRemoval: () {
          ScopeService.setCurrentUserId(
            transition == 'A-guest' ? null : 'user-b',
          );
          if (transition == 'A-B-A') ScopeService.setCurrentUserId('user-a');
        },
        operation: (service) => service.deleteAccountAndWipe(),
      );
      expect(run.outcome, isA<AccountOwnerPurgeUnavailable>());
      expect(run.auth.deleteCalls, 0);
      expect(run.after.sql, run.before.sql);
      expect(run.after.hive, run.before.hive);
      expect(run.after.syncKeys, run.before.syncKeys);
    });
  }

  group('L2-021: files and an interrupted deletion', () {
    late List<File> temporary;
    late List<File> kept;

    File seed(String path) => File(path)
      ..createSync(recursive: true)
      ..writeAsStringSync('synthetic');

    setUp(() {
      final cache = '${tempDir.path}/purge_cache';
      temporary = [
        seed('$cache/share/lifeos-health-report.pdf'),
        seed('$cache/share_plus/lifeos-veri-2026-12-01.zip'),
        seed('$cache/zreport_1.m4a'),
      ];
      kept = [
        // Set-aside folders of a restore and old backups: owner unknown.
        seed('${tempDir.path}/lifeos_yana_2026-12-01/app_meta.hive'),
        seed('${dbDir.path}/lifeos_yana_2026-12-02_1/brain.sqlite'),
        seed('${dbDir.path}/lifeos_backups/backup.json'),
        seed('$cache/WebView/state'),
      ];
    });

    String? marker(_Observation run) =>
        run.after.prefs[AccountPurgeMarker.key] as String?;

    void expectFiles() {
      expect(temporary.where((f) => f.existsSync()), isEmpty);
      for (final f in kept) {
        expect(f.existsSync(), isTrue, reason: f.path);
      }
    }

    test('account deletion removes temporary files and keeps what may be '
        'another account\'s only copy', () async {
      final run = await runAccountOperation(
        operation: (service) => service.deleteAccountAndWipe(),
      );
      expect(run.outcome, isA<AccountDeletionReceipt>());
      expectFiles();
      expectOnlyOwnerErased(run, ownerRef: 'acct:user-a', scope: 'user-a');
    });

    test('the target is stored after the server answer and before the local '
        'purge', () async {
      final prefs = await SharedPreferences.getInstance();
      Object? atRemote = 'not called';
      Object? atPurge = 'not called';
      final run = await runAccountOperation(
        auth: _RemoteProbeAuth(
          () => atRemote = prefs.get(AccountPurgeMarker.key),
        ),
        atScopePurge: () => atPurge = prefs.get(AccountPurgeMarker.key),
        operation: (service) => service.deleteAccountAndWipe(),
      );
      expect(run.outcome, isA<AccountDeletionReceipt>());
      expect(atRemote, isNull);
      expect(atPurge, 'user-a');
      expect(marker(run), isNull);
    });

    test('a failed remote deletion stores nothing', () async {
      final run = await runAccountOperation(
        auth: FakeDeletableAuthService(
          currentUserId: 'user-a',
          throwOnDelete: Exception('synthetic'),
        ),
        operation: (service) => service.deleteAccountAndWipe(),
      );
      expect(run.outcome, isA<AccountRemoteDeletionFailed>());
      expect(marker(run), isNull);
      expect(temporary.every((f) => f.existsSync()), isTrue);
    });

    test('an app that ended after the server answer: the next start erases '
        'only that account and signs it out', () async {
      await AccountPurgeMarker.write('user-a');
      final auth = _SessionAuth('user-a');
      final run = await runAccountOperation(
        auth: auth,
        operation: (service) => service.resumeInterruptedPurge(),
      );
      expect(run.outcome, isNull);
      expect(auth.deleteCalls, 0, reason: 'remote is never repeated');
      expect(auth.signOutCalls, 1);
      expect(ScopeService.currentUserId(), isNull);
      expectFiles();
      expect(marker(run), isNull);
      run.before.prefs.remove(AccountPurgeMarker.key);
      expectOnlyOwnerErased(run, ownerRef: 'acct:user-a', scope: 'user-a');
    });

    test('another account holds the session: it stays signed in and keeps '
        'every record', () async {
      await AccountPurgeMarker.write('user-a');
      ScopeService.setCurrentUserId('user-b');
      final auth = _SessionAuth('user-b');
      final run = await runAccountOperation(
        auth: auth,
        operation: (service) => service.resumeInterruptedPurge(),
      );
      expect(auth.signOutCalls, 0);
      expect(ScopeService.currentUserId(), 'user-b');
      expect(marker(run), isNull);
      run.before.prefs.remove(AccountPurgeMarker.key);
      expectOnlyOwnerErased(run, ownerRef: 'acct:user-a', scope: 'user-a');
    });

    test('a purge that fails again keeps the target for the next start and '
        'does not throw', () async {
      await AccountPurgeMarker.write('user-a');
      final run = await runAccountOperation(
        auth: _SessionAuth('user-a'),
        failScopePurges: 1,
        operation: (service) => service.resumeInterruptedPurge(),
      );
      expect(run.outcome, isNull);
      expect(marker(run), 'user-a');
      expect(ScopeService.currentUserId(), isNull);
      await run.service.resumeInterruptedPurge();
      expect(await AccountPurgeMarker.readAll(), isEmpty);
      expect(
        Hive.box<Map>('lifeos_categories').containsKey('user-a::row-1'),
        isFalse,
      );
    });

    test('a session that cannot be closed keeps the target', () async {
      await AccountPurgeMarker.write('user-a');
      final run = await runAccountOperation(
        auth: _SessionAuth('user-a')..signOutFailuresRemaining = 1,
        operation: (service) => service.resumeInterruptedPurge(),
      );
      expect(run.outcome, isNull);
      expect(marker(run), 'user-a');
    });

    test('a session that is still loading: the start waits for it and then '
        'closes it', () async {
      await AccountPurgeMarker.write('user-a');
      final auth = _LoadingAuth('user-a');
      var reads = 0;
      final run = await runAccountOperation(
        auth: auth,
        sessionReady: () => auth.loaded = ++reads > 2,
        operation: (service) => service.resumeInterruptedPurge(),
      );
      expect(run.outcome, isNull);
      expect(auth.signOutCalls, 1);
      expect(marker(run), isNull);
    });

    test('a session that does not load in time keeps the target', () async {
      await AccountPurgeMarker.write('user-a');
      final auth = _LoadingAuth('user-a');
      final run = await runAccountOperation(
        auth: auth,
        sessionReady: () => false,
        operation: (service) => service.resumeInterruptedPurge(),
      );
      expect(run.outcome, isNull);
      expect(marker(run), 'user-a');
      expect(
        Hive.box<Map>('lifeos_categories').containsKey('user-a::row-1'),
        isFalse,
      );
    });

    test('a second account deletion keeps the target of the first', () async {
      await AccountPurgeMarker.write('user-z');
      final run = await runAccountOperation(
        operation: (service) => service.deleteAccountAndWipe(),
      );
      expect(run.outcome, isA<AccountDeletionReceipt>());
      expect(await AccountPurgeMarker.readAll(), ['user-z']);
    });

    test('every stored target is finished by one start', () async {
      await AccountPurgeMarker.write('user-a');
      await AccountPurgeMarker.write('user-b');
      await AccountPurgeMarker.write('user-a');
      expect(await AccountPurgeMarker.readAll(), ['user-a', 'user-b']);
      await runAccountOperation(
        auth: _SessionAuth('user-b'),
        operation: (service) => service.resumeInterruptedPurge(),
      );
      expect(await AccountPurgeMarker.readAll(), isEmpty);
      final rows = Hive.box<Map>('lifeos_categories');
      expect(rows.containsKey('user-a::row-1'), isFalse);
      expect(rows.containsKey('user-b::row-1'), isFalse);
    });

    test('the guest space is never a target', () async {
      SharedPreferences.setMockInitialValues({
        AccountPurgeMarker.key: ScopeService.guestScope,
      });
      expect(await AccountPurgeMarker.readAll(), isEmpty);
    });

    test('brain store only in memory: the target stays for a start that '
        'reaches the store on disk', () async {
      await AccountPurgeMarker.write('user-a');
      final run = await runAccountOperation(
        auth: _SessionAuth('user-a'),
        brainMode: BrainStorageMode.inMemoryFallback,
        operation: (service) => service.resumeInterruptedPurge(),
      );
      expect(marker(run), 'user-a');
    });

    test('no stored target: a start changes nothing', () async {
      final run = await runAccountOperation(
        operation: (service) => service.resumeInterruptedPurge(),
      );
      expect(run.outcome, isNull);
      expectUntouched(run);
      expect(temporary.every((f) => f.existsSync()), isTrue);
    });

    for (final (name, operation)
        in <(String, Future<Object?> Function(AccountDeletionService))>[
          ('account deletion', (s) => s.deleteAccountAndWipe()),
          ('local purge', (s) => s.wipeLocalDevice(userId: 'user-a')),
        ]) {
      test('a pending transfer restore refuses the $name before any '
          'work', () async {
        seed('${tempDir.path}/${SetAsideFolders.restoreMarkerName}');
        final run = await runAccountOperation(operation: operation);
        expect(run.outcome, isA<AccountOwnerPurgeUnavailable>());
        expectUntouched(run);
        expect(temporary.every((f) => f.existsSync()), isTrue);
      });
    }
  });

  test('a running lifecycle wipe rejects both entry points', () async {
    final release = Completer<void>();
    final wiping = BackupLifecycle.wipe(() => release.future);
    try {
      final run = await runAccountOperation(
        operation: (service) => service.deleteAccountAndWipe(),
      );
      expect(run.outcome, isA<AccountOwnerPurgeUnavailable>());
      final local = await runAccountOperation(
        operation: (service) => service.wipeLocalDevice(userId: 'user-a'),
      );
      expect(local.outcome, isA<AccountOwnerPurgeUnavailable>());
      expect(run.auth.deleteCalls + local.auth.deleteCalls, 0);
    } finally {
      release.complete();
      await wiping;
    }
  });
}

Future<Map<String, Object?>> _sqlRows(AppDatabase db) async {
  final rows = <String, Object?>{};
  for (final table in ['user_profiles', 'finance_transactions']) {
    for (final row in await db.customSelect('SELECT * FROM $table').get()) {
      rows['$table:${row.data['id']}'] = row.data;
    }
  }
  return rows;
}

final class _Snapshot {
  const _Snapshot({
    required this.sql,
    required this.hive,
    required this.dbKeys,
    required this.syncKeys,
    required this.prefs,
    required this.dbFileExists,
  });
  final Map<String, Object?> sql;
  final Map<String, Object?> hive;
  final Map<String, String> dbKeys;
  final Map<String, String> syncKeys;
  final Map<String, Object?> prefs;
  final bool dbFileExists;
}

final class _Observation {
  const _Observation({
    required this.database,
    required this.outcome,
    required this.service,
    required this.auth,
    required this.callbacks,
    required this.platformCalls,
    required this.before,
    required this.after,
    required this.erasureRevisionChanged,
  });
  final AppDatabase database;
  final Object? outcome;
  final AccountDeletionService service;
  final FakeDeletableAuthService auth;
  final List<String> callbacks;
  final List<MethodCall> platformCalls;
  final _Snapshot before;
  final _Snapshot after;
  final bool erasureRevisionChanged;
}

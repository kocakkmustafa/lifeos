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
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqlite3/sqlite3.dart' as raw;

import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/core/export/full_export_service.dart';
import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/database/finance_rollback_point.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:lifeos/core/integrity/secure_wipe_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/privacy/pending_purge.dart';
import 'package:lifeos/core/privacy/usage_counting.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/core/services/river_sensitive_choice.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthApiException;
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/account_erasure_ui.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/journal_store.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/core/storage/user_profile_store.dart';
import 'package:lifeos/core/transfer/set_aside_folders.dart';
import 'package:lifeos/core/transfer/transfer_export_service.dart'
    show TransferLiveData;
import 'package:lifeos/core/transfer/transfer_keys.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/finance/data/finance_prefs_store.dart';
import 'package:lifeos/features/finance/data/repositories/finance_repository.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';
import 'package:lifeos/features/settings/account_deletion_flow.dart';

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
class FakeDeletableAuthService
    implements AuthService, RemoteAccountStateAuthService {
  FakeDeletableAuthService({
    this.currentUserId,
    this.throwOnDelete,
    this.signOutFailuresRemaining = 0,
    this.onDelete,
    this.accountState = RemoteAccountState.exists,
  });

  /// What the server says about the account after a failed request.
  RemoteAccountState accountState;
  final List<String> accountStateAsks = [];

  /// Holds the answer until the test lets it go.
  Future<void>? holdAsk;

  @override
  Future<RemoteAccountState> remoteAccountState(String userId) async {
    accountStateAsks.add(userId);
    if (holdAsk case final hold?) await hold;
    return accountState;
  }

  final String? currentUserId;
  final Object? throwOnDelete;

  /// Runs inside deleteAccount (before it throws/returns): lets a test observe
  /// device state at the moment the remote call happens.
  final Future<void> Function()? onDelete;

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
    await onDelete?.call();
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

/// YENI-73: the production auth's sign-in age capability, scripted.
final class AgedAuthService extends FakeDeletableAuthService
    implements RecentSignInAuthService {
  AgedAuthService({
    required this.age,
    this.anonymous = false,
    super.throwOnDelete,
  }) : super(currentUserId: 'user-a');

  final int? age;
  final bool anonymous;

  @override
  AuthUser? get currentUser {
    final user = super.currentUser;
    if (user == null || !anonymous) return user;
    return AuthUser(id: user.id, email: '', isAnonymous: true);
  }

  @override
  int? authAgeSeconds() => age;
}

class _NoKeys extends Fake implements TransferKeyStore {
  @override
  Future<void> delete(String name) async {}
}

class _NoLive extends Fake implements TransferLiveData {}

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

/// Where the journal of an unfinished encryption would be.
class _TempPath extends PathProviderPlatform {
  _TempPath(this.path);
  final String path;
  @override
  Future<String?> getTemporaryPath() async => path;
}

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
    // LIFE-249: günlük listesi ana kutuda (`<scope>::journal_entries`); hesap
    // silme adımı onu açık bulur (üretimde init() her zaman açar).
    await Hive.openBox<dynamic>('lifeos');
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

    // LIFE-DEL-01: secure_settings is device-global but holds the chat's
    // scope-keyed pending notes (plain text) plus device settings.
    final secureSettings = await Hive.openBox<dynamic>('secure_settings');
    for (final scope in ['user-a', 'user-b', 'guest']) {
      await secureSettings.put(
        HiveService.chatPendingNotesKeyFor(scope),
        '[{"id":"n-$scope","text":"synthetic-note-$scope","at":"2026-01-01"}]',
      );
    }
    await secureSettings.put(HiveService.chatPendingNotesBaseKey, 'legacy');
    await secureSettings.put('mentor_persona_test', 'device-setting');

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
    bool failDeviceWipe = false,
    void Function()? duringProviderRemoval,
    bool seedRollbackPoint = false,
    int? userVersion,
    Future<int?> Function()? readUserVersion,
    Future<void> Function(String state)? setWipeMarker,
    // Keeps only this account's owned records (ownerless rows stay), plus one
    // record of another account when [otherTrace] names a store.
    String? onlyOwner,
    String? otherTrace,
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
    final container = ProviderContainer(
      overrides: [
        authServiceProvider.overrideWithValue(fixtureAuth),
        appDatabaseProvider.overrideWith((ref) {
          final db = AppDatabase.forTesting(NativeDatabase(dbFile));
          ref.onDispose(db.close);
          return db;
        }),
        accountDeletionServiceProvider.overrideWith(
          (ref) => AccountDeletionService(
            ref,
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
            readUserVersion: readUserVersion,
            setWipeMarker: setWipeMarker,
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
            // Real owner-targeted purge (wipeLocalDevice path only; account
            // deletion wipes the whole device instead).
            purgeScopeData: (scope) async {
              callbacks.add('scope-purge:$scope');
              final removed = await HiveService.clearScopeData(scope);
              // The main store closes before the leftover files are judged.
              if (otherTrace == 'personal_meta-staging') {
                final name = '${PersonalMetaBox.boxName}__enc';
                await (await Hive.openBox<dynamic>(name)).close();
              }
              if (otherTrace == 'personal_meta-closed') {
                await Hive.box<dynamic>(PersonalMetaBox.boxName).close();
              }
              if (otherTrace == 'closed') {
                await Hive.box<dynamic>('lifeos').close();
              }
              return removed;
            },
            supportDir: tempDir,
            tempDir: Directory('${tempDir.path}/wipe_cache'),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);
    // The real composition-root resource: closes/reopens databases and
    // invalidates every provider around the device wipe.
    container.read(privateDataErasureProvider);
    final database = container.read(appDatabaseProvider);
    if (failDeviceWipe) {
      // A directory squatting on a database file name cannot be deleted.
      Directory('${dbDir.path}/brain.sqlite').createSync();
      File('${dbDir.path}/brain.sqlite/x').writeAsBytesSync([1]);
    }
    if (userVersion != null) {
      await database.customStatement('PRAGMA user_version = $userVersion');
    }
    if (seedRollbackPoint) {
      for (final name in [
        'lifeos_encrypted.pre-v22.sqlite',
        'lifeos_encrypted.pre-v22.sqlite.tmp',
      ]) {
        File('${dbDir.path}/$name').writeAsBytesSync([1, 2, 3]);
      }
    }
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
    for (final day in ['2026-10-20', '2026-10-21']) {
      await database
          .into(database.healthDailyLogs)
          .insert(
            HealthDailyLogsCompanion.insert(
              id: 'health-$day',
              createdAt: DateTime(2026),
              updatedAt: DateTime(2026),
              date: day,
              caloriesConsumed: 100,
              protein: 1,
              carbs: 1,
              fats: 1,
              waterMl: 1,
              sleepHours: 7,
              workoutCompleted: false,
              cardioMinutes: 0,
              stretchCompleted: false,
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
    // A device wipe closes Hive: a closed box reads as empty here, the
    // on-disk state is asserted separately where it matters.
    Map<String, Object?> hiveState() => {
      for (final name in hiveNames)
        name: Hive.isBoxOpen(name)
            ? jsonDecode(jsonEncode(Hive.box<Map>(name).toMap()))
            : <String, Object?>{},
      financePrefsBoxName: Hive.isBoxOpen(financePrefsBoxName)
          ? jsonDecode(
              jsonEncode(Hive.box<dynamic>(financePrefsBoxName).toMap()),
            )
          : <String, Object?>{},
    };
    if (onlyOwner != null) {
      for (final name in HiveService.scopedBoxNamesForTesting) {
        final box = Hive.box<Map>(name);
        await box.deleteAll([
          for (final key in box.keys)
            if ('$key'.contains('::') && !'$key'.startsWith('$onlyOwner::'))
              key,
        ]);
      }
      // The finance boxes too: a record there names its owner in the row or in
      // the key, and one that names nobody stays.
      for (final name in [
        FinanceRepository.entriesBoxName,
        FinanceRepository.assetsBoxName,
        FinanceRepository.snapshotsBoxName,
        'finance_rules',
        financePrefsBoxName,
      ]) {
        final box = name == financePrefsBoxName
            ? Hive.box<dynamic>(name)
            : Hive.box<Map>(name);
        await box.deleteAll([
          for (final key in box.keys)
            for (final owner in ['acct:user-a', 'acct:user-b', 'guest'])
              if (owner != 'acct:$onlyOwner' &&
                  ('$key' == '$name-$owner' ||
                      '$key'.startsWith(
                        FinanceOwnerEnvelope.qualifiedKey(owner, ''),
                      )))
                key,
        ]);
      }
      // Unsent chat text of the others is a record of theirs too (L2-225).
      await Hive.box<dynamic>('secure_settings').deleteAll([
        for (final scope in ['user-a', 'user-b', 'guest'])
          if (scope != onlyOwner) HiveService.chatPendingNotesKeyFor(scope),
      ]);
      await database.customStatement(
        "DELETE FROM finance_transactions WHERE owner_ref NOT IN (?, '')",
        ['acct:$onlyOwner'],
      );
    }
    switch (otherTrace) {
      case 'copy-cursor':
        // The copy's progress (L2-045): its cursor row names no person.
        await database.customStatement(
          'INSERT INTO legacy_copy_runs (id, run_id, store, name, owner_ref, '
          "codec_version) VALUES ('r|*|*|*', 'r', '*', '*', '*', 1)",
        );
      case 'hive':
        await Hive.box<Map>('lifeos_categories').put('user-b::x', {'v': 1});
      case 'profile':
        await (await Hive.openBox<dynamic>(
          UserProfileStore.boxName,
        )).put(UserProfileStore.scopedKey('user-b'), {'v': 1});
      case 'personal_meta':
        await (await Hive.openBox<dynamic>(
          PersonalMetaBox.boxName,
        )).put('user-b::permaScores', {'v': 1});
      case 'personal_meta-bare':
        // No first account is known: the value is the guest's.
        await (await Hive.openBox<dynamic>(
          PersonalMetaBox.boxName,
        )).put('permaScores', {'v': 1});
      case 'personal_meta-closed':
        await Hive.openBox<dynamic>(PersonalMetaBox.boxName);
      case 'people':
        // L2-083: the guest's people cards are another owner's data.
        await (Hive.isBoxOpen('lifeos')
                ? Hive.box<dynamic>('lifeos')
                : await Hive.openBox<dynamic>('lifeos'))
            .put(PeopleCardKeys.keyOf('guest'), ['card']);
      case 'closed':
        await (await Hive.openBox<dynamic>(
          'lifeos',
        )).put(JournalStore.key('user-b'), '[]');
      case 'app_meta-unreadable':
        await HiveService.writeAppMeta({'scopes': 'x'});
      case 'app_meta':
        await HiveService.writeAppMeta({
          'scopes': {'user-b': <String, Object?>{}},
        });
      case 'sql':
        await database
            .into(database.financeTransactions)
            .insert(
              FinanceTransactionsCompanion.insert(
                id: 'tx-other',
                ownerRef: const Value('acct:user-b'),
                date: '2026-10-21',
                type: 'expense',
                amount: 1,
                category: 'food',
                createdAt: DateTime(2026),
                updatedAt: DateTime(2026),
              ),
            );
    }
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
    final dbFileExistsAfter = dbFile.existsSync();
    // A device wipe closes (and invalidates) the container's database and
    // deletes its file: read the post-state through a fresh handle (opening a
    // deleted file recreates an empty schema, which is what the app sees).
    AppDatabase observed = database;
    try {
      await database.customSelect('SELECT 1').get();
    } catch (_) {
      observed = AppDatabase.forTesting(NativeDatabase(dbFile));
      addTearDown(observed.close);
    }
    return _Observation(
      database: observed,
      outcome: outcome,
      service: service,
      auth: fixtureAuth,
      callbacks: callbacks,
      platformCalls: platformCalls,
      before: before,
      after: _Snapshot(
        sql: await _sqlRows(observed),
        hive: hiveState(),
        dbKeys: Map<String, String>.from(dbStorage.data),
        syncKeys: Map<String, String>.from(syncStorage.data),
        prefs: {for (final key in prefs.getKeys()) key: prefs.get(key)},
        dbFileExists: dbFileExistsAfter,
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
    // L2-225: reminders and the widget show the guest's records too.
    bool clearsOutsideApp = false,
  }) {
    // Shared database file and every shared key survive.
    expect(run.after.dbFileExists, isTrue);
    expect(run.after.dbKeys, run.before.dbKeys);
    for (final legacy in [
      'close-database',
      'delete-database',
      'reset-keys',
      'hive-scope',
    ]) {
      expect(run.callbacks, isNot(contains(legacy)));
    }
    for (final outside in ['clear-widget', 'cancel-notifications']) {
      expect(
        run.callbacks,
        clearsOutsideApp ? contains(outside) : isNot(contains(outside)),
      );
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

  /// LIFE-DEL-02: nothing of the device's local data is left — every Drift
  /// table empty (or file gone), no Hive box file on disk, secure storage and
  /// preferences empty, the database file deleted.
  Future<void> expectDeviceWiped(_Observation run) async {
    expect(run.after.dbFileExists, isFalse, reason: 'database file deleted');
    expect(run.after.sql, isEmpty);
    for (final table in run.database.allTables) {
      final n = await run.database
          .customSelect('SELECT COUNT(*) AS n FROM "${table.actualTableName}"')
          .getSingle();
      expect(n.read<int>('n'), 0, reason: table.actualTableName);
    }
    final hiveFiles = [
      for (final f in tempDir.listSync().whereType<File>())
        if (RegExp(r'\.(hive|hivec|lock)$').hasMatch(f.path)) f.path,
    ];
    expect(hiveFiles, isEmpty, reason: 'every Hive box file removed');
    expect(await const FlutterSecureStorage().readAll(), isEmpty);
    expect(
      run.after.prefs.keys.where((k) => !k.startsWith('integrity_')),
      isEmpty,
    );
    expect(run.after.syncKeys.keys.where((k) => k.contains('user-a')), isEmpty);
    expect(run.callbacks, isNot(contains('scope-purge:user-a')));
    expect(AccountErasureUi.state.value.failed, isFalse);
    expect(AccountErasureUi.state.value.busy, isFalse);
  }

  test(
    'account deletion erases this account and keeps B and the guest area',
    () async {
      final run = await runAccountOperation(
        operation: (service) => service.deleteAccountAndWipe(
          idempotencyKeyOverride: 'synthetic-idempotency-key',
          documentsDir: dbDir,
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
      expect(run.auth.signOutCalls, 1);
      expect(run.callbacks, [
        'provider-credentials',
        'cancel-notifications',
        'clear-widget',
        'scope-purge:user-a',
      ]);
      expect(run.after.dbFileExists, isTrue);
      expect(
        run.before.sql.keys,
        contains('finance_transactions:tx-acct:user-a'),
      );
      expect(
        run.after.sql.keys,
        isNot(contains('finance_transactions:tx-acct:user-a')),
      );
      for (final key in [
        'finance_transactions:tx-acct:user-b',
        'finance_transactions:tx-guest',
        'user_profiles:user-b',
      ]) {
        expect(run.after.sql.keys, contains(key), reason: key);
      }
      expect(run.after.hive['lifeos_categories'], contains('user-b::row-1'));
      expect(run.after.hive['lifeos_categories'], contains('guest::row-1'));
      expect(
        run.after.hive['lifeos_categories'],
        isNot(contains('user-a::row-1')),
      );
      expect(
        run.after.syncKeys.keys.where((k) => k.contains('user-a')),
        isEmpty,
      );
      expect(
        run.after.syncKeys.keys.where((k) => k.contains('user-b')),
        isNotEmpty,
      );
      expect(await FailureJournal.getWipeState(), 'completed');
      expect(await SecureWipeService.checkAndResumeWipe(), isFalse);
      expect(AccountErasureUi.state.value.failed, isFalse);
    },
  );

  test(
    'when nobody else has data, account deletion wipes the whole device',
    () async {
      final cache = Directory('${tempDir.path}/wipe_cache')..createSync();
      File('${cache.path}/stale.bin').writeAsBytesSync([1]);
      final run = await runAccountOperation(
        onlyOwner: 'user-a',
        operation: (service) => service.deleteAccountAndWipe(
          idempotencyKeyOverride: 'synthetic-idempotency-key',
          documentsDir: dbDir,
        ),
      );
      expect(run.outcome, isA<AccountDeletionReceipt>());
      final receipt = run.outcome! as AccountDeletionReceipt;
      expect(receipt.remoteSucceeded, isTrue);
      expect(receipt.localWipe.databaseFilesDeleted, greaterThan(0));
      expect(receipt.localWipe.secureKeysCleared, isTrue);
      expect(receipt.localWipe.hiveWipeFailed, isFalse);
      expect(run.auth.signOutCalls, 1);
      expect(run.callbacks, [
        'provider-credentials',
        'cancel-notifications',
        'clear-widget',
      ]);
      await expectDeviceWiped(run);
      expect(cache.existsSync(), isTrue);
      expect(cache.listSync(), isEmpty);
    },
  );

  test(
    'after the wipe the app boots first-run: onboarding flags reset',
    () async {
      final run = await runAccountOperation(
        onlyOwner: 'user-a',
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
      );
      expect(run.outcome, isA<AccountDeletionReceipt>());
      // The next boot re-initialises Hive (BootScreen); fresh boxes are empty.
      await HiveService.initForTesting(tempDir.path);
      expect(HiveService.readOnboardingCompleted(), isFalse);
      expect(HiveService.readMedicalDisclaimerAccepted(), isFalse);
      expect(HiveService.readOnboardingExitMode(), isNot('finish_later'));
      expect(ScopeService.currentUserId(), isNull);
      // Leave the static HiveService flag as other tests expect it.
      await HiveService.wipeAllDeviceBoxes(supportDir: tempDir);
    },
  );

  group('LIFE-P0-06d pre-v22 rollback point', () {
    File pointFile(String suffix) =>
        File('${dbDir.path}/lifeos_encrypted.pre-v22.sqlite$suffix');

    test('account-only erasure deletes the stale pre-v22 copy', () async {
      final run = await runAccountOperation(
        seedRollbackPoint: true,
        operation: (service) =>
            service.wipeLocalDevice(userId: 'user-a', documentsDir: dbDir),
      );
      expect(run.outcome, isA<LocalWipeReceipt>());
      expect(
        (run.outcome! as LocalWipeReceipt).rollbackPointDeleteFailed,
        isFalse,
      );
      expect(pointFile('').existsSync(), isFalse);
      expect(pointFile('.tmp').existsSync(), isFalse);
      expectOnlyOwnerErased(run, ownerRef: 'acct:user-a', scope: 'user-a');
      final rows = run.after.sql.keys.toList();
      expect(rows, isNot(contains('finance_transactions:tx-acct:user-a')));
      expect(rows, contains('finance_transactions:tx-acct:user-b'));
    });

    test('a database below v22 keeps the copy (rollback net)', () async {
      final run = await runAccountOperation(
        seedRollbackPoint: true,
        userVersion: 21,
        operation: (service) =>
            service.wipeLocalDevice(userId: 'user-a', documentsDir: dbDir),
      );
      expect(run.outcome, isA<LocalWipeReceipt>());
      expect(pointFile('').existsSync(), isTrue);
      expect(pointFile('.tmp').existsSync(), isTrue);
    });

    test('an unreadable user_version keeps the copy', () async {
      final run = await runAccountOperation(
        seedRollbackPoint: true,
        readUserVersion: () async => throw StateError('synthetic'),
        operation: (service) =>
            service.wipeLocalDevice(userId: 'user-a', documentsDir: dbDir),
      );
      expect(run.outcome, isA<LocalWipeReceipt>());
      expect(
        (run.outcome! as LocalWipeReceipt).rollbackPointDeleteFailed,
        isFalse,
      );
      expect(pointFile('').existsSync(), isTrue);
      expect(pointFile('.tmp').existsSync(), isTrue);
    });

    test('user_version 0 keeps the copy', () async {
      final run = await runAccountOperation(
        seedRollbackPoint: true,
        userVersion: 0,
        operation: (service) =>
            service.wipeLocalDevice(userId: 'user-a', documentsDir: dbDir),
      );
      expect(run.outcome, isA<LocalWipeReceipt>());
      expect(pointFile('').existsSync(), isTrue);
      expect(pointFile('.tmp').existsSync(), isTrue);
    });

    test(
      'deleteAccountAndWipe never reports success when a database-side file '
      'cannot be deleted (LIFE-DEL-02: was a flag, is now a failure)',
      () async {
        final run = await runAccountOperation(
          onlyOwner: 'user-a',
          seedRollbackPoint: true,
          operation: (service) async {
            pointFile('').deleteSync();
            Directory(pointFile('').path).createSync();
            File('${pointFile('').path}/x').writeAsBytesSync([1]);
            return service.deleteAccountAndWipe(documentsDir: dbDir);
          },
        );
        expect(run.outcome, isA<FileSystemException>());
        expect(run.auth.signOutCalls, 0);
        expect(AccountErasureUi.state.value.failed, isTrue);
        expect(AccountErasureUi.state.value.retry, isNotNull);
      },
    );

    test('a delete failure is reported, never fails the erasure', () async {
      final run = await runAccountOperation(
        seedRollbackPoint: true,
        operation: (service) async {
          // A directory squatting on the copy path cannot be file-deleted.
          pointFile('').deleteSync();
          Directory(pointFile('').path).createSync();
          File('${pointFile('').path}/x').writeAsBytesSync([1]);
          return service.wipeLocalDevice(userId: 'user-a', documentsDir: dbDir);
        },
      );
      expect(run.outcome, isA<LocalWipeReceipt>());
      expect(
        (run.outcome! as LocalWipeReceipt).rollbackPointDeleteFailed,
        isTrue,
      );
    });
  });

  group('files outside the owner-scoped stores', () {
    late File proven;
    late File unproven;
    late File oldBackup;
    late List<File> temporary;
    late File unlisted;
    late File plainSource;
    late PathProviderPlatform paths;

    File seed(String path) => File(path)
      ..createSync(recursive: true)
      ..writeAsStringSync('synthetic');

    void sourceWith(String transaction) {
      SharedPreferences.setMockInitialValues({});
      if (plainSource.existsSync()) plainSource.deleteSync();
      final db = raw.sqlite3.open(plainSource.path);
      db.execute('CREATE TABLE finance_transactions (id TEXT PRIMARY KEY)');
      db.execute('INSERT INTO finance_transactions VALUES (?)', [transaction]);
      db.close();
    }

    setUp(() {
      final cache = '${tempDir.path}/wipe_cache';
      proven = seed('${tempDir.path}/lifeos_yana_2026-12-01/app_meta.hive');
      SetAsideFolders.markCompleted([proven.parent], DateTime.utc(2026, 12));
      unproven = seed('${dbDir.path}/lifeos_yana_2026-12-02/brain.sqlite');
      oldBackup = seed('${dbDir.path}/lifeos_backups/backup.json');
      temporary = [
        seed('$cache/share/lifeos-health-report.pdf'),
        seed('$cache/share_plus/lifeos-veri-2026-12-01.zip'),
        seed('$cache/zreport_1.m4a'),
      ];
      unlisted = seed('$cache/WebView/state');
      plainSource = BackupLifecycle.openDatabaseSource(dbDir).last;
      sourceWith('tx-acct:user-a');
      paths = PathProviderPlatform.instance;
      PathProviderPlatform.instance = _TempPath(tempDir.path);
    });

    tearDown(() => PathProviderPlatform.instance = paths);

    Future<Object?> purge(AccountDeletionService service) =>
        service.wipeLocalDevice(userId: 'user-a', documentsDir: dbDir);

    test('two accounts: the other one keeps every record and what may be its '
        'only copy', () async {
      final run = await runAccountOperation(operation: purge);
      expect(run.outcome, isA<LocalWipeReceipt>());
      expect(proven.existsSync(), isFalse);
      expect(temporary.where((f) => f.existsSync()), isEmpty);
      expect(unproven.existsSync(), isTrue);
      expect(oldBackup.existsSync(), isTrue);
      expect(plainSource.existsSync(), isTrue);
      expect(unlisted.existsSync(), isTrue);
      // The one new setting is about the file, not about a person.
      expect(run.after.prefs.remove('leftover_source_proven'), isNotNull);
      expectOnlyOwnerErased(run, ownerRef: 'acct:user-a', scope: 'user-a');
    });

    test('one account: everything goes', () async {
      // The other account-scoped boxes, opened with their production types.
      unproven.parent.deleteSync(recursive: true);
      final profile = await Hive.openBox<dynamic>(UserProfileStore.boxName);
      await profile.put(UserProfileStore.scopedKey('user-a'), {'v': 1});
      for (final name in HiveService.accountScopedPersonalBoxNames.skip(1)) {
        final type = FullExportService.boxValueType(name);
        if (type == 'DailySummary') {
          await HiveService.openDailySummariesPlainTyped();
          continue;
        }
        if (type == 'String') {
          final texts = await Hive.openBox<String>(name);
          await texts.put('user-a::x', '{}');
          continue;
        }
        final box = type == 'dynamic'
            ? await Hive.openBox<dynamic>(name)
            : await Hive.openBox<Map>(name);
        await box.put('user-a::x', {'v': 1});
      }
      final run = await runAccountOperation(
        onlyOwner: 'user-a',
        operation: purge,
      );
      expect(run.outcome, isA<LocalWipeReceipt>());
      for (final f in [proven, oldBackup, plainSource, ...temporary]) {
        expect(f.existsSync(), isFalse, reason: f.path);
      }
      expect(unlisted.existsSync(), isTrue);
    });

    test('one account: a source with a record the database lacks may be the '
        'only copy and stays', () async {
      unproven.parent.deleteSync(recursive: true);
      sourceWith('tx-elsewhere');
      final run = await runAccountOperation(
        onlyOwner: 'user-a',
        operation: purge,
      );
      expect(run.outcome, isA<LocalWipeReceipt>());
      expect(oldBackup.existsSync(), isFalse);
      expect(plainSource.existsSync(), isTrue);
    });

    test('a given-up move: its set-aside folder and the old backups stay, '
        'even with no other trace of another account', () async {
      seed(
        '${tempDir.path}/${SetAsideFolders.restoreMarkerName}',
      ).writeAsStringSync(
        jsonEncode({
          'state': 'placing',
          'staging': 'tasima_hazirlik_1',
          'yana': 'lifeos_yana_2026-12-02',
          'createdAt': '2026-12-02T00:00:00Z',
        }),
      );
      await TransferRestoreService(
        documentsDir: dbDir,
        supportDir: tempDir,
        keyStore: _NoKeys(),
        live: _NoLive(),
      ).abandonPending();
      final run = await runAccountOperation(
        onlyOwner: 'user-a',
        operation: purge,
      );
      expect(run.outcome, isA<LocalWipeReceipt>());
      expect(unproven.existsSync() && oldBackup.existsSync(), isTrue);
      expect(proven.existsSync(), isFalse);
    });

    for (final trace in [
      'hive',
      'profile',
      'personal_meta',
      'personal_meta-bare',
      'personal_meta-closed',
      'personal_meta-staging',
      'app_meta',
      'app_meta-unreadable',
      'sql',
      'closed',
      'people',
    ]) {
      test('one trace of another account ($trace) is enough to keep the old '
          'backups', () async {
        unproven.parent.deleteSync(recursive: true);
        final run = await runAccountOperation(
          onlyOwner: 'user-a',
          otherTrace: trace,
          operation: purge,
        );
        expect(run.outcome, isA<LocalWipeReceipt>());
        expect(oldBackup.existsSync(), isTrue);
      });
    }

    test('the copy\'s cursor row is no trace of another account: the old '
        'backups go', () async {
      unproven.parent.deleteSync(recursive: true);
      final run = await runAccountOperation(
        onlyOwner: 'user-a',
        otherTrace: 'copy-cursor',
        operation: purge,
      );
      expect(run.outcome, isA<LocalWipeReceipt>());
      expect(oldBackup.existsSync(), isFalse);
    });

    test('account deletion removes all of them', () async {
      final run = await runAccountOperation(
        onlyOwner: 'user-a',
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
      );
      expect(run.outcome, isA<AccountDeletionReceipt>());
      for (final f in [proven, unproven, oldBackup, unlisted, ...temporary]) {
        expect(f.existsSync(), isFalse, reason: f.path);
      }
      await expectDeviceWiped(run);
    });

    test('a pending transfer restore refuses the purge before any '
        'work', () async {
      seed('${tempDir.path}/${SetAsideFolders.restoreMarkerName}');
      final run = await runAccountOperation(operation: purge);
      expect(run.outcome, isA<AccountOwnerPurgeUnavailable>());
      expectUntouched(run);
      expect(proven.existsSync() && unproven.existsSync(), isTrue);
      expect(temporary.every((f) => f.existsSync()), isTrue);
    });
  });

  test('the counting days of the removed account go, of another account '
      'stay (L2-220a)', () async {
    for (final (counted, left) in [
      ('user-a', {'v', 'closed'}),
      ('user-b', {'v', 'firstDay', 'reached', 'account'}),
    ]) {
      await UsageStateStore.write(
        UsageCounting.begin(
          FirstEntry(at: DateTime(2027, 1, 13), account: counted),
          DateTime(2027, 1, 13),
          counted,
        ),
      );
      final run = await runAccountOperation(
        operation: (service) =>
            service.wipeLocalDevice(userId: 'user-a', documentsDir: dbDir),
      );
      expect(run.outcome, isA<LocalWipeReceipt>());
      expect((await UsageStateStore.read())!.toJson().keys.toSet(), left);
    }
  });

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
    'LIFE-224: owner purge erases only that account\'s consent history',
    () async {
      const consentStore = SecureSettingsConsentStore();
      var records = ConsentSnapshot.empty;
      for (final account in ['user-a', 'user-b']) {
        records = records.withGrant(
          ConsentPurpose.crashReport,
          at: DateTime.utc(2026, 12, 3),
          source: 'test',
          accountId: account,
        );
      }
      expect(await consentStore.write(records), isTrue);
      expect(await consentStore.writeSyncedScope('user-a', 'normal'), isTrue);
      expect(await consentStore.writeSyncedScope('user-b', 'normal'), isTrue);

      final run = await runAccountOperation(
        operation: (service) =>
            service.wipeLocalDevice(userId: 'user-a', documentsDir: dbDir),
      );
      expect(run.outcome, isA<LocalWipeReceipt>());

      final after = consentStore.read();
      expect(
        after.history(ConsentPurpose.crashReport, accountId: 'user-a'),
        isEmpty,
      );
      expect(consentStore.readSyncedScope('user-a'), isNull);
      expect(
        after.isGranted(ConsentPurpose.crashReport, accountId: 'user-b'),
        isTrue,
      );
      expect(consentStore.readSyncedScope('user-b'), 'normal');
    },
  );

  test('LIFE-232: closed consent box is never reported as erased: the purge '
      'fails, retries are queued (hashed), records stay until a later launch '
      'confirms the deletion', () async {
    const consentStore = SecureSettingsConsentStore();
    final records = ConsentSnapshot.empty.withGrant(
      ConsentPurpose.crashReport,
      at: DateTime.utc(2026, 12, 4),
      source: 'test',
      accountId: 'user-a',
    );
    expect(await consentStore.write(records), isTrue);

    final run = await runAccountOperation(
      operation: (service) async {
        // Kutu kapanır (ör. açılış hatası): okuma null döner, ama dosya diskte.
        await Hive.box<dynamic>('secure_settings').close();
        return service.wipeLocalDevice(userId: 'user-a', documentsDir: dbDir);
      },
    );
    // "Silindi" makbuzu YOK: işlem hata ile biter.
    expect(run.outcome, isA<StateError>());
    expect(run.outcome, isNot(isA<LocalWipeReceipt>()));

    // Yeniden deneme kuyruğu hesap kimliğini düz yazmaz, yalnız özetini tutar.
    final queued = (await SharedPreferences.getInstance()).getStringList(
      PendingPurgeQueue.key,
    );
    expect(
      [for (final e in queued!) e.split('@').first],
      [PendingPurgeQueue.digest('user-a')],
    );
    expect(queued.any((e) => e.contains('user-a')), isFalse);

    // Kutu sonraki açılışta açılır: kayıt yerinde (silme yapılmamıştı).
    await Hive.openBox<dynamic>('secure_settings');
    expect(
      consentStore.read().history(
        ConsentPurpose.crashReport,
        accountId: 'user-a',
      ),
      isNotEmpty,
    );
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
        clearsOutsideApp: true,
      );
    },
  );

  test('the guest area is not erased while somebody is signed in', () async {
    ScopeService.setCurrentUserId(null);
    final run = await runAccountOperation(
      operation: (service) => service.wipeLocalDevice(documentsDir: dbDir),
    );
    expect(run.outcome, isA<AccountOwnerPurgeUnavailable>());
    expectUntouched(run);
  });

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
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
      );
      expect(run.outcome, isA<AccountOwnerPurgeUnavailable>());
      expectUntouched(run);
      // LIFE-DEL-04: no target, no marker.
      expect(await FailureJournal.getWipeState(), isNull);
    });
  }

  test('a failed remote deletion erases no local record', () async {
    final run = await runAccountOperation(
      auth: FakeDeletableAuthService(
        currentUserId: 'user-a',
        throwOnDelete: Exception('synthetic-private-network-error'),
      ),
      operation: (service) => service.deleteAccountAndWipe(documentsDir: dbDir),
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

  // LIFE-DEL-04: the recovery marker is durable BEFORE the remote deletion, so
  // a kill between "server deleted" and "local wipe" resumes at next boot.
  test('the wipe marker is written before the remote deletion', () async {
    String? markerAtRemoteCall;
    final run = await runAccountOperation(
      auth: FakeDeletableAuthService(
        currentUserId: 'user-a',
        onDelete: () async =>
            markerAtRemoteCall = await FailureJournal.getWipeState(),
      ),
      operation: (service) => service.deleteAccountAndWipe(documentsDir: dbDir),
    );
    expect(run.outcome, isA<AccountDeletionReceipt>());
    expect(markerAtRemoteCall, 'account_pending:user-a');
    // The wipe itself finishes the marker.
    expect(await FailureJournal.getWipeState(), 'completed');
  });

  test(
    'a failed remote deletion withdraws the marker (no boot wipe)',
    () async {
      String? markerAtRemoteCall;
      final run = await runAccountOperation(
        auth: FakeDeletableAuthService(
          currentUserId: 'user-a',
          throwOnDelete: Exception('synthetic-private-network-error'),
          onDelete: () async =>
              markerAtRemoteCall = await FailureJournal.getWipeState(),
        ),
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
      );
      expect(run.outcome, isA<AccountRemoteDeletionFailed>());
      expect(markerAtRemoteCall, 'account_pending:user-a');
      expect(await FailureJournal.getWipeState(), 'aborted');
      expect(await SecureWipeService.checkAndResumeWipe(), isFalse);
      expect(run.after.hive, run.before.hive);
    },
  );

  // LIFE-181: a stale sign-in refused by the server rolls back exactly like a
  // remote failure, but the typed reason reaches the UI (it may ask for a
  // fresh sign-in). No local record is erased and no boot wipe is left behind.
  test('a reauthentication refusal withdraws the marker, erases no local '
      'record and passes the typed reason up', () async {
    String? markerAtRemoteCall;
    final run = await runAccountOperation(
      auth: FakeDeletableAuthService(
        currentUserId: 'user-a',
        throwOnDelete: const AccountReauthenticationRequired(),
        onDelete: () async =>
            markerAtRemoteCall = await FailureJournal.getWipeState(),
      ),
      operation: (service) => service.deleteAccountAndWipe(documentsDir: dbDir),
    );
    expect(run.outcome, isA<AccountReauthenticationRequired>());
    // Known limit (unchanged LIFE-DEL order): provider credentials are removed
    // BEFORE the remote call, so a SERVER refusal leaves them removed. Since
    // YENI-73 the device checks the sign-in age first (tests below), so this
    // remains only when that check cannot see the staleness (an auth without
    // the age capability as here, a device clock running behind, or the
    // request right after a fresh sign-in). Copy promises only that the
    // account was not deleted.
    expect(run.callbacks, ['provider-credentials']);
    expect(markerAtRemoteCall, 'account_pending:user-a');
    expect(await FailureJournal.getWipeState(), 'aborted');
    expect(await SecureWipeService.checkAndResumeWipe(), isFalse);
    expect(run.auth.deleteCalls, 1);
    expect(run.auth.signOutCalls, 0);
    expect(run.after.sql, run.before.sql);
    expect(run.after.hive, run.before.hive);
    expect(run.after.syncKeys, run.before.syncKeys);
    expect(run.after.dbKeys, run.before.dbKeys);
    expect(run.erasureRevisionChanged, isFalse);
  });

  // YENI-73: the fresh sign-in rule is checked on the device BEFORE any local
  // step, so a stale or unreadable sign-in keeps the provider keys and every
  // other local datum, and the server is never called.
  for (final age in <int?>[null, accountDeletionPrecheckAgeSeconds + 1, 5000]) {
    test('a sign-in age of $age is refused before any local step '
        '(provider keys kept)', () async {
      final run = await runAccountOperation(
        auth: AgedAuthService(
          age: age,
          throwOnDelete: const AccountReauthenticationRequired(),
        ),
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
      );
      expect(run.outcome, isA<AccountReauthenticationRequired>());
      expectUntouched(run);
      expect(await FailureJournal.getWipeState(), isNot('started'));
    });
  }

  test('a fresh sign-in keeps today\'s order and result', () async {
    final run = await runAccountOperation(
      onlyOwner: 'user-a',
      auth: AgedAuthService(age: accountDeletionPrecheckAgeSeconds),
      operation: (service) => service.deleteAccountAndWipe(
        idempotencyKeyOverride: 'synthetic-idempotency-key',
        documentsDir: dbDir,
      ),
    );
    expect(run.outcome, isA<AccountDeletionReceipt>());
    final receipt = run.outcome! as AccountDeletionReceipt;
    expect(receipt.remoteSucceeded, isTrue);
    expect(
      receipt.localWipe.providerCredentials,
      hasLength(ProviderId.values.length),
    );
    expect(run.auth.deleteCalls, 1);
    expect(run.auth.signOutCalls, 1);
    expect(run.callbacks, [
      'provider-credentials',
      'cancel-notifications',
      'clear-widget',
    ]);
    await expectDeviceWiped(run);
  });

  test('right after a fresh sign-in the server alone decides (a device clock '
      'running ahead cannot block deletion)', () async {
    final run = await runAccountOperation(
      auth: AgedAuthService(age: 5000),
      operation: (service) => service.deleteAccountAndWipe(
        afterFreshSignIn: true,
        documentsDir: dbDir,
      ),
    );
    expect(run.outcome, isA<AccountDeletionReceipt>());
    expect(run.auth.deleteCalls, 1);
    expect(run.callbacks.first, 'provider-credentials');
  });

  test('right after a fresh sign-in an UNREADABLE sign-in time is still '
      'refused before any local step (the server refuses it too)', () async {
    final run = await runAccountOperation(
      auth: AgedAuthService(
        age: null,
        throwOnDelete: const AccountReauthenticationRequired(),
      ),
      operation: (service) => service.deleteAccountAndWipe(
        afterFreshSignIn: true,
        documentsDir: dbDir,
      ),
    );
    expect(run.outcome, isA<AccountReauthenticationRequired>());
    expectUntouched(run);
  });

  test('an anonymous account is not asked for a sign-in age', () async {
    final run = await runAccountOperation(
      auth: AgedAuthService(age: null, anonymous: true),
      operation: (service) => service.deleteAccountAndWipe(documentsDir: dbDir),
    );
    expect(run.outcome, isA<AccountDeletionReceipt>());
    expect(run.auth.deleteCalls, 1);
  });

  test('flow + service: a stale sign-in whose fresh sign-in is CANCELLED '
      'keeps the provider keys and every local datum', () async {
    var signIns = 0;
    // Unknown age: the flow's own pre-check does not fire; the service's
    // check does, before any local step.
    final auth = AgedAuthService(age: null);
    final run = await runAccountOperation(
      auth: auth,
      operation: (service) => runAccountDeletionFlow(
        auth: auth,
        delete: ({required afterFreshSignIn}) => service.deleteAccountAndWipe(
          afterFreshSignIn: afterFreshSignIn,
          documentsDir: dbDir,
        ),
        reauthenticate: () async {
          signIns++;
          return false;
        },
      ),
    );
    expect(run.outcome, AccountDeletionFlowOutcome.reauthenticationCancelled);
    expect(signIns, 1);
    expectUntouched(run);
  });

  test('a retry after a reauthentication refusal is a NEW request '
      '(new idempotency key)', () async {
    final keys = <String?>[];
    late final FakeDeletableAuthService auth;
    auth = FakeDeletableAuthService(
      currentUserId: 'user-a',
      throwOnDelete: const AccountReauthenticationRequired(),
      onDelete: () async => keys.add(auth.capturedIdempotencyKey),
    );
    final run = await runAccountOperation(
      auth: auth,
      operation: (service) async {
        try {
          await service.deleteAccountAndWipe(documentsDir: dbDir);
        } on AccountReauthenticationRequired {
          // The UI signs in again here, then retries once.
        }
        return service.deleteAccountAndWipe(documentsDir: dbDir);
      },
    );
    expect(run.outcome, isA<AccountReauthenticationRequired>());
    expect(keys, hasLength(2));
    expect(keys, everyElement(isNotNull));
    expect(keys.first, isNot(keys.last));
    expect(run.after.hive, run.before.hive);
  });

  test('a marker that cannot be written blocks the remote call and is '
      'withdrawn (the write may have reached the disk)', () async {
    final writes = <String>[];
    final run = await runAccountOperation(
      setWipeMarker: (state) async {
        writes.add(state);
        if (state.startsWith('account_pending:')) {
          throw StateError('synthetic-readback-failure');
        }
        await FailureJournal.setWipeState(state);
      },
      operation: (service) => service.deleteAccountAndWipe(documentsDir: dbDir),
    );
    expect(run.outcome, isA<AccountRemoteDeletionFailed>());
    expect(run.auth.deleteCalls, 0);
    expect(writes, ['account_pending:user-a', 'aborted']);
    expect(await FailureJournal.getWipeState(), 'aborted');
    expect(run.after.hive, run.before.hive);
  });

  test('a marker that cannot be withdrawn after a remote failure is retried '
      'once and the real failure is still reported', () async {
    final writes = <String>[];
    var abortAttempts = 0;
    final run = await runAccountOperation(
      auth: FakeDeletableAuthService(
        currentUserId: 'user-a',
        throwOnDelete: Exception('synthetic-private-network-error'),
      ),
      setWipeMarker: (state) async {
        writes.add(state);
        if (state == 'aborted' && ++abortAttempts == 1) {
          throw StateError('synthetic-write-failure');
        }
        await FailureJournal.setWipeState(state);
      },
      operation: (service) => service.deleteAccountAndWipe(documentsDir: dbDir),
    );
    expect(run.outcome, isA<AccountRemoteDeletionFailed>());
    expect(writes, ['account_pending:user-a', 'aborted', 'aborted']);
    expect(await FailureJournal.getWipeState(), 'aborted');
  });

  for (final failAt in ['remote', 'marker', 'refused', 'target']) {
    test('a marker that stays after a failure ($failAt) is not reported as a '
        'failure that keeps the device data', () async {
      final writes = <String>[];
      final run = await runAccountOperation(
        auth: FakeDeletableAuthService(
          currentUserId: 'user-a',
          throwOnDelete: switch (failAt) {
            'remote' => Exception('synthetic-private-network-error'),
            'refused' => const AccountReauthenticationRequired(),
            _ => null,
          },
        ),
        setWipeMarker: (state) async {
          writes.add(state);
          if (state == 'aborted') throw StateError('synthetic-write-failure');
          await FailureJournal.setWipeState(state);
          if (failAt == 'marker') throw StateError('synthetic-readback');
          // The session changes while the marker write is in flight.
          if (failAt == 'target') ScopeService.setCurrentUserId('user-b');
        },
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
      );
      // The marker stays, so the next start asks the server again: the UI
      // must not promise that the deletion did not happen.
      expect(run.outcome, isA<AccountWipeMarkerStuck>());
      expect(writes, ['account_pending:user-a', 'aborted', 'aborted']);
      expect(await FailureJournal.getWipeState(), 'account_pending:user-a');
      expect(
        run.auth.deleteCalls,
        failAt == 'remote' || failAt == 'refused' ? 1 : 0,
      );
    });
  }

  test('the target is re-checked after the marker write, before the remote '
      'call; a changed target withdraws the marker', () async {
    final run = await runAccountOperation(
      setWipeMarker: (state) async {
        await FailureJournal.setWipeState(state);
        // The session changes while the marker write is in flight.
        if (state.startsWith('account_pending:')) {
          ScopeService.setCurrentUserId('user-b');
        }
      },
      operation: (service) => service.deleteAccountAndWipe(documentsDir: dbDir),
    );
    expect(run.outcome, isA<AccountOwnerPurgeUnavailable>());
    expect(run.auth.deleteCalls, 0);
    expect(await FailureJournal.getWipeState(), 'aborted');
  });

  for (final mode in ['throws', 'incomplete']) {
    test('provider credential removal $mode blocks before remote', () async {
      final run = await runAccountOperation(
        providerMode: mode,
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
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
        onlyOwner: 'user-a',
        auth: FakeDeletableAuthService(
          currentUserId: 'user-a',
          signOutFailuresRemaining: 1,
        ),
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
      );
      expect(run.outcome, isA<StateError>());
      expect(run.auth.deleteCalls, 1);
      // The device wipe already completed; only the sign-out is pending.
      expect(run.after.dbFileExists, isFalse);
      final state = AccountErasureUi.state.value;
      expect(state.failed, isTrue);
      expect(state.retry, isNotNull);
      await state.retry!();
      expect(run.auth.deleteCalls, 1, reason: 'remote is never repeated');
      expect(run.auth.signOutCalls, 2);
      expect(AccountErasureUi.state.value.failed, isFalse);
      expect(AccountErasureUi.state.value.retry, isNull);
    },
  );

  test('a failed device wipe after remote success is never reported as done; '
      'the retry completes it without a second remote call', () async {
    final run = await runAccountOperation(
      onlyOwner: 'user-a',
      failDeviceWipe: true,
      operation: (service) => service.deleteAccountAndWipe(documentsDir: dbDir),
    );
    expect(run.outcome, isA<FileSystemException>());
    expect(run.auth.deleteCalls, 1);
    expect(run.auth.signOutCalls, 0);
    final state = AccountErasureUi.state.value;
    expect(state.failed, isTrue);
    expect(state.retry, isNotNull);
    // LIFE-DEL-04: the account is gone remotely and the local wipe failed, so
    // the marker stays 'started' and the next boot finishes the wipe.
    expect(await FailureJournal.getWipeState(), 'started');
    // Hive stage never ran: nothing half-reported as deleted.
    expect(Hive.isBoxOpen('lifeos_categories'), isTrue);
    Directory('${dbDir.path}/brain.sqlite').deleteSync(recursive: true);
    await state.retry!();
    expect(run.auth.deleteCalls, 1);
    expect(run.auth.signOutCalls, 1);
    expect(AccountErasureUi.state.value.failed, isFalse);
    expect(File('${dbDir.path}/lifeos_encrypted.sqlite').existsSync(), isFalse);
    expect(
      tempDir.listSync().whereType<File>().where(
        (f) => f.path.endsWith('.hive'),
      ),
      isEmpty,
    );
  });

  for (final transition in ['A-B', 'A-guest', 'A-B-A']) {
    test('$transition before the remote call cannot retarget it', () async {
      final run = await runAccountOperation(
        duringProviderRemoval: () {
          ScopeService.setCurrentUserId(
            transition == 'A-guest' ? null : 'user-b',
          );
          if (transition == 'A-B-A') ScopeService.setCurrentUserId('user-a');
        },
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
      );
      expect(run.outcome, isA<AccountOwnerPurgeUnavailable>());
      expect(run.auth.deleteCalls, 0);
      expect(run.after.sql, run.before.sql);
      expect(run.after.hive, run.before.hive);
      expect(run.after.syncKeys, run.before.syncKeys);
    });
  }

  test('a running lifecycle wipe rejects both entry points', () async {
    final release = Completer<void>();
    final wiping = BackupLifecycle.wipe(() => release.future);
    try {
      final run = await runAccountOperation(
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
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

  group('L2-141 an unclear answer never counts as a deletion', () {
    void expectNothingErased(_Observation run) {
      expect(run.after.sql, run.before.sql);
      expect(run.after.hive, run.before.hive);
      expect(run.after.syncKeys, run.before.syncKeys);
      expect(run.after.dbKeys, run.before.dbKeys);
      expect(run.after.dbFileExists, isTrue);
      expect(run.auth.signOutCalls, 0);
    }

    test('no clear answer and no clear read: nothing on the phone is erased, '
        'the request stays asked and no start wipes the phone', () async {
      final run = await runAccountOperation(
        auth: FakeDeletableAuthService(
          currentUserId: 'user-a',
          throwOnDelete: Exception('synthetic-private-timeout'),
          accountState: RemoteAccountState.unknown,
        ),
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
      );
      expect(run.outcome, isA<AccountRemoteDeletionUnclear>());
      expect(run.outcome.toString(), isNot(contains('synthetic-private')));
      expect(run.auth.accountStateAsks, ['user-a']);
      expectNothingErased(run);
      expect(await FailureJournal.getWipeState(), 'account_pending:user-a');
      expect(await SecureWipeService.isResetPending(), isFalse);
      expect(await SecureWipeService.checkAndResumeWipe(), isFalse);
    });

    test('a failed request after which the server still shows the account '
        'withdraws the marker and erases nothing', () async {
      final run = await runAccountOperation(
        auth: FakeDeletableAuthService(
          currentUserId: 'user-a',
          throwOnDelete: Exception('synthetic-private-server-error'),
        ),
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
      );
      expect(run.outcome, isA<AccountRemoteDeletionFailed>());
      expectNothingErased(run);
      expect(await FailureJournal.getWipeState(), 'aborted');
    });

    test('a lost answer after which the server says the account does not '
        'exist erases this account only', () async {
      final run = await runAccountOperation(
        auth: FakeDeletableAuthService(
          currentUserId: 'user-a',
          throwOnDelete: Exception('synthetic-private-lost-answer'),
          accountState: RemoteAccountState.gone,
        ),
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
      );
      expect(run.outcome, isA<AccountDeletionReceipt>());
      expect(run.auth.deleteCalls, 1);
      expect(run.auth.signOutCalls, 1);
      expect(
        run.after.sql.keys,
        isNot(contains('finance_transactions:tx-acct:user-a')),
      );
      expect(
        run.after.sql.keys,
        contains('finance_transactions:tx-acct:user-b'),
      );
      expect(run.after.sql.keys, contains('finance_transactions:tx-guest'));
      expect(await FailureJournal.getWipeState(), 'completed');
    });

    Future<_Observation> resolveAtStart(
      String marker,
      FakeDeletableAuthService auth, {
      String? onlyOwner,
      Future<void> Function(String state)? setWipeMarker,
    }) => runAccountOperation(
      auth: auth,
      onlyOwner: onlyOwner,
      setWipeMarker: setWipeMarker,
      operation: (service) async {
        await FailureJournal.setWipeState(marker);
        // The cold start step comes first and must leave it alone.
        expect(await SecureWipeService.checkAndResumeWipe(), isFalse);
        await service.resolvePendingDeletion(documentsDir: dbDir);
        return null;
      },
    );

    test('at start, an asked deletion whose account still exists is '
        'withdrawn and every record stays', () async {
      final run = await resolveAtStart(
        'account_pending:user-a',
        FakeDeletableAuthService(currentUserId: 'user-a'),
      );
      expect(run.auth.accountStateAsks, ['user-a']);
      expect(run.auth.deleteCalls, 0);
      expectNothingErased(run);
      expect(await FailureJournal.getWipeState(), 'aborted');
    });

    test('at start, an asked deletion without a clear answer changes '
        'nothing and is asked again later', () async {
      final run = await resolveAtStart(
        'account_pending:user-a',
        FakeDeletableAuthService(
          currentUserId: 'user-a',
          accountState: RemoteAccountState.unknown,
        ),
      );
      expectNothingErased(run);
      expect(await FailureJournal.getWipeState(), 'account_pending:user-a');
    });

    test('at start, an asked deletion of another account than the signed-in '
        'one is not asked and changes nothing', () async {
      final run = await runAccountOperation(
        auth: FakeDeletableAuthService(
          currentUserId: 'user-a',
          accountState: RemoteAccountState.gone,
        ),
        operation: (service) async {
          await FailureJournal.setWipeState('account_pending:user-b');
          await service.resolvePendingDeletion(documentsDir: dbDir);
          return null;
        },
      );
      expect(run.auth.accountStateAsks, isEmpty);
      expectNothingErased(run);
      expect(await FailureJournal.getWipeState(), 'account_pending:user-b');
    });

    test('at start, an asked deletion the server confirms erases this '
        'account only and signs it out', () async {
      final run = await resolveAtStart(
        'account_pending:user-a',
        FakeDeletableAuthService(
          currentUserId: 'user-a',
          accountState: RemoteAccountState.gone,
        ),
      );
      expect(run.auth.deleteCalls, 0);
      expect(run.auth.signOutCalls, 1);
      expect(
        run.after.sql.keys,
        isNot(contains('finance_transactions:tx-acct:user-a')),
      );
      expect(
        run.after.sql.keys,
        contains('finance_transactions:tx-acct:user-b'),
      );
      expect(run.after.hive['lifeos_categories'], contains('guest::row-1'));
      expect(await FailureJournal.getWipeState(), 'completed');
    });

    test('at start, a confirmed deletion left half done is finished without '
        'asking again', () async {
      final run = await resolveAtStart(
        'account_gone:user-a',
        FakeDeletableAuthService(
          currentUserId: 'user-a',
          accountState: RemoteAccountState.unknown,
        ),
      );
      expect(run.auth.accountStateAsks, isEmpty);
      expect(
        run.after.sql.keys,
        isNot(contains('finance_transactions:tx-acct:user-a')),
      );
      expect(
        run.after.sql.keys,
        contains('finance_transactions:tx-acct:user-b'),
      );
      expect(await FailureJournal.getWipeState(), 'completed');
    });

    test(
      'while a deletion left by an earlier run is being settled, a new '
      'request is refused and the late answer acts on its own marker only',
      () async {
        final hold = Completer<void>();
        final auth = FakeDeletableAuthService(currentUserId: 'user-a')
          ..holdAsk = hold.future;
        Object? refused;
        final run = await runAccountOperation(
          auth: auth,
          operation: (service) async {
            await FailureJournal.setWipeState('account_pending:user-a');
            final settling = service.resolvePendingDeletion(
              documentsDir: dbDir,
            );
            await pumpEventQueue();
            expect(auth.accountStateAsks, ['user-a']);
            try {
              await service.deleteAccountAndWipe(documentsDir: dbDir);
            } catch (error) {
              refused = error;
            }
            // Another run moved the marker while the answer was on its way.
            await FailureJournal.setWipeState('account_gone:user-a');
            hold.complete();
            await settling;
            return null;
          },
        );
        expect(refused, isA<AccountOwnerPurgeUnavailable>());
        expect(run.auth.deleteCalls, 0);
        // The late "still there" did not withdraw the newer marker.
        expect(await FailureJournal.getWipeState(), 'account_gone:user-a');
        expectNothingErased(run);
      },
    );

    test(
      'at start, a confirmed deletion is finished while another account '
      'is signed in: that account stays signed in and keeps its records',
      () async {
        final run = await resolveAtStart(
          'account_gone:user-b',
          FakeDeletableAuthService(currentUserId: 'user-a'),
        );
        expect(run.auth.accountStateAsks, isEmpty);
        expect(run.auth.signOutCalls, 0);
        expect(
          run.after.sql.keys,
          isNot(contains('finance_transactions:tx-acct:user-b')),
        );
        expect(
          run.after.sql.keys,
          contains('finance_transactions:tx-acct:user-a'),
        );
        expect(await FailureJournal.getWipeState(), 'completed');
      },
    );

    test('at start, a confirmed deletion with nobody else on the phone '
        'wipes the whole device', () async {
      final run = await resolveAtStart(
        'account_gone:user-a',
        FakeDeletableAuthService(currentUserId: 'user-a'),
        onlyOwner: 'user-a',
      );
      expect(run.auth.signOutCalls, 1);
      await expectDeviceWiped(run);
    });

    test('a "gone" marker that cannot be written still erases this account '
        'only; the asked marker is settled by the end', () async {
      final writes = <String>[];
      final run = await runAccountOperation(
        auth: FakeDeletableAuthService(
          currentUserId: 'user-a',
          throwOnDelete: Exception('synthetic-private-lost-answer'),
          accountState: RemoteAccountState.gone,
        ),
        setWipeMarker: (state) async {
          writes.add(state);
          if (state.startsWith('account_gone:')) {
            throw StateError('synthetic-write-failure');
          }
          await FailureJournal.setWipeState(state);
        },
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
      );
      expect(run.outcome, isA<AccountDeletionReceipt>());
      expect(writes, [
        'account_pending:user-a',
        'account_gone:user-a',
        'completed',
      ]);
      expect(
        run.after.sql.keys,
        isNot(contains('finance_transactions:tx-acct:user-a')),
      );
      expect(
        run.after.sql.keys,
        contains('finance_transactions:tx-acct:user-b'),
      );
      expect(await FailureJournal.getWipeState(), 'completed');
    });

    test('a pending transfer restore refuses the deletion before the server '
        'is asked', () async {
      File(
        '${tempDir.path}/${SetAsideFolders.restoreMarkerName}',
      ).writeAsStringSync('x');
      final run = await runAccountOperation(
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
      );
      expect(run.outcome, isA<AccountOwnerPurgeUnavailable>());
      expectUntouched(run);
      expect(await FailureJournal.getWipeState(), isNull);
    });

    for (final marker in ['account_pending:user-b', 'account_gone:user-b']) {
      test('another account\'s unsettled deletion ($marker) is not '
          'overwritten: a new one is refused before any step', () async {
        final run = await runAccountOperation(
          operation: (service) async {
            await FailureJournal.setWipeState(marker);
            return service.deleteAccountAndWipe(documentsDir: dbDir);
          },
        );
        expect(run.outcome, isA<AccountOwnerPurgeUnavailable>());
        // The marker is this test's own set-up; nothing else moved.
        expect(run.auth.deleteCalls, 0);
        expect(run.auth.signOutCalls, 0);
        expect(run.callbacks, isEmpty);
        expect(run.after.sql, run.before.sql);
        expect(run.after.dbKeys, run.before.dbKeys);
        expect(await FailureJournal.getWipeState(), marker);
      });
    }

    test('at start, no marker or another one changes nothing', () async {
      for (final marker in ['aborted', 'completed']) {
        final run = await resolveAtStart(
          marker,
          FakeDeletableAuthService(
            currentUserId: 'user-a',
            accountState: RemoteAccountState.gone,
          ),
        );
        expect(run.auth.accountStateAsks, isEmpty);
        expectNothingErased(run);
      }
    });
  });

  group('L2-141 only the server\'s own "no such user" is gone', () {
    for (final (error, state) in [
      (
        const AuthApiException('x', statusCode: '403', code: 'user_not_found'),
        RemoteAccountState.gone,
      ),
      (
        const AuthApiException(
          'x',
          statusCode: '403',
          code: 'session_not_found',
        ),
        RemoteAccountState.unknown,
      ),
      (
        const AuthApiException('x', statusCode: '401', code: 'user_not_found'),
        RemoteAccountState.unknown,
      ),
      (
        const AuthApiException('x', statusCode: '403', code: 'bad_jwt'),
        RemoteAccountState.unknown,
      ),
      (
        const AuthApiException('x', statusCode: '500'),
        RemoteAccountState.unknown,
      ),
      (Exception('timeout'), RemoteAccountState.unknown),
    ]) {
      test('$error is $state', () {
        expect(remoteAccountStateOfError(error), state);
      });
    }
  });

  group('LIFE-DEL-01 local data zero after erasure', () {
    // Every Drift table must be listed in exactly one set below. A table added
    // later fails the coverage test until someone decides which set it is in:
    // there is no silent skip.
    const ownerPurged = {
      ...financeRollbackTables,
      'capture_candidates',
      'pending_capture_drafts',
      // Schema 27 (L2-038): rows named by owner_ref. The owner purge
      // (OwnedRows.deleteOf) removes only the deleted owner's rows; rows of
      // other owners and unclaimed '' rows stay (owned_rows_test).
      'records',
      'record_outbox',
      'legacy_holds',
      // Schema 28 (L2-045): progress of the copy, counts only, per owner.
      'legacy_copy_runs',
      // Schema 31 (L2-132): what the phone knows of the sync, per owner.
      'record_sync',
      'record_sync_names',
      'record_sync_places',
    };
    // No owner column and the schema may not change, so erasure empties the
    // whole table (the local database belongs to the device's single user).
    //
    // LIFE-DEL-02 (founder: "Tümünü sil"): the formerly open-gap tables
    // (personal data, no owner column) are now wiped too, together with the
    // database file itself. openGapUnpurged is empty and removed; a new table
    // must still be classified here or the coverage test fails.
    const wholePurged = {
      'health_daily_logs',
      'education_profiles',
      'courses',
      'study_programs',
      'study_daily_logs',
      'today_card_configs',
      'alignment_days',
      'life_profiles',
      'long_term_goals',
      'goal_progress_logs',
      'daily_alignment_logs',
      'physical_assets',
      'asset_maintenance_records',
      'asset_reminders',
      'routines',
      'routine_logs',
      'programs',
      'program_days',
      'program_enrollments',
      'daily_entries',
      'legacy_weekly_summaries',
      'legacy_monthly_summaries',
      'daily_status',
      'health_profiles',
      'workout_programs',
      'workout_exercises',
      'diet_targets',
      'hydration_targets',
      'sleep_targets',
      'supplement_lists',
      'weekly_summaries',
      'monthly_summaries',
      'user_profiles',
      'app_settings',
      'onboarding_states',
      // LIFE-099b: yazım günlüğü (önceki değer baytları) veritabanı
      // dosyasıyla birlikte silinir. Şema 27'den beri owner_ref taşır; bir
      // hesabın satırları 30 günlük temizliğe kadar kalır (L2-038 sözleşmesi).
      'write_journals',
      'write_journal_steps',
    };

    test('every Drift table is classified exactly once', () async {
      final run = await runAccountOperation(
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
      );
      final all = {for (final t in run.database.allTables) t.actualTableName};
      final classified = [...ownerPurged, ...wholePurged];
      expect(classified.toSet().length, classified.length, reason: 'dup');
      expect(
        all.difference(classified.toSet()),
        isEmpty,
        reason: 'unclassified table: decide purge vs exception',
      );
      expect(classified.toSet().difference(all), isEmpty);
    });

    test('account deletion leaves no local data at all', () async {
      final run = await runAccountOperation(
        onlyOwner: 'user-a',
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
      );
      expect(run.outcome, isA<AccountDeletionReceipt>());
      // Every Drift table (all 34 ownerless ones included) has 0 rows and the
      // file is gone; every Hive box file is gone from disk.
      await expectDeviceWiped(run);
      final all = {for (final t in run.database.allTables) t.actualTableName};
      expect(all.length, greaterThan(34));
    });

    test('guest erasure removes only the guest scope key', () async {
      final run = await runAccountOperation(
        auth: FakeDeletableAuthService(), // a guest: nobody is signed in
        operation: (service) async {
          ScopeService.setCurrentUserId(null);
          return service.wipeLocalDevice(userId: null);
        },
      );
      expect(run.outcome, isA<LocalWipeReceipt>());
      final box = Hive.box<dynamic>('secure_settings');
      expect(box.containsKey('chat_pending_notes_v1::guest'), isFalse);
      expect(box.containsKey(HiveService.chatPendingNotesBaseKey), isFalse);
      expect(box.containsKey('chat_pending_notes_v1::user-a'), isTrue);
      expect(box.containsKey('chat_pending_notes_v1::user-b'), isTrue);
      expect(box.containsKey('mentor_persona_test'), isTrue);
      // The rows of the account stay as well.
      final logs = await run.database
          .select(run.database.healthDailyLogs)
          .get();
      expect(logs.map((l) => l.ownerRef), ['acct:user-a', 'acct:user-a']);
    });

    for (final (what, erased, signedIn, operation) in [
      (
        'account deletion',
        'user-a',
        true,
        (AccountDeletionService s, Directory dir) =>
            s.deleteAccountAndWipe(documentsDir: dir),
      ),
      (
        'local erasure of an account',
        'user-a',
        true,
        (AccountDeletionService s, Directory dir) =>
            s.wipeLocalDevice(userId: 'user-a', documentsDir: dir),
      ),
      (
        'guest erasure',
        ScopeService.guestScope,
        false,
        (AccountDeletionService s, Directory dir) =>
            s.wipeLocalDevice(documentsDir: dir),
      ),
    ]) {
      test('$what takes only its own day stream choice', () async {
        const scopes = ['user-a', 'user-b', ScopeService.guestScope];
        final run = await runAccountOperation(
          auth: signedIn ? null : FakeDeletableAuthService(),
          operation: (service) async {
            if (!signedIn) ScopeService.setCurrentUserId(null);
            final prefs = await SharedPreferences.getInstance();
            for (final scope in scopes) {
              await prefs.setBool(RiverSensitiveChoice.key(scope), true);
            }
            return operation(service, dbDir);
          },
        );
        expect(
          run.outcome,
          anyOf(isA<AccountDeletionReceipt>(), isA<LocalWipeReceipt>()),
        );
        final prefs = await SharedPreferences.getInstance();
        for (final scope in scopes) {
          expect(
            prefs.getBool(RiverSensitiveChoice.key(scope)),
            scope == erased ? isNull : isTrue,
            reason: scope,
          );
        }
      });
    }

    test('account deletion keeps the data of B and the guest area', () async {
      final run = await runAccountOperation(
        operation: (service) =>
            service.deleteAccountAndWipe(documentsDir: dbDir),
      );
      expect(run.outcome, isA<AccountDeletionReceipt>());
      for (final key in [
        'finance_transactions:tx-acct:user-b',
        'finance_transactions:tx-guest',
        'finance_transactions:tx-archive',
        'user_profiles:user-b',
      ]) {
        expect(run.before.sql.keys, contains(key));
        expect(run.after.sql.keys, contains(key), reason: key);
      }
      expect(
        run.after.sql.keys,
        isNot(contains('finance_transactions:tx-acct:user-a')),
      );
      expect(File('${tempDir.path}/secure_settings.hive').existsSync(), isTrue);
    });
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

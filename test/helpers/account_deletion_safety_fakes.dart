// Synthetic call tracing for account-erasure orchestration (lifeos-02).
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/private_data_erasure.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/core/services/account_deletion_service.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/provider_credential_service.dart';
import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SafetyTraceAuth extends Fake implements AuthService {
  SafetyTraceAuth(this.calls, {this.userId = 'synthetic-safety-A'});

  final List<String> calls;
  String? userId;
  int currentUserReads = 0;

  @override
  AuthUser? get currentUser {
    currentUserReads++;
    final id = userId;
    return id == null ? null : AuthUser(id: id, email: 'fixture@example.test');
  }

  @override
  Stream<AuthUser?> get onAuthStateChange => Stream.value(currentUser);

  @override
  Stream<void> get onPasswordRecovery => const Stream.empty();

  @override
  Future<void> deleteAccount({String? idempotencyKey}) async {
    calls.add('remote-delete');
  }

  @override
  Future<void> signOut() async {
    calls.add('auth-sign-out');
    userId = null;
  }
}

class AccountSafetyFixture {
  AccountSafetyFixture._(this.directory) {
    auth = SafetyTraceAuth(calls);
  }

  final Directory directory;
  final calls = <String>[];
  final keys = <String, String>{
    'database': 'synthetic-db-marker',
    'hive': 'synthetic-hive-marker',
    'sync': 'synthetic-sync-marker',
  };
  late final SafetyTraceAuth auth;
  final records = <String, String>{
    'A': 'synthetic-owned-A',
    'B': 'synthetic-owned-B',
    'unclaimed': 'synthetic-unclaimed',
    'pending': 'synthetic-pending-not-to-replay',
  };

  static Future<AccountSafetyFixture> create() async {
    // LIFE-DEL-02: the account path runs the real device wipe, which touches
    // preferences and secure storage: both are in-memory mocks here.
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
    final directory = await Directory.systemTemp.createTemp('lifeos_guard_');
    final fixture = AccountSafetyFixture._(directory);
    for (final name in ['owned-A.bin', 'owned-B.bin', 'unclaimed.bin']) {
      await File('${directory.path}/$name').writeAsString('synthetic-$name');
    }
    return fixture;
  }

  Future<Map<String, List<int>>> fileBytes() async {
    final result = <String, List<int>>{};
    for (final file in directory.listSync().whereType<File>()) {
      result[file.uri.pathSegments.last] = await file.readAsBytes();
    }
    return result;
  }

  AccountDeletionService service(Ref ref) => AccountDeletionService(
    ref,
    deleteProviderCredentials: () async {
      calls.add('provider-delete');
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
    closeDatabase: () async => calls.add('database-close'),
    deleteDatabaseFiles: (_) async {
      calls.add('database-unlink');
      var count = 0;
      for (final file in directory.listSync().whereType<File>()) {
        await file.delete();
        count++;
      }
      return count;
    },
    resetEncryptionKeys: () async {
      calls.add('database-key-reset');
      keys.clear();
    },
    deleteSyncKeys: (_) async {
      calls.add('sync-key-delete');
      keys.remove('sync');
    },
    clearWidget: () async => calls.add('widget-clear'),
    cancelNotifications: () async => calls.add('notifications-cancel'),
    wipeHiveScope: (_) async {
      calls.add('hive-scope-wipe');
      records.clear();
    },
    // Owner-targeted ports: record the explicit target, erase only it.
    supportDir: directory,
    tempDir: Directory('${directory.path}/cache'),
    // One account on this phone: the deletion wipes the whole device.
    othersHaveData: () async => false,
    purgeFinanceOwner: (ownerRef) async {
      calls.add('finance-purge:$ownerRef');
      return 1;
    },
    purgeScopeData: (scope) async {
      calls.add('scope-purge:$scope');
      final key = scope == 'synthetic-safety-A' ? 'A' : scope;
      return records.remove(key) == null ? 0 : 1;
    },
  );

  ProviderContainer container({bool useProductionService = false}) =>
      ProviderContainer(
        overrides: [
          authServiceProvider.overrideWithValue(auth),
          // A regression must fail inside the fixture before touching a real
          // private-resource graph or native credential store.
          privateDataErasureProvider.overrideWith((_) {
            calls.add('private-resource-access');
            throw StateError('Fixture forbids real resource access');
          }),
          providerCredentialServiceProvider.overrideWith((_) {
            calls.add('provider-store-access');
            throw StateError('Fixture forbids native credential access');
          }),
          if (!useProductionService)
            accountDeletionServiceProvider.overrideWith(service),
        ],
      );

  Future<void> dispose() async {
    if (await directory.exists()) await directory.delete(recursive: true);
  }
}

Future<Object?> accountSafetyOutcome<T>(Future<T> future) => future
    .then<Object?>((_) => null, onError: (Object error, StackTrace _) => error);

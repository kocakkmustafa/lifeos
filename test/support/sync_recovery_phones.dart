// L2-125: phones of one invented account for the tests of the recovery code.
// Each phone keeps its keys and marks through the real SyncKeyService in its
// own secure storage in memory, so that an app start can be repeated on what
// was really kept. Only the servers are in memory; they are no evidence about
// a real server.
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/crypto/sync_key_service.dart';
import 'package:lifeos/core/sync/sync_pairing.dart';
import 'package:lifeos/core/sync/sync_recovery_code.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_actions.dart';

import 'sync_pairing_fakes.dart';
import 'sync_root_versions_fakes.dart';

const recoveryAccountId = 'a1250000-0000-4000-8000-0000000000e1';

/// The app ended in the middle of a step.
class AppEnded implements Exception {
  const AppEnded();
}

/// The secure storage of one phone. It outlives an app start.
class PhoneStorage extends Fake implements FlutterSecureStorage {
  final Map<String, String> data = {};

  /// Writes and deletes since the last [appStarts].
  int changes = 0;

  /// The app ends before the change of this number (from 1); null: never.
  int? endsBefore;

  void appStarts() {
    changes = 0;
    endsBefore = null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) {
    final key = invocation.namedArguments[#key];
    if (invocation.memberName == #read) return Future.value(data[key]);
    changes++;
    final end = endsBefore;
    if (end != null && changes >= end) {
      return Future<void>.error(const AppEnded());
    }
    final value = invocation.namedArguments[#value];
    if (invocation.memberName == #write && value != null) {
      data[key as String] = value as String;
    } else {
      data.remove(key);
    }
    return Future<void>.value();
  }
}

/// The wrappers of the account, with the rule of the next generation.
class RecoveryWrapperRows implements SyncRecoveryWrapperServer {
  final List<SyncRecoveryWrapperRow> rows = [];

  /// The generations a phone asked to remove the older ones of.
  final List<int> cleaned = [];

  /// Called before each step: a test can fail it.
  Future<void> Function(String step)? before;

  @override
  Future<SyncRecoveryWrapperHead?> readNewest(String userId) async {
    await before?.call('readNewest');
    if (rows.isEmpty) return null;
    final n = rows.reduce((a, b) => a.generation > b.generation ? a : b);
    return SyncRecoveryWrapperHead(n.generation, n.locator, n.keyVersion);
  }

  @override
  Future<List<SyncRecoveryWrapperRow>> readAll(String userId) async {
    await before?.call('readAll');
    return [...rows]..sort((a, b) => b.generation - a.generation);
  }

  @override
  Future<void> insert(SyncRecoveryWrapperRow row) async {
    await before?.call('insert');
    if (row.generation != rows.length + 1) throw const SyncRecoveryCodeRaced();
    rows.add(row);
  }

  @override
  Future<void> deleteBelow(String userId, int generation) async {
    await before?.call('deleteBelow');
    cleaned.add(generation);
  }
}

/// The account on the server side.
class RecoveryAccount {
  final roots = VersionedRootServer();
  final wrappers = RecoveryWrapperRows();
  final pairing = FakePairingServer(DateTime.now, caller: recoveryAccountId);
}

/// One phone of [account]. [start] is an app start: everything that was only
/// in memory is new, the secure storage stays.
class RecoveryPhone {
  RecoveryPhone(this.account, this.id);

  final RecoveryAccount account;
  final String id;
  final storage = PhoneStorage();

  SyncKeysActions start() {
    storage.appStarts();
    SyncKeyService.setStorage(storage);
    final gate = SyncRootGate(server: account.roots);
    return SyncKeysActions(
      userId: recoveryAccountId,
      deviceLabel: SyncKeysActions.labelOf(id, TargetPlatform.iOS),
      gate: gate,
      codes: SyncRecoveryCodes(
        gate: gate,
        server: account.wrappers,
        deviceId: id,
      ),
      pairing: SyncPairing(
        server: account.pairing,
        rootServer: account.roots,
        checkCurrent: () {},
      ),
      wrappers: account.wrappers,
      signIn: SyncKeysSignIn.password,
    );
  }
}

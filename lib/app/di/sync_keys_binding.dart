import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/sync/encrypted_sync_flags.dart';
import 'package:lifeos/core/sync/sync_pairing.dart';
import 'package:lifeos/core/sync/sync_recovery_code.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_actions.dart';

/// L2-125: the steps of the encrypted sync screens for the signed-in account;
/// null without a sign-in, without the cloud, or while the encrypted sync is
/// switched off.
final syncKeysActionsProvider = FutureProvider.autoDispose<SyncKeysActions?>((
  ref,
) async {
  final client = SupabaseService.clientOrNull;
  if (client == null || !EncryptedSyncFlags.isEnabled) return null;
  return syncKeysActionsFor(client);
});

/// The binding of the app: the servers of the account signed in on [client].
/// Every step stops when that account is no longer the one signed in, its
/// session changed, the data of this device was erased since, or an erase
/// runs (so that no key is written after the erase).
Future<SyncKeysActions?> syncKeysActionsFor(SupabaseClient client) async {
  final user = client.auth.currentUser;
  final session = client.auth.currentSession;
  if (user == null || session == null) return null;
  final revision = BackupLifecycle.revision;
  void checkCurrent() {
    if (client.auth.currentUser?.id != user.id ||
        !identical(client.auth.currentSession, session) ||
        ScopeService.currentUserId() != user.id ||
        BackupLifecycle.revision != revision ||
        BackupLifecycle.isWiping) {
      throw const BackupOperationCancelled();
    }
  }

  Future<T> runWrite<T>(Future<T> Function() write) =>
      BackupLifecycle.run((lease) async {
        checkCurrent();
        final result = await write();
        checkCurrent();
        return result;
      });

  final deviceId = await DeviceIdService.getOrCreateDeviceId();
  checkCurrent();
  final rootServer = SupabaseSyncRootServer(client, checkCurrent: checkCurrent);
  final gate = SyncRootGate(
    server: rootServer,
    checkCurrent: checkCurrent,
    runWrite: runWrite,
  );
  final wrappers = SupabaseSyncRecoveryWrapperServer(
    client,
    checkCurrent: checkCurrent,
  );
  return SyncKeysActions(
    userId: user.id,
    deviceLabel: SyncKeysActions.labelOf(deviceId, defaultTargetPlatform),
    gate: gate,
    codes: SyncRecoveryCodes(gate: gate, server: wrappers, deviceId: deviceId),
    pairing: SyncPairing(
      server: SupabaseSyncPairingServer(client),
      rootServer: rootServer,
      checkCurrent: checkCurrent,
    ),
    wrappers: wrappers,
    signIn: SyncKeysActions.signInOf(user.appMetadata),
  );
}

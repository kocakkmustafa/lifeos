import 'dart:convert';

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
        !sameSyncSession(session, client.auth.currentSession) ||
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
    codes: SyncRecoveryCodes(
      gate: gate,
      server: wrappers,
      deviceId: deviceId,
      marks: CheckedSyncRecoveryCodeMarks(
        const SecureSyncRecoveryCodeMarks(),
        checkCurrent: checkCurrent,
        runWrite: runWrite,
      ),
    ),
    pairing: SyncPairing(
      server: SupabaseSyncPairingServer(client),
      rootServer: rootServer,
      checkCurrent: checkCurrent,
      runWrite: runWrite,
    ),
    wrappers: wrappers,
    signIn: SyncKeysActions.signInOf(user.appMetadata),
  );
}

/// Whether [now] is still the sign-in of [start]: a refreshed token keeps
/// its session id, a new sign-in gets another one.
@visibleForTesting
bool sameSyncSession(Session start, Session? now) {
  if (now == null) return false;
  if (identical(now, start)) return true;
  final id = sessionIdOf(start.accessToken);
  return id != null && sessionIdOf(now.accessToken) == id;
}

/// The session id inside an access token, or null when it carries none.
/// It stays the same when the token is refreshed.
@visibleForTesting
String? sessionIdOf(String token) {
  try {
    final segments = token.split('.');
    if (segments.length != 3) return null;
    final payload = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(segments[1]))),
    );
    final id = payload is Map ? payload['session_id'] : null;
    return id is String && id.isNotEmpty ? id : null;
  } catch (_) {
    return null;
  }
}

/// [SyncRecoveryCodeMarks] whose writes stop, like every other step, when
/// the account is no longer the one signed in or the device is being erased.
@visibleForTesting
final class CheckedSyncRecoveryCodeMarks implements SyncRecoveryCodeMarks {
  CheckedSyncRecoveryCodeMarks(
    this._inner, {
    required this.checkCurrent,
    required this.runWrite,
  });

  final SyncRecoveryCodeMarks _inner;
  final void Function() checkCurrent;
  final Future<T> Function<T>(Future<T> Function() write) runWrite;

  @override
  Future<SyncRecoveryWrapperHead?> readWritten(String userId) async {
    checkCurrent();
    return _inner.readWritten(userId);
  }

  @override
  Future<void> writeWritten(String userId, SyncRecoveryWrapperHead head) =>
      runWrite(() => _inner.writeWritten(userId, head));

  @override
  Future<int?> readOwed(String userId) async {
    checkCurrent();
    return _inner.readOwed(userId);
  }

  @override
  Future<void> writeOwed(String userId, int? version) =>
      runWrite(() => _inner.writeOwed(userId, version));
}

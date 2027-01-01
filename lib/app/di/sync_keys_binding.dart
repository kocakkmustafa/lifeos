import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/services/sync_enabled_provider.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/tracker_mutations.dart';
import 'package:lifeos/core/sync/encrypted_sync_flags.dart';
import 'package:lifeos/core/sync/sync_pairing.dart';
import 'package:lifeos/core/sync/sync_recovery_code.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';
import 'package:lifeos/features/settings/sync_keys/sync_keys_actions.dart';

/// Whether the screens of the keys work: while the encrypted sync is on, and
/// before that in a build that has the sync (`ENABLE_CLOUD_SYNC`, off by
/// default), because setting up the keys there is what turns it on (L2-228).
bool get syncKeysOffered =>
    EncryptedSyncFlags.isEnabled || SyncService.cloudSyncAvailable;

/// What the row of the keys screen in Settings stands for.
enum SyncKeysRow {
  /// No row: a build without the sync, or nobody signed in who could use it.
  none,

  /// The encrypted sync is not on yet; setting up the keys there starts it.
  start,

  /// The keys of the encrypted sync.
  keys,

  /// The same while the person has turned the sync off on this phone.
  rests,
}

/// L2-228: the row for [user], the person signed in now.
SyncKeysRow syncKeysRowFor(AuthUser? user) {
  if (!SyncService.cloudSyncAvailable || user == null || user.isAnonymous) {
    return SyncKeysRow.none;
  }
  return switch (_runState) {
    SyncKeysRun.notYet => SyncKeysRow.start,
    SyncKeysRun.on => SyncKeysRow.keys,
    SyncKeysRun.rests => SyncKeysRow.rests,
  };
}

/// The sync of the open account on this phone. It rests while the encrypted
/// path is set up and the person's own switch is off.
SyncKeysRun get _runState => !EncryptedSyncFlags.isEnabled
    ? SyncKeysRun.notYet
    : SyncService.isResting
    ? SyncKeysRun.rests
    : SyncKeysRun.on;

/// L2-125: the steps of the encrypted sync screens for the signed-in account;
/// null without a sign-in, without the cloud, or while [syncKeysOffered] says
/// no.
final syncKeysActionsProvider = FutureProvider.autoDispose<SyncKeysActions?>((
  ref,
) async {
  final client = SupabaseService.clientOrNull;
  if (client == null || !syncKeysOffered) return null;
  return syncKeysActionsFor(
    client,
    onSwitched: () => ref.invalidate(syncEnabledProvider),
  );
});

/// The binding of the app: the servers of the account signed in on [client].
/// Every step stops when that account is no longer the one signed in, its
/// session changed, the data of this device was erased since, or an erase
/// runs (so that no key is written after the erase).
Future<SyncKeysActions?> syncKeysActionsFor(
  SupabaseClient client, {
  void Function()? onSwitched,
}) async {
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
    mayTurnOn: () => !user.isAnonymous && _mayTurnOn,
    turnOn: () async {
      if (user.isAnonymous) return;
      if (await _turnOn(runWrite)) onSwitched?.call();
    },
    runState: () => user.isAnonymous || !SyncService.cloudSyncAvailable
        ? SyncKeysRun.notYet
        : _runState,
    setResting: (rest) async {
      if (user.isAnonymous) return;
      if (await _setResting(rest, runWrite)) onSwitched?.call();
    },
  );
}

bool get _mayTurnOn =>
    SyncService.cloudSyncAvailable && !EncryptedSyncFlags.isEnabled;

/// L2-228: the one place that turns the encrypted sync on. Only in a build
/// with the sync, and only when it is not on yet; a person who switched the
/// sync off afterwards keeps it off. Both switches go in one write, so no run
/// sees the sync on without the encrypted path.
Future<bool> _turnOn(
  Future<void> Function(Future<void> Function() write) runWrite,
) async {
  if (!_mayTurnOn) return false;
  await runWrite(() async {
    await EncryptedSyncFlags.setEnabled(true, preference: true);
    await SyncService.setEnabled(true);
  });
  unawaited(SyncService.scheduleSync(delay: Duration.zero));
  return true;
}

/// L2-228: the person turns the sync of this account off on this phone, and on
/// again. Only their own switch changes: the encrypted path, the keys and the
/// place of the last complete run stay, so that the sync goes on from there.
Future<bool> _setResting(
  bool rest,
  Future<void> Function(Future<void> Function() write) runWrite,
) async {
  if (!SyncService.cloudSyncAvailable ||
      _runState != (rest ? SyncKeysRun.on : SyncKeysRun.rests)) {
    return false;
  }
  // An erasure that is being applied is finished first, never cut in half.
  await TrackerMutations.run(
    (_) => runWrite(() => SyncService.setEnabled(!rest)),
  );
  if (!rest) unawaited(SyncService.scheduleSync(delay: Duration.zero));
  return true;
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

import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/sync/sync_recovery_code.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';

/// L2-124: the steps of one sync run around the root key, for the sync
/// service. [checkCurrent] throws when the account of the run is gone;
/// [runWrite] runs each local write inside the run.
final class SyncRunRootSteps {
  SyncRunRootSteps(this._client, this._checkCurrent, this._runWrite);

  final SupabaseClient _client;
  final void Function() _checkCurrent;
  final Future<T> Function<T>(Future<T> Function() write) _runWrite;

  SyncRootGate get gate => SyncRootGate(
    server: SupabaseSyncRootServer(_client, checkCurrent: _checkCurrent),
    runWrite: _runWrite,
  );

  /// Before the pull, a device that holds only the newest root (paired after
  /// a new root) gets the older keys back from the chain of the claims, so
  /// the records under them are read at this pull instead of being skipped.
  /// It only reads the server; an error here stops nothing: the pull goes on
  /// and the push decides the root ([SyncRootGate.root]).
  Future<void> fillOlderBeforePull(String userId) async {
    try {
      await gate.fillOlderBeforePull(userId);
    } on Exception {
      _checkCurrent();
    }
  }

  /// After a new recovery code, the wrappers of the codes before it go as
  /// soon as the server allows it (seven days after the newer one); asked at
  /// every sync. A failure here stops nothing.
  Future<void> retireOldRecoveryCodes(String userId) async {
    try {
      await retireSupersededRecoveryWrappers(
        SupabaseSyncRecoveryWrapperServer(_client, checkCurrent: _checkCurrent),
        const SecureSyncRecoveryCodeMarks(),
        userId,
      );
    } on Exception {
      _checkCurrent();
    }
  }
}

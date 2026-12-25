import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/sync/sync_recovery_code.dart';
import 'package:lifeos/core/sync/sync_root_gate.dart';

/// L2-124: the steps of one sync run around the root key, for the sync
/// service. [checkCurrent] throws when the account of the run is gone;
/// [runWrite] runs each local write inside the run.
final class SyncRunRootSteps {
  SyncRunRootSteps(
    SupabaseClient client,
    void Function() checkCurrent,
    Future<T> Function<T>(Future<T> Function() write) runWrite,
  ) : this._(
        () => SyncRootGate(
          server: SupabaseSyncRootServer(client, checkCurrent: checkCurrent),
          runWrite: runWrite,
        ),
        checkCurrent,
        (userId) => retireSupersededRecoveryWrappers(
          SupabaseSyncRecoveryWrapperServer(client, checkCurrent: checkCurrent),
          const SecureSyncRecoveryCodeMarks(),
          userId,
        ),
      );

  /// The two quiet steps given directly, for a test.
  @visibleForTesting
  SyncRunRootSteps.parts({
    required SyncRootGate Function() gate,
    required void Function() checkCurrent,
    required Future<void> Function(String userId) retire,
  }) : this._(gate, checkCurrent, retire);

  SyncRunRootSteps._(this._gate, this._checkCurrent, this._retire);

  final SyncRootGate Function() _gate;
  final void Function() _checkCurrent;
  final Future<void> Function(String userId) _retire;

  SyncRootGate get gate => _gate();

  /// Before the pull, a device that holds only the newest root (paired after
  /// a new root) gets the older keys back from the chain of the claims, so
  /// the records under them are read at this pull instead of being skipped.
  /// It only reads the server; an error here stops nothing: the pull goes on
  /// and the push decides the root ([SyncRootGate.root]). A run whose
  /// account is gone stops here all the same. An [Error] (a fault of the
  /// code, not of the server or the store) is not swallowed: it stops the run.
  Future<void> fillOlderBeforePull(String userId) async {
    try {
      await gate.fillOlderBeforePull(userId);
    } on Exception {
      _checkCurrent();
    }
  }

  /// After a new recovery code, the wrappers of the codes before it go as
  /// soon as the server allows it (seven days after the newer one); asked at
  /// every sync. A failure here stops nothing; a run whose account is gone
  /// stops here all the same.
  Future<void> retireOldRecoveryCodes(String userId) async {
    try {
      await _retire(userId);
    } on Exception {
      _checkCurrent();
    }
  }
}

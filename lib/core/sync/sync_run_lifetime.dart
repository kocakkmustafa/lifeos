import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';

/// What one sync run belongs to: the account and sign-in it began with and the
/// records of this device as they were then. Every step of the run asks it
/// before and after.
final class SyncRunLifetime {
  SyncRunLifetime(this.client)
    : session = client.auth.currentSession,
      userId = client.auth.currentUser?.id ?? '',
      revision = BackupLifecycle.revision,
      restores = BackupLifecycle.restoreRevision;

  final SupabaseClient client;
  final Session? session;
  final String userId;
  final int revision;
  final int restores;

  bool get isCurrent =>
      _sameAccount && !_restored && !BackupLifecycle.isRestoring;

  /// A backup file replaced the rows since this run began.
  bool get _restored => BackupLifecycle.restoreRevision != restores;

  /// A run that a restore ended leaves no "syncing" behind; the next one reads
  /// the rows of the file.
  Future<void> leave() async {
    if (!_restored || !_sameAccount) return;
    await HiveService.updateScopedMeta({'syncStatus': 'idle'});
  }

  bool get _sameAccount =>
      session != null &&
      userId.isNotEmpty &&
      ScopeService.currentUserId() == userId &&
      identical(client.auth.currentSession, session) &&
      BackupLifecycle.revision == revision &&
      !BackupLifecycle.isWiping;

  void checkCurrent() {
    if (!isCurrent) throw const BackupOperationCancelled();
  }

  Future<T> local<T>(Future<T> Function() action) =>
      BackupLifecycle.run((lease) async {
        checkCurrent();
        final result = await action();
        checkCurrent();
        return result;
      });
}

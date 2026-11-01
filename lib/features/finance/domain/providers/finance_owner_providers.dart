import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

/// Changes whenever the finance owner lifetime changes: account or guest
/// switch (including A -> B -> A between frames) and wipe start/end. Finance
/// repositories and views watch it, so a new owner always recomputes and an
/// old owner's cached values are never shown under the new one.
final financeOwnerEpochProvider = Provider<int>((ref) {
  void renew() => ref.invalidateSelf();
  BackupLifecycle.changes.addListener(renew);
  ref.onDispose(() => BackupLifecycle.changes.removeListener(renew));
  return BackupLifecycle.revision;
});

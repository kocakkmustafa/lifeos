import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

final syncEnabledProvider = NotifierProvider<SyncEnabledNotifier, bool>(
  SyncEnabledNotifier.new,
);

class SyncEnabledNotifier extends Notifier<bool> {
  @override
  bool build() {
    if (!SyncService.cloudSyncAvailable) return false;
    try {
      final meta = HiveService.readScopedMeta();
      return meta['syncEnabled'] as bool? ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> setEnabled(bool enabled) async {
    final allowed = enabled && SyncService.cloudSyncAvailable;
    state = allowed;
    await HiveService.updateScopedMeta({'syncEnabled': allowed});
  }
}

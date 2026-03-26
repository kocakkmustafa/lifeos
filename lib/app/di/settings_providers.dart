import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/application/services/settings_service.dart';

/// SettingsService wired from composition root. Uses legacy global DB (GlobalDao).
final settingsServiceProvider = Provider<SettingsService>((ref) {
  final db = ref.watch(legacyGlobalDatabaseProvider);
  return SettingsService(db.globalDao);
});

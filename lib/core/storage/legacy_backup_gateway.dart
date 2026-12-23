import 'package:drift/drift.dart' show GeneratedDatabase;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/storage/legacy_backup_cleanup.dart';

/// Eski düz yedeklere erişim: testte sahteyle değiştirilir.
abstract interface class LegacyBackupGateway {
  Future<LegacyBackupSummary> scan();
  Future<void> deleteWithConsent(LegacyBackupDeletionConsent consent);
}

class RealLegacyBackupGateway implements LegacyBackupGateway {
  const RealLegacyBackupGateway({this.database});

  final GeneratedDatabase Function()? database;

  @override
  Future<LegacyBackupSummary> scan() async {
    final summary = await LegacyBackupCleanup.scan(database: database);
    // Kullanıcı karar verene dek dosyalar cihaz yedeğine girmesin (silmez).
    if (!summary.isEmpty) await LegacyBackupCleanup.keepOutOfDeviceBackup();
    return summary;
  }

  @override
  Future<void> deleteWithConsent(LegacyBackupDeletionConsent consent) =>
      LegacyBackupCleanup.deleteWithConsent(consent);
}

final legacyBackupGatewayProvider = Provider<LegacyBackupGateway>(
  (ref) =>
      RealLegacyBackupGateway(database: () => ref.read(appDatabaseProvider)),
);

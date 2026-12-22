import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/transfer/set_aside_folders.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';

/// Başarılı açılıştan sonra çağrılır (L2-021): geri yüklenen veriler okunuyorsa
/// süresi dolmuş yana alınan klasörleri siler. Hata atmaz; koşul sağlanmazsa
/// sonraki açılışta yeniden bakılır.
Future<void> retireSetAsideFolders(ProviderContainer container) async {
  try {
    await SetAsideFolders.removeProven(
      documentsDir: await getApplicationDocumentsDirectory(),
      supportDir: await getApplicationSupportDirectory(),
      restoredDataOpened: () => restoredDataReadable(container),
    );
  } catch (_) {
    // Sonraki açılışta yeniden denenir.
  }
}

/// Üç depo da bu açılışta KALICI haliyle okunuyor mu? Beyin veri tabanı
/// şifreli açılamayınca sessizce belleğe düşer; o durum kanıt sayılmaz.
Future<bool> restoredDataReadable(ProviderContainer container) async {
  if (!HiveService.isInitialized) return false;
  final brain = container.read(brainPersistenceOwnerProvider);
  if (brain == null || brain.mode != BrainStorageMode.encrypted) return false;
  const probe = 'SELECT count(*) FROM sqlite_master';
  await container.read(appDatabaseProvider).customSelect(probe).get();
  await brain.database.customSelect(probe).get();
  return true;
}

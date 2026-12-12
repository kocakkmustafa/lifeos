import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';

/// YENİ-10 dilim 3: eski (1.6.1) toplu göçün "doğrulamadan sil" yolunun yerine.
///
/// Eski `HiveService._migrateUnencryptedBoxes` düz kutuyu okuyup SİLİYOR, sonra
/// şifreli yazıyordu; araya giren kesinti ya da yazma hatası veriyi yok ederdi
/// ve `v1` işareti hata olsa bile yazılırdı. Burada göçü `EncryptedBoxOpener`
/// defteri yapar: şifreli kopya diskten geri okunup içerik eşitliği
/// doğrulanmadan düz kaynak SİLİNMEZ (bkz. `_verifyStaging`).
///
/// - Esas alınan kutu bazında deftere işli "tamam" kaydıdır; `v1` işareti
///   tek başına "bitti" demek değildir. İşaretli ama düz kalmış kutu göç eder.
/// - Herhangi bir kutu tamamlanamazsa işaret ilerlemez; sonraki açılışta aynı
///   yol yeniden denenir (idempotent).
/// - Anahtar yoksa hiçbir şey açılmaz, yazılmaz, silinmez.
/// - "Şifreli dene, olmazsa düzden göç" YOK: Hive CE yanlış anahtarla açılan
///   kutuyu sessizce siler.
class LegacyPlainMigration {
  LegacyPlainMigration._();

  static const String markerBoxName = 'hive_encryption_migration';
  static const String markerKey = 'migrated';
  static const String markerValue = 'v1';

  /// Göç edilen kişisel kayıt taşıyan sistem günlükleri: günlükte kategori
  /// adı, çakışma denetiminde kayıt anlık görüntüsü bulunur (YENİ-10c ölçümü).
  static const Set<String> logBoxNames = {'app_health_logs', 'conflict_audits'};

  /// [names] içinde tamamlanamayanların adları; boşsa hepsi şifreli ve tamam.
  static Future<List<String>> run({
    required Iterable<String> names,
    required bool keyAvailable,
    required Future<Box<dynamic>> Function(String name) openTyped,
  }) async {
    if (!keyAvailable) return names.toList(growable: false);
    final pending = <String>[];
    for (final name in names) {
      try {
        if (await EncryptedBoxOpener.isCommitted(name)) continue;
        if (!await Hive.boxExists(name) &&
            !await Hive.boxExists('${name}__enc')) {
          continue;
        }
        final box = await openTyped(name);
        await box.close();
        if (!await EncryptedBoxOpener.isCommitted(name)) pending.add(name);
      } catch (e) {
        debugPrint('LegacyPlainMigration: $name ertelendi: $e');
        pending.add(name);
      }
    }
    final marker = await Hive.openBox<String>(markerBoxName);
    if (pending.isEmpty && marker.get(markerKey) != markerValue) {
      await marker.put(markerKey, markerValue);
    }
    await marker.close();
    return pending;
  }

  /// Günlük kutuları: anahtar hazırsa şifreli (gerekirse doğrulamalı göçle),
  /// değilse AÇILMAZ (null): dosya şifreliyse anahtarsız açış Hive CE'nin
  /// sessiz sıfırlamasına yol açar. Yalnız dosya hiç yoksa (silinecek şey yok)
  /// ya da deftersiz düz dosya `crashRecovery: false` ile okunabiliyorsa düz
  /// açılır; anahtarsız hiçbir şey taşınmaz.
  static Future<Box<dynamic>?> openLog(
    String name, {
    required bool keyAvailable,
  }) async {
    if (keyAvailable) return EncryptedBoxOpener.open<dynamic>(name);
    if (!await Hive.boxExists(name)) return Hive.openBox(name);
    if (await EncryptedBoxOpener.isCommitted(name)) return null;
    try {
      return await Hive.openBox(name, crashRecovery: false);
    } catch (_) {
      return null;
    }
  }
}

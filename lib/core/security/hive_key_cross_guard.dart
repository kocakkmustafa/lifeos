import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/security/hive_file_key_probe.dart';

/// LIFE-228: Hive anahtarı için çapraz koruma.
///
/// Hive anahtarı yok ve Hive kutuları boşken `HiveEncryptionService` yeni
/// anahtar üretir. Anahtar deposu tümden silindiyse (Android anahtar dosyası,
/// telefon değişimi) ama şifreli DB dosyaları dolu kaldıysa bu üretim, aynı
/// anahtar kaybının Hive tarafında sessizce "temiz kurulum" sayılması demektir.
///
/// Koşul İKİLİDİR: (a) `lifeos_encrypted.sqlite` ya da `brain.sqlite` dolu
/// (length > 0) VE (b) DB'nin etkin anahtar kimliği güvenli depoda yok.
/// Yalnız (a) yetmez: temiz kurulumda `main()` brain açıcısı DB anahtarını ve
/// `brain.sqlite`'ı Hive'dan ÖNCE üretir; o durumda (b) sağlanmaz. Dosya
/// denetimi ya da anahtar okuması hata verirse kapalı kapıya (fail-closed)
/// düşülür: true döner.
class HiveKeyCrossGuard {
  HiveKeyCrossGuard._();

  static const List<String> dbFileNames = [
    'lifeos_encrypted.sqlite',
    'brain.sqlite',
  ];

  /// Test seam: dosya denetimini hata verdirmek için (C5).
  @visibleForTesting
  static int Function(File file)? debugLengthSync;

  /// LIFE-228: önyükleme hazırlığı, Hive açılışındaki anahtar kaybını yalnız
  /// BU durumda veri tabanı açılışına (kurtarma/«Yedeğim var» yolu) bırakabilir:
  /// ana DB dosyası dolu (length > 0), yani anahtarsız açılışı kesin
  /// [LocalDataKeyMissingException] ile biter ve uygulama Hive'sız çalışamaz.
  /// Denetlenemezse false (kapalı kapı: hata yukarı taşınır).
  static bool mainDbFilled(String documentsPath) {
    try {
      final f = File(p.join(documentsPath, dbFileNames.first));
      return f.existsSync() && (debugLengthSync?.call(f) ?? f.lengthSync()) > 0;
    } on FileSystemException {
      return false;
    }
  }

  /// LIFE-243: Hive anahtarı kaybı kanıtının TEK bileşik kararı. `HiveService.init`
  /// ve `EncryptedBoxOpener` aynı yardımcıyı kullanır; Hive kutu kanıtı
  /// [boxDataPresent] (kısa devre: önce o) ya da DB tarafı kanıtı. Belge
  /// dizini bulunamazsa true (kapalı kapı, [dbDataPresentWithoutKey] gibi):
  /// anahtar varken karar etkisizdir; anahtar yokken yeni anahtar üretilmez.
  static Future<bool> hiveKeyLossEvidence({
    required bool boxDataPresent,
  }) async {
    if (boxDataPresent) return true;
    final String documentsPath;
    try {
      documentsPath = (await getApplicationDocumentsDirectory()).path;
    } catch (e) {
      debugPrint('HiveKeyCrossGuard: documents dir failed → fail-closed: $e');
      return true;
    }
    return dbDataPresentWithoutKey(documentsPath);
  }

  /// Düz kalan kutular (`encrypted_file_inventory_test` ile aynı liste).
  static const Set<String> plainBoxNames = {
    'app_meta',
    'box_cipher_registry',
    'hive_encryption_migration',
    'lifeos_events',
    'lifeos_snapshots',
  };

  /// Her açılışta kendiliğinden yazılan, kullanıcı verisi taşımayan şifreli
  /// kutular (`HiveBoxTransferValidator.systemBoxes` ile aynı ölçüt). Yalnız
  /// bunlar doluysa Hive tarafında kaybedilecek veri yoktur: anahtar kaybı veri
  /// tabanı açılışına bırakılır (LIFE-228, «Yedeğim var») ve yeni üretilmiş
  /// anahtar "yanlış" sayılmaz.
  static const Set<String> contentFreeBoxNames = {'app_health_logs'};

  static bool isNoKeyEvidence(String name) =>
      plainBoxNames.contains(name) || contentFreeBoxNames.contains(name);

  /// L2-025: ŞİFRELİ yazılmış herhangi bir kutu dosyası dolu mu? Yalnız
  /// HiveService'in hassas listesine bakmak, veri tek bir açıcı kutusundayken
  /// (ör. kan tahlili) anahtar kaybını temiz kurulum sayıyordu. İlk satırı düz
  /// olan dosya (şifrelemesi henüz yapılmamış eski kutu) kanıt değildir:
  /// anahtarsız okunur, yeni anahtarla göç eder. Kararsız dosya kanıttır.
  /// Dosya hatası yukarı taşınır; çağıran kapalı kapıya düşer.
  static bool encryptedBoxFileFilled(String hivePath) =>
      Directory(hivePath).listSync().whereType<File>().any(
        (f) =>
            const {'.hive', '.hivec'}.contains(p.extension(f.path)) &&
            !isNoKeyEvidence(p.basenameWithoutExtension(f.path)) &&
            f.lengthSync() > 0 &&
            HiveFileKeyProbe.checkFile(f) != HiveKeyProbe.plain,
      );

  /// true ⇒ DB tarafı anahtar kaybı kanıtı var; Hive anahtarı üretilmemeli.
  static Future<bool> dbDataPresentWithoutKey(String documentsPath) async {
    try {
      final filled = dbFileNames.any((name) {
        final f = File(p.join(documentsPath, name));
        return f.existsSync() &&
            (debugLengthSync?.call(f) ?? f.lengthSync()) > 0;
      });
      if (!filled) return false;
    } on FileSystemException {
      return true;
    }
    try {
      return !await EncryptionKeyManager.activeKeyIdRecorded();
    } catch (e) {
      debugPrint('HiveKeyCrossGuard: key id read failed → fail-closed: $e');
      return true;
    }
  }
}

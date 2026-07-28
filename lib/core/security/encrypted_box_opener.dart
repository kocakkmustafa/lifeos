import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/hive_encryption_service.dart';

/// v2 L-088 + Hive güvenlik dalgası (2026-07-29).
///
/// `HiveService._openAllBoxes` DIŞINDA açılan her kutu bu açıcıdan geçer.
/// Eskiden 15 kutu (kan tahlili `bloodwork_entries` dahil) `encryptionCipher`
/// olmadan açılıyordu — cihazda düz metin tıbbi/kişisel veri.
///
/// ⚠️ KRİTİK Hive CE davranışı (bu dosyanın testinin İLK koşusunda
/// yakalandı): yanlış/eksik cipher'la açılan kutu FIRLATMAZ — Hive
/// "Recovering corrupted box" deyip içeriği SESSİZCE SİLER. Yani
/// "şifreli dene, olmazsa düz metinden göç" deseni üretimde kullanıcı
/// verisini yok ederdi. Bu yüzden yıkıcı deneme YOK; hangi kutunun şifreli
/// olduğu kalıcı bir KAYIT DEFTERİNDE tutulur:
///
///   • Defterde kayıtlı kutu → doğrudan şifreli açılır.
///   • Kayıtsız kutu → ya hiç yok ya ESKİ sürümün düz metni: düz açılır,
///     içerik kopyalanır, disk dosyası silinir, şifreli yeniden yazılır ve
///     deftere işlenir (tek seferlik göç, veri korunur).
///   • `HiveService` kendi şifreli kutularını init sırasında
///     [registerExternallyEncrypted] ile deftere işler — bir feature repo
///     yarış anında aynı kutuyu düz metin açıp Hive'ın "kurtarma" davranışına
///     kurban edemez.
///   • Cipher üretilemiyorsa (keychain arızası) eski davranış korunur —
///     düz metin açılır; merkezî cipher-arıza uyarısı ayrıca gösterilir.
///     Defter kaydı DÜŞÜLMEZ ki cipher geri gelince göç yine çalışsın.
///
/// Defter kutusu kullanıcı verisi içermez (yalnız kutu adı → bool) ve bu
/// yüzden düz metindir.
class EncryptedBoxOpener {
  EncryptedBoxOpener._();

  static const String _registryBoxName = 'box_cipher_registry';

  /// Test ortamında keychain yoktur; testler buradan sabit cipher enjekte
  /// eder. Üretimde null bırakılır → [HiveEncryptionService] kullanılır.
  @visibleForTesting
  static Future<HiveAesCipher?> Function()? debugCipherProvider;

  static Future<HiveAesCipher?> _cipher() async {
    try {
      if (debugCipherProvider != null) return await debugCipherProvider!();
      return await HiveEncryptionService.getEncryptionCipher();
    } catch (e) {
      // Fırlatmak, kutuyu kullanan ÖZELLİĞİ tamamen öldürürdü; düz metin
      // açılış mevcut (eski) davranıştır ve ayrıca merkezî uyarıya düşer.
      debugPrint('EncryptedBoxOpener: cipher alınamadı → düz metin: $e');
      return null;
    }
  }

  static Future<Box<dynamic>> _registry() async {
    return Hive.isBoxOpen(_registryBoxName)
        ? Hive.box<dynamic>(_registryBoxName)
        : await Hive.openBox<dynamic>(_registryBoxName);
  }

  /// `HiveService` gibi kutularını KENDİ açan katmanlar, şifreli açtıkları
  /// kutu adlarını deftere işler — buradan açılma ihtimaline karşı
  /// (boot-sırası yarışı) düz-metin denemesi ve Hive'ın sessiz silmesi
  /// imkânsızlaşır.
  static Future<void> registerExternallyEncrypted(
      Iterable<String> names) async {
    final reg = await _registry();
    for (final name in names) {
      if (reg.get(name) != true) {
        await reg.put(name, true);
      }
    }
  }

  static Future<Box<T>> open<T>(String name) async {
    if (Hive.isBoxOpen(name)) return Hive.box<T>(name);
    final cipher = await _cipher();
    if (cipher == null) return Hive.openBox<T>(name);

    final reg = await _registry();
    if (reg.get(name) == true) {
      // Kayıtlı kutu şifreli açılır. Gerçek bozulmada Hive'ın kendi
      // kurtarması devreye girer (eski davranışla aynı sınır).
      return Hive.openBox<T>(name, encryptionCipher: cipher);
    }

    // Kayıtsız kutu: ya hiç var olmadı ya eski sürümün DÜZ METNİ.
    // Düz açılır (mevcut veri güvenle okunur), şifreliye göçürülür.
    final plain = await Hive.openBox<T>(name);
    final copy = <dynamic, T>{
      for (final k in plain.keys)
        if (plain.get(k) != null) k: plain.get(k) as T,
    };
    await plain.deleteFromDisk();
    final enc = await Hive.openBox<T>(name, encryptionCipher: cipher);
    if (copy.isNotEmpty) {
      await enc.putAll(copy);
      debugPrint('EncryptedBoxOpener: "$name" düz metinden şifreliye göçtü '
          '(${copy.length} kayıt).');
    }
    await reg.put(name, true);
    return enc;
  }
}

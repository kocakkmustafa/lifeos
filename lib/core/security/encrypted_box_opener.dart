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
///   • Cipher üretilemiyorsa (keychain arızası): kutu defterde KAYITLIYSA
///     hiç açılmaz (FIRLATIR) — düz açmak içeriğini yok ederdi (P0-1).
///     Kayıtsız (hiç şifrelenmemiş) kutu düz açılır ve defter kaydı
///     DÜŞÜLMEZ ki anahtar dönünce göç yine çalışsın.
///   • Şifreli her açılış `crashRecovery: false` ile yapılır (F2): checksum
///     uymayan kutuyu Hive sessizce `truncate(0)` etmek yerine HiveError
///     fırlatır — sessiz imha yerine kurtarılabilir hata.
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

  /// Every box name this opener has ever registered — either pre-declared
  /// via [registerExternallyEncrypted] or discovered by [open] itself
  /// (including ones migrated from legacy plaintext). LIFEOS-P0-03: this
  /// registry is the only authoritative, self-maintaining list of "every
  /// box a feature has opened outside HiveService's own direct box
  /// management" — used by a complete-wipe flow so new features are
  /// covered automatically, without a parallel hand-maintained list that
  /// silently drifts out of sync as the app grows (exactly what happened
  /// to `HiveService.clearAllUserData` — see DEFTER L-14x).
  static Future<List<String>> registeredBoxNames() async {
    final reg = await _registry();
    return reg.keys.cast<String>().toList(growable: false);
  }

  static Future<Box<T>> open<T>(String name) async {
    if (Hive.isBoxOpen(name)) return Hive.box<T>(name);

    // ⚠️ P0-1 (adversarial tur 2026-07-29): defter cipher'DAN ÖNCE okunur.
    // Eski sırada `cipher == null` dalı deftere HİÇ bakmadan düz açıyordu;
    // yani göç etmiş (şifreli) bir kutu, keychain arızasında DÜZ açılmaya
    // çalışılıyor ve Hive onu sessizce siliyordu — tam da bu sınıfın
    // önlemek için var olduğu senaryo.
    final reg = await _registry();
    final registered = reg.get(name) == true;
    final cipher = await _cipher();

    if (cipher == null) {
      if (registered) {
        // Kutu şifreli, anahtar yok. Düz açmak = içeriği yok etmek.
        throw StateError(
            'EncryptedBoxOpener: "$name" şifreli ama anahtar alınamadı — '
            'kutu AÇILMIYOR (düz açmak içeriği silerdi).');
      }
      // Hiç şifrelenmemiş kutu + anahtar yok → eski davranış (düz metin).
      // Defter kaydı DÜŞÜLMEZ ki anahtar dönünce göç yine çalışsın.
      return Hive.openBox<T>(name);
    }

    if (registered) {
      // Kayıtlı kutu şifreli açılır. Gerçek bozulmada Hive'ın kendi
      // kurtarması devreye girer (eski davranışla aynı sınır).
      return Hive.openBox<T>(name,
          encryptionCipher: cipher, crashRecovery: false);
    }

    // Kayıtsız kutu: ya hiç var olmadı ya eski sürümün DÜZ METNİ.
    return _migrateToEncrypted<T>(name, cipher, reg);
  }

  /// P0-3: göç ÇÖKME-GÜVENLİ sırayla yapılır.
  ///
  /// Eski sıra `deleteFromDisk()` → `openBox(cipher)` → `putAll` → defter idi.
  /// İki ölümcül pencere vardı: (a) silme ile yazma arasında çökme → kutu
  /// kalıcı BOŞ; (b) yazma ile defter arasında çökme → dosya şifreli ama
  /// defter kayıtsız → sonraki açılışta düz-metin denemesi → Hive siler.
  ///
  /// Yeni sıra: veriyi ÖNCE ayrı bir şifreli kutuya yaz (`<name>__enc`),
  /// sonra düzü sil, sonra son ada taşı, en sonda defteri işaretle. Hangi
  /// adımda çökülürse çökülsün ya düz kopya ya şifreli kopya diskte durur;
  /// defter yalnız iş bittiğinde "şifreli" der, dolayısıyla yarım göçte
  /// asla düz-metin denemesi yapılmaz.
  static Future<Box<T>> _migrateToEncrypted<T>(
      String name, HiveAesCipher cipher, Box<dynamic> reg) async {
    final stagingName = '${name}__enc';
    final plain = await Hive.openBox<T>(name);
    if (plain.isEmpty) {
      // Taşınacak veri yok — yeni kutu. Düzü sil, şifreli aç, deftere yaz.
      await plain.deleteFromDisk();
      final fresh = await Hive.openBox<T>(name,
          encryptionCipher: cipher, crashRecovery: false);
      await reg.put(name, true);
      return fresh;
    }

    final copy = <dynamic, T>{
      for (final k in plain.keys)
        if (plain.get(k) != null) k: plain.get(k) as T,
    };

    // 1) Şifreli kopyayı AYRI bir dosyaya tam olarak yaz.
    final staging =
        await Hive.openBox<T>(stagingName,
            encryptionCipher: cipher, crashRecovery: false);
    await staging.clear();
    await staging.putAll(copy);
    await staging.close();

    // 2) Düz kopyayı sil (artık şifreli kopya diskte hazır).
    await plain.deleteFromDisk();

    // 3) Şifreli kopyayı son ada taşı.
    final target = await Hive.openBox<T>(name,
        encryptionCipher: cipher, crashRecovery: false);
    await target.putAll(copy);
    final stagingBox =
        await Hive.openBox<T>(stagingName,
            encryptionCipher: cipher, crashRecovery: false);
    await stagingBox.deleteFromDisk();

    // 4) EN SON deftere işle — buraya kadar gelinmediyse kutu hâlâ
    //    "kayıtsız" görünür ve göç bir sonraki açılışta baştan koşar.
    await reg.put(name, true);
    debugPrint('EncryptedBoxOpener: "$name" düz metinden şifreliye göçtü '
        '(${copy.length} kayıt).');
    return target;
  }
}

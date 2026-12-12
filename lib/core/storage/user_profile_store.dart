import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';

/// YENİ-10 dilim 1: kullanıcı profili (boy/kilo/kan grubu/kronik hastalık)
/// artık düz `app_meta` kutusunda değil, kendi ŞİFRELİ kutusunda yaşar.
///
/// Kutu `EncryptedBoxOpener` defteriyle açılır; "şifreli dene, olmazsa düzden
/// göç" deseni KULLANILMAZ (Hive CE yanlış anahtarla açılan kutuyu sessizce
/// siler). Okuma eşzamanlıdır (profil ekranı ve sağlık sağlayıcısı eşzamanlı
/// okur): kutu açılışta [migrateFrom] ile açılır; açık değilse okuma null verir.
///
/// Profil hesap kapsamına bağlı DEĞİLDİR (eski `app_meta.userProfile` üst
/// düzey anahtardı); hesap silme kutuyu defter + disk taramasıyla siler.
class UserProfileStore {
  UserProfileStore._();

  static const String boxName = 'user_profile';
  static const String _key = 'profile';

  static Future<Box<dynamic>> _open() =>
      EncryptedBoxOpener.open<dynamic>(boxName);

  /// Eşzamanlı okuma. Yeni kutuda profil varsa HER ZAMAN o döner. Kutu açık
  /// değilse ya da profil yoksa ve [legacy] eski kopyayı veriyorsa (göç
  /// başarısız/ertelendi) eski kopya SALT OKUMA döner: yazma, silme, göç yok.
  static Map<String, dynamic>? read({
    Map<String, dynamic>? Function()? legacy,
  }) {
    if (Hive.isBoxOpen(boxName)) {
      final raw = Hive.box<dynamic>(boxName).get(_key);
      if (raw is Map) return Map<String, dynamic>.from(raw);
    }
    return legacy?.call();
  }

  static Future<void> write(Map<String, dynamic> profile) async {
    final box = await _open();
    await box.put(_key, profile);
    await box.flush();
  }

  /// Doğrula-sonra-sil göçü (idempotent).
  ///
  /// 1. Eski kopya yoksa: kutuyu aç, başka bir şey yapma.
  /// 2. Şifreli kutuda zaten profil varsa o kazanır (yazmalar yalnız oraya
  ///    gider; eski kopya göçten sonra kalmışsa daha eskidir).
  /// 3. Yoksa yaz → geri oku → eşitse VE kutu defterde şifreli kayıtlıysa
  ///    eski kopyayı sil. Eşit değilse eski kopyaya dokunulmaz (sonraki
  ///    açılışta yeniden denenir).
  ///
  /// Yazmadan sonra silmeden önce kesilirse bir sonraki çağrı 2. adıma düşer.
  /// [readBack] yalnız testte doğrulama başarısızlığını benzetmek içindir.
  static Future<void> migrateFrom({
    required Map<String, dynamic>? Function() readLegacy,
    required Future<void> Function() deleteLegacy,
    @visibleForTesting Map<String, dynamic>? Function()? readBack,
  }) async {
    final box = await _open();
    final legacyRaw = readLegacy();
    if (legacyRaw == null) return;
    final legacy = Map<String, dynamic>.from(legacyRaw);
    if (box.get(_key) is! Map) {
      await box.put(_key, legacy);
      await box.flush();
      final back = readBack != null ? readBack() : read();
      if (back == null || !_deepEq(back, legacy)) {
        debugPrint('UserProfileStore: doğrulama başarısız; eski kopya kaldı.');
        return;
      }
    }
    // Düz açılmış (defterde şifreli kayıtsız) kutuda eski kopya silinmez.
    final names = await EncryptedBoxOpener.registeredBoxNames();
    if (!names.contains(boxName)) return;
    await deleteLegacy();
  }

  static bool _deepEq(Object? a, Object? b) {
    if (a is Map && b is Map) {
      if (a.length != b.length) return false;
      for (final k in a.keys) {
        if (!b.containsKey(k) || !_deepEq(a[k], b[k])) return false;
      }
      return true;
    }
    if (a is List && b is List) {
      if (a.length != b.length) return false;
      for (var i = 0; i < a.length; i++) {
        if (!_deepEq(a[i], b[i])) return false;
      }
      return true;
    }
    return a == b;
  }
}

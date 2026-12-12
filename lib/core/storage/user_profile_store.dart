import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';

/// YENİ-10 dilim 1: kullanıcı profili (boy/kilo/kan grubu/kronik hastalık)
/// artık düz `app_meta` kutusunda değil, kendi ŞİFRELİ kutusunda yaşar.
///
/// Kutu `EncryptedBoxOpener` defteriyle açılır; "şifreli dene, olmazsa düzden
/// göç" deseni KULLANILMAZ (Hive CE yanlış anahtarla açılan kutuyu sessizce
/// siler). Okuma eşzamanlıdır (profil ekranı ve sağlık sağlayıcısı eşzamanlı
/// okur): kutu açılışta [migrateFrom] ile açılır; açık değilse okuma null verir.
///
/// LIFE-245: profil HESABA bağlıdır. Anahtar `<scope>::profile`
/// ([scopedKey]); kapsamsız `profile` anahtarı yalnız güncelleme öncesinin
/// (ve `app_meta` göçünün) kalıntısıdır, okunmaz, ilk giren hesaba
/// `HiveService.adoptLegacyProfileAndStreakForCurrentScope` ile taşınır.
/// Hesap silme yalnız o hesabın anahtarını siler; yerel sıfırlama kutuyu
/// defter + disk taramasıyla topluca siler.
class UserProfileStore {
  UserProfileStore._();

  static const String boxName = 'user_profile';

  /// Kapsamsız (güncelleme öncesi) anahtar.
  static const String legacyKey = 'profile';

  static String scopedKey(String scope) => '$scope::$legacyKey';

  static Future<Box<dynamic>> open() =>
      EncryptedBoxOpener.open<dynamic>(boxName);

  static Future<Box<dynamic>> _open() => open();

  /// Eşzamanlı okuma ([scope] yoksa geçerli kapsam). Kutuda o kapsamın
  /// profili varsa HER ZAMAN o döner. Kutu açık değilse ya da kapsamın profili
  /// yoksa ve [legacy] eski kopyayı veriyorsa (göç başarısız/ertelendi) eski
  /// kopya SALT OKUMA döner: yazma, silme, göç yok.
  static Map<String, dynamic>? read({
    Map<String, dynamic>? Function()? legacy,
    String? scope,
  }) {
    if (Hive.isBoxOpen(boxName)) {
      final raw = Hive.box<dynamic>(boxName)
          .get(scopedKey(scope ?? ScopeService.currentScope()));
      if (raw is Map) return Map<String, dynamic>.from(raw);
    }
    return legacy?.call();
  }

  static Future<void> write(
    Map<String, dynamic> profile, {
    String? scope,
  }) async {
    final box = await _open();
    await box.put(scopedKey(scope ?? ScopeService.currentScope()), profile);
    await box.flush();
  }

  /// Yalnız [scope]'un profilini siler (hesap silme). Silinen sayısını döner.
  static Future<int> deleteScope(String scope) async {
    if (!Hive.isBoxOpen(boxName)) return 0;
    final box = Hive.box<dynamic>(boxName);
    final key = scopedKey(scope);
    if (!box.containsKey(key)) return 0;
    await box.delete(key);
    await box.compact();
    return 1;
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
    // Hedef KAPSAMSIZ `profile` anahtarıdır; sahibi (ilk giren hesap)
    // `adoptLegacyProfileAndStreakForCurrentScope` ile belirlenir.
    if (box.get(legacyKey) is! Map) {
      await box.put(legacyKey, legacy);
      await box.flush();
      final raw = box.get(legacyKey);
      final back = readBack != null
          ? readBack()
          : (raw is Map ? Map<String, dynamic>.from(raw) : null);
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

  static bool _deepEq(Object? a, Object? b) => ScopeKeyMove.deepEq(a, b);
}

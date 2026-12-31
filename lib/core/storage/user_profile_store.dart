import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/privacy/health_value_consent.dart';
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
///
/// Bilinen sınır: taşıma sırasında hedefte FARKLI bir kayıt varsa (hesabın
/// kendi verisi kazanır) kapsamsız/eski kopya silinmeden kalır; okunmaz ve
/// dışa aktarıma girmez, yalnız yerel sıfırlamayla gider.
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
      final raw = Hive.box<dynamic>(
        boxName,
      ).get(scopedKey(scope ?? ScopeService.currentScope()));
      if (raw is Map) return Map<String, dynamic>.from(raw);
    }
    return legacy?.call();
  }

  /// Kapsam, kutu açılışı BEKLENMEDEN yakalanır: açılış sürerken hesap
  /// değişirse profil başlatan hesabın anahtarına yazılır, yeni hesabınkine
  /// değil.
  ///
  /// L2-173: a new or changed health field needs the consent, asked here.
  /// After a no the other fields are saved and the health fields stay as they
  /// were; false then. [legacy]: the earlier profile when the box has none.
  static Future<bool> write(
    Map<String, dynamic> profile, {
    String? scope,
    Map<String, dynamic>? legacy,
  }) async {
    final owner = scope ?? ScopeService.currentScope();
    final key = scopedKey(owner);
    final box = await _open();
    Map before() => switch (box.get(key)) {
      final Map m => m,
      _ => legacy ?? const {},
    };
    final allowed =
        !HealthValueConsent.blocks(owner) ||
        !_givesHealth(before(), profile) ||
        await HealthValueConsent.given(owner);
    final had = allowed ? const {} : before();
    await box.put(key, {
      ...profile,
      if (!allowed)
        for (final f in healthFields)
          if (had.containsKey(f) || profile.containsKey(f)) f: had[f],
    });
    await box.flush();
    return allowed;
  }

  /// The health values of a profile.
  static const healthFields = [
    'heightCm',
    'weightKg',
    'bloodType',
    'chronicDiseases',
    'allergies',
  ];

  /// A health field of [after] says something [before] does not say; one that
  /// was emptied or only lost a part does not.
  static bool _givesHealth(Map before, Map after) => healthFields.any(
    (f) => switch (after[f]) {
      null || '' => false,
      final List l => HealthValueConsent.addsTo(before[f], l),
      final v => v != before[f],
    },
  );

  /// Yalnız [scope]'un profilini siler (hesap silme). Silinen sayısını döner.
  /// Kutu kapalıysa ama diskte varsa şifreli açıcıyla açılır; açılamazsa hata
  /// fırlar (hesap silme "eksik" raporlar, veri silinmiş sayılmaz).
  static Future<int> deleteScope(String scope) async {
    if (!Hive.isBoxOpen(boxName) && !await Hive.boxExists(boxName)) return 0;
    final box = await _open();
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
    String? Function()? adoptedBy,
  }) async {
    final box = await _open();
    final legacyRaw = readLegacy();
    if (legacyRaw == null) return;
    final legacy = Map<String, dynamic>.from(legacyRaw);
    // Hedef: sahiplenme işareti konmuşsa sahibinin `<kapsam>::profile`ı
    // (farklı kayıt varsa ÜZERİNE YAZILMAZ, eski kopya app_meta'da kalır);
    // yoksa KAPSAMSIZ `profile` (sahibi ilk girişte belirlenir).
    final owner = adoptedBy?.call();
    final target = owner == null ? legacyKey : scopedKey(owner);
    final existing = box.get(target);
    if (owner != null && existing is Map && !_deepEq(existing, legacy)) return;
    if (existing is! Map) {
      await box.put(target, legacy);
      await box.flush();
      final raw = box.get(target);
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

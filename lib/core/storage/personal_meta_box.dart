import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/hive_service.dart';

/// YENİ-10 dilim 6: `app_meta.meta` haritasındaki KİŞİSEL içerik anahtarları
/// (hatırlatıcılar, PERMA/SWLS/OKR/alışkanlık kayıtları) düz `app_meta`
/// yerine kendi ŞİFRELİ kutusunda yaşar.
///
/// Kutu `EncryptedBoxOpener` defteriyle açılır (dilim 1, 4, 5 deseni);
/// "şifreli dene, olmazsa düzden göç" YOK (Hive CE yanlış/eksik anahtarla
/// açılan kutuyu sessizce siler). Anahtar = eski üst düzey meta anahtarı,
/// değer = eski değer (biçim değişmez). Bu anahtarlar hesap kapsamlı DEĞİLDİR
/// (eskiden de üst düzey anahtardı): hesap silme kutuyu defter + disk
/// taramasıyla siler, hesap-kapsamlı temizlik (`clearScopeData`) bunlara
/// eskiden de dokunmuyordu ve dokunmaz.
///
/// Düz kalanlar (`app_meta`): şema/göç sürümü, cihaz kimliği, tema/dil, rıza
/// bayrakları (açılışta anahtarsız eşzamanlı okunur, LIFE-224), eşitleme
/// durumu/imleci ve kodlu `syncLogs`.
///
/// Anahtar yokken YAZILMAZ ve SİLİNMEZ: yazma fırlatır, okuma eski düz kopyayı
/// SALT OKUMA verir, göç hiçbir şey yapmaz (veri yerinde kalır, kaybolmaz).
class PersonalMetaBox {
  PersonalMetaBox._();

  static const String boxName = 'app_meta_personal';

  /// Taşınan anahtarlar (eski `app_meta.meta` üst düzey anahtarları).
  static const Set<String> keys = {
    'reminders',
    'permaScores',
    'swlsAssessments',
    'okrCycles',
    'okrObjectives',
    'okrKeyResults',
    'okrHealthChecks',
    'okrMetricLinks',
    'habitLogs',
    'habitStacks',
    // YENİ-10g: sağlayıcı kimlik bilgisi defteri (hangi sağlayıcı reddedildi,
    // kimlik bilgisinin bağlı olduğu hesap bağı).
    'providerCredentialDenied',
    'providerCredentialAccountBinding',
    // YENİ-10h: kalan kullanıcı sınıfı anahtarlar (sağlık tercihi/eşitleme
    // zamanı, inceleme istemi kullanım geçmişi, rıza ve geliştirici kancası).
    'hydrationGoalMl',
    'hydrationReminderMin',
    'lastHealthSyncTime',
    'reviewActiveDays',
    'reviewLastPromptAt',
    'reviewPromptCount',
    'gemmaDownloadConsentV1',
    'debugPremiumOverride',
  };

  static Future<Box<dynamic>> _open() =>
      EncryptedBoxOpener.open<dynamic>(boxName);

  /// Eşzamanlı okuma: kişisel anahtarların anlık görüntüsü. Anahtar yeni
  /// kutuda varsa HER ZAMAN o; yoksa (kutu açık değil / göç ertelendi) eski
  /// düz kopya SALT OKUMA.
  static Map<String, dynamic> read() {
    final legacy = HiveService.readAppMeta() ?? const <String, dynamic>{};
    final box = Hive.isBoxOpen(boxName) ? Hive.box<dynamic>(boxName) : null;
    return {
      for (final k in keys)
        if (box != null && box.containsKey(k))
          k: box.get(k)
        else if (legacy[k] != null)
          k: legacy[k],
    };
  }

  /// [data] içindeki kişisel anahtarları yeni kutuya yazar (başka anahtar
  /// yok sayılır; `app_meta`ya HİÇBİR ŞEY yazılmaz). Değeri kutudakiyle aynı
  /// olan anahtar yeniden yazılmaz. Anahtar yoksa ya da kutu şifreli kayıtlı
  /// değilse fırlatır (hiçbir şey yazılmaz).
  static Future<void> write(Map<String, dynamic> data) async {
    final entries = {
      for (final e in data.entries)
        if (keys.contains(e.key) && e.value != null) e.key: e.value,
    };
    if (entries.isEmpty) return;
    if (!HiveService.hasDataKey) {
      throw StateError('Personal meta needs the data key; nothing written.');
    }
    // Diskte ama kayıtsız kutu açıcıya verilmez (anahtarsız düz açış siler).
    if (!await EncryptedBoxOpener.isCommitted(boxName) &&
        await Hive.boxExists(boxName)) {
      throw StateError('Personal meta box is unregistered; nothing written.');
    }
    final box = await _open();
    if (!await EncryptedBoxOpener.isCommitted(boxName)) {
      throw StateError('Personal meta box is not encrypted; nothing written.');
    }
    var wrote = false;
    for (final e in entries.entries) {
      if (box.containsKey(e.key) && _deepEq(box.get(e.key), e.value)) continue;
      await box.put(e.key, e.value);
      wrote = true;
    }
    if (wrote) await box.flush();
  }

  /// [key]'i yeni kutudan siler; göç ertelenmişse eski düz kopya geri
  /// dirilmesin diye `app_meta`daki kalıntısı da gider. Anahtar yoksa ya da
  /// kutu şifreli kayıtlı değilse fırlatır (hiçbir şey silinmez).
  static Future<void> remove(String key) async {
    if (!keys.contains(key)) return;
    if (!HiveService.hasDataKey) {
      throw StateError('Personal meta needs the data key; nothing removed.');
    }
    if (!await EncryptedBoxOpener.isCommitted(boxName) &&
        await Hive.boxExists(boxName)) {
      throw StateError('Personal meta box is unregistered; nothing removed.');
    }
    final box = await _open();
    if (!await EncryptedBoxOpener.isCommitted(boxName)) {
      throw StateError('Personal meta box is not encrypted; nothing removed.');
    }
    if (box.containsKey(key)) {
      await box.delete(key);
      await box.flush();
    }
    final legacy = HiveService.readAppMeta();
    if (legacy != null && legacy.containsKey(key)) {
      final next = Map<String, dynamic>.of(legacy)..remove(key);
      await HiveService.writeAppMeta(next);
    }
  }

  /// Doğrula-sonra-sil göçü (idempotent, anahtar bazında): eski düz değeri
  /// olan her anahtar için şifreli kutuya yaz → geri oku → eşitse VE kutu
  /// defterde şifreli kayıtlıysa eski anahtarı `app_meta`dan sil. Kutuda
  /// anahtar zaten varsa kopyalanmaz ve kutudaki okumada kazanır (yazmalar
  /// yalnız oraya gider); eski düz değer yine de YALNIZ kutudakiyle birebir
  /// eşitse silinir. Eşit olmayan (bayat/farklı) ya da doğrulanamayan
  /// anahtarın eski kopyası KALIR: veri kaybı olmasın diye silinmez, her
  /// açılışta yeniden denenir ve iz bırakılır. Silmeden sonra `app_meta` sıkıştırılır (düz baytlar dosyadan
  /// da gitsin). Taşınacak kopya yoksa ve kutu defterde kayıtlı değilse hiçbir
  /// şey yapılmaz. [readBack] yalnız testte doğrulama başarısızlığını
  /// benzetmek içindir.
  static Future<void> migrateLegacy({
    required Map<String, dynamic>? Function() readMeta,
    required Future<void> Function(Map<String, dynamic> meta) writeMeta,
    required Future<void> Function() compactMeta,
    @visibleForTesting Object? Function(String key)? readBack,
  }) async {
    final meta = readMeta() ?? const <String, dynamic>{};
    final legacy = <String, Object?>{
      for (final k in keys)
        if (meta[k] != null) k: meta[k],
    };
    final registered = await EncryptedBoxOpener.isCommitted(boxName);
    if (!registered && legacy.isEmpty) return;
    final box = await _open();
    if (!await EncryptedBoxOpener.isCommitted(boxName)) return;
    final verified = <String>[];
    for (final e in legacy.entries) {
      if (!box.containsKey(e.key)) {
        await box.put(e.key, e.value);
        await box.flush();
      }
      final back = readBack != null ? readBack(e.key) : box.get(e.key);
      if (!_deepEq(back, e.value)) {
        debugPrint(
          'PersonalMetaBox: ${e.key} eşit doğrulanamadı; eski kopya kaldı.',
        );
        continue;
      }
      verified.add(e.key);
    }
    if (verified.isEmpty) return;
    await writeMeta({
      for (final e in meta.entries)
        if (!verified.contains(e.key)) e.key: e.value,
    });
    await compactMeta();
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

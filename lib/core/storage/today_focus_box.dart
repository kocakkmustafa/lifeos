import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';

/// YENİ-10 dilim 5: "Bugün odak alanları" tercihi düz `app_meta`
/// (`scopes[<sahip>].todayFocusAreas`) yerine kendi ŞİFRELİ kutusunda yaşar.
///
/// Karar: yeni kutu (`today_focus`), mevcut şifreli kutulara eklenmedi:
/// `secure_settings` cihaz geneli ayar kutusudur ve hesap silmede anahtar
/// anahtar ayıklanır; `resync_backups` başka bir kavramdır. Ayrı kutu
/// `EncryptedBoxOpener` defteriyle açılır (dilim 1 ve 4 deseni), anahtar =
/// sahip kapsamı, değer = kimlik listesi (eski dilimle aynı biçim).
///
/// "Şifreli dene, olmazsa düzden göç" YOK (Hive CE yanlış/eksik anahtarla
/// açılan kutuyu sessizce siler). Anahtar yokken YAZILMAZ ve SİLİNMEZ: yazma
/// fırlatır, okuma boş küme/eski kopya verir, göç hiçbir şey yapmaz.
class TodayFocusBox {
  TodayFocusBox._();

  static const String boxName = 'today_focus';

  /// Eski (1.6.x) yer: `app_meta.scopes[<kapsam>][legacyMetaKey]`.
  static const String legacyMetaKey = 'todayFocusAreas';

  static Future<Box<dynamic>> _open() =>
      EncryptedBoxOpener.open<dynamic>(boxName);

  /// Eşzamanlı okuma: yeni kutuda geçerli kapsamın kaydı varsa o; yoksa
  /// (göç ertelendi/başarısız) eski meta kopyası SALT OKUMA.
  static Object? read() {
    if (Hive.isBoxOpen(boxName)) {
      final raw = Hive.box<dynamic>(boxName).get(ScopeService.currentScope());
      if (raw is List) return raw;
    }
    return HiveService.readScopedMeta()[legacyMetaKey];
  }

  /// [ids] boşsa kayıt kaldırılır. Anahtar yoksa ya da kutu şifreli kayıtlı
  /// değilse fırlatır (hiçbir şey yazılmaz/silinmez).
  static Future<void> write(List<String> ids) async {
    if (!HiveService.hasDataKey) {
      throw StateError('Today focus needs the data key; nothing written.');
    }
    // Diskte ama kayıtsız kutu açıcıya verilmez (anahtarsız düz açış siler).
    if (!await EncryptedBoxOpener.isCommitted(boxName) &&
        await Hive.boxExists(boxName)) {
      throw StateError('Today focus box is unregistered; nothing written.');
    }
    final box = await _open();
    if (!await EncryptedBoxOpener.isCommitted(boxName)) {
      throw StateError('Today focus box is not encrypted; nothing written.');
    }
    final scope = ScopeService.currentScope();
    final owner = RecordErasureHook.ownerRefOfScope(scope);
    if (ids.isEmpty) {
      await RecordErasureHook.left('hive/$boxName', scope, owner);
      await box.delete(scope);
    } else {
      await box.put(scope, ids);
      await RecordErasureHook.back('hive/$boxName', scope, owner);
    }
    await box.flush();
    // Eski kopya (göç ertelenmişse) geri dirilmesin.
    final meta = HiveService.readScopedMeta();
    if (meta.containsKey(legacyMetaKey)) {
      meta.remove(legacyMetaKey);
      await HiveService.writeScopedMeta(meta);
    }
  }

  /// Hesap silme: [scope]'un kaydını siler (silinen kayıt sayısı döner).
  /// Kutu kapalıyken diskte duruyorsa temizlik kanıtlanamaz → fırlatır.
  static Future<int> clearScope(String scope) async {
    if (!Hive.isBoxOpen(boxName)) {
      if (await Hive.boxExists(boxName)) throw const HiveWipeIncomplete(1);
      return 0;
    }
    final box = Hive.box<dynamic>(boxName);
    if (!box.containsKey(scope)) return 0;
    await box.delete(scope);
    await box.compact();
    if (box.containsKey(scope)) throw const HiveWipeIncomplete(1);
    return 1;
  }

  /// Doğrula-sonra-sil göçü (idempotent): eski kopyası olan her kapsam için
  /// şifreli kutuya yaz → geri oku → eşitse VE kutu defterde şifreli
  /// kayıtlıysa eski kopyayı sil. Kutuda kapsam kaydı varsa o kazanır.
  /// Kutu yalnız defterde kayıtlıysa ya da taşınacak kopya varsa açılır.
  /// [readBack] yalnız testte doğrulama başarısızlığını benzetmek içindir.
  static Future<void> migrateLegacy({
    required Map<String, dynamic>? Function() readMeta,
    required Future<void> Function(Map<String, dynamic> meta) writeMeta,
    required Future<void> Function() compactMeta,
    @visibleForTesting Object? Function(String scope)? readBack,
  }) async {
    final meta = readMeta() ?? const <String, dynamic>{};
    final rawScopes = meta['scopes'] is Map ? meta['scopes'] as Map : const {};
    final legacy = <String, Object?>{
      for (final e in rawScopes.entries)
        if (e.value is Map && (e.value as Map).containsKey(legacyMetaKey))
          e.key.toString(): (e.value as Map)[legacyMetaKey],
    };
    final registered = await EncryptedBoxOpener.isCommitted(boxName);
    if (!registered && legacy.isEmpty) return;
    final box = await _open();
    if (!await EncryptedBoxOpener.isCommitted(boxName)) return;
    for (final e in legacy.entries) {
      // Liste olmayan değer bilgi taşımaz (okuma zaten boş küme verir).
      if (e.value is! List || box.get(e.key) is List) continue;
      final value = List<Object?>.of(e.value as List);
      await box.put(e.key, value);
      await box.flush();
      final back = readBack != null ? readBack(e.key) : box.get(e.key);
      if (back is! List || !listEquals(back, value)) {
        debugPrint('TodayFocusBox: doğrulama başarısız; eski kopya kaldı.');
        return;
      }
    }
    if (legacy.isEmpty) return;
    final scopes = Map<String, dynamic>.from(rawScopes);
    for (final scope in legacy.keys) {
      scopes[scope] = Map<String, dynamic>.from(scopes[scope] as Map)
        ..remove(legacyMetaKey);
    }
    await writeMeta({...meta, 'scopes': scopes});
    await compactMeta(); // düz baytlar dosyadan da gitsin
  }
}

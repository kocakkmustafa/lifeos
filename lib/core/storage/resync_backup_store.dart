import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';

/// YENİ-10 dilim 4: "yeniden eşitle" yedeği (silinmeden önce alınan ham
/// tracker/kayıt kopyaları = kişisel veri) düz `app_meta` kutusunda değil,
/// kendi ŞİFRELİ kutusunda yaşar.
///
/// Kutu `EncryptedBoxOpener` defteriyle açılır; "şifreli dene, olmazsa düzden
/// göç" YOK (Hive CE yanlış/eksik anahtarla açılan kutuyu sessizce siler).
/// Anahtar yokken YAZILMAZ ve SİLİNMEZ: yazma fırlatır (çağıran silmeye
/// geçmez), okuma eski kopyaya düşer, göç hiçbir şey yapmaz.
///
/// Anahtar = hesap kapsamı; değer = çalıştırma kimliği → yedek haritası
/// (eski `app_meta.scopes[<kapsam>].syncResyncBackup` ile aynı biçim).
class ResyncBackupStore {
  ResyncBackupStore._();

  static const String boxName = 'resync_backups';

  /// Eski (1.6.x) yer: `app_meta.scopes[<kapsam>][legacyMetaKey]`.
  static const String legacyMetaKey = 'syncResyncBackup';

  static Future<Box<dynamic>> _open() =>
      EncryptedBoxOpener.open<dynamic>(boxName);

  /// Eşzamanlı okuma (Ayarlar satırı). Yeni kutuda geçerli kapsamın kaydı
  /// varsa HER ZAMAN o döner; yoksa (göç ertelendi/başarısız) eski kopya SALT
  /// OKUMA döner.
  static Object? read() {
    final scope = ScopeService.currentScope();
    if (Hive.isBoxOpen(boxName)) {
      final raw = Hive.box<dynamic>(boxName).get(scope);
      if (raw is Map) return raw;
    }
    return HiveService.readScopedMeta()[legacyMetaKey];
  }

  /// The id of a new run: the clock, but always after the runs that are kept.
  /// The oldest ids are dropped, and a clock that was ahead must not make the
  /// newest backup the oldest one (L2-132).
  static String nextRunId() {
    var id = DateTime.now().millisecondsSinceEpoch;
    if (read() case final Map<dynamic, dynamic> runs) {
      for (final key in runs.keys) {
        final kept = int.tryParse('$key');
        if (kept != null && kept >= id) id = kept + 1;
      }
    }
    return '$id'.padLeft(16, '0');
  }

  /// [update] ile geçerli kapsamın bütün yedeğini değiştirir.
  static Future<void> write(Map<String, dynamic> runs) => update((_) => runs);

  /// Geçerli kapsamın yedek haritasını şifreli kutuda değiştirir ve diske
  /// basar. [change] yazım anındaki haritayı alır; okuma ile yazma arasında
  /// await yoktur, araya başka yazım girmez. Beklerken hesap değiştiyse
  /// [BackupOperationCancelled]: hiçbir hesaba yazılmaz. Anahtar yoksa
  /// fırlatır: yedek yazılamadıysa çağıran silmeye geçmemeli.
  static Future<void> update(
    Map<String, dynamic> Function(Map<String, dynamic> runs) change,
  ) async {
    final scope = ScopeService.currentScope();
    if (!HiveService.hasDataKey) {
      throw StateError('Resync backup needs the data key; nothing written.');
    }
    // Diskte ama kayıtsız kutu açıcıya verilmez (anahtarsız düz açış siler).
    if (!await EncryptedBoxOpener.isCommitted(boxName) &&
        await Hive.boxExists(boxName)) {
      throw StateError('Resync backup box is unregistered; nothing written.');
    }
    final box = await _open();
    // Defterde şifreli kayıtlı değilse (açıcı anahtarı alamadı) yazılmaz.
    if (!await EncryptedBoxOpener.isCommitted(boxName)) {
      throw StateError('Resync backup box is not encrypted; nothing written.');
    }
    if (ScopeService.currentScope() != scope) {
      throw const BackupOperationCancelled();
    }
    final current = read();
    final next = change({
      if (current is Map)
        for (final e in current.entries) e.key.toString(): e.value,
    });
    await box.put(scope, next);
    await box.flush();
  }

  /// Removes the copies of [scope]; the ones of others stay. Throws when a
  /// file is on the disk that cannot be opened, as `TodayFocusBox.clearScope`.
  static Future<int> clearScope(String scope) async {
    if (!Hive.isBoxOpen(boxName)) {
      if (!await Hive.boxExists(boxName)) return 0;
      if (!await EncryptedBoxOpener.isCommitted(boxName)) {
        throw const HiveWipeIncomplete(1);
      }
    }
    final box = await _open();
    if (!box.containsKey(scope)) return 0;
    await box.delete(scope);
    await box.compact();
    if (box.containsKey(scope)) throw const HiveWipeIncomplete(1);
    return 1;
  }

  /// Doğrula-sonra-sil göçü (idempotent): eski kopyası olan her kapsam için
  /// şifreli kutuya yaz → geri oku → eşitse VE kutu defterde şifreli
  /// kayıtlıysa eski kopyayı sil. Şifreli kutuda kapsam kaydı zaten varsa o
  /// kazanır. Eşit değilse eski kopyaya dokunulmaz (sonraki açılışta yeniden).
  /// [readBack] yalnız testte doğrulama başarısızlığını benzetmek içindir.
  static Future<void> migrateLegacy({
    required Map<String, dynamic>? Function() readMeta,
    required Future<void> Function(Map<String, dynamic> meta) writeMeta,
    required Future<void> Function() compactMeta,
    @visibleForTesting Object? Function(String scope)? readBack,
  }) async {
    final meta = readMeta() ?? const <String, dynamic>{};
    final rawScopes = meta['scopes'] is Map ? meta['scopes'] as Map : const {};
    final legacy = <String, Map<String, dynamic>>{
      for (final e in rawScopes.entries)
        if (e.value is Map && (e.value as Map)[legacyMetaKey] is Map)
          e.key.toString(): Map<String, dynamic>.from(
            (e.value as Map)[legacyMetaKey] as Map,
          ),
    };
    // Kutu yalnız (a) defterde şifreli kayıtlıysa (önceki açılışta yazılmış
    // yedek; eşzamanlı [read] için HER açılışta açılır) ya da (b) taşınacak
    // eski kopya varsa açılır. Diskte ama kayıtsız ve eski kopya yoksa AÇILMAZ:
    // açıcı anahtarı geçici alamazsa kutuyu düz açar, Hive de şifreli dosyayı
    // sessizce siler.
    final registered = await EncryptedBoxOpener.isCommitted(boxName);
    if (!registered && legacy.isEmpty) return;
    final box = await _open();
    // Açıcı anahtarı alamadıysa kutuyu düz açmıştır: hiçbir şey yazılmaz.
    if (!await EncryptedBoxOpener.isCommitted(boxName)) return;
    for (final e in legacy.entries) {
      if (box.get(e.key) is Map) continue;
      await box.put(e.key, e.value);
      await box.flush();
      final back = readBack != null ? readBack(e.key) : box.get(e.key);
      if (back is! Map || !_deepEq(back, e.value)) {
        debugPrint('ResyncBackupStore: doğrulama başarısız; eski kopya kaldı.');
        return;
      }
    }
    final names = await EncryptedBoxOpener.registeredBoxNames();
    if (!names.contains(boxName)) return;
    final scopes = Map<String, dynamic>.from(rawScopes);
    for (final scope in legacy.keys) {
      final slice = Map<String, dynamic>.from(scopes[scope] as Map)
        ..remove(legacyMetaKey);
      scopes[scope] = slice;
    }
    await writeMeta({...meta, 'scopes': scopes});
    await compactMeta(); // düz baytlar dosyadan da gitsin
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

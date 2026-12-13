import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/core/storage/today_focus_box.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';

/// YENİ-10 dilim 5: 1.6.x'in düz `app_meta`ya yazdığı ham eşitleme hata
/// metinleri (`scopes.*.syncLogs[].message`, `scopes.*.lastSyncError`) kodlara
/// indirgenir. Düz kutu olduğu için anahtar gerekmez; idempotenttir (ikinci
/// koşu değişiklik yapmaz ve yazmaz). Kayıt sayısı, sırası, `at`/`status`
/// alanları korunur.
class SyncMetaSanitizer {
  SyncMetaSanitizer._();

  /// [meta] için temizlenmiş kopya; değişiklik yoksa `null`. Saf işlev.
  static Map<String, dynamic>? sanitize(Map<String, dynamic>? meta) {
    final rawScopes = meta?['scopes'];
    if (meta == null || rawScopes is! Map) return null;
    var changed = false;
    final scopes = <String, dynamic>{};
    for (final e in rawScopes.entries) {
      final key = e.key.toString();
      final slice = e.value;
      if (slice is! Map) {
        scopes[key] = slice;
        continue;
      }
      final next = Map<String, dynamic>.from(slice);
      final logs = next['syncLogs'];
      if (logs is List) {
        next['syncLogs'] = [
          for (final item in logs)
            if (item is Map && item.containsKey('message'))
              () {
                changed = true;
                return _withCode(Map<String, dynamic>.from(item));
              }()
            else
              item,
        ];
      }
      if (next.containsKey('lastSyncError')) {
        final v = next['lastSyncError'];
        if (v != null && !(v is String && kSyncErrorCodes.contains(v))) {
          next['lastSyncError'] = kSyncErrUnknown;
          changed = true;
        }
      }
      scopes[key] = next;
    }
    return changed ? {...meta, 'scopes': scopes} : null;
  }

  static Map<String, dynamic> _withCode(Map<String, dynamic> log) {
    final message = log.remove('message');
    log['code'] ??= message is String && kSyncErrorCodes.contains(message)
        ? message
        : kSyncErrLegacy;
    return log;
  }

  /// Açılış göçü: hata metni temizliği (anahtarsız da) + odak alanlarının
  /// şifreli kutuya taşınması (yalnız anahtar varken).
  static Future<void> migrateAll({
    required Map<String, dynamic>? Function() readMeta,
    required Future<void> Function(Map<String, dynamic> meta) writeMeta,
    required Future<void> Function() compactMeta,
    required bool hasKey,
  }) async {
    await migrate(
      readMeta: readMeta,
      writeMeta: writeMeta,
      compactMeta: compactMeta,
    );
    if (!hasKey) return;
    await TodayFocusBox.migrateLegacy(
      readMeta: readMeta,
      writeMeta: writeMeta,
      compactMeta: compactMeta,
    );
    // YENİ-10f: kişisel anahtarlar (hatırlatıcı, PERMA/SWLS/OKR, alışkanlık).
    await PersonalMetaBox.migrateLegacy(
      readMeta: readMeta,
      writeMeta: writeMeta,
      compactMeta: compactMeta,
    );
  }

  /// Düz meta temizlenir ve baytlar dosyadan da gider.
  static Future<void> migrate({
    required Map<String, dynamic>? Function() readMeta,
    required Future<void> Function(Map<String, dynamic> meta) writeMeta,
    required Future<void> Function() compactMeta,
  }) async {
    final next = sanitize(readMeta());
    if (next == null) return;
    await writeMeta(next);
    await compactMeta();
  }
}

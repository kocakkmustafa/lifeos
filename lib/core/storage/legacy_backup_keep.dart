/// `app_meta` → `scopes.<kapsam>` anahtarı ([LegacyBackupKeep]). Üst düzey sabit:
/// `app_meta_keys_guard_test.dart` yazılan anahtarı koddan okur.
const String kLegacyBackupKeepMetaKey = 'legacyBackupKeep';

/// L2-026: "Şimdilik kalsın" kararı. Kararı verenin kendi alanında
/// (`app_meta` → `scopes` → alan) durur, başka hesap adına konuşmaz ve
/// [period] dolunca biter. Bu telefondan herhangi bir hesap silinince
/// herkesin kararı düşer ([forgetIn]): kalan dosyalar artık silinen kişinin
/// olabilir, kalan kişiye yeniden sorulur.
abstract final class LegacyBackupKeep {
  static const String metaKey = kLegacyBackupKeepMetaKey;
  static const Duration period = Duration(days: 30);

  static bool isActive(Map<dynamic, dynamic> scopeMeta, DateTime now) {
    final at = scopeMeta[metaKey];
    if (at is! int) return false;
    final age = now.millisecondsSinceEpoch - at;
    // Saat geri alınmışsa karar geçersiz: sormak susmaktan güvenlidir.
    return age >= 0 && age < period.inMilliseconds;
  }

  /// [meta] (`app_meta`), hiçbir alanda karar olmadan. Karar yoksa [meta]nın
  /// kendisi döner: yazacak bir şey yoktur.
  static Map<String, dynamic> forgetIn(Map<String, dynamic> meta) {
    final scopes = meta['scopes'];
    bool holds(Object? slice) => slice is Map && slice.containsKey(metaKey);
    if (scopes is! Map || !scopes.values.any(holds)) return meta;
    return {
      ...meta,
      'scopes': {
        for (final MapEntry(:key, :value) in scopes.entries)
          key: holds(value) ? ({...value as Map}..remove(metaKey)) : value,
      },
    };
  }
}

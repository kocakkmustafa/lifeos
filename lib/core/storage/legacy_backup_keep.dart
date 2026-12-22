/// L2-026: "Şimdilik kalsın" kararı. Kararı verenin kendi alanında
/// (`app_meta` → `scopes` → alan) durur, başka hesap adına konuşmaz ve
/// [period] dolunca biter. Bu telefondan herhangi bir hesap silinince
/// herkesin kararı düşer ([forgetIn]): kalan dosyalar artık silinen kişinin
/// olabilir, kalan kişiye yeniden sorulur.
abstract final class LegacyBackupKeep {
  static const String metaKey = 'legacyBackupKeep';
  static const Duration period = Duration(days: 30);

  static Map<String, dynamic> record(DateTime now) => {
    metaKey: now.millisecondsSinceEpoch,
  };

  static bool isActive(Map<dynamic, dynamic> scopeMeta, DateTime now) {
    final at = scopeMeta[metaKey];
    if (at is! int) return false;
    final age = now.millisecondsSinceEpoch - at;
    // Saat geri alınmışsa karar geçersiz: sormak susmaktan güvenlidir.
    return age >= 0 && age < period.inMilliseconds;
  }

  /// [scopes] kopyası, hiçbir alanda karar olmadan.
  static Map<String, dynamic> forgetIn(Map<dynamic, dynamic> scopes) => {
    for (final MapEntry(:key, :value) in scopes.entries)
      key as String: value is Map
          ? (Map<String, dynamic>.from(value)..remove(metaKey))
          : value,
  };
}

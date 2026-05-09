/// SQLCipher PRAGMA key için güvenli single-quote escape.
///
/// SQLCipher'ın `PRAGMA key` direktifi gerçek parametre binding kabul etmediği
/// için (kütüphane limitasyonu), inline string kullanmak zorundayız. Bu
/// fonksiyon key'i iki katmanda korur:
///
/// 1. Paranoid charset validation — key'in yalnızca base64url karakterleri
///    (A-Z, a-z, 0-9, `_`, `-`, `=`) içerdiğini doğrular. Başka karakter
///    görülürse `ArgumentError` fırlatılır. Bu, `EncryptionKeyManager`'ın
///    ürettiği key'lerle uyumludur ve injection vektörünü sıfırlar.
/// 2. SQL single-quote escape — olası `'` karakterleri SQL standardına göre
///    ikiye katlanır (`''`). Charset validation bunu teoride gereksiz kılar
///    ama defence-in-depth için eklenmiştir.
///
/// Kullanım:
/// ```dart
/// db.execute("PRAGMA key = '${escapeSqlCipherKey(key)}'");
/// ```
String escapeSqlCipherKey(String key) {
  if (key.isEmpty) {
    throw ArgumentError('SQLCipher key cannot be empty');
  }
  // Paranoid validation: base64url charset + equals padding.
  final validPattern = RegExp(r'^[A-Za-z0-9_\-=]+$');
  if (!validPattern.hasMatch(key)) {
    throw ArgumentError(
      'SQLCipher key contains invalid characters. '
      'Expected base64url charset only.',
    );
  }
  // SQL single-quote escape (ikiye katlanır).
  return key.replaceAll("'", "''");
}

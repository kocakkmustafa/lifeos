/// Kullanıcıya açılan YASAL bağlantıların TEK doğruluk kaynağı.
///
/// Bu iki URL paywall ve kimlik ekranından açılır. Uygulama ile mağaza
/// bağlantıları aynı canlı Yula Lab yasal sayfalarına gitmelidir.
///
/// Önceki Vercel `/#privacy` bağlantısı ve ayrı `/privacy` yolu
/// yayındaki yasal sayfaların kaynağı değildir. Değişiklikte gerçek HTTP
/// yanıtını ve LifeOS içeriğini ayrıca denetle; çevrimdışı sözleşme testi
/// tek başına canlılığı kanıtlayamaz.
class LegalUrls {
  const LegalUrls._();

  static const String _base = 'https://yulalab.com';

  /// Ortak kullanım koşulları/EULA LifeOS'u açıkça kapsar.
  static const String terms = '$_base/terms';

  /// LifeOS'a özgü gizlilik politikası / KVKK aydınlatma.
  static const String privacy = '$_base/privacy/lifeos';
}

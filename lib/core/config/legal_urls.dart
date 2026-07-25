/// Kullanıcıya açılan YASAL bağlantıların TEK doğruluk kaynağı.
///
/// Neden ayrı dosya: bu iki URL App Store 3.1.2 / Play politikası gereği
/// ÇALIŞMAK ZORUNDA (ölü ya da 404 link = ret sebebi) ve iki ayrı yüzeyden
/// (paywall + auth) açılıyor. Kopyalanan sabitler ayrı ayrı bayatlıyordu.
///
/// TARİHSEL HATA (2026-07-24, canlı simülatör turunda yakalandı):
/// `.../privacy` sayfası yasal sitede HİÇ YOK — 404 dönüyordu. Gizlilik/KVKK
/// metni ana sayfadaki `#privacy` çapasında yaşıyor. Paywall'daki "KVKK
/// aydınlatma" linki bu yüzden ölüydü; Apple denetçisi paywall linklerini
/// rutin olarak tıklar (BF projesi tam bu maddeden reddedilmişti).
///
/// DEĞİŞTİRMEDEN ÖNCE: yeni URL'i gerçekten `curl -I` ile doğrula; site
/// yapısı değişirse (örn. gerçek `/privacy` sayfası eklenirse) burayı
/// güncelle — sözleşme testi `test/core/config/legal_urls_test.dart`
/// biçimi kilitliyor, canlılığı kilitleyemez.
class LegalUrls {
  const LegalUrls._();

  static const String _base = 'https://lifeos-legal.vercel.app';

  /// Kullanım Koşulları (EULA) — Vercel clean-URL ile `terms.html`'e çözülür.
  static const String terms = '$_base/terms';

  /// Gizlilik Politikası / KVKK aydınlatma — ana sayfadaki bölüm çapası.
  static const String privacy = '$_base/#privacy';
}

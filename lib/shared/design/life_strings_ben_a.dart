// LIFE-UI-07 (A) — Ben hub'ı ve Ayarlar alt ekranları metinleri (tuval Ben*).
//
// ARB'ye YAZILMAZ; TR varsayılan, EN yedek. Mevcut ekran metinleri (satır
// başlıkları, açıklamalar, diyaloglar) ARB'de kalır; burada yalnız yeni
// bölüm etiketleri ve erişilebilirlik adları vardır.
//
// DÜRÜSTLÜK: sohbet profil/kişi/hafıza/ayar yazamaz; bu ekranlarda sohbet
// bağlantısı ve "sohbette güncelle" vaadi yoktur.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsBenA on LifeStrings {
  String _ba(String t, String e) => tr ? t : e;

  String get aSettingsTitle => _ba('Ben', 'Me');
  // Ayarlar 5 grup (YENİ-20a): Hesap · Verilerim · Gizlilik ve rıza ·
  // Görünüm ve dil · Abonelik. Hiçbiri "AI" demez (ai_free_labels_test).
  String get aSectionAccount => _ba('Hesap', 'Account');
  String get aSectionMyData => _ba('Verilerim', 'My data');
  String get aSectionPrivacyConsent =>
      _ba('Gizlilik ve rıza', 'Privacy and consent');
  String get aSectionAppearanceLanguage =>
      _ba('Görünüm ve dil', 'Appearance and language');
  String get aSectionSubscription => _ba('Abonelik', 'Subscription');

  String get aForget => _ba('Unut', 'Forget');
  String get aAddFact => _ba('Ekle', 'Add');
  String get aSelected => _ba('Seçili', 'Selected');
}

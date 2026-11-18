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
  String get aSectionAppearance => _ba('Görünüm', 'Appearance');
  String get aSectionAccount => _ba('Hesap', 'Account');
  String get aSectionAi => _ba('Yapay zekâ', 'AI');
  // AI yokken "AI" demeyen nötr ad (ai_free_labels_test kuralı).
  String get aSectionCoaching => _ba('Koçluk ve hafıza', 'Coaching and memory');
  String get aSectionData => _ba('Veri', 'Data');
  String get aSectionPrivacy =>
      _ba('Gizlilik ve destek', 'Privacy and support');
  String get aSectionAccountActions =>
      _ba('Hesap işlemleri', 'Account actions');

  String get aForget => _ba('Unut', 'Forget');
  String get aAddFact => _ba('Ekle', 'Add');
  String get aSelected => _ba('Seçili', 'Selected');
}

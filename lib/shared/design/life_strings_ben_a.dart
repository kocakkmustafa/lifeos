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
  // Ayarlar 5 grup etiketleri (YENİ-20a) ARB'de: settingsGroup* anahtarları
  // (lib/l10n/app_*.arb). Hiçbiri "AI" demez (ai_free_labels_test).

  String get aForget => _ba('Unut', 'Forget');
  String get aAddFact => _ba('Ekle', 'Add');
  String get aSelected => _ba('Seçili', 'Selected');
}

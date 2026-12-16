// LIFE-UI-07 (A) — Ben hub'ı ve Ayarlar alt ekranları metinleri (tuval Ben*).
//
// Metinler ARB'dedir (`benStrings*`, LIFE-019 life_strings dilim 1); burada
// yalnız getter adları kalır. Mevcut ekran metinleri (satır başlıkları,
// açıklamalar, diyaloglar) kendi ARB anahtarlarındadır; burada yalnız yeni
// bölüm etiketleri ve erişilebilirlik adları vardır.
//
// DÜRÜSTLÜK: sohbet profil/kişi/hafıza/ayar yazamaz; bu ekranlarda sohbet
// bağlantısı ve "sohbette güncelle" vaadi yoktur.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsBenA on LifeStrings {
  String get aSettingsTitle => l10n.benStringsSettingsTitle;
  // Ayarlar 5 grup etiketleri (YENİ-20a) ARB'de: settingsGroup* anahtarları
  // (lib/l10n/app_*.arb). Hiçbiri "AI" demez (ai_free_labels_test).

  String get aForget => l10n.benStringsForget;
  String get aAddFact => l10n.benStringsAddFact;
  String get aSelected => l10n.benStringsSelected;
}

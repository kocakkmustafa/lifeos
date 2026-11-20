// LIFE-UI-07 (B) — Ben ve Ayarlar: Profil / Verilerin / Gizlilik / Yasal.
//
// ARB'ye YAZILMAZ; TR varsayılan, EN yedek. Yalnız erişilebilirlik
// etiketleri: ekran metinleri mevcut ARB'den gelir (beyan = kod).
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsBenB on LifeStrings {
  String _b(String t, String e) => tr ? t : e;

  String get bProfileSummaryLabel => _b('Profil özeti', 'Profile summary');
  String get bSaving => _b('Kaydediliyor', 'Saving');
}

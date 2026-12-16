// LIFE-UI-07 (B) — Ben ve Ayarlar: Profil / Verilerin / Gizlilik / Yasal.
//
// Metinler ARB'dedir (`benStrings*`, LIFE-019 life_strings dilim 1). Yalnız
// erişilebilirlik etiketleri: ekran metinleri mevcut ARB'den gelir
// (beyan = kod).
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsBenB on LifeStrings {
  String get bProfileSummaryLabel => l10n.benStringsProfileSummaryLabel;
  String get bSaving => l10n.benStringsSaving;
}

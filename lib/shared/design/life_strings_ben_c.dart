// LIFE-UI-07 / C — Paywall ve Premium kapısı görsel revizesi metinleri.
//
// Metinler ARB'dedir (`benStrings*`, LIFE-019 life_strings dilim 1). Yalnız
// erişilebilirlik etiketleri: fiyat, deneme ve abonelik metinleri
// mağazadan/ARB'den gelmeye devam eder.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsBenC on LifeStrings {
  /// Seçili plan: renk tek başına anlam taşımaz; halka + bu etiket.
  String get cPlanSelected => l10n.benStringsPlanSelected;
  String get cPlanNotSelected => l10n.benStringsPlanNotSelected;
}

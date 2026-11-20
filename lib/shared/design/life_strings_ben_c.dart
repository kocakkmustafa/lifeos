// LIFE-UI-07 / C — Paywall ve Premium kapısı görsel revizesi metinleri.
//
// ARB'ye YAZILMAZ; TR varsayılan, EN yedek. Yalnız erişilebilirlik etiketleri:
// fiyat, deneme ve abonelik metinleri mağazadan/ARB'den gelmeye devam eder.
import 'package:lifeos/shared/design/life_strings.dart';

extension LifeStringsBenC on LifeStrings {
  /// Seçili plan: renk tek başına anlam taşımaz; halka + bu etiket.
  String get cPlanSelected => tr ? 'seçili' : 'selected';
  String get cPlanNotSelected => tr ? 'seçili değil' : 'not selected';
}

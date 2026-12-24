/// Kayıt satırındaki miktar ve birim, GÖSTERİM anındaki uygulama diliyle.
///
/// Ayrıştırıcı birimi dilden bağımsız bir kod olarak saklar (`saat`, `dk`,
/// `adet`, `adım`, `ml`, `kg` …; tarihsel nedenle Türkçe yazılmış kodlar).
/// Kod hiçbir zaman olduğu gibi gösterilmez: burada uygulamanın diline
/// çevrilir, sayı da o dilin binlik ve kesir işaretiyle yazılır.
library;

import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_format.dart';

/// Saklanan birim kodu → gösterilecek kısa birim; `null` = birim yazılmaz.
/// `adım` yazılmaz: satırın tür etiketi ya da kullanıcının kendi cümlesi
/// "adım/steps" der. `ml`, `kg`, `km`, `kcal` gibi simgeler evrenseldir.
String? lifeUnitWord(AppLocalizations l10n, String? unit) => switch (unit) {
  null || '' => null,
  'saat' => l10n.saglikStringsHourUnit,
  'dk' => l10n.saglikStringsMinUnit,
  'adet' => '×',
  'adım' => null,
  final other => other,
};

/// `7`, `saat` → `7 sa` (tr) / `7 h` (en); `2500`, `ml` → `2.500 ml` (tr) /
/// `2,500 ml` (en); `1.5`, `saat` → `1,5 sa` / `1.5 h`.
String lifeAmountWithUnit(
  AppLocalizations l10n,
  double amount,
  String? unit, {
  String? locale,
}) {
  final n = lifeDecimal(amount, locale: locale ?? l10n.localeName);
  final u = lifeUnitWord(l10n, unit);
  return u == null ? n : '$n $u';
}

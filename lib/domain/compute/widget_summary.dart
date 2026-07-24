/// v2 L9.2 — Android ana ekran widget'ının özet satırını üreten SAF Dart
/// katmanı. Widget native (Kotlin RemoteViews) render edildiği için Flutter
/// `AppLocalizations`'a erişemez; bu yüzden metin burada, Dart tarafında,
/// sistem diline göre üretilip `HomeWidgetService` aracılığıyla native'e
/// data olarak geçirilir (bkz. `lib/core/services/home_widget_service.dart`).
///
/// Yalnız TR/EN ayrımı yapılır — desteklenen diğer 8 dil (LifeOS toplam
/// 10 dil destekler) EN'e düşer; widget metni bir özet satırı olduğundan
/// bu basitleştirme kabul edilebilir (tam i18n paritesi Flutter tarafının
/// sorumluluğunda kalır).
library;

/// "Bugün 3/5 rutin" / "Today 3/5 routines" biçiminde tek satırlık özet.
///
/// [done] bugün tamamlanan (DISTINCT) rutin sayısı, [planned] bugün için
/// gösterilen aktif rutin sayısı. [localeCode] `Localizations.localeOf`'un
/// `languageCode`'u ile aynı formatta beklenir ('tr', 'en', 'de', ...).
String widgetSummaryLine({
  required int done,
  required int planned,
  required String localeCode,
}) {
  if (localeCode == 'tr') {
    return 'Bugün $done/$planned rutin';
  }
  return 'Today $done/$planned routines';
}

/// Bugün için planlı rutin yoksa (yeni kullanıcı / boş liste) gösterilen
/// nazik boş-durum satırı.
String widgetEmptyLine(String localeCode) {
  if (localeCode == 'tr') {
    return 'Bugün planlı rutin yok';
  }
  return 'No routines planned today';
}

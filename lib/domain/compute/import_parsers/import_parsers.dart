/// v2 L6 WP1 — import parser barrel + format algılama (SAF Dart).
///
/// SAF Dart: drift/data/flutter importu YASAK (tool/architecture_check.sh).
///
/// NOT — Drivvo BİLİNÇLİ desteklenmiyor: format yalnızca gerçek bir dosya
/// örneğiyle doğrulanamayan, üçüncü-taraf pozisyonel varsayımlarla biliniyordu.
/// Dürüstlük ilkesi gereği doğrulanmamış bir parser sevk edilmedi — bu bir
/// eksiklik değil, bilinçli karar (kayıt: K22 sapma notu). [detectFormat]
/// Drivvo dosyalarını TANIR (UI dürüst "desteklenmiyor" mesajı verebilsin
/// diye) ama içeriğini PARSE ETMEZ; bir parseDrivvo fonksiyonu YOKTUR.
library;

export 'csv_reader.dart';
export 'daylio_parser.dart';
export 'fuelio_parser.dart';
export 'generic_finance_parser.dart';
export 'loop_parser.dart';

/// İçerik/dosya adına bakarak Format algılar.
///
/// Dönüş: 'fuelio' | 'daylio' | 'loopHabits' | 'drivvo' (tanınır ama parse
/// edilmez — UI dürüst mesaj gösterir) | null (→ generic akışı UI'da seçilir).
String? detectFormat(String content, {String? fileName}) {
  if (fileName != null && fileName.toLowerCase().endsWith('.zip')) {
    return 'loopHabits';
  }

  if (content.contains('"## Vehicle"') || content.contains('## Log')) {
    return 'fuelio';
  }

  if (content.contains('##Refuelling') ||
      content.contains('#Reabastecimiento') ||
      content.contains('##Abastecimento')) {
    return 'drivvo';
  }

  final firstLine = content.split(RegExp(r'\r\n|\r|\n')).first;
  if (firstLine.startsWith('full_date,date,weekday')) {
    return 'daylio';
  }

  if (firstLine.startsWith('Date,') &&
      content.contains('Position,Name,Type,Question')) {
    return 'loopHabits';
  }

  return null;
}

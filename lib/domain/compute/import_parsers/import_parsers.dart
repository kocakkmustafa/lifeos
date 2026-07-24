/// v2 L6/L8 WP1 — import parser barrel + format algılama (SAF Dart).
///
/// SAF Dart: drift/data/flutter importu YASAK (tool/architecture_check.sh).
///
/// NOT — Drivvo 2026-07-24'te doğrulandı: format önceden (K22) yalnızca
/// gerçek bir dosya örneğiyle doğrulanamayan, üçüncü-taraf pozisyonel
/// varsayımlarla biliniyordu; dürüstlük ilkesi gereği o dönem parser sevk
/// edilmemişti. 3 gerçek Drivvo dışa aktarım dosyasıyla (İtalyanca/İngilizce/
/// Danca, iki şema nesli) + iki üçüncü-taraf üretim parser'ıyla çapraz
/// doğrulama sonrası [parseDrivvo] eklendi (bkz. `drivvo_parser.dart`).
/// PT/ES başlık varyantları (Reabastecimiento/Abastecimento/Despesa/
/// Servicio/Servico) yapısal çekirdek eşlemeyle çalışır; yapısal olarak
/// tutarsız bir varyantla karşılaşılırsa (kolon sayısı<5, tarih parse
/// edilemiyor) parser satırları reddeder ve dürüst bir uyarı döner —
/// [detectFormat]'ın 'drivvo' dönüşü AYNEN kalır.
library;

export 'csv_reader.dart';
export 'daylio_parser.dart';
export 'drivvo_parser.dart';
export 'fuelio_parser.dart';
export 'generic_finance_parser.dart';
export 'loop_parser.dart';

/// İçerik/dosya adına bakarak Format algılar.
///
/// Dönüş: 'fuelio' | 'daylio' | 'loopHabits' | 'drivvo' (bkz. [parseDrivvo] —
/// tutarsız/tanınmayan varyantlarda UI dürüst mesaj gösterir) | null (→
/// generic akışı UI'da seçilir).
String? detectFormat(String content, {String? fileName}) {
  if (fileName != null && fileName.toLowerCase().endsWith('.zip')) {
    return 'loopHabits';
  }

  if (content.contains('"## Vehicle"') || content.contains('## Log')) {
    return 'fuelio';
  }

  // Drivvo bölüm işaretçisi — SATIR-DEMİRLİ (mühür P1 fix'i): yalnız
  // Refuelling imzasına bakmak, parser'ın desteklediği yalnız-Service /
  // yalnız-Expense gerçek dosyaları generic akışa düşürüyordu (İngilizce-2025
  // gerçek dosya böyleydi). Tüm bölüm adları + tek/çift # toleransı; tam-satır
  // eşleşme jenerik kelime çakışmasını ("Service" veri hücresinde geçebilir)
  // önler. Fuelio'nun boşluklu `"## Vehicle"` başlığı bilinçli EŞLEŞMEZ
  // (boşluksuz `#{1,2}Vehicle` deseni) ve Fuelio kontrolü zaten önce koşar.
  final drivvoSection = RegExp(
    r'^"?#{1,2}(Refuelling|Reabastecimiento|Abastecimento|Expense|Despesa|'
    r'Gasto|Service|Servicio|Servi[cç]o|Vehicle)"?\s*$',
    multiLine: true,
    caseSensitive: false,
  );
  if (drivvoSection.hasMatch(content)) {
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

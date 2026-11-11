import 'dart:typed_data';

import 'package:lifeos/features/import/domain/import_file_guard.dart';

/// LIFE-P1-01e — PDF metin çıkarma (yalnız METİN katmanı; OCR YOK).
///
/// Saf Dart arayüz: paket adaptörü [PdfPageTextReader] arkasındadır, servis
/// ve testler pakete bağlı değildir. Her şey cihaz içidir; ağ çağrısı yok.

/// Çıkarmanın neden başarısız olduğu. UI bu anahtarı l10n'a çevirir.
enum PdfExtractFailure {
  /// Parola gerektiren / desteklenmeyen şifreleme.
  encrypted,

  /// PDF olarak okunamadı (bozuk/kesik/PDF değil).
  malformed,

  /// Sayfa sayısı sınırı aşıldı (bellek/süre koruması).
  tooManyPages,

  /// Çıkarma süre sınırını aştı (takılan/şişirilmiş dosya); iptal edildi.
  timedOut,

  /// Metin katmanı yok ya da boş (ör. taranmış PDF). OCR yapılmaz.
  noText,
}

class PdfTextExtractionFailure implements Exception {
  const PdfTextExtractionFailure(this.reason, this.message);

  final PdfExtractFailure reason;
  final String message;

  @override
  String toString() => message;
}

/// Paket adaptörü sözleşmesi: sayfa başına düz metin döner. Hataları
/// [PdfTextExtractionFailure] olarak (encrypted/malformed/tooManyPages)
/// fırlatır.
abstract interface class PdfPageTextReader {
  Future<List<String>> readPages(Uint8List bytes, {required int maxPages});
}

class PdfTextResult {
  const PdfTextResult(this.pages);

  /// Sayfa başına çıkarılan metin (boş sayfalar dahil).
  final List<String> pages;

  String get text => pages.where((p) => p.trim().isNotEmpty).join('\n');
}

class PdfTextExtractionService {
  const PdfTextExtractionService(this._reader);

  final PdfPageTextReader _reader;

  /// Üst sayfa sınırı: banka ekstresi/fatura ölçeğinin çok üstünde, ama
  /// bozuk/şişirilmiş dosyayı keser.
  static const int maxPages = 300;

  /// Baytları okur. Boyut [ImportFileGuard.maxFileBytes]'ı aşarsa
  /// [ImportFileRejected]; metin yoksa [PdfExtractFailure.noText].
  Future<PdfTextResult> extract(Uint8List bytes) async {
    ImportFileGuard.checkFileSize(bytes.lengthInBytes);
    final pages = await _reader.readPages(bytes, maxPages: maxPages);
    final result = PdfTextResult(List.unmodifiable(pages));
    if (result.text.trim().isEmpty) {
      throw const PdfTextExtractionFailure(
        PdfExtractFailure.noText,
        'No text found in this PDF (scanned PDFs need OCR, which is not '
        'supported).',
      );
    }
    return result;
  }
}

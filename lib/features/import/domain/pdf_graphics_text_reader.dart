import 'dart:async';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:pdf_cos/pdf_cos.dart'
    show CosPasswordException, UnsupportedEncryptionException;
import 'package:pdf_document/pdf_document.dart';
import 'package:pdf_graphics/pdf_graphics.dart';

import 'package:lifeos/features/import/domain/pdf_text_extraction.dart';

/// `pdf_graphics`/`pdf_document` (Apache-2.0, saf Dart) adaptörü. Ağ ve
/// yerel ikili yok; ayrıştırma ayrı isolate'ta çalışır ki UI donmasın ve
/// takılan/şişirilmiş dosya [timeout] sonunda isolate'ı öldürerek kesilir.
///
/// Not: `dart:isolate` web hedefinde desteklenmez; import ekranı yalnız
/// mobil/masaüstü hedeflerde kullanılır (ADR-0010).
class PdfGraphicsTextReader implements PdfPageTextReader {
  /// [isolateEntry] yalnız testler içindir: süre aşımı yolunu, gerçek bir
  /// ayrıştırmanın hızına (ve işletim sisteminin zamanlamasına) bağlamadan,
  /// hiç yanıt vermeyen bir çocuk iş fonksiyonuyla deterministik sınamak için.
  /// Üretimde hiçbir çağıran vermez; varsayılan `_entry`dir.
  const PdfGraphicsTextReader({
    this.timeout = const Duration(seconds: 30),
    @visibleForTesting this.isolateEntry = _entry,
  });

  final Duration timeout;

  /// Çocuk isolate'ın çalıştırdığı üst düzey iş fonksiyonu.
  @visibleForTesting
  final PdfReaderIsolateEntry isolateEntry;

  @override
  Future<List<String>> readPages(
    Uint8List bytes, {
    required int maxPages,
  }) async {
    final port = ReceivePort();
    Isolate? isolate;
    try {
      isolate = await Isolate.spawn(
        isolateEntry,
        (port.sendPort, bytes, maxPages),
        onExit: port.sendPort,
        errorsAreFatal: true,
      );
      // İsolate sonuç yollamadan çıkarsa (ör. bellek yetersizliği) `null`
      // gelir ve "okunamadı" sayılır.
      final msg =
          await port.first.timeout(timeout)
              as (PdfExtractFailure?, List<String>)?;
      if (msg == null) {
        throw const PdfTextExtractionFailure(
          PdfExtractFailure.malformed,
          'PDF reader stopped without a result.',
        );
      }
      if (msg.$1 != null) {
        throw PdfTextExtractionFailure(
          msg.$1!,
          'PDF text extraction: ${msg.$1}',
        );
      }
      return msg.$2;
    } on TimeoutException {
      throw const PdfTextExtractionFailure(
        PdfExtractFailure.timedOut,
        'PDF text extraction timed out.',
      );
    } finally {
      port.close();
      isolate?.kill(priority: Isolate.immediate);
    }
  }
}

/// Çocuk isolate'a verilen iş: (sonuç portu, PDF baytları, sayfa sınırı).
@visibleForTesting
typedef PdfReaderIsolateEntry = void Function((SendPort, Uint8List, int) args);

void _entry((SendPort, Uint8List, int) args) {
  args.$1.send(readPdfPagesSync(args.$2, args.$3));
}

/// Senkron çekirdek (isolate içinde çalışır). [open] test için enjekte
/// edilebilir: şifreli PDF üretmek mümkün olmadığından istisna eşlemesi
/// sahte açıcıyla sınanır.
@visibleForTesting
(PdfExtractFailure?, List<String>) readPdfPagesSync(
  Uint8List bytes,
  int maxPages, {
  PdfDocument Function(Uint8List bytes)? open,
}) {
  try {
    final doc = (open ?? (b) => PdfDocument.open(b))(bytes);
    final count = doc.pageCount;
    if (count > maxPages) {
      return (PdfExtractFailure.tooManyPages, const <String>[]);
    }
    final pages = <String>[
      for (var i = 0; i < count; i++) PdfTextExtractor.extract(doc, i).text,
    ];
    return (null, pages);
  } on CosPasswordException {
    return (PdfExtractFailure.encrypted, const <String>[]);
  } on UnsupportedEncryptionException {
    return (PdfExtractFailure.encrypted, const <String>[]);
  } catch (_) {
    return (PdfExtractFailure.malformed, const <String>[]);
  }
}

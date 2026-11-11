import 'dart:isolate';
import 'dart:typed_data';

import 'package:pdf_cos/pdf_cos.dart'
    show CosPasswordException, UnsupportedEncryptionException;
import 'package:pdf_document/pdf_document.dart';
import 'package:pdf_graphics/pdf_graphics.dart';

import 'package:lifeos/features/import/domain/pdf_text_extraction.dart';

/// `pdf_graphics`/`pdf_document` (Apache-2.0, saf Dart) adaptörü. Ağ ve
/// yerel ikili yok; ayrıştırma ayrı isolate'ta çalışır ki UI donmasın.
class PdfGraphicsTextReader implements PdfPageTextReader {
  const PdfGraphicsTextReader();

  @override
  Future<List<String>> readPages(
    Uint8List bytes, {
    required int maxPages,
  }) async {
    final outcome = await Isolate.run(() => _readSync(bytes, maxPages));
    final failure = outcome.$1;
    if (failure != null) {
      throw PdfTextExtractionFailure(failure, 'PDF text extraction: $failure');
    }
    return outcome.$2;
  }
}

(PdfExtractFailure?, List<String>) _readSync(Uint8List bytes, int maxPages) {
  try {
    final doc = PdfDocument.open(bytes);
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

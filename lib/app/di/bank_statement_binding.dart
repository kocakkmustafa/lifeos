/// L2-155 — binds the ports of the bank statement sources: the PDF text of
/// the old import path (`PdfTextExtractionService`, on the device, its own
/// isolate and time limit) turned into the statement's rows, and the owner
/// keys of the secure store. Called where the strip opens, when
/// `kSourceStrip` opens; until then a PDF statement answers
/// `pdf_unavailable` and a CSV statement `key_unavailable`.
library;

import 'dart:typed_data';

import 'package:lifeos/application/sources/bank_statement_adapter.dart';
import 'package:lifeos/data/sources/secure_source_row_keys.dart';
import 'package:lifeos/domain/sources/source_types.dart' show SourceRowKeys;
import 'package:lifeos/features/import/domain/import_file_guard.dart';
import 'package:lifeos/features/import/domain/pdf_graphics_text_reader.dart';
import 'package:lifeos/features/import/domain/pdf_statement_candidates.dart';
import 'package:lifeos/features/import/domain/pdf_text_extraction.dart';

/// The PDF rows of a statement through the old path's text service.
class PdfStatementTextPort implements StatementTextPort {
  const PdfStatementTextPort(this._service);
  final PdfTextExtractionService _service;

  @override
  Future<String> pdfRows(Uint8List bytes) async {
    try {
      final r = await _service.extract(bytes);
      return PdfStatementCandidates.fromText(r.text).csv;
    } on ImportFileRejected {
      throw const StatementTextFailure(BankFileError.tooLarge);
    } on PdfTextExtractionFailure catch (e) {
      throw StatementTextFailure(switch (e.reason) {
        PdfExtractFailure.encrypted => BankFileError.encrypted,
        PdfExtractFailure.noText => BankFileError.noTextInPdf,
        PdfExtractFailure.tooManyPages => BankFileError.tooLarge,
        PdfExtractFailure.timedOut => BankFileError.unreadable,
        PdfExtractFailure.malformed => BankFileError.unreadable,
      });
    }
  }
}

/// Binds both ports; [keys] and [pdf] only for tests.
void bindBankStatementPorts({SourceRowKeys? keys, StatementTextPort? pdf}) {
  BankStatementPorts.keys = keys ?? SecureSourceRowKeys();
  BankStatementPorts.pdf =
      pdf ??
      const PdfStatementTextPort(
        PdfTextExtractionService(PdfGraphicsTextReader()),
      );
}

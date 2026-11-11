/// LIFE-P1-01e — PDF metninden işlem adayı üretimi (saf Dart).
///
/// Çıkarılan metinden "tarih ... tutar" biçimli satırları seçip başlıklı bir
/// CSV'ye çevirir (`date,description,amount,extra`). Bu CSV, mevcut genel CSV
/// kolon-eşleme + önizleme + mükerrer/"yine de ekle" hattına (P1-01b/c/d)
/// aynen girer; PDF yolu ayrı bir yazım yolu AÇMAZ. Tahmin yürütülmez:
/// tanınmayan satır atılır ve sayılır.
class PdfCandidateResult {
  const PdfCandidateResult({
    required this.csv,
    required this.candidateCount,
    required this.skippedLineCount,
  });

  final String csv;
  final int candidateCount;
  final int skippedLineCount;
}

class PdfStatementCandidates {
  const PdfStatementCandidates._();

  static const String header = 'date,description,amount,extra';

  static final RegExp _date = RegExp(
    r'^(\d{1,2}[./-]\d{1,2}[./-]\d{4}|\d{4}-\d{2}-\d{2})\s+(.*)$',
  );

  // Tutar: isteğe bağlı işaret, rakam grupları, ayraçlar; sonda para birimi.
  static const String _amt =
      r'[-+−]?\d[\d.,]*(?:\s?(?:TL|TRY|₺|USD|EUR|\$|€))?';
  static final RegExp _tail = RegExp(
    '^(.*?)\\s+($_amt)(?:\\s+($_amt))?\\s*\$',
    caseSensitive: false,
  );
  static final RegExp _currency = RegExp(
    r'\s?(TL|TRY|₺|USD|EUR|\$|€)$',
    caseSensitive: false,
  );

  static PdfCandidateResult fromText(String text) {
    final out = StringBuffer('$header\n');
    var candidates = 0;
    var skipped = 0;
    for (final raw in text.split(RegExp(r'\r?\n'))) {
      final line = raw.trim().replaceAll(RegExp(r'[ \t]+'), ' ');
      if (line.isEmpty) continue;
      final d = _date.firstMatch(line);
      final t = d == null ? null : _tail.firstMatch(d.group(2)!);
      if (d == null || t == null || !RegExp(r'\d').hasMatch(t.group(2)!)) {
        skipped++;
        continue;
      }
      final desc = t.group(1)!.trim();
      final amount = t.group(2)!.replaceAll(_currency, '').trim();
      final extra = (t.group(3) ?? '').replaceAll(_currency, '').trim();
      out.writeln([d.group(1)!, desc, amount, extra].map(_q).join(','));
      candidates++;
    }
    return PdfCandidateResult(
      csv: out.toString(),
      candidateCount: candidates,
      skippedLineCount: skipped,
    );
  }

  static String _q(String v) =>
      v.contains(RegExp('[",\n]')) ? '"${v.replaceAll('"', '""')}"' : v;
}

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

  // `_tryParseGenericDate` ile AYNI biçimler (yyyy-M-d | d.M.yyyy | d/M/yyyy);
  // takvim doğrulaması aşağıda `_validDate` ile.
  static final RegExp _date = RegExp(
    r'^(\d{4}-\d{1,2}-\d{1,2}|\d{1,2}\.\d{1,2}\.\d{4}|\d{1,2}/\d{1,2}/\d{4})\s+(.*)$',
  );
  static final RegExp _dateParts = RegExp(r'\d+');

  // Tutar ONDALIKLI olmak zorunda (",dd" / ".dd", binlik ayraçlı olabilir);
  // ondalıksız tam sayılar (taksit sayısı, 20261105 gibi referans no)
  // açıklamada kalır. Sonda isteğe bağlı para birimi.
  static const String _amt =
      r'[-+]?(?:\d{1,3}(?:[.,]\d{3})+|\d+)[.,]\d{2}(?:\s?(?:TL|TRY|₺|USD|EUR|\$|€))?';
  static final RegExp _tail = RegExp(
    '^(.*?)\\s+($_amt)(?:\\s+($_amt))?\\s*\$',
    caseSensitive: false,
  );
  static final RegExp _currency = RegExp(
    r'\s?(TL|TRY|₺|USD|EUR|\$|€)$',
    caseSensitive: false,
  );
  static final RegExp _lineBreaks = RegExp(r'\r\n|[\r\n\u2028\u2029\u0085]');

  static bool _validDate(String raw) {
    final n = _dateParts.allMatches(raw).map((m) => int.parse(m.group(0)!));
    final v = n.toList();
    final iso = raw.contains('-');
    final y = iso ? v[0] : v[2];
    final mo = v[1];
    final d = iso ? v[2] : v[0];
    if (mo < 1 || mo > 12 || d < 1 || d > 31) return false;
    final dt = DateTime(y, mo, d);
    return dt.year == y && dt.month == mo && dt.day == d;
  }

  static PdfCandidateResult fromText(String text) {
    final out = StringBuffer('$header\n');
    var candidates = 0;
    var skipped = 0;
    // U+2212 (gerçek eksi işareti) ASCII '-' olur; yoksa tutar işareti kaybolur.
    final normalized = text.replaceAll('\u2212', '-');
    for (final raw in normalized.split(_lineBreaks)) {
      final line = raw.trim().replaceAll(RegExp(r'[ \t]+'), ' ');
      if (line.isEmpty) continue;
      final d = _date.firstMatch(line);
      final t = d == null ? null : _tail.firstMatch(d.group(2)!);
      if (d == null || t == null || !_validDate(d.group(1)!)) {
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

  static String _q(String v) {
    final flat = v.replaceAll(RegExp(r'[\r\u2028\u2029\u0085]'), ' ');
    return flat.contains(RegExp('[",\n]'))
        ? '"${flat.replaceAll('"', '""')}"'
        : flat;
  }
}

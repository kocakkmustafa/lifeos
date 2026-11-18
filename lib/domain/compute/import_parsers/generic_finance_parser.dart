/// v2 L6 WP1 — kullanıcı kolon-eşlemeli genel finans CSV parser (SAF Dart).
///
/// Banka ekstreleri/kişisel finans dışa aktarımları sabit bir şemaya uymaz;
/// kullanıcı hangi kolonun tarih/tutar/tür/kategori/not olduğunu eşler.
library;

import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/compute/import_parsers/csv_reader.dart';

/// Kullanıcının CSV kolonlarını finans alanlarına eşlemesi (0-tabanlı index).
class GenericFinanceMapping {
  const GenericFinanceMapping({
    required this.dateCol,
    required this.amountCol,
    required this.hasHeader,
    this.typeCol,
    this.categoryCol,
    this.noteCol,
    this.decimalSeparator = 'auto',
  });

  final int dateCol;
  final int amountCol;
  final int? typeCol;
  final int? categoryCol;
  final int? noteCol;
  final bool hasHeader;

  /// mühür P1-3 — ondalık ayracı: 'auto' (sezgi, TEK-ayraçlı+3-hane
  /// belirsizse SESSİZCE YAZMAZ → ambiguousNumber) | 'dot' (nokta ondalık,
  /// virgül binlik) | 'comma' (virgül ondalık, nokta binlik). Kullanıcı
  /// UI'da seçer — dürüst varsayılan 'auto'dur.
  final String decimalSeparator;
}

/// Genel finans CSV'sini [mapping]'e göre [ImportParseReport]'a çevirir.
ImportParseReport parseGenericFinance(
  String content,
  GenericFinanceMapping mapping,
) {
  final csvRows = readCsvRows(content);
  final errors = <ImportRowError>[];
  final resultRows = <ImportRow>[];

  final startIdx = mapping.hasHeader ? 1 : 0;
  final requiredMaxCol = mapping.dateCol > mapping.amountCol
      ? mapping.dateCol
      : mapping.amountCol;

  for (var i = startIdx; i < csvRows.length; i++) {
    final row = csvRows[i];
    final cells = row.cells;
    if (cells.length == 1 && cells[0].trim().isEmpty) continue; // emptyRow

    if (cells.length <= requiredMaxCol) {
      errors.add(ImportRowError(line: row.line, reason: 'tooFewColumns'));
      continue;
    }

    final dateRaw = cells[mapping.dateCol].trim();
    final date = _tryParseGenericDate(dateRaw);
    if (date == null) {
      errors.add(ImportRowError(line: row.line, reason: 'badDate'));
      continue;
    }

    final amountRaw = cells[mapping.amountCol].trim();
    final parsedAmount = _parseGenericNumber(
      amountRaw,
      mapping.decimalSeparator,
    );
    if (parsedAmount.ambiguous) {
      // mühür P1-3 — TEK ayraçlı + tam 3 hane sonrası: binlik mi ondalık mı
      // BELİRSİZ. Uydurma yorum YAPILMAZ, satır dürüstçe reddedilir; UI
      // kullanıcıya ondalık-ayracı seçtirip yeniden parse eder.
      errors.add(
        ImportRowError(
          line: row.line,
          reason: 'ambiguousNumber',
          detail: amountRaw,
        ),
      );
      continue;
    }
    if (parsedAmount.value == null) {
      errors.add(ImportRowError(line: row.line, reason: 'badNumber'));
      continue;
    }

    ImportRowKind kind;
    if (mapping.typeCol != null && mapping.typeCol! < cells.length) {
      final typeRaw = cells[mapping.typeCol!].trim().toLowerCase();
      final isIncome =
          typeRaw == 'gelir' ||
          typeRaw == 'income' ||
          typeRaw == 'credit' ||
          typeRaw == '+';
      kind = isIncome
          ? ImportRowKind.financeIncome
          : ImportRowKind.financeExpense;
    } else {
      // typeCol yoksa: banka ekstresi konvansiyonları değişken (bazıları
      // gideri negatif, bazıları pozitif yazar) — dürüst varsayılan HER ZAMAN
      // gider; kullanıcı UI önizlemesinde satırı görüp düzeltebilir.
      kind = ImportRowKind.financeExpense;
    }

    final category =
        (mapping.categoryCol != null && mapping.categoryCol! < cells.length)
        ? cells[mapping.categoryCol!].trim()
        : null;
    final note = (mapping.noteCol != null && mapping.noteCol! < cells.length)
        ? cells[mapping.noteCol!].trim()
        : null;

    resultRows.add(
      ImportRow(
        kind: kind,
        date: date,
        sourceLine: row.line,
        amount: parsedAmount.value!.abs(),
        category: (category != null && category.isNotEmpty) ? category : null,
        note: (note != null && note.isNotEmpty) ? note : null,
      ),
    );
  }

  return ImportParseReport(
    format: 'genericFinance',
    rows: resultRows,
    errors: errors,
  );
}

final _isoDate = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})$');
final _dottedDate = RegExp(r'^(\d{1,2})\.(\d{1,2})\.(\d{4})$');
final _slashedDate = RegExp(r'^(\d{1,2})/(\d{1,2})/(\d{4})$');

/// Sırayla ISO (`yyyy-MM-dd`) → `dd.MM.yyyy` → `dd/MM/yyyy` dener (TR
/// önceliği: gün her zaman ilk grup — ay/gün belirsizliği MM/dd olarak
/// YORUMLANMAZ, dd>12 olsa bile dd/MM varsayılır).
DateTime? _tryParseGenericDate(String raw) {
  final s = raw.trim();

  var m = _isoDate.firstMatch(s);
  if (m != null) {
    return _buildDate(m.group(1)!, m.group(2)!, m.group(3)!);
  }

  m = _dottedDate.firstMatch(s);
  if (m != null) {
    return _buildDate(m.group(3)!, m.group(2)!, m.group(1)!);
  }

  m = _slashedDate.firstMatch(s);
  if (m != null) {
    return _buildDate(m.group(3)!, m.group(2)!, m.group(1)!);
  }

  return null;
}

DateTime? _buildDate(String y, String mo, String d) {
  final year = int.parse(y);
  final month = int.parse(mo);
  final day = int.parse(d);
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final date = DateTime(year, month, day);
  // DateTime taşma normalize eder (ör. 31 Şubat → Mart) — bunu reddet.
  if (date.year != year || date.month != month || date.day != day) {
    return null;
  }
  return date;
}

/// [decimalSeparator]='dot'/'comma' iken sezgi KAPALI: o ayraç ondalık,
/// diğeri (varsa) binlik olarak silinir. 'auto' iken: hem `1234.56` hem
/// `1.234,56` (nokta binlik/virgül ondalık) hem `1234,56` (virgül ondalık,
/// binlik yok) formatını dener (son ayraç ondalıktır) — AMA tek ayraçlı ve
/// ayraç-sonrası TAM 3 hane varsa (`1,500` / `1.500`) binlik mi ondalık mı
/// BELİRSİZDİR: [_GenericNumberResult.ambiguous]=true döner, uydurma yorum
/// YAPILMAZ (mühür P1-3).
({double? value, bool ambiguous}) _parseGenericNumber(
  String raw,
  String decimalSeparator,
) {
  final s = raw.trim();
  if (s.isEmpty) return (value: null, ambiguous: false);

  if (decimalSeparator == 'dot') {
    return (value: double.tryParse(s.replaceAll(',', '')), ambiguous: false);
  }
  if (decimalSeparator == 'comma') {
    final normalized = s.replaceAll('.', '').replaceFirst(',', '.');
    return (value: double.tryParse(normalized), ambiguous: false);
  }

  // 'auto'
  final lastComma = s.lastIndexOf(',');
  final lastDot = s.lastIndexOf('.');
  final hasComma = lastComma != -1;
  final hasDot = lastDot != -1;

  if (!hasComma && !hasDot) {
    return (value: double.tryParse(s), ambiguous: false);
  }

  if (hasComma && hasDot) {
    // İki ayraç birden var — SON görülen ondalıktır, belirsizlik yok.
    String normalized;
    if (lastComma > lastDot) {
      normalized = s.replaceAll('.', '').replaceFirst(',', '.');
    } else {
      normalized = s.replaceAll(',', '');
    }
    return (value: double.tryParse(normalized), ambiguous: false);
  }

  // TEK ayraç var (yalnız virgül ya da yalnız nokta).
  final sepIndex = hasComma ? lastComma : lastDot;
  final digitsAfter = s.length - sepIndex - 1;
  if (digitsAfter == 3) {
    return (value: null, ambiguous: true);
  }
  final sep = hasComma ? ',' : '.';
  return (value: double.tryParse(s.replaceFirst(sep, '.')), ambiguous: false);
}

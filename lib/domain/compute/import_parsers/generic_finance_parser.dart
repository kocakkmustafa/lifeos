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
  });

  final int dateCol;
  final int amountCol;
  final int? typeCol;
  final int? categoryCol;
  final int? noteCol;
  final bool hasHeader;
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
    final parsedAmount = _tryParseGenericNumber(amountRaw);
    if (parsedAmount == null) {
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
        amount: parsedAmount.abs(),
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

/// Hem `1234.56` hem `1.234,56` (nokta binlik/virgül ondalık) hem `1234,56`
/// (virgül ondalık, binlik yok) formatını dener: son ayraç ondalıktır.
double? _tryParseGenericNumber(String raw) {
  final s = raw.trim();
  if (s.isEmpty) return null;

  final lastComma = s.lastIndexOf(',');
  final lastDot = s.lastIndexOf('.');

  if (lastComma == -1 && lastDot == -1) {
    return double.tryParse(s);
  }

  String normalized;
  if (lastComma > lastDot) {
    // Virgül ondalık ayracı; nokta (varsa) binlik → sil.
    normalized = s.replaceAll('.', '').replaceFirst(',', '.');
    normalized = normalized.replaceAll(',', '');
  } else {
    // Nokta ondalık ayracı; virgül (varsa) binlik → sil.
    normalized = s.replaceAll(',', '');
  }
  return double.tryParse(normalized);
}

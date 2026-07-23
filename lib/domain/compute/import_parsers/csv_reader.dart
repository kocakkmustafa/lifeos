/// v2 L6 WP1 — el-yazımı RFC4180 CSV okuyucu (SAF Dart, dış paket yok).
///
/// Desteklenenler: tırnaklı alanlar, alan içinde virgül/newline, `""` kaçışlı
/// tırnak, `\r\n` ve yalnız `\n` satır sonu, baştaki UTF-8 BOM, trailing
/// virgül toleransı (satır sonunda fazladan virgül → boş son hücre — bu
/// hücre SİLİNMEZ, çağıran taraf karar verir).
library;

/// Tek bir CSV satırı: hücreler + kaynak dosyadaki 1-tabanlı satır numarası.
///
/// Tırnaklı bir alan içinde gömülü satır sonu varsa [line], satırın
/// BAŞLADIĞI fiziksel satırı gösterir (gömülü satır sonları [line]'ı
/// artırmaz, yalnız sonraki satırların numarasını kaydırır).
class CsvRow {
  const CsvRow(this.cells, this.line);

  final List<String> cells;
  final int line;
}

/// [content]'i RFC4180 kurallarına göre satır/hücre listesine çevirir.
List<List<String>> readCsv(String content) =>
    readCsvRows(content).map((row) => row.cells).toList();

/// [readCsv] ile aynı ayrıştırma, ama her satırın kaynak satır numarasını da
/// taşıyan varyant (hata/önizleme izi için gerekli — T14).
List<CsvRow> readCsvRows(String content) {
  var text = content;
  // Baştaki UTF-8 BOM'u soy.
  if (text.isNotEmpty && text.codeUnitAt(0) == 0xFEFF) {
    text = text.substring(1);
  }

  final rows = <CsvRow>[];
  final len = text.length;
  var i = 0;
  var currentLine = 1;
  var rowStartLine = 1;
  var cells = <String>[];
  final buffer = StringBuffer();
  var inQuotes = false;

  void endField() {
    cells.add(buffer.toString());
    buffer.clear();
  }

  void endRow() {
    endField();
    rows.add(CsvRow(List.of(cells), rowStartLine));
    cells = [];
  }

  while (i < len) {
    final ch = text[i];
    if (inQuotes) {
      if (ch == '"') {
        if (i + 1 < len && text[i + 1] == '"') {
          buffer.write('"');
          i += 2;
        } else {
          inQuotes = false;
          i++;
        }
      } else if (ch == '\r') {
        if (i + 1 < len && text[i + 1] == '\n') {
          i++;
        }
        buffer.write('\n');
        currentLine++;
        i++;
      } else if (ch == '\n') {
        buffer.write('\n');
        currentLine++;
        i++;
      } else {
        buffer.write(ch);
        i++;
      }
      continue;
    }

    if (ch == '"') {
      inQuotes = true;
      i++;
    } else if (ch == ',') {
      endField();
      i++;
    } else if (ch == '\r') {
      if (i + 1 < len && text[i + 1] == '\n') {
        i++;
      }
      endRow();
      currentLine++;
      rowStartLine = currentLine;
      i++;
    } else if (ch == '\n') {
      endRow();
      currentLine++;
      rowStartLine = currentLine;
      i++;
    } else {
      buffer.write(ch);
      i++;
    }
  }

  // Son satır trailing newline olmadan biterse yine de kaydet.
  if (buffer.isNotEmpty || cells.isNotEmpty) {
    endRow();
  }

  return rows;
}

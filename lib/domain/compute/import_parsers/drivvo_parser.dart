/// v2 L6/L8 — Drivvo CSV parser (SAF Dart).
///
/// Spec kaynağı: 3 gerçek Drivvo dışa aktarım dosyası (İtalyanca-2026 24-kolon
/// nesil, İngilizce/ABD-2025 mil birimi, Danca-2018-21 21-kolon eski nesil) +
/// 2 üçüncü-taraf üretim parser'ıyla çapraz doğrulama, 2026-07-24. Önceki
/// sürümde (K22) Drivvo BİLİNÇLİ desteklenmiyordu — üçüncü-taraf varsayımlar
/// gerçek bir dosyayla doğrulanamamıştı. Bu doğrulamayla parser eklendi.
///
/// Dosya yapısı: `##Bölüm` (bazen tek `#`) işaretleyici satırları + tırnaklı
/// LOKALİZE kolon başlığı + veri satırları. Bölüm adları modern export'ta
/// İngilizce (Refuelling/Expense/Service); eski/dil varyantları (İspanyolca
/// Reabastecimiento, Portekizce Abastecimento/Despesa/Servico, İspanyolca
/// Servicio) da tanınır. Kolon SAYISI şema neslinden nesile değişir (21→24
/// kolon; Distance/Driver/PaymentMethod eklendi) — bu yüzden TAIL-INDEX
/// eşleme YASAK, yalnız her iki neslin de sabit tuttuğu ÇEKİRDEK kolonlar
/// (baş + son) yapısal olarak okunur; tail (istasyon adı, sürücü, ödeme
/// yöntemi vb.) nesle göre kaydığından güvenle alınamaz, alınmaz.
library;

import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/compute/import_parsers/csv_reader.dart';

/// Drivvo dışa aktarımını [ImportParseReport]'a çevirir.
ImportParseReport parseDrivvo(String content) {
  final csvRows = readCsvRows(content);
  final warnings = <String>[];
  final errors = <ImportRowError>[];
  final resultRows = <ImportRow>[];

  void addWarningOnce(String warning) {
    if (!warnings.contains(warning)) warnings.add(warning);
  }

  // Bölüm işaretleyici satırlarını bul: tek dolu hücre, `#`/`##` ile başlar.
  final markerIdx = <int>[];
  for (var i = 0; i < csvRows.length; i++) {
    if (_isMarkerRow(csvRows[i].cells)) markerIdx.add(i);
  }

  if (markerIdx.isEmpty) {
    // 'drivvo' olarak algılandı ama tanınan hiçbir bölüm işaretleyicisi yok
    // — dosya biçimi doğrulanamadı, dürüst boş sonuç + uyarı.
    return const ImportParseReport(
      format: 'drivvo',
      rows: [],
      errors: [],
      warnings: ['drivvoUnverifiedVariant'],
    );
  }

  for (var m = 0; m < markerIdx.length; m++) {
    final startIdx = markerIdx[m];
    final endIdx = m + 1 < markerIdx.length ? markerIdx[m + 1] : csvRows.length;
    final markerMatch = _sectionMarkerPattern.firstMatch(
      csvRows[startIdx].cells[0].trim(),
    )!;
    final section = _classifySectionName(markerMatch.group(1)!.trim());

    if (section == null) {
      addWarningOnce('drivvoUnknownSection');
      continue;
    }

    final headerIdx = startIdx + 1;
    if (headerIdx >= endIdx) continue; // bölümün başlık/veri satırı yok
    final header = csvRows[headerIdx].cells;
    final data = csvRows.sublist(headerIdx + 1, endIdx);

    // Yapısal çekirdek en az 5 kolon gerektirir (Odometer/Date/Cost/Type/
    // Location — Expense/Service; Odometer/Date/Fuel/Price/Cost — Refuelling
    // için de asgari budur). Daha az kolon = tanınmayan/bozuk varyant.
    if (header.length < 5) {
      for (final row in data) {
        if (row.cells.length == 1 && row.cells[0].trim().isEmpty) continue;
        errors.add(ImportRowError(line: row.line, reason: 'tooFewColumns'));
      }
      continue;
    }

    switch (section) {
      case _DrivvoSection.refuelling:
        _parseRefuellingSection(
          header: header,
          data: data,
          resultRows: resultRows,
          errors: errors,
        );
      case _DrivvoSection.expense:
        _parseCostSection(
          header: header,
          data: data,
          resultRows: resultRows,
          errors: errors,
          defaultRecordType: 'other',
        );
      case _DrivvoSection.service:
        _parseCostSection(
          header: header,
          data: data,
          resultRows: resultRows,
          errors: errors,
          defaultRecordType: 'service',
        );
    }
  }

  // Tanınan bölüm(ler) vardı, satır hatası da üretildi ama tek bir geçerli
  // satır bile çıkmadıysa bu varyant dürüstçe "doğrulanamadı" sayılır — UI
  // uydurma bir "0 satır, sorun yok" izlenimi vermez.
  if (resultRows.isEmpty && errors.isNotEmpty) {
    addWarningOnce('drivvoUnverifiedVariant');
  }

  return ImportParseReport(
    format: 'drivvo',
    rows: resultRows,
    errors: errors,
    warnings: warnings,
  );
}

// ── Bölüm işaretleyici tanıma ────────────────────────────────────────────

final _sectionMarkerPattern = RegExp(r'^#{1,2}\s*(.+)$');

bool _isMarkerRow(List<String> cells) {
  if (cells.isEmpty) return false;
  final first = cells[0].trim();
  if (!first.startsWith('#')) return false;
  // Trailing virgül toleransı (csv_reader.dart) — işaretleyiciden sonraki
  // fazladan hücreler boşsa yine de işaretleyici satırı say.
  for (var i = 1; i < cells.length; i++) {
    if (cells[i].trim().isNotEmpty) return false;
  }
  return _sectionMarkerPattern.hasMatch(first);
}

enum _DrivvoSection { refuelling, expense, service }

/// Bölüm adını (case-insensitive, çok-dilli) tanınan türe eşler. `##Vehicle`
/// dahil bilinmeyen/görülmemiş adlar null döner → çağıran taraf
/// 'drivvoUnknownSection' uyarısıyla atlar.
_DrivvoSection? _classifySectionName(String raw) {
  final lower = raw.trim().toLowerCase();
  switch (lower) {
    case 'refuelling':
    case 'reabastecimiento':
    case 'abastecimento':
      return _DrivvoSection.refuelling;
    case 'expense':
    case 'despesa':
    case 'gasto': // detection regex'iyle tutarlılık (mühür rid'ı)
      return _DrivvoSection.expense;
    case 'service':
    case 'servicio':
    case 'servico':
    case 'serviço':
      return _DrivvoSection.service;
    default:
      return null;
  }
}

// ── Refuelling → fuelRecord ──────────────────────────────────────────────

void _parseRefuellingSection({
  required List<String> header,
  required List<CsvRow> data,
  required List<ImportRow> resultRows,
  required List<ImportRowError> errors,
}) {
  final milesUnit = _isMilesHeader(header[0]);
  final kmUnit = _isKmHeader(header[0]);
  final volumeUnitLabel = milesUnit ? 'gal' : (kmUnit ? 'L' : null);
  final lastIdx = header.length - 1;

  for (final row in data) {
    final cells = row.cells;
    if (cells.length == 1 && cells[0].trim().isEmpty) continue; // boş satır

    final date = _tryParseDrivvoDate(_cellAt(cells, 1) ?? '');
    if (date == null) {
      errors.add(ImportRowError(line: row.line, reason: 'badDate'));
      continue;
    }

    final odo = _parseOdometer(_cellAt(cells, 0) ?? '', milesUnit);

    final fuelTypeRaw = (_cellAt(cells, 2) ?? '').trim();
    final priceRaw = (_cellAt(cells, 3) ?? '').trim();
    final totalRaw = (_cellAt(cells, 4) ?? '').trim();
    final volumeRaw = (_cellAt(cells, 5) ?? '').trim();
    final notesRaw = (_cellAt(cells, lastIdx) ?? '').trim();

    final totalVal = totalRaw.isEmpty ? null : double.tryParse(totalRaw);
    double? amount;
    if (totalVal != null && totalVal != 0) {
      amount = totalVal;
    } else {
      final priceVal = double.tryParse(priceRaw);
      final volVal = double.tryParse(volumeRaw);
      if (priceVal != null && volVal != null) {
        amount = priceVal * volVal;
      }
    }
    // Mühür P2-2 (Expense/Service simetrisi): Total DOLU ama parse
    // edilemiyor VE fallback da üretilemiyorsa satırı sessizce amount=null
    // ile geçirme — dürüst badNumber hatası ver (sessiz eksik-değer yasak).
    if (totalRaw.isNotEmpty && totalVal == null && amount == null) {
      errors.add(
        ImportRowError(line: row.line, reason: 'badNumber', detail: totalRaw),
      );
      continue;
    }

    final volumeNote = volumeRaw.isEmpty
        ? null
        : (volumeUnitLabel != null ? '$volumeRaw $volumeUnitLabel' : volumeRaw);

    final noteParts = <String>[
      if (fuelTypeRaw.isNotEmpty) fuelTypeRaw,
      ?volumeNote,
      ?odo.mileageNote,
      if (notesRaw.isNotEmpty) notesRaw,
    ];

    resultRows.add(
      ImportRow(
        kind: ImportRowKind.fuelRecord,
        recordType: 'fuel',
        date: date,
        sourceLine: row.line,
        amount: amount,
        odometerKm: odo.km,
        note: noteParts.isEmpty ? null : noteParts.join(', '),
      ),
    );
  }
}

// ── Expense / Service → costRecord ───────────────────────────────────────

void _parseCostSection({
  required List<String> header,
  required List<CsvRow> data,
  required List<ImportRow> resultRows,
  required List<ImportRowError> errors,
  required String defaultRecordType,
}) {
  final milesUnit = _isMilesHeader(header[0]);
  final lastIdx = header.length - 1;

  for (final row in data) {
    final cells = row.cells;
    if (cells.length == 1 && cells[0].trim().isEmpty) continue; // boş satır

    final date = _tryParseDrivvoDate(_cellAt(cells, 1) ?? '');
    if (date == null) {
      errors.add(ImportRowError(line: row.line, reason: 'badDate'));
      continue;
    }

    final odo = _parseOdometer(_cellAt(cells, 0) ?? '', milesUnit);

    final costRaw = (_cellAt(cells, 2) ?? '').trim();
    double? amount;
    if (costRaw.isNotEmpty) {
      amount = double.tryParse(costRaw);
      if (amount == null) {
        errors.add(ImportRowError(line: row.line, reason: 'badNumber'));
        continue;
      }
    }

    final typeRaw = (_cellAt(cells, 3) ?? '').trim();
    final locationRaw = (_cellAt(cells, 4) ?? '').trim();
    final notesRaw = (_cellAt(cells, lastIdx) ?? '').trim();

    final noteParts = <String>[
      if (typeRaw.isNotEmpty) typeRaw,
      if (locationRaw.isNotEmpty) locationRaw,
      ?odo.mileageNote,
      if (notesRaw.isNotEmpty) notesRaw,
    ];

    resultRows.add(
      ImportRow(
        kind: ImportRowKind.costRecord,
        recordType: _classifyCostType(typeRaw, defaultRecordType),
        date: date,
        sourceLine: row.line,
        amount: amount,
        odometerKm: odo.km,
        note: noteParts.isEmpty ? null : noteParts.join(', '),
      ),
    );
  }
}

/// Tür metnini (İtalyanca/İngilizce/Danca/Türkçe içerik testi, çok-dilli)
/// AssetMaintenanceRecords.type anahtarına eşler; eşleşme yoksa bölüm
/// varsayılanı kullanılır (Service→service, Expense→other).
String _classifyCostType(String typeRaw, String defaultType) {
  final lower = typeRaw.toLowerCase();
  if (lower.contains('assicura') ||
      lower.contains('insurance') ||
      lower.contains('forsikring') ||
      lower.contains('sigorta')) {
    return 'insurance';
  }
  if (lower.contains('bollo') ||
      lower.contains('tax') ||
      lower.contains('vergi') ||
      lower.contains('mtv')) {
    return 'tax';
  }
  if (lower.contains('muayene') || lower.contains('inspection')) {
    return 'inspection';
  }
  return defaultType;
}

// ── Ortak yardımcılar ─────────────────────────────────────────────────────

String? _cellAt(List<String> cells, int idx) {
  if (idx < 0 || idx >= cells.length) return null;
  return cells[idx];
}

bool _isMilesHeader(String header) =>
    RegExp(r'\(mi\)', caseSensitive: false).hasMatch(header);

bool _isKmHeader(String header) =>
    RegExp(r'\(km\)', caseSensitive: false).hasMatch(header);

/// Odometer hücresini (km cinsinden) çözer; birim mil ise çevirip orijinal
/// değeri not olarak taşır (Fuelio deseni — [fuelio_parser.dart]).
class _OdoParsed {
  const _OdoParsed(this.km, this.mileageNote);
  final double? km;
  final String? mileageNote;
}

_OdoParsed _parseOdometer(String raw, bool milesUnit) {
  final t = raw.trim();
  if (t.isEmpty) return const _OdoParsed(null, null);
  final v = double.tryParse(t);
  if (v == null) return const _OdoParsed(null, null);
  // v2 L-037 — dile gömülü 'orij. … mi' yerine dilden bağımsız dönüşüm
  // gösterimi (not DB'ye KALICI yazılıyor, 10 dilde Türkçe kalıyordu).
  if (milesUnit) return _OdoParsed(v * 1.60934, '$t mi \u2192 km');
  return _OdoParsed(v, null);
}

final _drivvoDateTime = RegExp(
  r'^(\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2}):(\d{2})$',
);
final _drivvoDateOnly = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// `YYYY-MM-DD HH:MM:SS` (birincil) veya `YYYY-MM-DD` (fallback) — saat
/// bileşeni [ImportRow.date] doc'una göre önemsiz olduğundan gün hassasiyetli
/// döner (Fuelio ile aynı yaklaşım, `_tryParseFuelioDate`).
DateTime? _tryParseDrivvoDate(String raw) {
  final s = raw.trim();
  var m = _drivvoDateTime.firstMatch(s);
  if (m != null) {
    return DateTime(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
  }
  m = _drivvoDateOnly.firstMatch(s);
  if (m != null) {
    return DateTime(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
  }
  return null;
}

/// v2 L6 WP1 — Fuelio CSV parser (SAF Dart).
///
/// Fuelio tek bir CSV dosyasında "## Vehicle" / "## Log" / "## CostCategories"
/// / "## Costs" bölümleri barındırır; her bölüm başlığı tırnaklı tek hücreli
/// bir satırdır ve HEMEN ALTINDA kendi kolon başlığı gelir. Çok araçlı
/// dosyalarda blok tekrarlanır — yalnız ilk aracın bölümleri okunur.
library;

import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/compute/import_parsers/csv_reader.dart';

/// Fuelio dışa aktarımını [ImportParseReport]'a çevirir.
ImportParseReport parseFuelio(String content) {
  final csvRows = readCsvRows(content);
  final warnings = <String>[];
  final errors = <ImportRowError>[];
  final resultRows = <ImportRow>[];

  const vehicleMarker = '## Vehicle';
  final vehicleIdx = <int>[];
  for (var i = 0; i < csvRows.length; i++) {
    final cells = csvRows[i].cells;
    if (cells.length == 1 && cells[0].trim() == vehicleMarker) {
      vehicleIdx.add(i);
    }
  }

  var scope = csvRows;
  if (vehicleIdx.length > 1) {
    // Çok araçlı dosya: yalnız ilk "## Vehicle" ile ikincisi arasını al.
    scope = csvRows.sublist(vehicleIdx[0], vehicleIdx[1]);
    warnings.add('multiVehicleFirstOnly');
  }

  // Bölüm sınırlarını bul (isim + başlangıç indeksi).
  const sectionMarkers = {
    '## Vehicle',
    '## Log',
    '## CostCategories',
    '## Costs',
  };
  final markers = <MapEntry<String, int>>[];
  for (var i = 0; i < scope.length; i++) {
    final cells = scope[i].cells;
    if (cells.length == 1 && sectionMarkers.contains(cells[0].trim())) {
      markers.add(MapEntry(cells[0].trim(), i));
    }
  }

  List<String>? logHeader;
  List<CsvRow> logData = const [];
  List<String>? costCategoriesHeader;
  List<CsvRow> costCategoriesData = const [];
  List<String>? costsHeader;
  List<CsvRow> costsData = const [];

  for (var m = 0; m < markers.length; m++) {
    final name = markers[m].key;
    final startIdx = markers[m].value;
    final endIdx = m + 1 < markers.length ? markers[m + 1].value : scope.length;
    final headerIdx = startIdx + 1;
    if (headerIdx >= endIdx) continue; // bölümün header'ı yok
    final header = scope[headerIdx].cells;
    final data = scope.sublist(headerIdx + 1, endIdx);
    switch (name) {
      case '## Log':
        logHeader = header;
        logData = data;
      case '## CostCategories':
        costCategoriesHeader = header;
        costCategoriesData = data;
      case '## Costs':
        costsHeader = header;
        costsData = data;
    }
  }

  // --- CostCategories: CostTypeID -> AssetMaintenanceRecords.type anahtarı.
  final categoryRecordType = <String, String>{};
  if (costCategoriesHeader != null) {
    final idIdx = _indexOfExact(costCategoriesHeader, 'CostTypeID');
    final nameIdx = _indexOfExact(costCategoriesHeader, 'Name');
    if (idIdx != null && nameIdx != null) {
      for (final row in costCategoriesData) {
        final cells = row.cells;
        if (idIdx >= cells.length || nameIdx >= cells.length) continue;
        final id = cells[idIdx].trim();
        if (id.isEmpty) continue;
        categoryRecordType[id] = _classifyCostCategory(cells[nameIdx]);
      }
    }
  }

  // Birim tespiti: Log başlığındaki `Odo (mi)`/`Odo (km)` TÜM dosyanın
  // mesafe birimidir — Costs bölümünün yalın "Odo" kolonu da aynı birimi
  // taşır (mühür-öncesi düzeltme: mil dosyasında Costs.Odo çevrilmeden
  // km alanına yazılıyordu).
  var fileOdoIsMiles = false;
  if (logHeader != null) {
    final i = _indexOfPrefix(logHeader, 'Odo (');
    fileOdoIsMiles = i != null && logHeader[i].toLowerCase().contains('mi');
  }

  // --- Log → fuelRecord.
  if (logHeader != null) {
    final dataIdx = _indexOfExact(logHeader, 'Data');
    final odoIdx = _indexOfPrefix(logHeader, 'Odo (');
    final fuelIdx = _indexOfPrefix(logHeader, 'Fuel (');
    final priceIdx = _indexOfExact(logHeader, 'Price (optional)');
    final volumePriceIdx = _indexOfExact(logHeader, 'VolumePrice');
    final notesIdx = _indexOfExact(logHeader, 'Notes (optional)');

    final odoIsMiles = fileOdoIsMiles;
    final fuelUnitLabel = fuelIdx != null
        ? (logHeader[fuelIdx].toLowerCase().contains('gallon') ? 'gal' : 'L')
        : null;

    for (final row in logData) {
      final cells = row.cells;
      if (cells.length == 1 && cells[0].trim().isEmpty) continue; // boş satır

      final dateRaw = _cellAt(cells, dataIdx);
      final date = _tryParseFuelioDate(dateRaw ?? '');
      if (date == null) {
        errors.add(ImportRowError(line: row.line, reason: 'badDate'));
        continue;
      }

      final priceRaw = (_cellAt(cells, priceIdx) ?? '').trim();
      final fuelRaw = (_cellAt(cells, fuelIdx) ?? '').trim();
      final volumePriceRaw = (_cellAt(cells, volumePriceIdx) ?? '').trim();

      double? amount;
      if (priceRaw.isNotEmpty) {
        amount = double.tryParse(priceRaw);
      } else {
        final fuelVal = double.tryParse(fuelRaw);
        final volumeVal = double.tryParse(volumePriceRaw);
        if (fuelVal != null && volumeVal != null) {
          amount = fuelVal * volumeVal;
        }
      }

      double? odometerKm;
      String? mileageNote;
      final odoRaw = (_cellAt(cells, odoIdx) ?? '').trim();
      if (odoRaw.isNotEmpty) {
        final odoVal = double.tryParse(odoRaw);
        if (odoVal != null) {
          if (odoIsMiles) {
            odometerKm = odoVal * 1.60934;
            // v2 L-037 — dilden bağımsız dönüşüm notu (bkz. drivvo_parser).
            mileageNote = '$odoRaw mi \u2192 km';
          } else {
            odometerKm = odoVal;
          }
        }
      }

      final noteParts = <String>[];
      if (fuelRaw.isNotEmpty && fuelUnitLabel != null) {
        noteParts.add('$fuelRaw $fuelUnitLabel');
      }
      if (mileageNote != null) {
        noteParts.add(mileageNote);
      }
      final userNotes = (_cellAt(cells, notesIdx) ?? '').trim();
      if (userNotes.isNotEmpty) {
        noteParts.add(userNotes);
      }

      resultRows.add(
        ImportRow(
          kind: ImportRowKind.fuelRecord,
          recordType: 'fuel',
          date: date,
          sourceLine: row.line,
          amount: amount,
          odometerKm: odometerKm,
          note: noteParts.isEmpty ? null : noteParts.join(', '),
        ),
      );
    }
  }

  // --- Costs → costRecord.
  if (costsHeader != null) {
    final titleIdx = _indexOfExact(costsHeader, 'CostTitle');
    final dateIdx = _indexOfExact(costsHeader, 'Date');
    final odoIdx = _indexOfExact(costsHeader, 'Odo');
    final typeIdx = _indexOfExact(costsHeader, 'CostTypeID');
    final notesIdx = _indexOfExact(costsHeader, 'Notes');
    final costIdx = _indexOfExact(costsHeader, 'Cost');
    final isTemplateIdx = _indexOfExact(costsHeader, 'isTemplate');

    for (final row in costsData) {
      final cells = row.cells;
      if (cells.length == 1 && cells[0].trim().isEmpty) continue; // boş satır

      final isTemplateRaw = (_cellAt(cells, isTemplateIdx) ?? '0').trim();
      if (isTemplateRaw == '1') {
        continue; // şablon satırı — gerçek gider değil, sessiz atla
      }

      final dateRaw = _cellAt(cells, dateIdx);
      final date = _tryParseFuelioDate(dateRaw ?? '');
      if (date == null) {
        errors.add(ImportRowError(line: row.line, reason: 'badDate'));
        continue;
      }

      final odoRaw = (_cellAt(cells, odoIdx) ?? '').trim();
      double? odometerKm;
      String? costMileageNote;
      if (odoRaw.isNotEmpty) {
        final odoVal = double.tryParse(odoRaw);
        if (odoVal != null && odoVal != 0) {
          if (fileOdoIsMiles) {
            odometerKm = odoVal * 1.60934;
            // v2 L-037 — dilden bağımsız dönüşüm notu (bkz. drivvo_parser).
            costMileageNote = '$odoRaw mi \u2192 km';
          } else {
            odometerKm = odoVal;
          }
        }
      }

      final costRaw = (_cellAt(cells, costIdx) ?? '').trim();
      double? amount;
      if (costRaw.isNotEmpty) {
        amount = double.tryParse(costRaw);
        if (amount == null) {
          errors.add(ImportRowError(line: row.line, reason: 'badNumber'));
          continue;
        }
      }

      final typeRaw = (_cellAt(cells, typeIdx) ?? '').trim();
      final recordType = categoryRecordType[typeRaw] ?? 'other';

      final title = (_cellAt(cells, titleIdx) ?? '').trim();
      final notesRaw = (_cellAt(cells, notesIdx) ?? '').trim();
      final noteParts = <String>[
        if (title.isNotEmpty) title,
        ?costMileageNote,
        if (notesRaw.isNotEmpty) notesRaw,
      ];

      resultRows.add(
        ImportRow(
          kind: ImportRowKind.costRecord,
          recordType: recordType,
          date: date,
          sourceLine: row.line,
          amount: amount,
          odometerKm: odometerKm,
          note: noteParts.isEmpty ? null : noteParts.join(', '),
        ),
      );
    }
  }

  return ImportParseReport(
    format: 'fuelio',
    rows: resultRows,
    errors: errors,
    warnings: warnings,
  );
}

String? _cellAt(List<String> cells, int? idx) {
  if (idx == null || idx >= cells.length) return null;
  return cells[idx];
}

int? _indexOfExact(List<String> header, String name) {
  for (var i = 0; i < header.length; i++) {
    if (header[i].trim() == name) return i;
  }
  return null;
}

int? _indexOfPrefix(List<String> header, String prefix) {
  for (var i = 0; i < header.length; i++) {
    if (header[i].trim().startsWith(prefix)) return i;
  }
  return null;
}

final _fuelioDateOnly = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');
final _fuelioDateTime = RegExp(r'^(\d{4})-(\d{2})-(\d{2}) (\d{2}):(\d{2})$');

DateTime? _tryParseFuelioDate(String raw) {
  final s = raw.trim();
  var m = _fuelioDateOnly.firstMatch(s);
  if (m != null) {
    return DateTime(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    );
  }
  m = _fuelioDateTime.firstMatch(s);
  if (m != null) {
    return DateTime(
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
      int.parse(m.group(4)!),
      int.parse(m.group(5)!),
    );
  }
  return null;
}

/// Fuelio CostCategories.Name serbest metnini AssetMaintenanceRecords.type
/// anahtarına eşler (küçük-harf içerik testi, çeviri değil sınıflama).
String _classifyCostCategory(String name) {
  final lower = name.toLowerCase();
  if (lower.contains('servis') ||
      lower.contains('service') ||
      lower.contains('bakım') ||
      lower.contains('bakim')) {
    return 'service';
  }
  if (lower.contains('sigorta') || lower.contains('insurance')) {
    return 'insurance';
  }
  if (lower.contains('vergi') ||
      lower.contains('tax') ||
      lower.contains('mtv')) {
    return 'tax';
  }
  if (lower.contains('muayene') || lower.contains('inspection')) {
    return 'inspection';
  }
  if (lower.contains('lastik') || lower.contains('tire')) {
    return 'other';
  }
  return 'other';
}

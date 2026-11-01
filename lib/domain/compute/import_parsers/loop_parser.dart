/// v2 L6 WP1 — Loop Habit Tracker export parser (SAF Dart).
///
/// Loop export'u ZIP'tir; açma işi UI katmanında yapılır — buraya
/// yol→içerik haritası gelir. İki biçim desteklenir:
/// - Kök `Checkmarks.csv` (wide format): `Date,<Habit1>,<Habit2>,...` — sonda
///   fazladan virgül var, trailing boş kolon atılır.
/// - `NNN <Ad>/Checkmarks.csv` alt-dosyaları (long format):
///   `Date,Value,Notes`; habitName klasör adından "NNN " öneki soyularak
///   çıkarılır.
library;

import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/compute/import_parsers/csv_reader.dart';

/// Loop export'unu (dosya-yolu → içerik haritası) [ImportParseReport]'a çevirir.
ImportParseReport parseLoop(Map<String, String> files) {
  final errors = <ImportRowError>[];
  final resultRows = <ImportRow>[];

  final rootKey = files.keys.firstWhere(
    (k) => k == 'Checkmarks.csv',
    orElse: () => '',
  );

  if (rootKey.isNotEmpty) {
    _parseWideCheckmarks(files[rootKey]!, resultRows, errors);
  } else {
    for (final entry in files.entries) {
      const suffix = '/Checkmarks.csv';
      if (!entry.key.endsWith(suffix)) continue;
      final folderPath = entry.key.substring(
        0,
        entry.key.length - suffix.length,
      );
      final folderName = folderPath.contains('/')
          ? folderPath.substring(folderPath.lastIndexOf('/') + 1)
          : folderPath;
      final habitName = _stripHabitPrefix(folderName);
      _parseLongCheckmarks(entry.value, habitName, resultRows, errors);
    }
  }

  return ImportParseReport(
    format: 'loopHabits',
    rows: resultRows,
    errors: errors,
  );
}

final _habitPrefix = RegExp(r'^\d+\s+');

String _stripHabitPrefix(String folderName) =>
    folderName.replaceFirst(_habitPrefix, '');

void _parseWideCheckmarks(
  String content,
  List<ImportRow> rows,
  List<ImportRowError> errors,
) {
  final csvRows = readCsvRows(content);
  if (csvRows.isEmpty) return;

  final header = csvRows.first.cells;
  final habitCols = <int, String>{};
  for (var i = 1; i < header.length; i++) {
    final name = header[i].trim();
    if (name.isEmpty) continue; // trailing boş kolon
    habitCols[i] = name;
  }

  for (var r = 1; r < csvRows.length; r++) {
    final row = csvRows[r];
    final cells = row.cells;
    if (cells.length == 1 && cells[0].trim().isEmpty) continue; // boş satır

    final dateRaw = cells[0].trim();
    final date = DateTime.tryParse(dateRaw);
    if (date == null) {
      errors.add(ImportRowError(line: row.line, reason: 'badDate'));
      continue;
    }

    habitCols.forEach((colIdx, habitName) {
      if (colIdx >= cells.length) return;
      final done = _mapCheckmarkValue(cells[colIdx].trim());
      if (done == null) return; // NO/UNKNOWN/tanınmayan → üretme
      rows.add(
        ImportRow(
          kind: ImportRowKind.habitCheck,
          date: date,
          sourceLine: row.line,
          habitName: habitName,
          habitDone: done,
        ),
      );
    });
  }
}

void _parseLongCheckmarks(
  String content,
  String habitName,
  List<ImportRow> rows,
  List<ImportRowError> errors,
) {
  final csvRows = readCsvRows(content);
  if (csvRows.isEmpty) return;

  // Header: Date,Value,Notes — atla.
  for (var r = 1; r < csvRows.length; r++) {
    final row = csvRows[r];
    final cells = row.cells;
    if (cells.length == 1 && cells[0].trim().isEmpty) continue; // boş satır

    if (cells.length < 2) {
      errors.add(ImportRowError(line: row.line, reason: 'tooFewColumns'));
      continue;
    }

    final dateRaw = cells[0].trim();
    final date = DateTime.tryParse(dateRaw);
    if (date == null) {
      errors.add(ImportRowError(line: row.line, reason: 'badDate'));
      continue;
    }

    final done = _mapCheckmarkValue(cells[1].trim());
    if (done == null) continue; // NO/UNKNOWN/tanınmayan → üretme

    final note = cells.length > 2 ? cells[2].trim() : '';
    rows.add(
      ImportRow(
        kind: ImportRowKind.habitCheck,
        date: date,
        sourceLine: row.line,
        habitName: habitName,
        habitDone: done,
        note: note.isEmpty ? null : note,
      ),
    );
  }
}

/// Checkmark hücre değerini yapıldı/atlandı/üretme durumuna çevirir.
/// Yeni format: YES_MANUAL/YES_AUTO=done, SKIP=atlandı, NO/UNKNOWN=üretme.
/// Eski format (2025-06-26 öncesi ham int): 2|1=done, 3=atlandı, 0|-1=üretme.
bool? _mapCheckmarkValue(String raw) {
  switch (raw) {
    case 'YES_MANUAL':
    case 'YES_AUTO':
      return true;
    case 'SKIP':
      return false;
    case 'NO':
    case 'UNKNOWN':
      return null;
  }
  final n = int.tryParse(raw);
  if (n != null) {
    if (n == 2 || n == 1) return true;
    if (n == 3) return false;
    if (n == 0 || n == -1) return null;
  }
  return null;
}

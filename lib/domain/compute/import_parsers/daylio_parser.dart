/// v2 L6 WP1 — Daylio CSV parser (SAF Dart).
///
/// Daylio export'u tek CSV, 8 kolon:
/// `full_date,date,weekday,time,mood,activities,note_title,note`. Yalnız
/// `full_date` (ISO) güvenilir — `date`/`weekday` cihaz diline göre yerelleşir,
/// bu yüzden KULLANILMAZ.
library;

import 'package:lifeos/domain/compute/import_model.dart';
import 'package:lifeos/domain/compute/import_parsers/csv_reader.dart';

/// Daylio moodu 1-5 (Daylio'nun kendi ölçeği) — kullanıcı özel etiket
/// tanımlayabildiği için serbest metin gelir: trim + küçük-harf eşleme.
/// Önce [moodOverrides] denenir, sonra varsayılan harita.
const Map<String, int> _defaultMoodMap = {
  'awful': 1,
  'bad': 2,
  'meh': 3,
  'good': 4,
  'rad': 5,
};

/// Daylio dışa aktarımını [ImportParseReport]'a çevirir.
ImportParseReport parseDaylio(
  String content, {
  Map<String, int> moodOverrides = const {},
}) {
  final csvRows = readCsvRows(content);
  final errors = <ImportRowError>[];
  final resultRows = <ImportRow>[];

  // İlk satır header (full_date,date,weekday,time,mood,activities,note_title,note) — atla.
  for (var i = 1; i < csvRows.length; i++) {
    final row = csvRows[i];
    final cells = row.cells;
    if (cells.length == 1 && cells[0].trim().isEmpty) continue; // boş satır

    if (cells.length < 8) {
      errors.add(ImportRowError(line: row.line, reason: 'tooFewColumns'));
      continue;
    }

    final fullDateRaw = cells[0].trim();
    final date = DateTime.tryParse(fullDateRaw);
    if (date == null) {
      errors.add(ImportRowError(line: row.line, reason: 'badDate'));
      continue;
    }

    final moodRaw = cells[4].trim().toLowerCase();
    final mood = moodOverrides[moodRaw] ?? _defaultMoodMap[moodRaw];
    if (mood == null) {
      errors.add(ImportRowError(line: row.line, reason: 'unknownMood'));
      continue;
    }

    final activitiesRaw = cells[5].trim();
    final noteTitle = cells[6].trim();
    final noteBody = cells[7].trim();

    final noteParts = <String>[];
    final titleAndBody = [
      noteTitle,
      noteBody,
    ].where((s) => s.isNotEmpty).join(' ');
    if (titleAndBody.isNotEmpty) noteParts.add(titleAndBody);

    if (activitiesRaw.isNotEmpty) {
      final activities = activitiesRaw
          .split(RegExp(r'\s*\|\s*'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .join(', ');
      if (activities.isNotEmpty) {
        noteParts.add('aktiviteler: $activities');
      }
    }

    resultRows.add(
      ImportRow(
        kind: ImportRowKind.mood,
        mood: mood,
        date: date,
        sourceLine: row.line,
        note: noteParts.isEmpty ? null : noteParts.join(', '),
      ),
    );
  }

  return ImportParseReport(format: 'daylio', rows: resultRows, errors: errors);
}

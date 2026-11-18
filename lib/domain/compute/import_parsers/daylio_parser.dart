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

    final moodRawOriginal = cells[4].trim();
    final moodRaw = moodRawOriginal.toLowerCase();
    final mood = moodOverrides[moodRaw] ?? _defaultMoodMap[moodRaw];
    if (mood == null) {
      // mühür P1-2 — ham etiket (trim'li, orijinal harf durumuyla) UI'ın
      // mood-eşleme aşamasında kullanıcıya göstermesi için detail'e girer.
      errors.add(
        ImportRowError(
          line: row.line,
          reason: 'unknownMood',
          detail: moodRawOriginal,
        ),
      );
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
        // v2 L-037 — eskiden 'aktiviteler: ' TR öneki basılıyordu ve nota
        // KALICI yazılıyordu (10 dilde Türkçe). Köşeli parantezli liste
        // dilden bağımsızdır ve kullanıcının kendi etiket metnini korur.
        noteParts.add('[$activities]');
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

  // mühür P2 — aynı gün birden çok mood satırı varsa TEKLE: dosyada SON
  // görünen (dosyanın alt kısmındaki) satır kazanır. Daylio export'u genel
  // olarak yeni→eski sıralıdır; bu yüzden aynı-gün kümesinde dosyada en son
  // görünen satır, o günün kronolojik olarak İLK kaydına karşılık gelir —
  // ama kural basitçe "dosya sırasında en son görüneni tut"tur (Map
  // overwrite ile: konum korunur, değer son yazandan gelir).
  final byDay = <DateTime, ImportRow>{};
  var multiMoodCollapsed = false;
  for (final row in resultRows) {
    if (byDay.containsKey(row.date)) multiMoodCollapsed = true;
    byDay[row.date] = row;
  }
  final dedupedRows = byDay.values.toList();

  return ImportParseReport(
    format: 'daylio',
    rows: dedupedRows,
    errors: errors,
    warnings: multiMoodCollapsed ? const ['multiMoodDayCollapsed'] : const [],
  );
}

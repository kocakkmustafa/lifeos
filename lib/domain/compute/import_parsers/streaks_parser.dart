/// L2-159 — the CSV export of the Streaks habit app, read as habit marks.
///
/// Columns are found by their names (`entry_date`, `entry_type`, `title`,
/// optional `task_id`, `entry_timestamp`, `quantity`); their order may
/// change. `entry_date` (`yyyyMMdd`, or ISO) is the person's own day; the
/// time stamp is UTC and is never used to make a day.
///
/// Rule of this row: an unmarked day is no success. Only a mark the person
/// set (`*_manually`) is a mark. A row the app filled in itself (`*_auto`)
/// is counted `not_marked`, never a success and never a miss; a day the file
/// has no row for gives nothing at all. A type this reader does not know is
/// counted with its name.
library;

import 'package:lifeos/domain/compute/import_parsers/csv_reader.dart';

/// What one mark of the person says about a day.
abstract final class StreaksMark {
  static const done = 'done';
  static const missed = 'missed';
  static const skipped = 'skipped';
}

/// Whole-file errors: nothing of the file is taken.
abstract final class StreaksError {
  static const empty = 'empty_file';
  static const wrongFormat = 'wrong_format';
}

/// Reasons of one row that is no mark.
abstract final class StreaksReject {
  static const badDate = 'bad_date';
  static const tooFewColumns = 'too_few_columns';
  static const tooManyColumns = 'too_many_columns';
  static const noTask = 'no_task';

  /// Filled in by the app, not by the person: no success, no miss.
  static const notMarked = 'not_marked';
  static const unknownValue = 'unknown_value';
  static const badQuantity = 'bad_quantity';
}

/// One mark of the person.
class StreaksEntry {
  const StreaksEntry({
    required this.line,
    required this.day,
    required this.task,
    required this.taskId,
    required this.mark,
    required this.quantity,
    required this.timestamp,
    this.other = const {},
  });

  final int line;

  /// `yyyy-MM-dd`, the person's own day.
  final String day;

  /// The task's title as the file writes it.
  final String task;

  /// The task's id when the file has one, else ''.
  final String taskId;

  /// One of [StreaksMark].
  final String mark;

  /// The amount of a counted or timed task, null when the file has none.
  final double? quantity;

  /// The row's time stamp as written ('' when none); part of what makes the
  /// row, never read as a day.
  final String timestamp;

  /// Every other named column of the row, kept as written.
  final Map<String, String> other;
}

class StreaksRowReject {
  const StreaksRowReject(this.line, this.reason, {this.detail, this.day});
  final int line;
  final String reason;
  final String? detail;

  /// The row's day when it has a real one (the period is asked of it).
  final String? day;
}

class StreaksParse {
  const StreaksParse({
    this.entries = const [],
    this.rejects = const [],
    this.error,
  });
  final List<StreaksEntry> entries;
  final List<StreaksRowReject> rejects;
  final String? error;
}

const _verbs = {
  'completed': StreaksMark.done,
  'missed': StreaksMark.missed,
  'skipped': StreaksMark.skipped,
};

final _compactDay = RegExp(r'^(\d{4})(\d{2})(\d{2})$');
final _isoDay = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

/// `yyyy-MM-dd` of a `yyyyMMdd` or ISO day; null when it is no real day.
String? streaksDay(String raw) {
  final t = raw.trim();
  final m = _compactDay.firstMatch(t) ?? _isoDay.firstMatch(t);
  if (m == null) return null;
  final y = int.parse(m.group(1)!);
  final mo = int.parse(m.group(2)!);
  final d = int.parse(m.group(3)!);
  final dt = DateTime(y, mo, d);
  if (dt.year != y || dt.month != mo || dt.day != d) return null;
  return '${m.group(1)}-${m.group(2)}-${m.group(3)}';
}

StreaksParse parseStreaks(String text) {
  final lines = readCsvRows(
    text,
  ).where((l) => l.cells.any((c) => c.trim().isNotEmpty)).toList();
  if (lines.isEmpty) return const StreaksParse(error: StreaksError.empty);
  final head = [for (final h in lines.first.cells) h.trim().toLowerCase()];
  final dayCol = head.indexOf('entry_date');
  final typeCol = head.indexOf('entry_type');
  final titleCol = head.indexOf('title');
  final idCol = head.indexOf('task_id');
  final stampCol = head.indexOf('entry_timestamp');
  final qtyCol = head.indexOf('quantity');
  if (dayCol < 0 || typeCol < 0 || (titleCol < 0 && idCol < 0)) {
    return const StreaksParse(error: StreaksError.wrongFormat);
  }
  final used = {dayCol, typeCol, titleCol, idCol, stampCol, qtyCol};
  final need = [dayCol, typeCol].reduce((a, b) => a > b ? a : b);
  String cell(List<String> c, int i) =>
      i < 0 || i >= c.length ? '' : c[i].trim();

  final entries = <StreaksEntry>[];
  final rejects = <StreaksRowReject>[];
  for (final l in lines.skip(1)) {
    final c = l.cells;
    if (c.length <= need) {
      rejects.add(StreaksRowReject(l.line, StreaksReject.tooFewColumns));
      continue;
    }
    // A cell past the header (a title with a comma, not quoted) would shift
    // the row: counted, never read.
    if (c.skip(head.length).any((x) => x.trim().isNotEmpty)) {
      rejects.add(StreaksRowReject(l.line, StreaksReject.tooManyColumns));
      continue;
    }
    final day = streaksDay(c[dayCol]);
    if (day == null) {
      rejects.add(
        StreaksRowReject(
          l.line,
          StreaksReject.badDate,
          detail: c[dayCol].trim(),
        ),
      );
      continue;
    }
    final task = cell(c, titleCol);
    final taskId = cell(c, idCol);
    if (task.isEmpty && taskId.isEmpty) {
      rejects.add(StreaksRowReject(l.line, StreaksReject.noTask, day: day));
      continue;
    }
    final name = task.isEmpty ? taskId : task;
    final type = c[typeCol].trim().toLowerCase();
    final cut = type.lastIndexOf('_');
    final verb = cut < 0 ? type : type.substring(0, cut);
    final how = cut < 0 ? '' : type.substring(cut + 1);
    final mark = _verbs[verb];
    if (mark != null && how == 'auto') {
      rejects.add(
        StreaksRowReject(
          l.line,
          StreaksReject.notMarked,
          detail: '$name: $type',
          day: day,
        ),
      );
      continue;
    }
    if (mark == null || how != 'manually') {
      rejects.add(
        StreaksRowReject(
          l.line,
          StreaksReject.unknownValue,
          detail: '$name: ${c[typeCol].trim()}',
          day: day,
        ),
      );
      continue;
    }
    final rawQty = cell(c, qtyCol);
    double? qty;
    if (rawQty.isNotEmpty) {
      qty = double.tryParse(
        rawQty.contains('.') ? rawQty : rawQty.replaceFirst(',', '.'),
      );
      if (qty == null || qty.isNaN || qty.isInfinite || qty < 0) {
        rejects.add(
          StreaksRowReject(
            l.line,
            StreaksReject.badQuantity,
            detail: '$name: $rawQty',
            day: day,
          ),
        );
        continue;
      }
    }
    entries.add(
      StreaksEntry(
        line: l.line,
        day: day,
        task: name,
        taskId: taskId,
        mark: mark,
        quantity: qty,
        timestamp: cell(c, stampCol),
        other: {
          for (var i = 0; i < head.length && i < c.length; i++)
            if (head[i].isNotEmpty &&
                !used.contains(i) &&
                c[i].trim().isNotEmpty)
              head[i]: c[i].trim(),
        },
      ),
    );
  }
  return StreaksParse(entries: entries, rejects: rejects);
}

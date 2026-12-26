import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/features/brain/data/brain_owner_move.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/story_day_cells.dart';

/// L2-022: what the guest's unfinished erases make of the day cells before
/// they move, by the rules `CaptureRecordEraser` uses when it resumes an
/// erase. The intent itself stays with the guest, whose own rows it still has
/// to clean; only the cell must not reach the account uncorrected.
///
///  * mood: the cell the person erased goes; one written again later, or one
///    that carries the person's own words, stays;
///  * water and sleep: the cell is recomputed from the quick entries left
///    without the erased one, and goes when none is left.
///
/// Expense, income and lab erases touch no cell that moves.
/// [healthRows] are the guest's stored health rows by record id.
BrainPendingErase guestPendingErase(
  List<CaptureEraseIntent> intents,
  Map<String, Map<dynamic, dynamic>> healthRows,
) {
  final moods = <String, Set<int?>>{};
  final days = <String, String>{};
  final erasing = <String>{};
  for (final x in intents) {
    if (x.entryId case final id?) erasing.add(id);
    switch (x.kind) {
      case 'mood' when x.step < 1:
        (moods['mood:${x.day}'] ??= {}).add(x.cellRev);
      case 'water':
        days['water:${x.day}'] = 'hydration_ml';
      case 'sleep':
        days['sleep:${x.day}'] = 'sleep_tst_min';
    }
  }

  List<Map<dynamic, dynamic>> left(String day, String tracker) => [
    for (final MapEntry(:key, :value) in healthRows.entries)
      if (!erasing.contains(key) &&
          value['source'] == _quick &&
          value['trackerType'] == tracker &&
          '${value['date']}'.split('T').first == day)
        value,
  ]..sort((a, b) => '${a['createdAt']}'.compareTo('${b['createdAt']}'));

  return (cell) {
    if (cell.data['source'] != _quick) return cell;
    if (moods[cell.id] case final revisions?) {
      final erased =
          revisions.contains(cell.recordedAt.millisecondsSinceEpoch) &&
          !_hasUserText(cell);
      return erased ? null : cell;
    }
    final tracker = days[cell.id];
    if (tracker == null) return cell;
    // L2-100: a sleep day told in a story is not the erased entry's.
    final share = storyShareOf(cell);
    if (tracker != 'hydration_ml' && share != 0) return cell;
    final rows = left(cell.id.substring(cell.id.indexOf(':') + 1), tracker);
    double value(Map<dynamic, dynamic> row) =>
        (row['value'] as num?)?.toDouble() ?? 0;
    final corrected = tracker == 'hydration_ml'
        ? rows.fold<double>(share, (sum, row) => sum + value(row))
        : rows.isEmpty
        ? 0.0
        : value(rows.last) / 60;
    if ((rows.isEmpty && share == 0) ||
        (tracker == 'hydration_ml' && corrected <= 1e-6)) {
      return null;
    }
    return cell.copyWith(data: {...cell.data, 'value': corrected});
  };
}

const _quick = 'quick_capture';

bool _hasUserText(Cell cell) => ['note', 'gratitude', 'factors'].any((key) {
  final value = cell.data[key];
  return value is String
      ? value.trim().isNotEmpty
      : value is List && value.isNotEmpty;
});

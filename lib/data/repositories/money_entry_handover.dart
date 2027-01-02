/// L2-229 — the day's list of money (`finance_daily_entries`) beside the
/// table `finance_transactions`, as the handover of the money entries reads
/// it: which entries stand in both, which in one alone, and whether anything
/// is under way that the handover has to wait for. Only reads. A reason names
/// an entry by its source ref, never a value of it.
library;

import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/storage/finance_entry_write_lock.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/legacy_copy_sources.dart';
import 'package:lifeos/data/repositories/money_entry_rows.dart';
import 'package:lifeos/data/repositories/write/finance_story_expense_store.dart'
    show financeStoryDayOf;
import 'package:lifeos/domain/migration/legacy_copy_plan.dart';
import 'package:lifeos/domain/repositories/write/finance_write_repository.dart'
    show isFinanceImportTxId;

/// The rows of the day's list of one owner, compared with their movements.
final class MoneyDayList {
  MoneyDayList._(this._besides, this.alone);

  /// Row id → what the record holds beside the columns.
  final Map<String, Map<String, Object?>> _besides;

  /// The entries without a movement, as rows of the table would be.
  final List<LegacyCopyValue> alone;

  Map<String, Object?> besideOf(String rowId) => _besides[rowId] ?? const {};

  static const entriesBox = 'finance_daily_entries';
  static const journalBox = 'finance_bridge_journal';
  static const _prefix = 'hive/$entriesBox/';

  /// Reads the list of [owner] in the handover's transaction, after its first
  /// statement: a writer takes the lock of its entry before it asks the
  /// mark, so one that began earlier still holds it and a later one waits.
  /// Throws [MoneyEntriesWait] with the reason when the family has to stay on
  /// the old store for now.
  static Future<MoneyDayList> read(
    AppDatabase db,
    String owner,
    List<LegacyCopySource> sources,
  ) async {
    if (FinanceEntryWriteLock.anyHeld) {
      throw const MoneyEntriesWait('an entry is being written');
    }
    final table = {
      for (final r in await (db.select(
        db.financeTransactions,
      )..where((t) => t.ownerRef.equals(owner))).get())
        r.id: r,
    };
    for (final v in await _valuesOf(
      journalBox,
      Hive.isBoxOpen(journalBox) ? Hive.box<Map>(journalBox) : null,
      sources,
    )) {
      if (v.ownerRef != owner) continue;
      final row = v.value;
      if (row is! Map) throw MoneyEntriesWait('${v.sourceRef}: not readable');
      // What was written and not finished: the repair of the next start ends
      // it, then the handover is tried again.
      if (row['state'] == 'pending' ||
          row['kind'] == 'follow' ||
          row['kind'] == 'import') {
        throw MoneyEntriesWait('${v.sourceRef}: not finished');
      }
    }
    final besides = <String, Map<String, Object?>>{};
    final alone = <LegacyCopyValue>[];
    final listed = <String>{};
    for (final v in await _valuesOf(
      entriesBox,
      Hive.isBoxOpen(entriesBox) ? Hive.box<Map>(entriesBox) : null,
      sources,
    )) {
      if (v.ownerRef != owner) continue;
      Never wait(String why) => throw MoneyEntriesWait('${v.sourceRef}: $why');
      final e = v.value;
      if (e is! Map) wait('not readable');
      final id = e['id'];
      if (id is! String || id.isEmpty || v.sourceRef != '${_prefix}s:$id') {
        wait('its key is not its id');
      }
      if (e.containsKey('_manualFinanceV1')) {
        final manual = e['_manualFinanceV1'];
        final state = manual is Map ? manual['state'] : null;
        if (state != 'complete' && state != 'superseded') {
          wait('a manual entry that is not finished');
        }
      }
      // As the list shows an entry of an old build.
      final type = e['type'] ?? 'expense';
      final amount = e['amount'] ?? 0;
      final category = e['category'];
      final note = e['note'];
      final asset = e['targetAssetId'];
      final day = _dayOf(e['date']);
      if (day == null ||
          type is! String ||
          amount is! num ||
          !amount.isFinite ||
          category is! String? ||
          note is! String? ||
          asset is! String?) {
        wait('not readable');
      }
      listed.add(id);
      final row = table[id];
      if (row == null) {
        if (isFinanceImportTxId(id) || financeStoryDayOf(id) != null) {
          wait('its movement was taken back');
        }
        final made = DateTime.tryParse('${e['createdAt']}');
        if (made == null) wait('no creation time');
        final at = made.millisecondsSinceEpoch ~/ 1000;
        besides[id] = {
          MoneyEntryRows.onlyInField: MoneyEntryRows.onlyDay,
          MoneyEntryRows.targetAssetField: ?asset,
        };
        alone.add(
          LegacyCopyValue(
            sourceRef: v.sourceRef,
            entry: legacyDriftEntry('finance_transactions')!,
            ownerRef: owner,
            value: <String, Object?>{
              'owner_ref': owner,
              'id': id,
              'date': day,
              'type': type,
              'amount': amount.toDouble(),
              'category': _category(category),
              'note': note ?? '',
              'created_at': at,
              'updated_at': at,
              'deleted_at': null,
            },
          ),
        );
        continue;
      }
      if (row.deletedAt != null) wait('its movement is deleted');
      final other = [
        if (row.date != day) 'day',
        if (row.type != type) 'type',
        if (row.amount != amount) 'amount',
        if (_category(row.category) != _category(category)) 'category',
        if (row.note != (note ?? '')) 'note',
      ];
      if (other.isNotEmpty) {
        wait('differs from its movement: ${other.join(', ')}');
      }
      if (asset != null) {
        besides[id] = {MoneyEntryRows.targetAssetField: asset};
      }
    }
    for (final row in table.values) {
      // A row of a file or a story stands in the list as soon as its day is
      // opened; any other one the list does not have was never shown there.
      if (listed.contains(row.id) ||
          row.deletedAt != null ||
          isFinanceImportTxId(row.id) ||
          financeStoryDayOf(row.id) != null) {
        continue;
      }
      besides[row.id] = {
        MoneyEntryRows.onlyInField: MoneyEntryRows.onlyMovements,
      };
    }
    return MoneyDayList._(besides, alone);
  }

  static String _category(String? c) => c == null || c.isEmpty ? 'general' : c;

  static String? _dayOf(Object? date) {
    final d = date is String ? DateTime.tryParse(date) : null;
    if (d == null) return null;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${d.year.toString().padLeft(4, '0')}-${two(d.month)}-${two(d.day)}';
  }

  /// Every value of the box [name] as it is now: of the open box, else as
  /// the copy of this handover read it.
  static Future<List<LegacyCopyValue>> _valuesOf(
    String name,
    Box<Map>? open,
    List<LegacyCopySource> sources,
  ) async {
    final source = open != null
        ? HiveBoxCopySource(open)
        : sources
              .where((s) => s.store == 'hive' && s.name == name)
              .firstOrNull;
    if (source == null) return const [];
    final out = <LegacyCopyValue>[];
    String? after;
    while (true) {
      final page = await source.read(after: after, limit: 500);
      out.addAll(page.values);
      if (page.done || page.lastKey == null) return out;
      after = page.lastKey;
    }
  }
}

/// The money entries stay on the old store for now.
final class MoneyEntriesWait implements Exception {
  const MoneyEntriesWait(this.reason);

  /// One line, names no value of the person.
  final String reason;
  @override
  String toString() => 'MoneyEntriesWait($reason)';
}

/// L2-044 — writer families of the brain and the remaining Drift writes
/// (contract `requests/L2-038.md` section 5). Only the L2-044 session edits
/// this file.
library;

import 'package:drift/drift.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/write/brain_rows.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/data/repositories/write/health_entry_writes.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';

/// Kinds of this family. Hive and brain kinds, never a `TxFamily` name.
abstract final class Kinds044 {
  static const healthEntry = kHealthEntryKind;
  static const brainCell = BrainKinds.cell;
  static const brainEdge = BrainKinds.edge;
  static const brainVector = BrainKinds.vector;

  /// The day summary row of one owner and date.
  static const dailyEntry = 'daily_entry';

  /// The alignment of one owner and date.
  static const dailyAlignment = 'daily_alignment';

  /// The closed day's status of one date (no owner column).
  static const dailyStatus = 'daily_status';

  static const _dailyEntry = 'daily_entries:';
  static const _dailyAlignment = 'daily_alignment_logs:';
  static const _dailyStatus = 'daily_status:';

  static String dailyEntryId(String scope, String date) =>
      '$_dailyEntry${_enc(scope, date)}';
  static String dailyAlignmentId(String scope, String date) =>
      '$_dailyAlignment${_enc(scope, date)}';
  static String dailyStatusId(String date) => '$_dailyStatus$date';

  static String _enc(String a, String b) =>
      '${Uri.encodeComponent(a)}/${Uri.encodeComponent(b)}';

  static (String, String)? _pair(String id, String prefix) {
    if (!id.startsWith(prefix)) return null;
    final parts = id.substring(prefix.length).split('/');
    if (parts.length != 2) return null;
    try {
      final a = Uri.decodeComponent(parts[0]);
      final b = Uri.decodeComponent(parts[1]);
      return a.isEmpty || b.isEmpty ? null : (a, b);
    } on Object {
      return null;
    }
  }
}

List<TxFamily> families044(AppDatabase db) => [
  _DayRowsFamily<$DailyEntriesTable, DailyEntryData>(
    Kinds044.dailyEntry,
    db,
    db.dailyEntries,
    DailyEntryData.fromJson,
    (id) {
      final key = Kinds044._pair(id, Kinds044._dailyEntry);
      if (key == null) return null;
      return db.dailyEntries.date.equals(key.$2) &
          OwnerAtWrite(key.$1).owns(db.dailyEntries);
    },
  ),
  _DayRowsFamily<$DailyAlignmentLogsTable, DailyAlignmentLogData>(
    Kinds044.dailyAlignment,
    db,
    db.dailyAlignmentLogs,
    DailyAlignmentLogData.fromJson,
    (id) {
      final key = Kinds044._pair(id, Kinds044._dailyAlignment);
      if (key == null) return null;
      return db.dailyAlignmentLogs.date.equals(key.$2) &
          OwnerAtWrite(key.$1).owns(db.dailyAlignmentLogs);
    },
  ),
  _DayRowsFamily<$DailyStatusTable, DailyStatusEntryData>(
    Kinds044.dailyStatus,
    db,
    db.dailyStatus,
    DailyStatusEntryData.fromJson,
    (id) {
      if (!id.startsWith(Kinds044._dailyStatus)) return null;
      final date = id.substring(Kinds044._dailyStatus.length);
      return date.isEmpty ? null : db.dailyStatus.date.equals(date);
    },
  ),
];

/// The rows of one record (one owner and day) as one state; `restore`
/// puts exactly those rows back. The owner condition is part of the
/// record's rows, so a row of another owner is never read or touched. It is
/// the writers' own condition (`OwnerAtWrite.owns`, with the rows without an
/// owner for the one who owns them), so a row a write takes over is part of
/// the prior state and an undo puts it back as it was.
class _DayRowsFamily<T extends Table, D extends Insertable<D>>
    implements TxFamily {
  _DayRowsFamily(this.kind, this._db, this._table, this._fromJson, this._where);

  @override
  final String kind;
  final AppDatabase _db;
  final TableInfo<T, D> _table;
  final D Function(Map<String, dynamic> json) _fromJson;
  final Expression<bool>? Function(String recordId) _where;

  GeneratedColumn<String> get _id =>
      _table.columnsByName['id']! as GeneratedColumn<String>;

  Future<List<D>> _rows(String recordId) async {
    final w = _where(recordId);
    if (w == null) return const [];
    return (_db.select(_table)
          ..where((_) => w)
          ..orderBy([(_) => OrderingTerm(expression: _id)]))
        .get();
  }

  @override
  Future<Map<String, Object?>?> read(String recordId) async {
    final rows = await _rows(recordId);
    if (rows.isEmpty) return null;
    return {
      'rows': [for (final r in rows) (r as DataClass).toJson()],
    };
  }

  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    if (_where(recordId) == null) {
      throw ArgumentError.value(recordId, 'recordId');
    }
    for (final r in await _rows(recordId)) {
      final id = (r as DataClass).toJson()['id']! as String;
      await (_db.delete(_table)..where((_) => _id.equals(id))).go();
    }
    final rows = state?['rows'];
    if (rows is! List) return;
    for (final r in rows) {
      await _db
          .into(_table)
          .insert(_fromJson(Map<String, dynamic>.from(r as Map)));
    }
  }
}

/// Puts the L2-044 data executors in front of [others] in the gate's chain
/// (called once by `WriteGateRuntime.forDatabase`; Recovery and undo use the
/// same chain): health day entries (Box<Map>, key `<scope>::<id>`) and the
/// brain's rows (`BrainRows.bound`).
StoreExecutor wrapExecutor044(
  StoreExecutor others, {
  HealthBoxOpener? openHealthBox,
}) => HealthEntryHiveExecutor(
  others: BrainRowsExecutor(others: others),
  openBox: openHealthBox ?? _openMapBox,
);

Future<Box<Map>> _openMapBox(String name) => Hive.isBoxOpen(name)
    ? Future.value(Hive.box<Map>(name))
    : EncryptedBoxOpener.open<Map>(name);

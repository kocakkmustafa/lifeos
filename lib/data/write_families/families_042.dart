/// L2-042 — writer families of routine, education and asset (contract
/// `requests/L2-038.md` section 5). Only the L2-042 session edits this file.
///
/// Each family reads and restores ONE record as plain JSON (the data class's
/// own `toJson`/`fromJson`). A record whose change touches several rows at
/// once (an asset with its records and reminders, the runs of one program,
/// the weekly study plan, one health day) is one record here, so a cut, an
/// undo and the check for a later write see all of its rows together. The
/// gate calls `read` inside its transaction before and after the writer's
/// change and `restore` only for an undo; owner checks stay in the writers
/// and in the undo's owner key.
library;

import 'package:drift/drift.dart';

import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/repositories/write/owned_gate_write.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';

/// Kinds of the family (journal column `kind`).
abstract final class Kinds042 {
  static const routine = 'routine';
  static const routineLog = 'routine_log';

  /// All runs (enrollments) of one program of one owner.
  static const programRuns = 'program_runs';
  static const course = 'course';
  static const studyLog = 'study_log';
  static const studyProgram = 'study_program';

  /// A course with its sessions and plan rows as ONE record (record id = the
  /// course id): the story's first session of a new course (L2-074).
  static const studyCourseStart = 'study_course_start';

  /// The weekly study plan of one owner (all its weekly rows).
  static const studyWeekPlan = 'study_week_plan';
  static const educationProfile = 'education_profile';

  /// An asset with its maintenance records and reminders.
  static const asset = 'physical_asset';
  static const assetRecord = 'asset_maintenance';
  static const assetReminder = 'asset_reminder';

  /// The health row of one day of one owner (unique per owner and date).
  static const healthDay = 'health_day';

  /// Day bucket of the weekly study plan rows.
  static const weeklyBucket = 'weekly';

  static const educationProfilePrefix = 'education_profiles:';

  static String programRunsId(String scope, String programId) =>
      'program_runs:${_pair(scope, programId)}';
  static String studyWeekPlanId(String scope) =>
      'study_week_plan:${Uri.encodeComponent(scope)}';
  static String healthDayId(String scope, String date) =>
      'health_daily_logs:${_pair(scope, date)}';

  static String _pair(String a, String b) =>
      '${Uri.encodeComponent(a)}/${Uri.encodeComponent(b)}';

  /// The two parts of an id after [prefix], or null.
  static (String, String)? parsePair(String id, String prefix) {
    if (!id.startsWith(prefix)) return null;
    final parts = id.substring(prefix.length).split('/');
    if (parts.length != 2) return null;
    try {
      final a = Uri.decodeComponent(parts[0]);
      final b = Uri.decodeComponent(parts[1]);
      return a.isEmpty || b.isEmpty ? null : (a, b);
    } on Object {
      // ArgumentError (bad escape) or FormatException (bad UTF-8).
      return null;
    }
  }

  static String? parseScope(String id, String prefix) {
    if (!id.startsWith(prefix)) return null;
    try {
      final s = Uri.decodeComponent(id.substring(prefix.length));
      return s.isEmpty || s.contains('/') ? null : s;
    } on Object {
      // ArgumentError (bad escape) or FormatException (bad UTF-8).
      return null;
    }
  }
}

List<TxFamily> families042(AppDatabase db) => [
  _RowFamily<$RoutinesTable, RoutineData>(
    Kinds042.routine,
    db,
    db.routines,
    RoutineData.fromJson,
    children: [(db.routineLogs, 'routine_id')],
  ),
  _RowFamily<$RoutineLogsTable, RoutineLogData>(
    Kinds042.routineLog,
    db,
    db.routineLogs,
    RoutineLogData.fromJson,
  ),
  _RowFamily<$CoursesTable, CourseData>(
    Kinds042.course,
    db,
    db.courses,
    CourseData.fromJson,
    children: [
      (db.studyDailyLogs, 'course_id'),
      (db.studyPrograms, 'course_id'),
    ],
  ),
  _RowFamily<$StudyDailyLogsTable, StudyDailyLogData>(
    Kinds042.studyLog,
    db,
    db.studyDailyLogs,
    StudyDailyLogData.fromJson,
  ),
  _RowFamily<$StudyProgramsTable, StudyProgramData>(
    Kinds042.studyProgram,
    db,
    db.studyPrograms,
    StudyProgramData.fromJson,
  ),
  _RowFamily<$EducationProfilesTable, EducationProfileData>(
    Kinds042.educationProfile,
    db,
    db.educationProfiles,
    EducationProfileData.fromJson,
    keyColumn: 'user_id',
    prefix: Kinds042.educationProfilePrefix,
  ),
  _MovedRowFamily<$AssetMaintenanceRecordsTable, AssetMaintenanceRecordData>(
    Kinds042.assetRecord,
    db,
    db.assetMaintenanceRecords,
    AssetMaintenanceRecordData.fromJson,
  ),
  _MovedRowFamily<$AssetRemindersTable, AssetReminderData>(
    Kinds042.assetReminder,
    db,
    db.assetReminders,
    AssetReminderData.fromJson,
  ),
  _AssetFamily(db),
  _StudyCourseStartFamily(db),
  _ProgramRunsFamily(db),
  _StudyWeekPlanFamily(db),
  _HealthDayFamily(db),
];

/// A study session without a note reads as before the note came (local
/// schema 29), so what was written before the update can still be undone.
Map<String, Object?> _json(DataClass d) {
  final json = d.toJson();
  if (d is StudyDailyLogData && d.note == null) json.remove('note');
  return json;
}

/// The gate's own read of ONE record, whatever its owner: [TxFamily.read]
/// and [TxFamily.restore] run inside the gate's transaction and must see the
/// record as it is, so that the gate compares its owner key with the
/// write's or the undo's (`kTxOwnerField`, [_ownerMark]). Only the families
/// below use these two; a writer reads through `selectOf`.
SimpleSelectStatement<T, D> _recordSelect<T extends Table, D>(
  AppDatabase db,
  TableInfo<T, D> table,
) => db.select(table);

DeleteStatement<T, D> _recordDelete<T extends Table, D>(
  AppDatabase db,
  TableInfo<T, D> table,
) => db.delete(table);

/// Key of the owner the record belongs to NOW, kept in the read state next
/// to the row's own fields. A row without a named owner (`''`, or a table
/// without an owner column) belongs to whoever owns the device's bare
/// records, and a child row to its parent's owner. When the first account
/// takes the bare records over, or a parent changes hands, the state differs
/// from the written one and an undo of the earlier owner is refused as a
/// later change: it would remove or put back a row of the new owner.
const _ownerMark = '_owner_now';

/// Owner key of the device's bare records; '?' when `app_meta` cannot be
/// read (then nobody owns them, as [OwnedBox.ownsBare] says).
String _bareOwner() {
  final meta = HiveService.readAppMeta();
  if (meta == null) return '?';
  return FinanceOwnerRefs.forScope(
    GuestDataClaim.ownerOf(meta) ?? ScopeService.guestScope,
  );
}

String _effective(String ref) => ref.isEmpty ? _bareOwner() : ref;

/// [_ownerMark] and [_effective] for the gate families of other rows (the
/// same rule, kept in one place).
const kTxOwnerNowField = _ownerMark;
String txOwnerNow(String ref) => _effective(ref);

Future<String?> _ownerNow(
  AppDatabase db,
  String table,
  String keyColumn,
  String key,
) async {
  if (OwnedRows.archive.contains(table)) return _bareOwner();
  final child = OwnedRows.children[table];
  final sql = child == null
      ? 'SELECT "${OwnedRows.column}" AS o FROM "$table" '
            'WHERE "$keyColumn" = ?'
      : 'SELECT p."${OwnedRows.column}" AS o FROM "${child.parent}" p '
            'JOIN "$table" c ON p."id" = c."${child.key}" '
            'WHERE c."$keyColumn" = ?';
  final row = await db
      .customSelect(sql, variables: [Variable.withString(key)])
      .getSingleOrNull();
  final ref = row?.read<String?>('o');
  return ref == null ? null : _effective(ref);
}

/// One row of a table with a text `id` primary key.
class _RowFamily<T extends Table, D extends Insertable<D>> implements TxFamily {
  _RowFamily(
    this.kind,
    this._db,
    this._table,
    this._fromJson, {
    this.children = const [],
    this.keyColumn = 'id',
    this.prefix = '',
  });

  @override
  final String kind;
  final AppDatabase _db;
  final TableInfo<T, D> _table;
  final D Function(Map<String, dynamic> json) _fromJson;

  /// Child tables and their column with this row's id: an undo that would
  /// remove the row while a child points at it is refused (contract, change
  /// of 16:30, rule d).
  final List<(TableInfo<Table, dynamic>, String)> children;

  /// Primary key column (text) and the part of the record id before it.
  final String keyColumn;
  final String prefix;

  GeneratedColumn<String> get _id =>
      _table.columnsByName[keyColumn]! as GeneratedColumn<String>;

  String? _key(String recordId) =>
      recordId.startsWith(prefix) && recordId.length > prefix.length
      ? recordId.substring(prefix.length)
      : null;

  @override
  Future<Map<String, Object?>?> read(String recordId) async {
    final key = _key(recordId);
    if (key == null) return null;
    final row = await (_db.select(
      _table,
    )..where((_) => _id.equals(key))).getSingleOrNull();
    if (row == null) return null;
    return {
      ..._json(row as DataClass),
      _ownerMark: await _ownerNow(_db, _table.actualTableName, keyColumn, key),
    };
  }

  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    final key = _key(recordId);
    if (key == null) throw ArgumentError.value(recordId, 'recordId');
    if (state == null) {
      for (final (child, column) in children) {
        final rows = await _db
            .customSelect(
              'SELECT 1 FROM "${child.actualTableName}" '
              'WHERE "$column" = ? LIMIT 1',
              variables: [Variable.withString(key)],
              readsFrom: {child},
            )
            .get();
        if (rows.isNotEmpty) {
          throw StateError('$kind has rows that point at it');
        }
      }
    }
    if (state == null) {
      await (_db.delete(_table)..where((_) => _id.equals(key))).go();
      return;
    }
    // One statement: rows that point at this one stay valid (a delete
    // before the insert would fail on their foreign key).
    await _db
        .into(_table)
        .insert(
          _fromJson(Map.of(state)..remove(_ownerMark)),
          mode: InsertMode.insertOrReplace,
        );
  }
}

/// A row that is a record once its owner was handed over (L2-229). Its state
/// has the same form in both stores, so a write made before the handover can
/// still be undone after it, in the store that counts now.
class _MovedRowFamily<T extends Table, D extends Insertable<D>>
    extends _RowFamily<T, D>
    implements OwnedTxFamily {
  _MovedRowFamily(super.kind, super._db, super._table, super._fromJson);

  late final SingleStoreRows<T, D> _records = SingleStoreRows(_db, _table);

  @override
  Future<Map<String, Object?>?> readOf(String ownerRef, String recordId) async {
    if (!await _records.holds(ownerRef)) return read(recordId);
    final row = await _records.byId(ownerRef, recordId);
    return row == null
        ? null
        : {..._json(row as DataClass), _ownerMark: ownerRef};
  }

  @override
  Future<void> restoreOf(
    String ownerRef,
    String recordId,
    Map<String, Object?>? state,
  ) async {
    if (!await _records.holds(ownerRef)) return restore(recordId, state);
    await _records.put(
      ownerRef,
      recordId,
      state == null ? null : _fromJson(Map.of(state)..remove(_ownerMark)),
    );
  }
}

List<Map<String, dynamic>> _list(Object? v) => [
  if (v is List)
    for (final r in v) Map<String, dynamic>.from(r as Map),
];

/// An asset with all its maintenance records and reminders:
/// `{"asset": {...}, "records": [...], "reminders": [...]}` ordered by id,
/// or null when none of it exists. For an owner handed over to the record
/// store (L2-229) the same state is read from and put back to the records.
class _AssetFamily implements OwnedTxFamily {
  _AssetFamily(this._db)
    : _assets = SingleStoreRows(_db, _db.physicalAssets),
      _records = SingleStoreRows(_db, _db.assetMaintenanceRecords),
      _reminders = SingleStoreRows(_db, _db.assetReminders);
  final AppDatabase _db;
  final SingleStoreRows<$PhysicalAssetsTable, PhysicalAssetData> _assets;
  final SingleStoreRows<
    $AssetMaintenanceRecordsTable,
    AssetMaintenanceRecordData
  >
  _records;
  final SingleStoreRows<$AssetRemindersTable, AssetReminderData> _reminders;

  @override
  Future<Map<String, Object?>?> readOf(String ownerRef, String recordId) async {
    if (!await _assets.holds(ownerRef)) return read(recordId);
    return _state(
      await _assets.byId(ownerRef, recordId),
      [...await _records.active(ownerRef, of: recordId, deletedToo: true)]
        ..sort((a, b) => a.id.compareTo(b.id)),
      [...await _reminders.active(ownerRef, of: recordId, deletedToo: true)]
        ..sort((a, b) => a.id.compareTo(b.id)),
    );
  }

  @override
  Future<void> restoreOf(
    String ownerRef,
    String recordId,
    Map<String, Object?>? state,
  ) async {
    if (!await _assets.holds(ownerRef)) return restore(recordId, state);
    final asset = state?['asset'];
    // The thing first: a record or reminder needs it.
    if (asset is Map) {
      await _assets.put(
        ownerRef,
        recordId,
        PhysicalAssetData.fromJson(Map<String, dynamic>.from(asset)),
      );
    }
    final records = [
      for (final r in _list(state?['records']))
        AssetMaintenanceRecordData.fromJson(r),
    ];
    final reminders = [
      for (final r in _list(state?['reminders'])) AssetReminderData.fromJson(r),
    ];
    // What the state does not know was made after it: taken back.
    for (final r in await _records.active(
      ownerRef,
      of: recordId,
      deletedToo: true,
    )) {
      if (!records.any((x) => x.id == r.id)) {
        await _records.put(ownerRef, r.id, null);
      }
    }
    for (final r in await _reminders.active(
      ownerRef,
      of: recordId,
      deletedToo: true,
    )) {
      if (!reminders.any((x) => x.id == r.id)) {
        await _reminders.put(ownerRef, r.id, null);
      }
    }
    for (final r in records) {
      await _records.put(ownerRef, r.id, r);
    }
    for (final r in reminders) {
      await _reminders.put(ownerRef, r.id, r);
    }
    if (asset is! Map) await _assets.put(ownerRef, recordId, null);
  }

  static Map<String, Object?>? _state(
    PhysicalAssetData? asset,
    List<AssetMaintenanceRecordData> records,
    List<AssetReminderData> reminders,
  ) {
    if (asset == null && records.isEmpty && reminders.isEmpty) return null;
    return {
      if (asset != null) kTxOwnerField: asset.ownerRef,
      if (asset != null) _ownerMark: _effective(asset.ownerRef),
      'asset': asset == null ? null : _json(asset),
      'records': [for (final r in records) _json(r)],
      'reminders': [for (final r in reminders) _json(r)],
    };
  }

  @override
  String get kind => Kinds042.asset;

  @override
  Future<Map<String, Object?>?> read(String recordId) async {
    final asset = await (_recordSelect(
      _db,
      _db.physicalAssets,
    )..where((t) => t.id.equals(recordId))).getSingleOrNull();
    final records =
        await (_recordSelect(_db, _db.assetMaintenanceRecords)
              ..where((t) => t.assetId.equals(recordId))
              ..orderBy([(t) => OrderingTerm(expression: t.id)]))
            .get();
    final reminders =
        await (_recordSelect(_db, _db.assetReminders)
              ..where((t) => t.assetId.equals(recordId))
              ..orderBy([(t) => OrderingTerm(expression: t.id)]))
            .get();
    return _state(asset, records, reminders);
  }

  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    await (_recordDelete(
      _db,
      _db.assetMaintenanceRecords,
    )..where((t) => t.assetId.equals(recordId))).go();
    await (_recordDelete(
      _db,
      _db.assetReminders,
    )..where((t) => t.assetId.equals(recordId))).go();
    await (_recordDelete(
      _db,
      _db.physicalAssets,
    )..where((t) => t.id.equals(recordId))).go();
    if (state == null) return;
    final asset = state['asset'];
    if (asset is Map) {
      await _db
          .into(_db.physicalAssets)
          .insert(PhysicalAssetData.fromJson(Map<String, dynamic>.from(asset)));
    }
    for (final r in _list(state['records'])) {
      await _db
          .into(_db.assetMaintenanceRecords)
          .insert(AssetMaintenanceRecordData.fromJson(r));
    }
    for (final r in _list(state['reminders'])) {
      await _db.into(_db.assetReminders).insert(AssetReminderData.fromJson(r));
    }
  }
}

/// A course with its sessions and plan rows:
/// `{"course": {...}, "logs": [...], "programs": [...]}` ordered by id, or
/// null when none of it exists. An undo of the story's first session of a new
/// course removes the course with it; the gate refuses it when anything of it
/// changed after the write (a later session, an edit).
class _StudyCourseStartFamily implements TxFamily {
  _StudyCourseStartFamily(this._db);
  final AppDatabase _db;

  @override
  String get kind => Kinds042.studyCourseStart;

  @override
  Future<Map<String, Object?>?> read(String recordId) async {
    final course = await (_recordSelect(
      _db,
      _db.courses,
    )..where((t) => t.id.equals(recordId))).getSingleOrNull();
    final logs =
        await (_recordSelect(_db, _db.studyDailyLogs)
              ..where((t) => t.courseId.equals(recordId))
              ..orderBy([(t) => OrderingTerm(expression: t.id)]))
            .get();
    final programs =
        await (_recordSelect(_db, _db.studyPrograms)
              ..where((t) => t.courseId.equals(recordId))
              ..orderBy([(t) => OrderingTerm(expression: t.id)]))
            .get();
    if (course == null && logs.isEmpty && programs.isEmpty) return null;
    return {
      if (course != null) kTxOwnerField: course.ownerRef,
      if (course != null) _ownerMark: _effective(course.ownerRef),
      'course': course == null ? null : _json(course),
      'logs': [for (final r in logs) _json(r)],
      'programs': [for (final r in programs) _json(r)],
    };
  }

  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    await (_recordDelete(
      _db,
      _db.studyDailyLogs,
    )..where((t) => t.courseId.equals(recordId))).go();
    await (_recordDelete(
      _db,
      _db.studyPrograms,
    )..where((t) => t.courseId.equals(recordId))).go();
    await (_recordDelete(
      _db,
      _db.courses,
    )..where((t) => t.id.equals(recordId))).go();
    if (state == null) return;
    final course = state['course'];
    if (course is Map) {
      await _db
          .into(_db.courses)
          .insert(CourseData.fromJson(Map<String, dynamic>.from(course)));
    }
    for (final r in _list(state['logs'])) {
      await _db.into(_db.studyDailyLogs).insert(StudyDailyLogData.fromJson(r));
    }
    for (final r in _list(state['programs'])) {
      await _db.into(_db.studyPrograms).insert(StudyProgramData.fromJson(r));
    }
  }
}

/// Rows chosen by a query, read and put back as `{"rows": [...]}` ordered by
/// id (null when there is none).
abstract class _SetFamily<T extends Table, D extends Insertable<D>>
    implements TxFamily {
  _SetFamily(this._db, this._table, this._fromJson);
  final AppDatabase _db;
  final TableInfo<T, D> _table;
  final D Function(Map<String, dynamic> json) _fromJson;

  /// The rows of [recordId]; null for an id this family does not know.
  Expression<bool>? where(String recordId);

  GeneratedColumn<String> get _id =>
      _table.columnsByName['id']! as GeneratedColumn<String>;

  Future<List<D>> _rows(String recordId) async {
    final w = where(recordId);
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
      'rows': [for (final r in rows) _json(r as DataClass)],
    };
  }

  @override
  Future<void> restore(String recordId, Map<String, Object?>? state) async {
    if (where(recordId) == null) {
      throw ArgumentError.value(recordId, 'recordId');
    }
    for (final r in await _rows(recordId)) {
      final id = (r as DataClass).toJson()['id']! as String;
      await (_db.delete(_table)..where((_) => _id.equals(id))).go();
    }
    for (final r in _list(state?['rows'])) {
      await _db.into(_table).insert(_fromJson(r));
    }
  }
}

/// All runs of one program of one owner (start, restart, days, pause); for an
/// owner handed over to the record store (L2-229) the records.
class _ProgramRunsFamily
    extends _SetFamily<$ProgramEnrollmentsTable, ProgramEnrollmentData>
    implements OwnedTxFamily {
  _ProgramRunsFamily(AppDatabase db)
    : _records = SingleStoreRows(db, db.programEnrollments),
      super(db, db.programEnrollments, ProgramEnrollmentData.fromJson);

  final SingleStoreRows<$ProgramEnrollmentsTable, ProgramEnrollmentData>
  _records;

  Future<List<ProgramEnrollmentData>> _recordsOf(
    String ownerRef,
    String recordId,
  ) async {
    final program = Kinds042.parsePair(recordId, 'program_runs:')?.$2;
    return [
      for (final r in await _records.active(ownerRef, deletedToo: true))
        if (r.programId == program) r,
    ]..sort((a, b) => a.id.compareTo(b.id));
  }

  @override
  Future<Map<String, Object?>?> readOf(String ownerRef, String recordId) async {
    if (!await _records.holds(ownerRef)) return read(recordId);
    final rows = await _recordsOf(ownerRef, recordId);
    return rows.isEmpty
        ? null
        : {
            'rows': [for (final r in rows) _json(r)],
          };
  }

  @override
  Future<void> restoreOf(
    String ownerRef,
    String recordId,
    Map<String, Object?>? state,
  ) async {
    if (!await _records.holds(ownerRef)) return restore(recordId, state);
    if (where(recordId) == null) {
      throw ArgumentError.value(recordId, 'recordId');
    }
    final rows = [for (final r in _list(state?['rows'])) _fromJson(r)];
    for (final r in await _recordsOf(ownerRef, recordId)) {
      if (!rows.any((x) => x.id == r.id)) {
        await _records.put(ownerRef, r.id, null);
      }
    }
    for (final r in rows) {
      await _records.put(ownerRef, r.id, r);
    }
  }

  @override
  String get kind => Kinds042.programRuns;

  @override
  Expression<bool>? where(String recordId) {
    final key = Kinds042.parsePair(recordId, 'program_runs:');
    if (key == null) return null;
    final (scope, programId) = key;
    return _db.programEnrollments.programId.equals(programId) &
        OwnerAtWrite(scope).owns(_db.programEnrollments);
  }
}

/// The weekly study plan of one owner.
class _StudyWeekPlanFamily
    extends _SetFamily<$StudyProgramsTable, StudyProgramData> {
  _StudyWeekPlanFamily(AppDatabase db)
    : super(db, db.studyPrograms, StudyProgramData.fromJson);

  @override
  String get kind => Kinds042.studyWeekPlan;

  @override
  Expression<bool>? where(String recordId) {
    final scope = Kinds042.parseScope(recordId, 'study_week_plan:');
    if (scope == null) return null;
    return _db.studyPrograms.scheduledDay.equals(Kinds042.weeklyBucket) &
        OwnerAtWrite(scope).owns(_db.studyPrograms);
  }
}

/// The health row of one day of one owner (the owner column as a row
/// written by that owner now carries it).
class _HealthDayFamily
    extends _SetFamily<$HealthDailyLogsTable, HealthDailyLogData> {
  _HealthDayFamily(AppDatabase db)
    : super(db, db.healthDailyLogs, HealthDailyLogData.fromJson);

  @override
  String get kind => Kinds042.healthDay;

  @override
  Expression<bool>? where(String recordId) {
    final key = Kinds042.parsePair(recordId, 'health_daily_logs:');
    if (key == null) return null;
    final (scope, date) = key;
    return _db.healthDailyLogs.date.equals(date) &
        _db.healthDailyLogs.ownerRef.equals(OwnerAtWrite(scope).rowOwner);
  }
}

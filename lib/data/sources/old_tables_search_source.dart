/// L2-093 — the records a person saved in the app's own tables, read for the
/// search where the screens read them: every Drift table the old store map
/// sends to a kind of version 2 (courses' study days, assets, subscriptions,
/// budgets, money goals, portfolio days, physical assets with their upkeep
/// and reminders, long-term goals with their progress, routines with their
/// days, program enrolments), the courses themselves, the journal and the
/// entries of the person's own trackers (`lifeos_category_entries`).
///
/// Money and health day entries have their own reader
/// (`old_entries_search_source.dart`). Each row becomes a [RecordRow] of its
/// kind that exists only in memory. Only reads: nothing is written, moved,
/// adopted or deleted, and no box is opened.
///
/// Every query names the owner itself: a money table by its owner column
/// (`owner_ref = ?`), a table the screens share with a guest's earlier rows
/// by the screens' own condition for the signed-in scope
/// ([OwnedRows.condition]), a child table through its parent; the journal
/// and the trackers by the keys of the signed-in scope only. Deleted rows,
/// children of a deleted or archived parent (but a study session, which the
/// screens show without its course too) and rows whose erasure began are
/// left out. A row without a day of its own takes the local day of its
/// creation.
library;

import 'dart:convert';

import 'package:drift/drift.dart';

import 'package:lifeos/core/search/old_row_words.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/repositories/single_store_rows.dart';
import 'package:lifeos/data/sources/old_entries_search_source.dart'
    show kOldSearchedTables, oldDriftSourceRef, oldTableChanges;
import 'package:lifeos/domain/migration/legacy_kind_map.dart';
import 'package:lifeos/domain/migration/legacy_record_convert.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/record_forms.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';

/// Ref prefix of a document read from an old table: `table:<table>:<id>`.
const String kOldTableRefPrefix = 'table:';

/// Ref prefix of a journal entry's document.
const String kOldJournalRefPrefix = 'journal:';

/// Ref prefix of a tracker entry's document.
const String kOldTrackerRefPrefix = 'tracker:';

/// Ref prefix of a tracker plan's document (r7).
const String kOldTrackerPlanRefPrefix = 'plan:';

/// Tables of the kinds-v2 map read by [OldEntriesSearchSource] instead.
const Set<String> kOldTablesReadElsewhere = {
  'finance_transactions',
  'health_daily_logs',
};

/// Envelope targets of the map: they make the record's frame, not its words.
const Set<String> _frame = {
  'id',
  'ownerRef',
  'recordedAt',
  'deletedAt',
  'updatedAt',
  'localDay',
};

final RegExp _day = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// One table the reader reads: its map entry (null for courses, which no
/// kind carries whole yet) and the parts of its query.
final class OldSearchTable {
  const OldSearchTable(this.name, this.entry);
  final String name;
  final LegacyKindEntry? entry;
}

/// The tables of the kinds-v2 map this reader reads, in map order, and the
/// courses.
List<OldSearchTable> get oldSearchTables => [
  for (final e in kLegacyKindMap)
    if (e.outcome == LegacyOutcome.mapped &&
        e.store == LegacyStore.drift &&
        e.kindVersion == 2 &&
        !kOldTablesReadElsewhere.contains(legacyColumnOf(e.name)))
      OldSearchTable(legacyColumnOf(e.name), e),
  const OldSearchTable('courses', null),
];

class OldTablesSearchSource implements SearchRecordSource {
  OldTablesSearchSource(
    this._db, {
    String Function()? scope,
    List<Map<String, dynamic>>? Function(String scope)? journal,
    List<Map<String, dynamic>>? Function(String box, String scope)? trackers,
    bool Function(String scope, String id)? erasedForGood,
    Map<String, dynamic>? Function(String scope, String id)? tombstone,
  }) : _scope = scope ?? ScopeService.currentScope,
       _tombstone = tombstone ?? HiveService.readTombstoneInScope,
       _journal = journal ?? _readJournal,
       _trackers = trackers ?? _readTrackers,
       _erasedForGood = erasedForGood ?? _readErasedForGood;

  final AppDatabase _db;
  final String Function() _scope;
  final List<Map<String, dynamic>>? Function(String scope) _journal;
  final List<Map<String, dynamic>>? Function(String box, String scope)
  _trackers;
  final bool Function(String scope, String id) _erasedForGood;
  final Map<String, dynamic>? Function(String scope, String id) _tombstone;

  /// A tracker or entry the person erased for good (its permanent mark in
  /// the scope's tombstones). Unreadable counts as erased: nothing of it is
  /// shown.
  static bool _readErasedForGood(String scope, String id) {
    try {
      return HiveService.readTombstoneInScope(scope, id)?['permanent'] == true;
    } on Object {
      return true;
    }
  }

  /// A row with any tombstone in the scope: its deletion began (or it was
  /// erased for good). Unreadable counts as deleting.
  bool _deleting(String scope, String id) {
    if (_erasedForGood(scope, id)) return true;
    try {
      return _tombstone(scope, id) != null;
    } on Object {
      return true;
    }
  }

  static List<Map<String, dynamic>>? _readTrackers(String box, String scope) {
    try {
      return readTrackerListInScope(box, scope);
    } on Object {
      // The tracker boxes are not open (yet): there is nothing to read.
      return null;
    }
  }

  static List<Map<String, dynamic>>? _readJournal(String scope) {
    try {
      return readJournalListInScope(scope);
    } on Object {
      // The main box is not open (yet): there is nothing to read.
      return null;
    }
  }

  /// The signed-in scope when it is [owner]'s, else null.
  String? _ownScope(String owner) {
    final scope = _scope();
    return RecordErasureHook.ownerRefOfScope(scope) == owner ? scope : null;
  }

  /// The condition that binds [table] to [owner], or null when its rows are
  /// shown only to the signed-in owner and [owner] is not that one.
  (String, List<Variable<Object>>)? _owned(String table, String owner) {
    final scope = _ownScope(owner);
    if (OwnedRows.covers(table)) {
      if (scope == null) return null;
      final cond = OwnedRows.condition(table, scope, shown: true);
      final child = OwnedRows.children[table];
      if (child == null) return (cond, const []);
      // A study session is a record of its own: the screens show it, and
      // count it, also when its course is gone.
      if (table == 'study_daily_logs') return (cond, const []);
      // A row of a deleted parent is not shown either.
      return (
        '$cond AND "${child.key}" IN (SELECT "id" FROM "${child.parent}" '
            'WHERE "deleted_at" IS NULL)',
        const [],
      );
    }
    // The money tables: the owner column, as their screens read them.
    return ('owner_ref = ?', [Variable.withString(owner)]);
  }

  /// L2-229: whether no screen reads [table] for [owner] any more. What still
  /// stands there without a record (a service an import kept) could be found
  /// but neither opened nor deleted. Not to be known: nothing is shown.
  Future<bool> _asRecords(String table, String owner) async {
    final family = SingleStoreFamily.ofTable(table);
    try {
      return family != null && await SingleStoreMarks.isOn(_db, owner, family);
    } on SingleStoreRefused {
      return true;
    }
  }

  @override
  Future<List<RecordRow>> recordsOf(String owner) async {
    if (owner.isEmpty) return const [];
    // Read before any await, so an account switch cannot fall between the
    // check of the scope and the read of its journal and trackers.
    final erasing = _erasing(owner);
    // Unreadable erasures: nothing whose erasure may have begun is shown.
    if (erasing == null) return const [];
    final journal = _journalOf(owner, erasing);
    final trackers = _trackerEntriesOf(owner, erasing);
    final plans = _trackerPlansOf(owner, erasing);
    final out = <RecordRow>[];
    for (final t in oldSearchTables) {
      final owned = _owned(t.name, owner);
      if (owned == null || await _asRecords(t.name, owner)) continue;
      final (cond, vars) = owned;
      final columns = t.entry == null
          ? const ['id', 'name', 'platform', 'start_date', 'created_at']
          : [for (final k in t.entry!.carries.keys) legacyColumnOf(k)];
      final rows = await _db
          .customSelect(
            'SELECT ${columns.map((c) => '"$c"').join(', ')} '
            'FROM "${t.name}" WHERE $cond AND "deleted_at" IS NULL '
            'ORDER BY "id"',
            variables: vars,
          )
          .get();
      for (final r in rows) {
        final id = r.data['id'];
        if (id is! String || id.isEmpty || erasing.contains(id)) continue;
        final row = t.entry == null
            ? _course(owner, r.data)
            : _rowOf(t.name, t.entry!, owner, r.data);
        if (row != null) out.add(row);
      }
    }
    return [..._withCourses(out), ...journal, ...trackers, ...plans];
  }

  /// A row of [e] as its record: every carried value that is text or a
  /// finite number under the kind's field name, the frame from the row.
  /// Read loosely, unlike the copy: a row the copy keeps aside (an id that
  /// is no uuid, a time it cannot carry) is still found.
  RecordRow? _rowOf(
    String table,
    LegacyKindEntry e,
    String owner,
    Map<String, Object?> data,
  ) {
    final payload = <String, Object?>{...e.sets};
    String? day;
    for (final MapEntry(key: old, value: target) in e.carries.entries) {
      final v = data[legacyColumnOf(old)];
      if (target == 'localDay') {
        if (v is String && _day.hasMatch(v)) day = v;
        continue;
      }
      if (_frame.contains(target)) continue;
      if (v is String || (v is num && v.isFinite)) payload[target] = v;
    }
    final at = _createdMs(data['created_at']);
    day ??= at == null ? null : _localDay(at);
    if (day == null) return null;
    final id = data['id']! as String;
    return _row(
      id: '$kOldTableRefPrefix$table:$id',
      owner: owner,
      sourceRef: oldDriftSourceRef(table, id),
      kind: e.kind!,
      day: day,
      at: at ?? 0,
      payload: oldRowWords(table, payload),
    );
  }

  /// A course: its name is what the person saved and is found by; it is an
  /// education record (no kind carries a course whole yet).
  RecordRow? _course(String owner, Map<String, Object?> data) {
    final name = data['name'];
    if (name is! String || name.trim().isEmpty) return null;
    final at = _createdMs(data['created_at']);
    final start = data['start_date'];
    final day = start is String && _day.hasMatch(start)
        ? start
        : (at == null ? null : _localDay(at));
    if (day == null) return null;
    final id = data['id']! as String;
    return _row(
      id: '${kOldTableRefPrefix}courses:$id',
      owner: owner,
      sourceRef: oldDriftSourceRef('courses', id),
      kind: kKindIntent,
      day: day,
      at: at ?? 0,
      payload: {
        'title': name,
        'moduleType': 'education',
        if (data['platform'] case final String p when p.trim().isNotEmpty)
          'note': p,
      },
    );
  }

  /// L2-094: a study session says the name of its course, as its screens do;
  /// a course whose name another course also has says its studied time, so
  /// that the two hits can be told apart. A course that is not among [rows]
  /// gives its sessions no name.
  List<RecordRow> _withCourses(List<RecordRow> rows) {
    const course = '${kOldTableRefPrefix}courses:';
    const session = '${kOldTableRefPrefix}study_daily_logs:';
    Map<String, Object?> said(RecordRow r) =>
        jsonDecode(r.payload) as Map<String, Object?>;
    String same(String name) => name.trim().toLowerCase();

    final names = <String, String>{
      for (final r in rows)
        if (r.id.startsWith(course))
          r.id.substring(course.length): said(r)['title']! as String,
    };
    final alike = <String, int>{};
    for (final name in names.values) {
      alike.update(same(name), (n) => n + 1, ifAbsent: () => 1);
    }
    final studied = <Object?, num>{};
    for (final r in rows) {
      if (!r.id.startsWith(session)) continue;
      final p = said(r);
      if (p['durationMinutes'] case final num minutes) {
        studied.update(
          p['courseId'],
          (sum) => sum + minutes,
          ifAbsent: () => minutes,
        );
      }
    }
    return [
      for (final r in rows)
        if (r.id.startsWith(session) && names[said(r)['courseId']] != null)
          r.copyWith(
            payload: jsonEncode({
              ...said(r),
              'title': names[said(r)['courseId']],
            }),
          )
        else if (r.id.startsWith(course) &&
            alike[same(said(r)['title']! as String)]! > 1)
          r.copyWith(
            payload: jsonEncode({
              ...said(r),
              'durationMinutes': studied[r.id.substring(course.length)] ?? 0,
            }),
          )
        else
          r,
    ];
  }

  /// The journal of the signed-in owner: each entry with words, its title
  /// and text as the person wrote them; one whose erasure began is not.
  List<RecordRow> _journalOf(String owner, Set<String> erasing) {
    final scope = _ownScope(owner);
    if (scope == null) return const [];
    final entries = _journal(scope) ?? const [];
    final out = <RecordRow>[];
    for (final e in entries) {
      final id = e['id'];
      final title = e['title'];
      final text = e['content'];
      final date = DateTime.tryParse('${e['date']}');
      if (id is! String || id.isEmpty || date == null) continue;
      if (erasing.contains(id)) continue;
      final payload = <String, Object?>{
        if (title is String && title.trim().isNotEmpty) 'title': title,
        if (text is String && text.trim().isNotEmpty) 'text': text,
      };
      if (payload.isEmpty) continue;
      final day =
          '${date.year.toString().padLeft(4, '0')}-'
          '${date.month.toString().padLeft(2, '0')}-'
          '${date.day.toString().padLeft(2, '0')}';
      out.add(
        _row(
          id: '$kOldJournalRefPrefix$id',
          owner: owner,
          sourceRef: 'journal/$scope/$id',
          kind: kKindMemory,
          kindVersion: 1,
          day: day,
          at: date.millisecondsSinceEpoch,
          payload: payload,
        ),
      );
    }
    return out;
  }

  /// The entries of the signed-in owner's own trackers, as the tracker
  /// screens show them: the tracker's name, the typed text and note, the
  /// number. A deleted entry, one of a tracker that is gone, archived or
  /// erased for good, and one whose erasure began are left out. A tracker is
  /// the person's own grouping, so nothing says which area its words touch:
  /// the record needs every area (an event with no area of its own).
  List<RecordRow> _trackerEntriesOf(String owner, Set<String> erasing) {
    final scope = _ownScope(owner);
    if (scope == null) return const [];
    final entries = _trackers('tracker_entries', scope);
    if (entries == null || entries.isEmpty) return const [];
    final trackers = <String, Map<String, dynamic>>{
      for (final t in _trackers('trackers', scope) ?? const [])
        if (t['id'] case final String id) id: t,
    };
    bool erased(String id) => _erasedForGood(scope, id);
    final out = <RecordRow>[];
    for (final e in entries) {
      final id = e['id'];
      final trackerId = e['trackerId'] ?? e['categoryId'];
      if (id is! String || id.isEmpty || trackerId is! String) continue;
      if (e['isDeleted'] == true || erasing.contains(id)) continue;
      final tracker = trackers[trackerId];
      if (tracker == null ||
          tracker['isArchived'] == true ||
          tracker['isDeleted'] == true ||
          erasing.contains(trackerId) ||
          erased(id) ||
          erased(trackerId)) {
        continue;
      }
      final dayMs = e['entryDateEpochMs'] ?? e['dateEpochMs'];
      final at = e['occurredAtEpochMs'] ?? dayMs ?? e['createdAtEpochMs'];
      final dayAt = dayMs is int ? dayMs : at;
      if (dayAt is! int || at is! int) continue;
      final title = tracker['title'];
      final number = e['valueNum'] ?? e['value'];
      final payload = <String, Object?>{
        if (title is String && title.trim().isNotEmpty) 'title': title,
        if (e['valueText'] case final String t when t.trim().isNotEmpty)
          'text': t,
        if (e['note'] case final String n when n.trim().isNotEmpty) 'note': n,
        if (number is num && number.isFinite) 'value': number,
      };
      if (payload.isEmpty) continue;
      out.add(
        _row(
          id: '$kOldTrackerRefPrefix$id',
          owner: owner,
          sourceRef: 'tracker_entries/$scope/$id',
          kind: kKindEvent,
          day: _localDay(dayAt),
          at: at,
          payload: payload,
        ),
      );
    }
    return out;
  }

  /// The plans of the signed-in owner's trackers (r7), as the tracker
  /// screen shows them: the plan's title and text the person typed, with
  /// the tracker's name. A plan of a tracker that is gone, archived or
  /// erased, a plan whose deletion began (its tombstone is written before
  /// the row goes) and one whose erasure began are left out. Like the
  /// entries, a plan names no area: its words need every area.
  List<RecordRow> _trackerPlansOf(String owner, Set<String> erasing) {
    final scope = _ownScope(owner);
    if (scope == null) return const [];
    final plans = _trackers('tracker_plans', scope);
    if (plans == null || plans.isEmpty) return const [];
    final trackers = <String, Map<String, dynamic>>{
      for (final t in _trackers('trackers', scope) ?? const [])
        if (t['id'] case final String id) id: t,
    };
    final out = <RecordRow>[];
    for (final p in plans) {
      final id = p['id'];
      final trackerId = p['trackerId'] ?? p['categoryId'];
      if (id is! String || id.isEmpty || trackerId is! String) continue;
      if (p['isDeleted'] == true || erasing.contains(id)) continue;
      final tracker = trackers[trackerId];
      if (tracker == null ||
          tracker['isArchived'] == true ||
          tracker['isDeleted'] == true ||
          erasing.contains(trackerId) ||
          _deleting(scope, id) ||
          _erasedForGood(scope, trackerId)) {
        continue;
      }
      final at = p['createdAtEpochMs'] ?? p['updatedAtEpochMs'];
      if (at is! int || at <= 0) continue;
      final payload = <String, Object?>{
        if (p['title'] case final String t when t.trim().isNotEmpty) 'title': t,
        if (p['body'] case final String b when b.trim().isNotEmpty) 'text': b,
        if (tracker['title'] case final String n when n.trim().isNotEmpty)
          'name': n,
      };
      if (!payload.containsKey('title') && !payload.containsKey('text')) {
        continue;
      }
      out.add(
        _row(
          id: '$kOldTrackerPlanRefPrefix$id',
          owner: owner,
          sourceRef: 'tracker_plans/$scope/$id',
          kind: kKindEvent,
          day: _localDay(at),
          at: at,
          payload: payload,
        ),
      );
    }
    return out;
  }

  /// Ids whose erasure began and did not end, for the signed-in owner; null
  /// while they cannot be read.
  Set<String>? _erasing(String owner) {
    final scope = _ownScope(owner);
    if (scope == null) return const {};
    final pending = CaptureEraseIntents.pendingNow(scope);
    return pending == null ? null : {for (final x in pending) ?x.entryId};
  }

  /// A cheap stamp: per table the number of rows, their newest creation,
  /// change and deletion time and the sum of their change times (an edit of
  /// an older row moves it), and the journal's entries. Reads no value of a
  /// person; the index reads the rows only when it changes.
  @override
  Future<String> stampOf(String owner) async {
    final parts = <String>[];
    for (final t in oldSearchTables) {
      final owned = _owned(t.name, owner);
      if (owned == null) {
        parts.add('-');
        continue;
      }
      final (cond, vars) = owned;
      final r = await _db
          .customSelect(
            'SELECT COUNT(*) AS n, MAX("created_at") AS c, '
            'MAX("updated_at") AS u, SUM("updated_at") AS s, '
            'MAX("deleted_at") AS d FROM "${t.name}" WHERE $cond',
            variables: vars,
          )
          .getSingle();
      parts.add(
        '${r.data['n']},${r.data['c']},${r.data['u']},${r.data['s']},'
        '${r.data['d']}',
      );
    }
    final scope = _ownScope(owner);
    final journal = scope == null ? null : _journal(scope);
    parts.add('j${journal == null ? '-' : _hash(journal.toString())}');
    for (final box in const ['trackers', 'tracker_entries', 'tracker_plans']) {
      final list = scope == null ? null : _trackers(box, scope);
      // A permanent erasure marked (also from another device) before the
      // row itself is gone moves the stamp too.
      final erased = [
        for (final m in list ?? const <Map<String, dynamic>>[])
          if (m['id'] case final String id
              when box == 'tracker_plans'
                  ? _deleting(scope!, id)
                  : _erasedForGood(scope!, id))
            id,
      ];
      parts.add(
        't${list == null ? '-' : _hash(list.toString())}'
        'x${_hash(erased.join(','))}',
      );
    }
    if (scope != null) {
      final erasing = _erasing(owner)?.toList()?..sort();
      parts.add('e${erasing?.join(',') ?? '?'}');
    }
    final changes = oldTableChanges(_db, kOldSearchedTables);
    return 'tables|$changes|${parts.join('|')}';
  }
}

/// FNV-1a, 64 bit.
int _hash(String value) {
  var hash = 0xcbf29ce484222325;
  for (final unit in value.codeUnits) {
    hash = (hash ^ unit) * 0x100000001b3;
  }
  return hash;
}

/// A Drift time column as epoch ms (stored as unix seconds).
int? _createdMs(Object? v) => switch (v) {
  final int s when s >= 0 => s * 1000,
  final DateTime d => d.millisecondsSinceEpoch,
  _ => null,
};

/// The local day of [ms], as the screens show the day of a row.
String _localDay(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

RecordRow _row({
  required String id,
  required String owner,
  required String sourceRef,
  required String kind,
  int kindVersion = 2,
  required String day,
  required int at,
  required Map<String, Object?> payload,
}) => RecordRow(
  id: id,
  ownerRef: owner,
  sourceRef: sourceRef,
  kind: kind,
  kindVersion: kindVersion,
  occurredAt: at,
  recordedAt: at,
  localDay: day,
  utcOffsetMinutes: 0,
  source: RegistrySource.userStated.name,
  revision: 1,
  deleted: false,
  payload: jsonEncode(payload),
);

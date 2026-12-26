/// L2-093 r7 — words a person typed into the per-owner boxes of the screens,
/// read for the record search where those screens read them:
///
/// * the health detail lists (`health_v2_cache`): workouts (program, session,
///   exercises, notes), cardio (activity), meals (meal name), lab results
///   (lab, markers, notes), medical documents (title, description),
///   medicines (name, dose, notes) and moods (notes);
/// * the medicines the person keeps (`health_meds_management`: name, dose,
///   goal, notes) and a day's medicine schedule (`meds_<y>_<m>_<d>`: name,
///   dose);
/// * the training programs, eating plans and routines the person keeps
///   (`health_training_programs`, `health_nutrition_plans`,
///   `health_routines`: name and notes);
/// * quarterly plans (`quarterly_plans`: title, vision, goals);
/// * lab rows (`bloodwork_entries`): marker and note;
/// * habits (`life_habits`: name) and the notes of a habit's day
///   (`life_habit_logs`);
/// * the lifestyle journal (`lifeos_lifestyle`: activity title and notes, the
///   notes of a day's factors);
/// * the life centre notes (`lifecenter_entries`);
/// * study tasks, trackers and assignments (`education_tasks`,
///   `education_trackers`, `education_task_entities`), the weekly study
///   templates and day plans with their typed blocks
///   (`education_routine_templates`, `education_plans`).
///
/// Only the signed-in owner is read, through each box's own view of one
/// scope ([OwnedView]): a value an earlier version kept under a bare key only
/// for the scope that owns the device's bare values, never for a second
/// account. A record removed from its box is gone; one whose erasure began
/// is left out. Only reads: no box is opened, nothing is written, moved,
/// claimed or deleted. A box that is not open has nothing to read (the start
/// opens every one that exists while it settles their owners).
library;

import 'dart:convert';

import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/bloodwork_entry_store.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/core/storage/owned_record_stores.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';

/// Ref prefix of a value read from a per-owner box:
/// `box:<part>:<id>`, the part as in [kOldBoxParts].
const String kOldBoxRefPrefix = 'box:';

/// The parts this reader reads, by the name its refs carry.
const Set<String> kOldBoxParts = {
  'workouts',
  'cardio',
  'nutrition',
  'bloodTests',
  'medDocs',
  'medications',
  'mood',
  'medsPlan',
  'medsDay',
  'bloodwork',
  'quarterlyPlan',
  'habit',
  'habitLog',
  'lifestyle',
  'lifecenter',
  'eduTask',
  'eduTracker',
  'eduAssignment',
  'trainingPlan',
  'eatingPlan',
  'healthRoutine',
  'eduTemplate',
  'eduPlan',
};

/// The records of [scope] in the open box [store], by id; empty while it is
/// not open.
Map<String, Map<dynamic, dynamic>> _ownRecords(
  OwnedBox<Map> store,
  String scope,
) {
  final view = store.view(scope);
  if (!view.isOpen) return const {};
  return view.records;
}

class OldBoxesSearchSource implements SearchRecordSource {
  OldBoxesSearchSource({
    String Function()? scope,
    Map<String, Map<dynamic, dynamic>> Function(
      OwnedBox<Map> store,
      String scope,
    )?
    records,
    List<Map<String, dynamic>> Function(String scope)? lifestyle,
    Set<String> Function(String scope)? erasing,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       _scope = scope ?? ScopeService.currentScope,
       _records = records ?? _ownRecords,
       _lifestyle = lifestyle ?? _readLifestyle,
       _erasing = erasing ?? _readErasing;

  final String Function() _scope;
  final Map<String, Map<dynamic, dynamic>> Function(
    OwnedBox<Map> store,
    String scope,
  )
  _records;
  final List<Map<String, dynamic>> Function(String scope) _lifestyle;
  final Set<String> Function(String scope) _erasing;

  /// A value without any date stands on the day it is read.
  final DateTime Function() _now;

  /// The ids whose erasure began in [scope]; unreadable throws, and then
  /// nothing is shown.
  static Set<String> _readErasing(String scope) {
    final pending = CaptureEraseIntents.pendingNow(scope);
    if (pending == null) throw StateError('erasures not readable');
    return {for (final x in pending) ?x.entryId};
  }

  static List<Map<String, dynamic>> _readLifestyle(String scope) {
    try {
      return readTrackerListInScope('lifestyle', scope);
    } on Object {
      // The box is not open (yet): there is nothing to read.
      return const [];
    }
  }

  @override
  Future<List<RecordRow>> recordsOf(String owner) async {
    if (owner.isEmpty) return const [];
    final scope = _scope();
    if (RecordErasureHook.ownerRefOfScope(scope) != owner) return const [];
    // Every read is synchronous: an account switch cannot fall between the
    // check of the scope and them.
    final Set<String> erasing;
    try {
      erasing = _erasing(scope);
    } on Object {
      // Unreadable erasures: nothing whose erasure may have begun is shown.
      return const [];
    }
    final b = _Rows(owner, erasing);
    final health = _records(HealthRecordsStore.store, scope);
    List<Map<dynamic, dynamic>> list(String key) => [
      if (health['${key}_list']?['list'] case final List l)
        for (final e in l)
          if (e is Map) e,
    ];
    for (final w in list('workouts')) {
      b.add('workouts', w['id'], kKindMeasurement, _dayOf(w['date']), {
        'title': _joined([w['programName'], w['sessionName']], ' · '),
        'name': _joined([
          if (w['sets'] case final List sets)
            for (final s in sets)
              if (s is Map) s['exerciseName'],
        ], ', '),
        'note': _joined([w['notes'], w['injuryNotes']], '\n'),
        'durationMinutes': _number(w['durationMinutes']),
      });
    }
    for (final c in list('cardio')) {
      b.add('cardio', c['id'], kKindMeasurement, _dayOf(c['date']), {
        'title': _text(c['activityName']),
        'durationMinutes': _number(c['durationMinutes']),
      });
    }
    for (final n in list('nutrition')) {
      b.add('nutrition', n['id'], kKindMeasurement, _dayOf(n['date']), {
        'title': _text(n['mealName']),
      });
    }
    for (final t in list('bloodTests')) {
      b.add('bloodTests', t['id'], kKindMeasurement, _dayOf(t['date']), {
        'title': _text(t['labName']),
        'name': _joined([
          if (t['markers'] case final List markers)
            for (final m in markers)
              if (m is Map) m['name'],
        ], ', '),
        'note': _text(t['notes']),
      });
    }
    for (final d in list('medDocs')) {
      b.add('medDocs', d['id'], kKindMeasurement, _dayOf(d['date']), {
        'title': _text(d['title']),
        'description': _text(d['description']),
      });
    }
    for (final m in list('medications')) {
      b.add('medications', m['id'], kKindMeasurement, _dayOf(m['startDate']), {
        'name': _text(m['name']),
        'note': _joined([m['dosage'], m['notes']], '\n'),
      });
    }
    for (final m in list('mood')) {
      b.add('mood', m['id'], kKindMeasurement, _dayOf(m['date']), {
        'note': _text(m['notes']),
      });
    }
    // The medicines the person keeps (the chat writes them there too).
    if (health['health_meds_management']?['list'] case final List l) {
      for (final m in l) {
        if (m is! Map) continue;
        b.add(
          'medsPlan',
          m['id'],
          kKindMeasurement,
          _dayOf(m['createdAt']) ?? _dayOf(m['startDate']),
          {
            'name': _text(m['name']),
            'note': _joined([m['dose'], m['goal'], m['notes']], '\n'),
          },
        );
      }
    }
    // The plans the person keeps, by their manage screens' own lists.
    for (final (part, key) in const [
      ('trainingPlan', 'health_training_programs'),
      ('eatingPlan', 'health_nutrition_plans'),
      ('healthRoutine', 'health_routines'),
    ]) {
      if (health[key]?['list'] case final List l) {
        for (final p in l) {
          if (p is! Map) continue;
          b.add(
            part,
            p['id'],
            kKindMeasurement,
            _dayOf(p['createdAt']) ?? _localDay(_now()),
            {'name': _text(p['name']), 'note': _text(p['notes'])},
          );
        }
      }
    }
    // A day's medicine schedule: names and doses, shown with their marks.
    for (final MapEntry(key: key, value: v) in health.entries) {
      final m = _medsDayKey.firstMatch(key);
      if (m == null || v['list'] is! List) continue;
      final day = _ymd(m.group(1)!, m.group(2)!, m.group(3)!);
      for (final e in v['list'] as List) {
        if (e is! Map || e['id'] is! String) continue;
        b.add('medsDay', '$key:${e['id']}', kKindMeasurement, day, {
          'name': _text(e['name']),
          'note': _text(e['dosage']),
        });
      }
    }
    for (final MapEntry(key: id, value: q) in _records(
      OwnedRecordStores.quarterlyPlans,
      scope,
    ).entries) {
      b.add(
        'quarterlyPlan',
        q['id'] ?? id,
        kKindIntent,
        _dayOf(q['startDate']),
        {
          'name': _text(q['title']),
          'text': _joined([
            q['vision'],
            if (q['goals'] case final List goals)
              for (final g in goals)
                if (g is Map) ...[g['title'], g['description']],
          ], '\n'),
        },
      );
    }
    for (final MapEntry(key: id, value: r) in _records(
      BloodworkEntryStore.store,
      scope,
    ).entries) {
      b.add('bloodwork', r['id'] ?? id, kKindMeasurement, _dayOf(r['date']), {
        'title': _text(r['markerId']),
        'value': _number(r['value']),
        'note': _text(r['note']),
      });
    }
    final habits = _records(OwnedRecordStores.habits, scope);
    for (final MapEntry(key: id, value: h) in habits.entries) {
      b.add('habit', h['id'] ?? id, kKindIntent, _dayOf(h['createdAt']), {
        'title': _text(h['name']),
      });
    }
    for (final MapEntry(key: id, value: l) in _records(
      OwnedRecordStores.habitLogs,
      scope,
    ).entries) {
      final habit = habits[l['habitId']];
      // A habit that was deleted takes its days with it.
      if (habit == null) continue;
      b.add(
        'habitLog',
        id,
        kKindMemory,
        _dayOf(l['date']),
        {'title': _text(habit['name']), 'text': _text(l['notes'])},
        words: const ['text'],
      );
    }
    for (final a in _lifestyle(scope)) {
      final factor = a['id'] == null && a['date'] != null;
      final created = a['createdAtEpochMs'];
      b.add(
        'lifestyle',
        factor ? 'lf_${_dayOf(a['date'])}' : a['id'],
        kKindMemory,
        factor
            ? _dayOf(a['date'])
            : created is int
            ? _localDay(DateTime.fromMillisecondsSinceEpoch(created))
            : null,
        {'title': _text(a['title']), 'text': _text(a['notes'])},
      );
    }
    for (final MapEntry(key: id, value: e) in _records(
      OwnedRecordStores.lifeCenterEntries,
      scope,
    ).entries) {
      b.add(
        'lifecenter',
        e['id'] ?? id,
        kKindMemory,
        _dayOf(e['date']),
        {'text': _text(e['text']), 'category': _text(e['category'])},
        words: const ['text'],
      );
    }
    // A study title goes under `name`, never `title`: the title of an
    // education record is its course, found with the sensitive areas off;
    // these are free words and need every area.
    for (final (part, store, description) in [
      ('eduTask', OwnedRecordStores.educationTasks, true),
      ('eduTracker', OwnedRecordStores.educationTrackers, false),
      ('eduAssignment', OwnedRecordStores.educationAssignments, false),
    ]) {
      for (final MapEntry(key: id, value: t) in _records(
        store,
        scope,
      ).entries) {
        // A tracker carries no creation time, only its start; without either
        // it is left out, never put on a made-up day.
        final meta = t['metadata'];
        final day =
            _dayOf(t['createdAt']) ??
            (meta is Map ? _dayOf(meta['startDate']) : null);
        b.add(part, t['id'] ?? id, kKindIntent, day, {
          'moduleType': 'education',
          'name': _text(t['title']),
          if (description) 'description': _text(t['description']),
          if (meta is Map)
            'note': _joined([meta['provider'], meta['notes']], '\n'),
        });
      }
    }
    // The blocks of a week's template and of a day's plan: free words too.
    for (final MapEntry(key: id, value: t) in _records(
      OwnedRecordStores.routineTemplates,
      scope,
    ).entries) {
      final days = t['days'];
      // The mark of the template in use holds an id and no words.
      if (days is! Map) continue;
      b.add(
        'eduTemplate',
        t['id'] ?? id,
        kKindIntent,
        _dayOf(t['createdAt']) ?? _localDay(_now()),
        {
          'moduleType': 'education',
          'name': _text(t['name']),
          'text': _joined([
            for (final blocks in days.values)
              if (blocks is List)
                for (final x in blocks)
                  if (x is Map) x['title'],
          ], '\n'),
        },
      );
    }
    for (final MapEntry(key: id, value: p) in _records(
      OwnedRecordStores.educationPlans,
      scope,
    ).entries) {
      final items = p['items'];
      if (items is! List) continue;
      b.add('eduPlan', p['id'] ?? id, kKindIntent, _dayOf(p['date']), {
        'moduleType': 'education',
        'text': _joined([
          for (final x in items)
            if (x is Map) x['title'],
        ], '\n'),
      });
    }
    return b.rows;
  }

  /// The rows themselves, hashed: these boxes are small, and a changed word
  /// moves it.
  @override
  Future<String> stampOf(String owner) async {
    final rows = await recordsOf(owner);
    var hash = 0xcbf29ce484222325;
    for (final r in rows) {
      for (final unit
          in '${r.id}\u0000${r.localDay}\u0000${r.payload}\u0000'.codeUnits) {
        hash = (hash ^ unit) * 0x100000001b3;
      }
    }
    return 'boxes|${rows.length}|$hash';
  }
}

/// Collects the rows of one read: a value without an id, a day or any typed
/// word is left out, and so is one whose erasure began.
final class _Rows {
  _Rows(this.owner, this.erasing);
  final String owner;
  final Set<String> erasing;
  final rows = <RecordRow>[];
  final _seen = <String>{};

  void add(
    String part,
    Object? rawId,
    String kind,
    String? day,
    Map<String, Object?> fields, {
    List<String>? words,
  }) {
    if (rawId is! String || rawId.isEmpty || day == null) return;
    if (erasing.contains(rawId)) return;
    final payload = {
      for (final MapEntry(:key, :value) in fields.entries) key: ?value,
    };
    // Found by what the person typed: no typed word, no hit.
    final typed =
        words ?? const ['title', 'name', 'note', 'description', 'text'];
    if (!typed.any((w) => payload[w] is String)) return;
    final id = '$kOldBoxRefPrefix$part:$rawId';
    if (!_seen.add(id)) return;
    final at = DateTime.parse('${day}T12:00:00').millisecondsSinceEpoch;
    rows.add(
      RecordRow(
        id: id,
        ownerRef: owner,
        sourceRef: 'box/$part/$rawId',
        kind: kind,
        kindVersion: kind == kKindMemory ? 1 : 2,
        occurredAt: at,
        recordedAt: at,
        localDay: day,
        utcOffsetMinutes: 0,
        source: RegistrySource.userStated.name,
        revision: 1,
        deleted: false,
        payload: jsonEncode(payload),
      ),
    );
  }
}

final RegExp _medsDayKey = RegExp(r'^meds_(\d{4})_(\d{1,2})_(\d{1,2})$');

String _ymd(String y, String m, String d) =>
    '${y.padLeft(4, '0')}-${m.padLeft(2, '0')}-${d.padLeft(2, '0')}';

String? _text(Object? v) =>
    v is String && v.trim().isNotEmpty ? v.trim() : null;

String? _joined(List<Object?> parts, String by) {
  final words = <String>[];
  for (final p in parts) {
    final t = _text(p);
    if (t != null && !words.contains(t)) words.add(t);
  }
  return words.isEmpty ? null : words.join(by);
}

num? _number(Object? v) => v is num && v.isFinite ? v : null;

/// The local day of a stored time (ISO text), or null.
String? _dayOf(Object? v) {
  if (v is! String) return null;
  final at = DateTime.tryParse(v);
  if (at == null) return null;
  // A time without a zone is local already; one in UTC takes its local day.
  return _localDay(at);
}

String _localDay(DateTime at) {
  final d = at.toLocal();
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

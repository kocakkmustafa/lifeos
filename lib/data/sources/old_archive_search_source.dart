/// L2-093 r7 — words a person typed into stores that no version writes any
/// more: they are kept as found, no screen shows them, and the search is the
/// one place to find them again.
///
/// * meals (`nutrition_meal_entries`), vehicles (`vehicles_data`), days
///   (`lifeos_daily`), the day log (`daily_log_entries`), events and
///   snapshots (`lifeos_events`, `lifeos_snapshots`, JSON texts);
/// * a day's routine and training (`routine_<y>_<m>_<d>`,
///   `fitness_<y>_<m>_<d>` of `health_v2_cache`);
/// * objectives and key results (`okr…` of the personal meta).
///
/// Their shapes differ from version to version, so every word of a value is
/// read; ids, types, units and dates are not. The found record shows those
/// words; it has no screen to lead to. One value is one hit.
///
/// Only the signed-in owner is read, through each store's own view of one
/// scope: a value under a bare key only for the scope that owns the device's
/// bare values. A value whose erasure began is left out. Free words: found
/// only while every sensitive area is on. Only reads.
library;

import 'dart:convert';

import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/capture_erase_intents.dart';
import 'package:lifeos/core/storage/health_records_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_archive_stores.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';

/// Ref prefix of a value read from such a store: `archive:<part>:<id>`.
const String kArchiveRefPrefix = 'archive:';

/// The parts this reader reads, by the name its refs carry.
const Set<String> kArchiveParts = {
  'meal',
  'vehicle',
  'day',
  'dayLog',
  'event',
  'snapshot',
  'routineDay',
  'fitnessDay',
  'okr',
};

/// The keys of the personal meta read here.
const Set<String> kArchiveMetaKeys = {
  'okrCycles',
  'okrObjectives',
  'okrKeyResults',
  'okrHealthChecks',
};

class OldArchiveSearchSource implements SearchRecordSource {
  OldArchiveSearchSource({String Function()? scope, DateTime Function()? now})
    : _scope = scope ?? ScopeService.currentScope,
      _now = now ?? DateTime.now;

  final String Function() _scope;

  /// A value without any date stands on the day it is read.
  final DateTime Function() _now;

  static Map<String, E> _own<E>(OwnedBox<E> store, String scope) {
    final view = store.view(scope);
    return view.isOpen ? view.records : const {};
  }

  @override
  Future<List<RecordRow>> recordsOf(String owner) async {
    if (owner.isEmpty) return const [];
    final scope = _scope();
    if (RecordErasureHook.ownerRefOfScope(scope) != owner) return const [];
    // Every read is synchronous: an account switch cannot fall between the
    // check of the scope and them.
    final pending = CaptureEraseIntents.pendingNow(scope);
    // Unreadable erasures: nothing whose erasure may have begun is shown.
    if (pending == null) return const [];
    final erasing = {for (final x in pending) ?x.entryId};
    final today = _localDay(_now());
    final rows = <String, RecordRow>{};

    void add(String part, String id, Object? value) {
      if (id.isEmpty || erasing.contains(id)) return;
      if (value is Map && erasing.contains(value['id'])) return;
      final words = archiveWords(value);
      if (words.isEmpty) return;
      final day = _dayOf(id, value) ?? today;
      final at = DateTime.parse('${day}T12:00:00').millisecondsSinceEpoch;
      rows.putIfAbsent(
        '$kArchiveRefPrefix$part:$id',
        () => RecordRow(
          id: '$kArchiveRefPrefix$part:$id',
          ownerRef: owner,
          sourceRef: 'archive/$part/$id',
          kind: kKindMemory,
          kindVersion: 1,
          occurredAt: at,
          recordedAt: at,
          localDay: day,
          utcOffsetMinutes: 0,
          source: RegistrySource.userStated.name,
          revision: 1,
          deleted: false,
          payload: jsonEncode({'text': words.join('\n')}),
        ),
      );
    }

    for (final (part, store) in [
      ('meal', OwnedArchiveStores.meals),
      ('vehicle', OwnedArchiveStores.vehicles),
      ('day', OwnedArchiveStores.legacyDaily),
    ]) {
      _own(store, scope).forEach((id, value) => add(part, id, value));
    }
    for (final (part, store) in [
      ('event', OwnedArchiveStores.events),
      ('snapshot', OwnedArchiveStores.snapshots),
    ]) {
      _own(store, scope).forEach((id, text) => add(part, id, _decoded(text)));
    }
    for (final entry in readDayLogInScope(scope)) {
      final id = entry['id'] ?? entry['timestamp'];
      if (id is String) add('dayLog', id, entry);
    }
    _own(HealthRecordsStore.store, scope).forEach((key, value) {
      switch (_healthDayKey.firstMatch(key)?.group(1)) {
        case 'routine':
          add('routineDay', key, value);
        case 'fitness':
          add('fitnessDay', key, value);
      }
    });
    final meta = _meta(scope);
    for (final key in kArchiveMetaKeys) {
      final items = switch (meta[key]) {
        final List l => l,
        final Map m => m.values,
        _ => const <Object?>[],
      };
      var n = 0;
      for (final item in items) {
        final id = item is Map ? item['id'] : null;
        add('okr', '$key:${id is String ? id : n}', item);
        n++;
      }
    }
    return [...rows.values];
  }

  static Map<String, dynamic> _meta(String scope) {
    try {
      return PersonalMetaBox.read(scope: scope);
    } on Object {
      // Not open (yet): there is nothing to read.
      return const {};
    }
  }

  /// The rows themselves, hashed: a changed word moves it.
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
    return 'archive|${rows.length}|$hash';
  }
}

/// Fields that name, sort or point; never the person's words.
final RegExp _fieldOfTheApp = RegExp(
  r'(^|_)(id|ids|key|uuid|hash|type|kind|unit|source|status|state|scope|'
  r'owner|version|currency|color|icon|emoji|date|day|time|timestamp|'
  r'locale|timezone)$|(Id|Ids|Key|Uuid|Type|Kind|Unit|Source|Status|State|'
  r'Ref|Version|Currency|Color|Icon|Emoji|Date|Day|Time|At|Ms)$',
);

/// Fields a person types into: also a number or a date in them is theirs
/// (a book called "1984").
const Set<String> _typedFields = {
  'title',
  'name',
  'note',
  'notes',
  'label',
  'text',
  'content',
  'description',
};

/// The distinct words of a stored value, in its own order: every text of it
/// but the fields of the app, and dates and numbers outside a typed field.
List<String> archiveWords(Object? value) {
  final words = <String>{};
  void walk(Object? v, int depth, {bool typed = false}) {
    if (depth > 8) return;
    switch (v) {
      case final String s:
        final t = s.trim();
        if (t.isNotEmpty &&
            (typed ||
                (DateTime.tryParse(t) == null && num.tryParse(t) == null))) {
          words.add(t);
        }
      case final Map m:
        for (final MapEntry(:key, value: inner) in m.entries) {
          if (inner is String && _fieldOfTheApp.hasMatch('$key')) continue;
          walk(inner, depth + 1, typed: _typedFields.contains(key));
        }
      case final Iterable l:
        for (final inner in l) {
          walk(inner, depth + 1);
        }
    }
  }

  walk(value, 0);
  return [...words];
}

/// A JSON text of an earlier version; one that is none is itself the words.
Object? _decoded(String text) {
  try {
    return jsonDecode(text);
  } on FormatException {
    return text;
  }
}

final RegExp _healthDayKey = RegExp(
  r'^(routine|fitness)_\d{4}_\d{1,2}_\d{1,2}$',
);
final RegExp _dayInKey = RegExp(r'(\d{4})[-_](\d{1,2})[-_](\d{1,2})');

/// The day a value carries itself, else the day in its id, else null.
String? _dayOf(String id, Object? value) {
  if (value is Map) {
    for (final field in const [
      'date',
      'day',
      'timestamp',
      'occurredAt',
      'time',
      'startDate',
      'purchaseDate',
      'createdAt',
      'updatedAt',
    ]) {
      if (value[field] case final String s) {
        if (DateTime.tryParse(s) case final at?) return _localDay(at);
      }
    }
  }
  final m = _dayInKey.firstMatch(id);
  if (m == null) return null;
  final (y, mo, d) = (
    int.parse(m.group(1)!),
    int.parse(m.group(2)!),
    int.parse(m.group(3)!),
  );
  final at = DateTime(y, mo, d);
  return at.month == mo && at.day == d ? _localDay(at) : null;
}

String _localDay(DateTime at) {
  final d = at.toLocal();
  return '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

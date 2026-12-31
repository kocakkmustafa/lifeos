/// L2-093 r7 — words a person typed that stand outside the record tables,
/// read for the record search where they are kept:
///
/// * reminder texts (`reminders` of the personal meta),
/// * gratitude lines (`gratitude_<day>_l<n>` in the key store, or in the old
///   preferences before they moved),
/// * the medicine stock (`health_inventory`),
/// * the people cards (`<scope>::people_cards_v1` in the main box).
///
/// Only the signed-in owner is read. A value an earlier version kept
/// without an owner follows the rule that already decides who may see such
/// values, never a second account: the bare personal keys only for the scope
/// that owns the device's bare values (the stock screen shows no bare stock
/// item, so none is read)
/// ([OwnedBox.ownsBare], as [PersonalMetaBox.read] does), the gratitude lines
/// (device-wide, no owner at all) by the same rule, the bare people cards
/// only for the owner of the memory written before per-account keys
/// ([PeopleCardKeys.read]). Only reads: nothing is written, moved, claimed or
/// deleted (the gratitude lines are not moved into the key store here).
library;

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/gratitude_journal_store.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';

/// Ref prefix of a reminder's document.
const String kReminderRefPrefix = 'reminder:';

/// Ref prefix of a day's gratitude lines.
const String kGratitudeRefPrefix = 'gratitude:';

/// Ref prefix of a medicine stock item.
const String kStockRefPrefix = 'stock:';

/// The ref of the stock item named [name] and kept under [id]: its name
/// without the spaces around it, and the stored one after it when it has
/// some; an item kept under anything but its name has the id after both. So
/// two items that look the same, or have the same name, are two records.
String stockRef(String name, {required String id}) {
  final shown = name.trim();
  return [
    '$kStockRefPrefix$shown',
    if (shown != name || id != name) name,
    if (id != name) id,
  ].join('\n');
}

/// Ref prefix of a people card.
const String kPeopleRefPrefix = 'people:';

final RegExp _gratitudeKey = RegExp(
  r'^gratitude_(\d{4}-\d{2}-\d{2})_l([1-3])$',
);

class PersonalWordsSearchSource implements SearchRecordSource {
  PersonalWordsSearchSource({
    String Function()? scope,
    bool Function(String scope)? ownsBare,
    Map<String, dynamic> Function(String scope)? personalMeta,
    Future<Map<String, String>> Function()? keyStore,
    Future<Map<String, String>> Function()? oldPreferences,
    Map<String, Map<String, dynamic>> Function(String scope)? stock,
    List<Map<String, Object?>> Function(String scope)? people,
    DateTime Function()? now,
  }) : _scope = scope ?? ScopeService.currentScope,
       _ownsBare = ownsBare ?? OwnedBox.ownsBare,
       _personalMeta = personalMeta ?? _readPersonalMeta,
       _keyStore = keyStore ?? _readKeyStore,
       _oldPreferences = oldPreferences ?? _readOldPreferences,
       _stock = stock ?? readSupplementInventoryInScope,
       _people = people ?? _readPeople,
       _now = now ?? DateTime.now;

  final String Function() _scope;
  final bool Function(String scope) _ownsBare;
  final Map<String, dynamic> Function(String scope) _personalMeta;
  final Future<Map<String, String>> Function() _keyStore;
  final Future<Map<String, String>> Function() _oldPreferences;
  final Map<String, Map<String, dynamic>> Function(String scope) _stock;
  final List<Map<String, Object?>> Function(String scope) _people;
  final DateTime Function() _now;

  static Map<String, dynamic> _readPersonalMeta(String scope) =>
      PersonalMetaBox.read(scope: scope);

  static Future<Map<String, String>> _readKeyStore() async {
    final all = await GratitudeJournalStore.secureStorage.readAll();
    return {
      for (final MapEntry(:key, :value) in all.entries)
        if (_gratitudeKey.hasMatch(key)) key: value,
    };
  }

  static Future<Map<String, String>> _readOldPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      for (final key in prefs.getKeys())
        if (_gratitudeKey.hasMatch(key))
          if (prefs.getString(key) case final String v) key: v,
    };
  }

  static List<Map<String, Object?>> _readPeople(String scope) {
    final box = mainBoxIfOpen();
    return box == null ? const [] : PeopleCardKeys.read(box, scope);
  }

  /// The signed-in scope when it is [owner]'s, else null.
  String? _ownScope(String owner) {
    final scope = _scope();
    return RecordErasureHook.ownerRefOfScope(scope) == owner ? scope : null;
  }

  @override
  Future<List<RecordRow>> recordsOf(String owner) async {
    if (owner.isEmpty) return const [];
    final scope = _ownScope(owner);
    if (scope == null) return const [];
    // Every synchronous read first, so an account switch cannot fall
    // between the check of the scope and these reads.
    final bare = _ownsBare(scope);
    final today = _localDay(_now());
    final reminders = _reminders(
      owner,
      _personalMeta(scope)['reminders'],
      today,
    );
    // Only the items of the scope: the stock screen shows no bare item, so
    // a hit of one could lead nowhere.
    final stock = _stockOf(owner, _stock(scope), today);
    final people = _peopleOf(owner, _people(scope));
    final gratitude = bare
        ? _gratitudeOf(owner, {
            ...await _oldPreferences(),
            // A line in the key store wins over the old one, as the screen
            // reads it.
            ...await _keyStore(),
          })
        : const <RecordRow>[];
    // The scope moved while the key store was read: nothing of it is shown.
    if (_ownScope(owner) != scope) return const [];
    return [...reminders, ...stock, ...people, ...gratitude];
  }

  /// Reminders: the text the person gave a reminder. A reminder has no day
  /// of its own: it stands on today.
  List<RecordRow> _reminders(String owner, Object? raw, String today) => [
    if (raw is List)
      for (final r in raw)
        if (r is Map &&
            r['id'] is String &&
            (r['id'] as String).isNotEmpty &&
            r['title'] is String &&
            (r['title'] as String).trim().isNotEmpty)
          _row(
            id: '$kReminderRefPrefix${r['id']}',
            owner: owner,
            sourceRef: 'reminders/${r['id']}',
            kind: kKindIntent,
            day: today,
            payload: {
              'title': (r['title'] as String).trim(),
              if (r['category'] == 'medication') 'moduleType': 'health',
            },
          ),
  ];

  /// The medicine stock: the name the person gave an item, its servings.
  /// An item has no day of its own: it stands on today. Two items are two
  /// records, whatever their names.
  List<RecordRow> _stockOf(
    String owner,
    Map<String, Map<String, dynamic>> items,
    String today,
  ) {
    return [
      for (final MapEntry(key: id, value: item) in items.entries)
        if (item['name'] case final String name when name.trim().isNotEmpty)
          _row(
            id: stockRef(name, id: id),
            owner: owner,
            sourceRef: 'health_inventory/$name',
            kind: kKindMeasurement,
            day: today,
            payload: {
              'name': name.trim(),
              if (item['currentServings'] case final num n when n.isFinite)
                'quantity': n,
            },
          ),
    ];
  }

  /// People cards: the name of the person and the sentences they were
  /// mentioned in. A card is about a person: it is a record of
  /// relationships, and its words need every area.
  List<RecordRow> _peopleOf(String owner, List<Map<String, Object?>> cards) {
    final out = <RecordRow>[];
    for (final c in cards) {
      final id = c['id'];
      final name = c['name'];
      if (id is! String || id.isEmpty || name is! String) continue;
      if (name.trim().isEmpty) continue;
      final created = DateTime.tryParse('${c['createdAt']}');
      if (created == null) continue;
      final snippets = [
        if (c['mentions'] case final List mentions)
          for (final m in mentions)
            if (m is Map)
              if (m['snippet'] case final String s when s.trim().isNotEmpty)
                s.trim(),
      ];
      out.add(
        _row(
          id: '$kPeopleRefPrefix$id',
          owner: owner,
          sourceRef: 'people_cards/$id',
          kind: kKindMemory,
          kindVersion: 1,
          day: _localDay(created),
          payload: {
            'title': name.trim(),
            if (snippets.isNotEmpty) 'text': snippets.join('\n'),
            'relatedIds': [id],
          },
        ),
      );
    }
    return out;
  }

  /// The gratitude lines of each day, together, on their day.
  List<RecordRow> _gratitudeOf(String owner, Map<String, String> lines) {
    final byDay = <String, Map<int, String>>{};
    for (final MapEntry(:key, :value) in lines.entries) {
      final m = _gratitudeKey.firstMatch(key);
      if (m == null || value.trim().isEmpty) continue;
      (byDay[m.group(1)!] ??= {})[int.parse(m.group(2)!)] = value.trim();
    }
    final days = byDay.keys.toList()..sort();
    return [
      for (final day in days)
        _row(
          id: '$kGratitudeRefPrefix$day',
          owner: owner,
          sourceRef: 'gratitude/$day',
          kind: kKindMemory,
          kindVersion: 1,
          day: day,
          payload: {
            'text': [
              for (final n in (byDay[day]!.keys.toList()..sort()))
                byDay[day]![n],
            ].join('\n'),
          },
        ),
    ];
  }

  /// The rows themselves, hashed: these lists are short, and a changed
  /// word moves it.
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
    return 'words|${rows.length}|$hash';
  }
}

String _localDay(DateTime at) {
  final d = at.toLocal();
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
  required Map<String, Object?> payload,
}) {
  final at = DateTime.parse('${day}T12:00:00').millisecondsSinceEpoch;
  return RecordRow(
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
}

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/search/search_fold.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';

/// The search of the past follows the existing category permission of the
/// memory (health, finance, relationships): one switch per area, no second
/// permission. A category nobody answered counts as OFF here, whatever a
/// screen shows as its default.
abstract final class SearchAreas {
  static const Map<String, int> bits = {
    'health': SearchSensitive.health,
    'finance': SearchSensitive.finance,
    'relationships': SearchSensitive.relationships,
  };

  /// Bits of the areas the person switched on; an unanswered one is off.
  static int enabledMask(SharedPreferences prefs) {
    var mask = 0;
    for (final category in MemoryCategoryPreferences.categories) {
      if (prefs.getBool(MemoryCategoryPreferences.key(category)) == true) {
        mask |= bits[category] ?? 0;
      }
    }
    return mask;
  }
}

/// One search document: built from one record, for its owner.
class SearchDocument {
  const SearchDocument({
    required this.ref,
    required this.kind,
    required this.owner,
    required this.day,
    required this.sensitive,
    required this.body,
    this.entities = const [],
    this.parts = const [],
  });

  /// The record's id; a hit opens this record.
  final String ref;
  final String kind;
  final String owner;

  /// `YYYYMMDD` of the record's local day.
  final int day;

  /// [SearchSensitive] bits of the areas the record touches.
  final int sensitive;
  final String body;

  /// What the record points to, as `<type>:<id>`: the people it is about
  /// (`person:`), the asset (`asset:`), course (`course:`), goal (`goal:`)
  /// or routine (`routine:`), and the areas its structure names (`area:`).
  /// Only ids, and only of a document that may come out; a person makes the
  /// document one of relationships.
  final List<String> entities;

  /// What [body] is made of, field by field, for a screen: a screen shows
  /// these in the person's language ([SearchPart]), never [body] itself,
  /// whose closed-set values are stored ids.
  final List<SearchPart> parts;

  String get folded => searchFold(body);
}

/// One piece of a document for a screen: the payload [field] it comes from
/// (one of [kSearchFreeLabelFields], [kSearchLabelFields],
/// [kSearchNumberFields] or [kSearchProseFields]) and its [value] as stored.
typedef SearchPart = ({String field, String value});

/// Words the person wrote freely. They may touch any area, so they enter a
/// document only while every sensitive area is on, and then the document
/// carries every bit.
const Set<String> kSearchProseFields = {
  'note',
  'description',
  'text',
  'measurableTarget',
};

/// Names the person typed (a title, a name, a category of their own, the
/// make and model of a vehicle). Free text like the prose: it may touch any
/// area, so it enters a document only while every area is on, and then the
/// document carries every bit; the record itself is still found in its own
/// area by the rest of it. Two exceptions: the title of an education record
/// is its course, and the names of a record whose area is unclear make it
/// need every area (they are all it may be found by).
const List<String> kSearchFreeLabelFields = [
  'title',
  'name',
  'category',
  'make',
  'model',
];

/// Chosen values from a closed set.
const List<String> kSearchLabelFields = [
  'metric',
  'unit',
  'currency',
  'direction',
  'txType',
  'assetType',
  'assetClass',
  'physicalKind',
  'fuelType',
  'maintenanceType',
  'status',
  'horizon',
  'period',
  'subscriptionKind',
  'reminderKind',
  'frequency',
  'frequencyType',
  'streakType',
];

const List<String> kSearchNumberFields = [
  'value',
  'amount',
  'quantity',
  'targetAmount',
  'monthlyLimit',
  'sleepHours',
  'waterMl',
  'caloriesConsumed',
  'durationMinutes',
  'odometerKm',
  'mileageKm',
  'progressPercent',
  'totalValue',
];

const Set<String> _eventMoney = {
  'amount',
  'financeTxId',
  'assetId',
  'maintenanceType',
  'odometerKm',
  'energyKwh',
};

const Set<String> _intentMoney = {
  'targetAmount',
  'currentAmount',
  'monthlyContribution',
  'monthlyLimit',
  'amount',
  'subscriptionKind',
  'txType',
  'nextChargeDate',
  'currency',
  'assetId',
  'reminderKind',
  'dueMileageKm',
};

/// Kinds that never become a document: raw input of a capture and derived
/// statements (derived sensitive facts stay out of the search).
const Set<String> kSearchSkippedKinds = {kKindCaptureInput, kKindInference};

/// Area of a record from its structure. `null` = unclear: nothing in its
/// fields says which area its words belong to, so its words count as
/// sensitive in every area. `0` = education, the only area outside the
/// sensitive ones.
///
/// Relationships have no structural marker of their own (only `relatedIds`):
/// a record about a person is caught by "unclear = every area" and by its
/// free text, which needs every area.
int? _structuralArea(String kind, Map<String, Object?> p) {
  bool has(Set<String> keys) => keys.any((k) => p[k] != null);
  // Every module field that is set must agree; two that differ say nothing.
  String? module() {
    final named = {
      for (final k in const ['moduleType', 'linkedModule'])
        if (p[k] != null) p[k].toString().toLowerCase(),
    };
    return named.length == 1 ? named.single : null;
  }

  switch (kind) {
    case kKindMovement || kKindAsset:
      return SearchSensitive.finance;
    case kKindMeasurement:
      return SearchSensitive.health;
    case kKindEvent:
      if (has(_eventMoney)) return SearchSensitive.finance;
      return p['courseId'] != null ? 0 : null;
    case kKindIntent:
      // A health plan with a cost touches health and finance.
      final money = has(_intentMoney) ? SearchSensitive.finance : 0;
      final area = switch (module()) {
        'health' => SearchSensitive.health,
        'finance' => SearchSensitive.finance,
        'education' => 0,
        _ => null,
      };
      if (area == null) return money == 0 ? null : money;
      return area | money;
    default:
      return null;
  }
}

final RegExp _localDay = RegExp(r'^\d{4}-\d{2}-\d{2}$');

String _number(Object v) {
  if (v is num && v == v.roundToDouble() && v.abs() < 1e15) {
    return v.toInt().toString();
  }
  return v.toString();
}

/// The document of [record] for the areas in [enabledMask], or null when
/// nothing of it may come out: a deleted, unowned or unknown record, a kind
/// that is never searched, or a record of an area that is off.
SearchDocument? buildSearchDocument(RecordRow record, int enabledMask) {
  if (record.deleted || record.ownerRef.isEmpty) return null;
  if (kSearchSkippedKinds.contains(record.kind)) return null;
  if (lookupKind(record.kind, record.kindVersion) == null) return null;
  if (!_localDay.hasMatch(record.localDay)) return null;
  final day = int.parse(record.localDay.replaceAll('-', ''));
  final Map<String, Object?> payload;
  try {
    final decoded = jsonDecode(record.payload);
    if (decoded is! Map<String, Object?>) return null;
    payload = decoded;
  } on FormatException {
    return null;
  }

  final structural = _structuralArea(record.kind, payload);
  final related = payload['relatedIds'];
  final relations = related is List && related.isNotEmpty
      ? SearchSensitive.relationships
      : 0;
  final allOn = enabledMask & SearchSensitive.all == SearchSensitive.all;
  // A typed name of a record whose structure names its area (money, a
  // measurement, an asset) is left out unless every area is on, like its
  // free text: its own area decides whether the record is found, and the
  // words of a name never open it in another area. The title of a study
  // record is its course; the names of an unclear record count as before.
  final named = <String, String>{
    for (final f in kSearchFreeLabelFields)
      if (payload[f] case final String s
          when s.trim().isNotEmpty &&
              (structural == null ||
                  allOn ||
                  (structural == 0 && f == 'title')))
        f: s.trim(),
  };
  final parts = <SearchPart>[
    for (final MapEntry(:key, :value) in named.entries)
      (field: key, value: value),
    for (final f in kSearchLabelFields)
      if (payload[f] case final String s when s.trim().isNotEmpty)
        (field: f, value: s.trim()),
    for (final f in kSearchNumberFields)
      if (payload[f] case final num n) (field: f, value: _number(n)),
  ];
  var mask = (structural ?? 0) | relations;
  if (structural == null && parts.isNotEmpty) mask = SearchSensitive.all;
  // Only the title of an education record is its course; any other typed
  // name may touch any area.
  final freeNames = structural == 0
      ? named.keys.where((f) => f != 'title')
      : named.keys;
  if (freeNames.isNotEmpty) mask = SearchSensitive.all;

  if (allOn) {
    for (final f in kSearchProseFields) {
      if (payload[f] case final String s when s.trim().isNotEmpty) {
        parts.add((field: f, value: s.trim()));
        mask = SearchSensitive.all;
      }
    }
  }
  if (parts.isEmpty) return null;
  if (mask & ~enabledMask != 0) return null;
  final entities = <String>{
    if (related is List)
      for (final id in related)
        if (id is String && id.isNotEmpty) 'person:$id',
    for (final (field, type) in _entityFields)
      if (payload[field] case final String id when id.isNotEmpty) '$type:$id',
    // The areas the record belongs to by its structure, for a filter; the
    // free text that makes a document carry every bit does not count here.
    for (final MapEntry(:key, :value) in SearchAreas.bits.entries)
      if (((structural ?? 0) | relations) & value != 0) 'area:$key',
  };
  return SearchDocument(
    ref: record.id,
    kind: record.kind,
    owner: record.ownerRef,
    day: day,
    sensitive: mask,
    body: [for (final part in parts) part.value].join(' '),
    entities: entities.toList(),
    parts: parts,
  );
}

const List<(String, String)> _entityFields = [
  ('assetId', 'asset'),
  ('courseId', 'course'),
  ('goalId', 'goal'),
  ('routineId', 'routine'),
];

/// Prefix of the ref of a memory fact's document; never the id of a record.
const String kMemoryRefPrefix = 'memory:';

/// The document of a kept memory fact of [owner] for the areas in
/// [enabledMask], or null when it may not come out: forgotten (deleted,
/// a rejection marker), offered and not yet kept, no longer carried by the
/// numbers, empty, a relation derived from a sensitive area (left out at
/// the start), or while any sensitive area is off: what the person wrote
/// freely may touch every area, so it comes out only while all are on.
SearchDocument? buildMemoryDocument(
  MemoryFact fact,
  String owner,
  int enabledMask,
) {
  if (owner.isEmpty) return null;
  if (!fact.inUse || fact.rejectionMarker || fact.evicted) return null;
  if (fact.isDerived && fact.sensitive != null) return null;
  if (enabledMask & SearchSensitive.all != SearchSensitive.all) return null;
  final text = fact.content.trim();
  if (text.isEmpty) return null;
  final added = DateTime.tryParse(fact.addedAt)?.toLocal();
  if (added == null) return null;
  final category = SearchAreas.bits[fact.category] == null
      ? null
      : fact.category;
  return SearchDocument(
    ref: '$kMemoryRefPrefix${fact.id}',
    kind: kKindMemory,
    owner: owner,
    day: added.year * 10000 + added.month * 100 + added.day,
    sensitive: SearchSensitive.all,
    body: text,
    entities: [if (category != null) 'area:$category'],
    parts: [(field: 'text', value: text)],
  );
}

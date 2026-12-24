import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/search/search_fold.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/data/database/app_database.dart';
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
        mask |= bits[category] ?? SearchSensitive.all;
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

  String get folded => searchFold(body);
}

/// Words the person wrote freely. They may touch any area, so they enter a
/// document only while every sensitive area is on, and then the document
/// carries every bit.
const Set<String> kSearchProseFields = {
  'note',
  'description',
  'text',
  'measurableTarget',
};

/// Short labels and chosen values.
const List<String> kSearchLabelFields = [
  'title',
  'name',
  'metric',
  'unit',
  'category',
  'currency',
  'direction',
  'txType',
  'assetType',
  'assetClass',
  'physicalKind',
  'make',
  'model',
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
/// sensitive in every area.
int? _structuralArea(String kind, Map<String, Object?> p) {
  bool has(Set<String> keys) => keys.any((k) => p[k] != null);
  String? module() =>
      (p['moduleType'] ?? p['linkedModule'])?.toString().toLowerCase();
  switch (kind) {
    case kKindMovement || kKindAsset:
      return SearchSensitive.finance;
    case kKindMeasurement:
      return SearchSensitive.health;
    case kKindEvent:
      if (has(_eventMoney)) return SearchSensitive.finance;
      return p['courseId'] != null ? 0 : null;
    case kKindIntent:
      if (has(_intentMoney)) return SearchSensitive.finance;
      return switch (module()) {
        'health' => SearchSensitive.health,
        'finance' => SearchSensitive.finance,
        'education' => 0,
        _ => null,
      };
    default:
      return null;
  }
}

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
  final day = int.tryParse(record.localDay.replaceAll('-', ''));
  if (day == null || record.localDay.length != 10) return null;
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
  final words = <String>[
    for (final f in kSearchLabelFields)
      if (payload[f] case final String s when s.trim().isNotEmpty) s.trim(),
    for (final f in kSearchNumberFields)
      if (payload[f] case final num n) _number(n),
  ];
  var mask = (structural ?? 0) | relations;
  if (structural == null && words.isNotEmpty) mask = SearchSensitive.all;

  final allOn = enabledMask & SearchSensitive.all == SearchSensitive.all;
  if (allOn) {
    for (final f in kSearchProseFields) {
      if (payload[f] case final String s when s.trim().isNotEmpty) {
        words.add(s.trim());
        mask = SearchSensitive.all;
      }
    }
  }
  if (words.isEmpty) return null;
  if (mask & ~enabledMask != 0) return null;
  return SearchDocument(
    ref: record.id,
    kind: record.kind,
    owner: record.ownerRef,
    day: day,
    sensitive: mask,
    body: words.join(' '),
  );
}

/// L2-085 — learning from a correction. After the person corrects one field
/// of a record saved from a story, they choose "only once" (nothing is
/// learned) or "always": a rule of the owner that from then on gives the
/// same value to that field in records of the same kind whose words hold the
/// rule's words. Pure values, no storage.
library;

import 'package:lifeos/domain/story/story_types.dart' show Money, Quantity;

/// The five areas a rule can belong to. A kind outside them learns nothing.
enum CorrectionArea { money, health, day, growth, people }

/// The memory permission an area needs besides the learning switch
/// (L2-096: health, finance, relationships); null = no sensitive area.
String? sensitiveCategoryOf(CorrectionArea area) => switch (area) {
  CorrectionArea.money => 'finance',
  CorrectionArea.health => 'health',
  CorrectionArea.people => 'relationships',
  CorrectionArea.day || CorrectionArea.growth => null,
};

const _areas = <String, CorrectionArea>{
  'expense': CorrectionArea.money,
  'finance_rule': CorrectionArea.money,
  'finance_goal': CorrectionArea.money,
  'finance_budget': CorrectionArea.money,
  'finance_subscription': CorrectionArea.money,
  'finance_asset': CorrectionArea.money,
  'asset': CorrectionArea.money,
  'measure': CorrectionArea.health,
  'meal': CorrectionArea.health,
  'workout': CorrectionArea.health,
  'body': CorrectionArea.health,
  'vitals': CorrectionArea.health,
  'task': CorrectionArea.day,
  'routine': CorrectionArea.day,
  'habit_check': CorrectionArea.day,
  'tracker': CorrectionArea.day,
  'tracker_plan': CorrectionArea.day,
  'category': CorrectionArea.day,
  'study': CorrectionArea.growth,
  'life_plan': CorrectionArea.growth,
  'life_plan_progress': CorrectionArea.growth,
  'journal_entry': CorrectionArea.growth,
};

/// The area of a story kind; null = the kind learns nothing. No people kind
/// tells records yet: the people area learns once one does.
CorrectionArea? correctionAreaOf(String kindId) {
  final a = _areas[kindId];
  if (a != null) return a;
  if (kindId.startsWith('person') || kindId.startsWith('people')) {
    return CorrectionArea.people;
  }
  return null;
}

/// What the person chose after a correction.
enum CorrectionChoice { once, always }

final _word = RegExp(r'\p{L}+', unicode: true);

/// The words of a text as a rule compares them: letters only (numbers,
/// amounts and signs left out), lower case, the Turkish I folded.
Set<String> correctionWordsOf(String text) => {
  for (final m in _word.allMatches(
    text.replaceAll('̇', '').replaceAll(RegExp('[İIı]'), 'i'),
  ))
    m.group(0)!.toLowerCase(),
};

/// Whether a rule can keep [v]: text, a number, a yes/no, an amount of
/// money or a quantity with its unit.
bool storableRuleValue(Object? v) =>
    v is String || v is num || v is bool || v is Money || v is Quantity;

Object? _encode(Object v) => switch (v) {
  Money(:final minor, :final currency) => {'minor': minor, 'cur': currency},
  Quantity(:final value, :final unit) => {'qty': value, 'unit': unit},
  _ => v,
};

Object? _decode(Object? v) {
  if (v is String || v is num || v is bool) return v;
  if (v is Map) {
    final minor = v['minor'], cur = v['cur'], qty = v['qty'], unit = v['unit'];
    if (minor is int && cur is String && v.length == 2) {
      return Money(minor, cur);
    }
    if (qty is num && unit is String && v.length == 2) {
      return Quantity(qty.toDouble(), unit);
    }
  }
  return null;
}

/// One rule of an owner: records of [kindId] whose words hold every word of
/// [words] get [value] in [field].
class CorrectionRule {
  const CorrectionRule({
    required this.id,
    required this.ownerRef,
    required this.kindId,
    required this.field,
    required this.value,
    required this.words,
    required this.createdAt,
    this.changed = const [],
    this.withdrawnAt,
  });

  final String id;
  final String ownerRef;
  final String kindId;
  final String field;

  /// A value [storableRuleValue] takes, as the kind's field holds it.
  final Object value;
  final Set<String> words;
  final int createdAt;

  /// Journal ids of the records the rule changed when it was made (what a
  /// withdrawal may take back), as 'recordId|journalId'.
  final List<String> changed;

  /// Set when the person took the rule back; a withdrawn rule changes
  /// nothing any more.
  final int? withdrawnAt;

  bool get active => withdrawnAt == null;

  CorrectionArea? get area => correctionAreaOf(kindId);

  /// Whether the words of a record's story meet this rule.
  bool meets(String kind, String text) =>
      kind == kindId &&
      words.isNotEmpty &&
      correctionWordsOf(text).containsAll(words);

  CorrectionRule copyWith({List<String>? changed, int? withdrawnAt}) =>
      CorrectionRule(
        id: id,
        ownerRef: ownerRef,
        kindId: kindId,
        field: field,
        value: value,
        words: words,
        createdAt: createdAt,
        changed: changed ?? this.changed,
        withdrawnAt: withdrawnAt ?? this.withdrawnAt,
      );

  Map<String, Object?> toJson() => {
    'id': id,
    'owner': ownerRef,
    'kind': kindId,
    'field': field,
    'value': _encode(value),
    'words': (words.toList()..sort()),
    'at': createdAt,
    'changed': changed,
    if (withdrawnAt != null) 'withdrawn': withdrawnAt,
  };

  /// Null for a row that is not a whole rule (never guessed).
  static CorrectionRule? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'], owner = raw['owner'], kind = raw['kind'];
    final field = raw['field'], value = _decode(raw['value']), at = raw['at'];
    final words = raw['words'], changed = raw['changed'] ?? const [];
    final withdrawn = raw['withdrawn'];
    if (id is! String ||
        owner is! String ||
        kind is! String ||
        field is! String ||
        value == null ||
        at is! int ||
        words is! List ||
        changed is! List ||
        (withdrawn != null && withdrawn is! int)) {
      return null;
    }
    return CorrectionRule(
      id: id,
      ownerRef: owner,
      kindId: kind,
      field: field,
      value: value,
      words: {for (final w in words) '$w'},
      createdAt: at,
      changed: [for (final c in changed) '$c'],
      withdrawnAt: withdrawn as int?,
    );
  }
}

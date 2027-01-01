/// L2-062 — the types of one story on its way to saved records.
///
/// A story is what the person typed, said or pasted at once. Kinds read its
/// parts and PROPOSE; nothing is written before the person chooses an item of
/// the confirm strip. Every value a proposal shows has a source: the words it
/// came from ([SourceSpan]) or a named conversion ([SourceConversion]). Pure
/// Dart, no I/O.
library;

import 'package:lifeos/domain/capture/capture_candidate_days.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/sources/source_types.dart';

export 'package:lifeos/domain/model_check/model_answer_sources.dart'
    show SourceConversion, SourceField;
export 'package:lifeos/domain/sources/source_types.dart' show SourceRecordRef;

/// Where a story came from. [example] never writes.
enum StoryOrigin { typed, voice, picture, pasted, example }

/// The kind of source the model check uses for an origin. An example is
/// checked like typed text; it is never written anyway.
SourceKind sourceKindOf(StoryOrigin origin) => switch (origin) {
  StoryOrigin.typed || StoryOrigin.example => SourceKind.typed,
  StoryOrigin.voice => SourceKind.voice,
  StoryOrigin.picture => SourceKind.picture,
  StoryOrigin.pasted => SourceKind.pasted,
};

/// One story as the person sent it.
class StoryInput {
  const StoryInput({
    required this.inputId,
    required this.text,
    required this.ownerRef,
    required this.writtenAt,
    this.origin = StoryOrigin.typed,
    this.appLanguage,
    this.profileCurrency,
    this.currencyChosen = true,
    this.dayFirst = true,
    this.monthNames = const [],
    this.temporary = false,
  }) : assert(ownerRef != '');

  /// The same story in other words of the same text (a sum in digits).
  StoryInput withText(String text) => StoryInput(
    inputId: inputId,
    text: text,
    ownerRef: ownerRef,
    writtenAt: writtenAt,
    origin: origin,
    appLanguage: appLanguage,
    profileCurrency: profileCurrency,
    currencyChosen: currencyChosen,
    dayFirst: dayFirst,
    monthNames: monthNames,
    temporary: temporary,
  );

  /// The idempotency root: the raw draft id when one exists, else an id made
  /// at send. Part of every item id and every write key of this story.
  final String inputId;

  /// The text, trimmed ONCE at send. Every [SourceSpan] points into it.
  final String text;

  /// Owner key taken once at send ('guest' or 'acct:<scope>'), never ''.
  final String ownerRef;

  /// Local time the person wrote it; a story without a day speaks of it.
  final DateTime writtenAt;
  final StoryOrigin origin;
  final String? appLanguage;

  /// ISO code of the profile currency; null = unknown (money then asks).
  final String? profileCurrency;

  /// False: [profileCurrency] is only the default the finance store keeps
  /// without a profile; the person never chose it. A named currency ('USD',
  /// 'dollars') is read as named; a bare sign ('\$') is not read as the
  /// default: its currency is asked.
  final bool currencyChosen;

  /// The profile currency a bare sign or a plain number may be read as:
  /// null while the person chose none.
  String? get signCurrency => currencyChosen ? profileCurrency : null;

  /// Date order of the person's region; null = a date like 03/04 is asked.
  final bool? dayFirst;
  final List<String> monthNames;

  /// L2-057: sent in a temporary chat. Its words are never kept: not in the
  /// strip's log, not in a saved record's origin; nothing of it is saved
  /// without the person's tap, and it is never merged with other inputs.
  final bool temporary;
}

/// Characters [start, end) of [StoryInput.text].
class SourceSpan {
  const SourceSpan(this.start, this.end) : assert(start <= end);
  final int start;
  final int end;

  bool overlaps(SourceSpan o) =>
      start < o.end && o.start < end ||
      (start == end && o.start <= start && start < o.end) ||
      (o.start == o.end && start <= o.start && o.start < end);

  String of(String text) => text.substring(start, end);

  @override
  bool operator ==(Object other) =>
      other is SourceSpan && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => '[$start, $end)';
}

/// One field of a proposal. [value] null = asked. A value without [span] is
/// allowed only with a named [conversion] other than
/// [SourceConversion.asWritten].
class SourcedField {
  const SourcedField({
    required this.key,
    required this.spec,
    this.value,
    this.span,
    this.conversion = SourceConversion.asWritten,
    this.checkFields = const {},
  });

  /// Stable within the kind ('amount', 'day', 'value', ...). Equal to the data
  /// key the kind uses in its model row, so a [SourceGap] finds its field.
  final String key;
  final FieldSpec spec;
  final Object? value;
  final SourceSpan? span;
  final SourceConversion conversion;

  /// The fields of the model check this field maps to (money: amount and
  /// currency). Empty = not checked there.
  final Set<SourceField> checkFields;

  bool get asked => value == null;

  /// A shown value without a source is a defect of the kind.
  bool get hasSource =>
      value == null || span != null || conversion != SourceConversion.asWritten;

  SourcedField copyWith({
    Object? value,
    SourceSpan? span,
    SourceConversion? conversion,
    bool clearSpan = false,
  }) => SourcedField(
    key: key,
    spec: spec,
    value: value ?? this.value,
    span: clearSpan ? null : (span ?? this.span),
    conversion: conversion ?? this.conversion,
    checkFields: checkFields,
  );
}

/// How the strip shows and edits a field. The strip owns the widgets; a kind
/// only describes.
sealed class FieldSpec {
  const FieldSpec();
}

/// Value: [Money] (amount AND currency in one field).
final class MoneySpec extends FieldSpec {
  const MoneySpec();
}

/// Value: [Quantity] in one of [units].
final class QuantitySpec extends FieldSpec {
  const QuantitySpec(this.units);
  final List<String> units;
}

/// Value: a local day 'yyyy-MM-dd'.
final class DaySpec extends FieldSpec {
  const DaySpec();
}

/// Value: 'HH:mm'.
final class TimeSpec extends FieldSpec {
  const TimeSpec();
}

final class TextSpec extends FieldSpec {
  const TextSpec({this.maxLength = 200});
  final int maxLength;
}

/// Value: one of [options] (l10n keys).
final class ChoiceSpec extends FieldSpec {
  const ChoiceSpec(this.options, {this.names = const {}});
  final List<String> options;

  /// The names the person gave the things some options stand for (an option
  /// or the value it saves -> their own name); the strip shows these, never
  /// the option or the id itself.
  final Map<String, String> names;
}

/// A thing a record is about: a person, an account, a place, or one of the
/// owner's things (a vehicle, an appliance: L2-067).
enum EntityKind { person, account, place, thing }

/// One entity of the owner, as its own store names it.
class EntityRef {
  const EntityRef({required this.kind, required this.id, required this.label})
    : assert(id != '');
  final EntityKind kind;
  final String id;

  /// The name the person gave it ("Ayşe", "Garanti", "Ev").
  final String label;

  Map<String, Object?> toJson() => {
    'kind': kind.name,
    'id': id,
    'label': label,
  };

  static EntityRef? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final kind = EntityKind.values.asNameMap()[raw['kind']];
    final id = raw['id'], label = raw['label'];
    if (kind == null || id is! String || id.isEmpty || label is! String) {
      return null;
    }
    return EntityRef(kind: kind, id: id, label: label);
  }

  @override
  bool operator ==(Object other) =>
      other is EntityRef && other.kind == kind && other.id == id;

  @override
  int get hashCode => Object.hash(kind, id);

  @override
  String toString() => 'EntityRef(${kind.name}:$id)';
}

/// The person's answer "none of them" to a name clash: no link is kept.
class NoEntity {
  const NoEntity();

  @override
  bool operator ==(Object other) => other is NoEntity;

  @override
  int get hashCode => 0;
}

/// L2-063 — value of an entity field: [EntityRef] (linked) or [NoEntity]
/// (the person chose none). Null = asked (a clash not answered yet).
///
/// A choice, so a strip that knows choices offers it: [options] are
/// [entityOptionOf] of each candidate plus [noEntityOption]; the label of an
/// option is the candidate's [EntityRef.label]. The proposal takes either the
/// option string or the [EntityRef] / [NoEntity] itself.
final class EntitySpec extends ChoiceSpec {
  EntitySpec(this.candidates)
    : super([for (final c in candidates) entityOptionOf(c), noEntityOption]);

  /// What the strip offers: the clash (two or more) or the one linked.
  final List<EntityRef> candidates;

  /// The candidate or [NoEntity] an option stands for; null when unknown.
  Object? valueOf(Object? option) {
    if (option is NoEntity || option == noEntityOption) {
      return const NoEntity();
    }
    for (final c in candidates) {
      if (c == option || entityOptionOf(c) == option) return c;
    }
    return null;
  }
}

/// The option of [e] in an [EntitySpec] ('entity:<kind>:<id>').
String entityOptionOf(EntityRef e) => 'entity:${e.kind.name}:${e.id}';

/// The option "none of them".
const String noEntityOption = 'entity:none';

/// Minor units plus ISO currency; never a double, never summed across
/// currencies.
/// The currency of a [Money] whose amount was told with a sign the person's
/// own currency does not resolve: the amount stays, the currency is asked.
/// Never written (the check blocks it; every store refuses it).
const currencyAsked = '';

class Money {
  const Money(this.minor, this.currency);
  final int minor;
  final String currency;

  @override
  bool operator ==(Object other) =>
      other is Money && other.minor == minor && other.currency == currency;

  @override
  int get hashCode => Object.hash(minor, currency);

  @override
  String toString() => 'Money($minor $currency)';
}

class Quantity {
  const Quantity(this.value, this.unit);
  final double value;
  final String unit;

  @override
  bool operator ==(Object other) =>
      other is Quantity && other.value == value && other.unit == unit;

  @override
  int get hashCode => Object.hash(value, unit);

  @override
  String toString() => 'Quantity($value $unit)';
}

/// A problem the validator finds in field [key]. Never fixed silently.
class FieldProblem {
  const FieldProblem(this.key, this.code);
  final String key;
  final String code;

  @override
  bool operator ==(Object other) =>
      other is FieldProblem && other.key == key && other.code == code;

  @override
  int get hashCode => Object.hash(key, code);

  @override
  String toString() => 'FieldProblem($key, $code)';
}

/// What one kind proposes for one part. Leaves subclass it (immutable).
abstract class Proposal {
  const Proposal();

  /// 'expense', 'measure', 'tracker', ...
  String get kindId;

  /// Index in RoutedMessage.parts; -1 for a model row no part holds and for
  /// a source record.
  int get partIndex;

  /// Further parts this proposal read to their last word ("..., next payment
  /// today" behind a subscription): they are answered with it.
  Set<int> get moreParts => const {};

  /// The words this proposal covers; `SourceSpan(0, 0)` for a source record.
  SourceSpan get span;
  List<SourcedField> get fields;

  /// Fix: a copy with [key] set to [value]; the field's span becomes null and
  /// its conversion [SourceConversion.confirmed].
  Proposal withField(String key, Object? value);

  /// For the raw draft and the tests; no secret, no other person's data.
  Map<String, Object?> toJson();

  /// The record outside a story this proposal came from (requests/L2-151.md);
  /// null for a story proposal.
  SourceRecordRef? get source => null;

  /// The proposal's own words for the day rule of the whole story
  /// (`resolveCaptureDays` over all proposals in text order). Null = this
  /// proposal has no day.
  CaptureDayPart? get dayPart => null;

  /// The day the story rule gave this proposal; the kind sets its day field
  /// (asked when [day] asks). Default: unchanged.
  Proposal withDay(ResolvedDay day) => this;

  SourcedField? field(String key) {
    for (final f in fields) {
      if (f.key == key) return f;
    }
    return null;
  }
}

enum KindRelease { off, on }

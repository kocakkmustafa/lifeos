/// L2-085 — the words of a value a rule learned from a correction holds, or
/// would hold: in the question, the preview and the rules list, the old and
/// the new value read in the words of the app or of the person, never as an
/// id or an option key. A choice reads by its label, a link by the name the
/// linked record of the SAME owner has now; a linked record that is gone
/// reads as a plain sentence. Null = the value has no words, and then no
/// rule is offered for it (`correction_fields.dart` decides every field;
/// its guard proves the words in every language).
library;

import 'package:lifeos/application/story/correction_fields.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/story_history_values.dart';

/// The words of [value] in field [field] of [kindId] of [ownerRef]. [spec] is
/// the record's own field spec where one is at hand (the preview and the
/// question); the rules list has none and reads links from [directory]
/// (default: the one bound at start).
Future<String?> ruleValueWords({
  required AppLocalizations s,
  required String locale,
  required String ownerRef,
  required String kindId,
  required String field,
  required Object? value,
  FieldSpec? spec,
  EntityDirectory? directory,
}) async {
  if (value == null) return s.stripAsked;
  switch (correctionFieldOf(kindId, field)) {
    case RuleMoney():
      return value is Money
          ? historyValueText(
              SourcedField(key: field, spec: const MoneySpec(), value: value),
              s: s,
              locale: locale,
            )
          : null;
    case RuleQuantity():
      if (value is! Quantity) return null;
      final own = historyValueText(
        SourcedField(
          key: field,
          spec: QuantitySpec([value.unit]),
          value: value,
        ),
        s: s,
        locale: locale,
      );
      if (own != null && own != s.storyHistoryValueOther) return own;
      return StoryValueWordPorts.quantity?.call(s, locale, value);
    case RuleChoice(:final options):
      if (value is! String || !options.contains(value)) return null;
      final w = StoryValueWordPorts.option?.call(
        s,
        locale,
        kindId,
        field,
        spec,
        value,
      );
      return w == null || w.trim().isEmpty ? null : w;
    case RuleLink(:final kind):
      if (value == noEntityOption) return s.stripEntityNone;
      final link = linkOf(kind, value);
      if (link == null) return null;
      final dir = directory ?? EntityDirectories.current;
      if (dir != null) {
        try {
          for (final e in await dir.entitiesOf(ownerRef)) {
            if (e.kind == link.$1 && e.id == link.$2) {
              return e.label.trim().isEmpty ? s.correctionValueGone : e.label;
            }
          }
          // Read, and not there any more: said so, never its id.
          return s.correctionValueGone;
        } on Object {
          // An unreadable directory: the record's own name below.
        }
      }
      return _labelIn(spec, value as String);
    case RuleNever():
      return null;
  }
}

/// The name a record's own field gives a link option; null when none.
String? _labelIn(FieldSpec? spec, String option) {
  if (spec is EntitySpec) {
    final v = spec.valueOf(option);
    if (v is EntityRef && v.label.trim().isNotEmpty) return v.label;
    return null;
  }
  if (spec is ChoiceSpec) {
    final n = spec.names[option];
    if (n != null && n.trim().isNotEmpty) return n;
  }
  return null;
}

// L2-085 — the guard of the words of learning from a correction. It walks
// EVERY kind of the live list and every field its source can correct, and
// turns red when a kind or a field is not decided in `correction_fields.dart`,
// when a kind's option is not known there, or when the old or the new value
// of a field a rule can be made for has no words, or shows an id, an option
// key or a text key, in any language the app builds. A new kind, field,
// option or unit without words fails here by itself.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/di/correction_learning_binding.dart';
import 'package:lifeos/application/story/correction_fields.dart';
import 'package:lifeos/application/story/kinds/body_kind.dart';
import 'package:lifeos/application/story/kinds/meal_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/kinds/vitals_kind.dart';
import 'package:lifeos/application/story/kinds/workout_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/domain/story/correction_rule.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/strip_words.dart' show stripSymbolUnits;
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/widgets/correction_value_words.dart';
import 'package:lifeos/shared/widgets/story_history_values.dart';

import '../../features/story/strip_words_guard_test.dart' show rawReason;

/// Every language the app builds (the 14 and the three aliases).
final _all = [
  for (final loc in AppLocalizations.supportedLocales)
    (loc.toString(), lookupAppLocalizations(loc)),
];

/// Kind id -> the source files that build and correct its fields.
const _sources = {
  'expense': ['expense_kind.dart'],
  'measure': ['measure_kind.dart'],
  'asset': ['asset_kind.dart'],
  'tracker': ['tracker_kind.dart'],
  'category': ['category_kind.dart'],
  'tracker_plan': ['plan_kind.dart'],
  'finance_rule': ['finance_rule_kind.dart'],
  'finance_budget': ['budget_kind.dart'],
  'finance_goal': ['finance_goal_kind.dart'],
  'finance_subscription': ['subscription_kind.dart'],
  'finance_asset': ['portfolio_kind.dart'],
  'study': ['study_kind.dart'],
  'workout': ['workout_kind.dart'],
  'meal': ['meal_kind.dart'],
  'body': ['body_kind.dart'],
  'vitals': ['vitals_kind.dart'],
  'task': ['task_kind.dart'],
  'routine': ['routine_kind.dart'],
  'life_plan': ['life_plan_kind.dart'],
  'life_plan_progress': ['life_plan_kind.dart'],
  'habit_check': ['habit_check_kind.dart'],
  'journal_entry': ['journal_entry_kind.dart'],
  'person': ['person_kind.dart'],
};

String _src(String file) =>
    File('lib/application/story/kinds/$file').readAsStringSync();

/// The text of the call or block opening at [open], nested brackets kept.
String _block(String s, int open) {
  var depth = 0;
  for (var i = open; i < s.length; i++) {
    final c = s[i];
    if (c == '(' || c == '[' || c == '{') depth++;
    if (c == ')' || c == ']' || c == '}') {
      depth--;
      if (depth == 0) return s.substring(open + 1, i);
    }
  }
  return s.substring(open + 1);
}

final _lit = RegExp(r"'([A-Za-z0-9_%]+)'");

/// Every field key the source of a kind builds or corrects: `key: 'x'`,
/// the money and words helpers, and the cases of each `withField`.
Set<String> _fieldsIn(String text) {
  final out = <String>{
    for (final m in RegExp(
      r"(?:key:\s*|wordsField\(\s*|moneyField\(\s*)'(\w+)'",
    ).allMatches(text))
      m[1]!,
  };
  for (final m in RegExp(
    r'Proposal withField\(String \w+, Object\? \w+\)\s*(?:=>|\{)',
  ).allMatches(text)) {
    // A block body, or an expression: `=> switch (key) {` (the cases are
    // in the switch's braces, not in its parenthesis).
    var open = m.end - 1;
    if (text[open] != '{') {
      final sw = RegExp(
        r'switch\s*\([^)]*\)\s*\{',
      ).matchAsPrefix(text.substring(m.end).trimLeft());
      if (sw == null) continue;
      open = text.indexOf('{', m.end);
    }
    final body = _block(text, open);
    for (final c in RegExp(
      r"(?:case\s+|^\s*)'(\w+)'(?:\s+when\b.*?)?\s*(?:=>|:)",
      multiLine: true,
    ).allMatches(body)) {
      out.add(c[1]!);
    }
  }
  return out;
}

/// Every option literal a `ChoiceSpec(...)` of the source names (named
/// lists are the constants the table itself holds).
Set<String> _optionsIn(String text) {
  final out = <String>{};
  for (final m in RegExp(r'ChoiceSpec\(').allMatches(text)) {
    var args = _block(text, m.end - 1);
    final names = args.indexOf('names:');
    if (names >= 0) args = args.substring(0, names);
    for (final l in _lit.allMatches(args)) {
      out.add(l[1]!);
    }
  }
  // Private option lists: `static const _xSpec = ChoiceSpec([...])` is read
  // above; option enums give their option through the table's own lists.
  return out;
}

/// Every unit a quantity of a story kind can carry.
Set<String> _units() {
  final out = <String>{
    for (final t in MeasureType.values) t.unit,
    for (final m in BodyMetric.values) m.unit,
    for (final m in VitalsMetric.values) m.unit,
    MealKind.kcalUnit,
    MealKind.gramUnit,
    WorkoutKind.unit,
  };
  final quantity = RegExp(r"Quantity\([^;]*?,\s*'([A-Za-z%]+)'\s*\)");
  final constant = RegExp(r"[uU]nit\s*=\s*'([A-Za-z%]+)'");
  final spec = RegExp(r"QuantitySpec\(\s*(?:const\s*)?\[([^\]]*)\]");
  for (final f in Directory(
    'lib/application/story',
  ).listSync(recursive: true)) {
    if (f is! File || !f.path.endsWith('.dart')) continue;
    final src = f.readAsStringSync();
    for (final m in [
      ...quantity.allMatches(src),
      ...constant.allMatches(src),
    ]) {
      out.add(m[1]!);
    }
    for (final m in spec.allMatches(src)) {
      for (final l in _lit.allMatches(m[1]!)) {
        out.add(l[1]!);
      }
    }
  }
  return out;
}

/// The owner A's records [list]; owner B's [other].
class _Dir implements EntityDirectory {
  const _Dir(this.list, {this.other = const []});
  final List<EntityRef> list;
  final List<EntityRef> other;
  @override
  Future<List<EntityRef>> entitiesOf(String ownerRef) async =>
      switch (ownerRef) {
        'acct:a' => list,
        'acct:b' => other,
        _ => const [],
      };
}

AppLocalizations _l(String tag) => _all.firstWhere((e) => e.$1 == tag).$2;

/// The English words of a value read with [dir] as the owner's records.
Future<String?> _en(
  String kind,
  String field,
  Object v,
  EntityDirectory dir, {
  String owner = 'acct:a',
}) => ruleValueWords(
  s: _l('en'),
  locale: 'en',
  ownerRef: owner,
  kindId: kind,
  field: field,
  value: v,
  directory: dir,
);

void main() {
  setUpAll(bindCorrectionLearning);
  tearDownAll(unbindCorrectionLearning);

  test('every listed kind is decided, field by field, with its area', () {
    final listed = {for (final k in allListedKinds()) k.id};
    expect(listed, isNotEmpty);
    for (final id in listed) {
      expect(
        correctionFields.containsKey(id),
        isTrue,
        reason: 'kind $id has no line in correction_fields.dart',
      );
      expect(
        correctionAreaOf(id),
        isNotNull,
        reason: 'kind $id belongs to none of the five areas',
      );
      expect(_sources.containsKey(id), isTrue, reason: 'no source of $id');
    }
    // No line for a kind that is gone.
    for (final id in correctionFields.keys) {
      expect(listed.contains(id), isTrue, reason: 'stale line $id');
    }
  });

  test('every field a kind builds or corrects is decided; every option of a '
      'choice is known', () {
    final byFile = <String, Set<String>>{};
    for (final MapEntry(key: kind, value: files) in _sources.entries) {
      for (final f in files) {
        (byFile[f] ??= {}).add(kind);
      }
    }
    for (final MapEntry(key: file, value: kinds) in byFile.entries) {
      final text = _src(file);
      final decided = {for (final k in kinds) ...?correctionFields[k]?.keys};
      final fields = _fieldsIn(text);
      expect(fields, isNotEmpty, reason: 'no field found in $file');
      for (final key in fields) {
        expect(
          decided.contains(key),
          isTrue,
          reason: 'field $key of $file is not decided in correction_fields',
        );
      }
      final known = {
        for (final k in kinds)
          for (final f in correctionFields[k]!.values)
            if (f is RuleChoice) ...f.options,
      };
      for (final o in _optionsIn(text)) {
        expect(
          known.contains(o),
          isTrue,
          reason: 'option $o of $file is not known to correction_fields',
        );
      }
    }
  });

  Future<void> expectWords(
    String kind,
    String field,
    Object? value, {
    FieldSpec? spec,
    EntityDirectory? dir,
  }) async {
    for (final (tag, l) in _all) {
      final w = await ruleValueWords(
        s: l,
        locale: tag,
        ownerRef: 'acct:a',
        kindId: kind,
        field: field,
        value: value,
        spec: spec,
        directory: dir ?? const _Dir([]),
      );
      final where = '$kind.$field = $value in $tag';
      expect(w, isNotNull, reason: '$where has no words');
      // A unit written as its international symbol is no id ('mmHg').
      final plain = w!.replaceAll(
        RegExp('\\b(?:${stripSymbolUnits.join('|')})\\b'),
        '',
      );
      expect(rawReason(plain, {'$value'}), isNull, reason: '$where: "$w"');
      expect(w, isNot(l.storyHistoryValueOther), reason: where);
    }
  }

  test(
    'the old and the new value of every learnable field read in words in '
    'every language: options by their label, amounts and units, "not said"',
    () async {
      final units = _units();
      for (final MapEntry(key: kind, value: fields)
          in correctionFields.entries) {
        for (final MapEntry(key: field, value: form) in fields.entries) {
          if (form is RuleNever) continue;
          // An old value that was never said reads as such.
          await expectWords(kind, field, null);
          switch (form) {
            case RuleChoice(:final options):
              expect(options, isNotEmpty, reason: '$kind.$field');
              for (final o in options) {
                expect(
                  ruleValueKeepable(kind, field, o),
                  isTrue,
                  reason: '$kind.$field $o',
                );
                await expectWords(kind, field, o, spec: ChoiceSpec(options));
              }
            case RuleMoney():
              for (final c in ['TRY', 'USD', 'EUR', 'JPY', 'GBP']) {
                await expectWords(kind, field, Money(123450, c));
              }
            case RuleQuantity():
              for (final u in units) {
                await expectWords(kind, field, Quantity(1500, u));
                await expectWords(kind, field, Quantity(2.5, u));
              }
              // A unit the person typed is their own word.
              await expectWords(kind, field, const Quantity(3, 'sayfa'));
            case RuleLink(kind: final linkKind):
              // The id as the kind keeps it: a thing made from a story.
              const id = 'asset:story:in-1:item-1:0';
              final e = EntityRef(kind: linkKind, id: id, label: 'Mavi');
              // Another owner's record with the same id is never read.
              final other = EntityRef(kind: linkKind, id: id, label: 'Gri');
              final dir = _Dir([e], other: [other]);
              expect(ruleValueKeepable(kind, field, id), isTrue);
              await expectWords(kind, field, id, dir: dir);
              expect(await _en(kind, field, id, dir), 'Mavi');
              expect(await _en(kind, field, id, dir, owner: 'acct:b'), 'Gri');
              // Gone from the owner's records: a plain sentence, no id.
              await expectWords(kind, field, id);
              expect(
                await _en(kind, field, id, _Dir(const [], other: [other])),
                _l('en').correctionValueGone,
              );
            case RuleNever():
              break;
          }
        }
      }
    },
  );

  test('the history card reads an option of the kind by its label, not '
      '"one more detail"', () {
    for (final (tag, l) in _all) {
      for (final (kind, field, options) in [
        ('meal', 'meal', MealTime.options),
        ('workout', 'category', WorkoutCategory.options),
        ('task', 'state', const ['storyTaskStateOpen', 'storyTaskStateDone']),
      ]) {
        for (final o in options) {
          final w = historyValueText(
            SourcedField(key: field, spec: ChoiceSpec(options), value: o),
            s: l,
            locale: tag,
            kindId: kind,
          );
          expect(w, isNot(l.storyHistoryValueOther), reason: '$o $tag');
          expect(rawReason(w!, {o}), isNull, reason: '$o $tag: $w');
        }
      }
    }
  });
}

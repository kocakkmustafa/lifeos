// Package 20 (L2-063, 067, 070 to 073, 079): the guard of the strip's
// words. It walks EVERY kind of the live list and every field, option, unit
// and problem code its source can give, in every language the app builds,
// and turns red as soon as the strip would show an id, an option key, a
// translation key or an unfilled placeholder. A new kind, field, option list
// or problem code without words fails here by itself.
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/application/story/kinds/body_kind.dart';
import 'package:lifeos/application/story/kinds/budget_kind.dart';
import 'package:lifeos/application/story/kinds/finance_rule_kind.dart';
import 'package:lifeos/application/story/kinds/life_plan_kind.dart';
import 'package:lifeos/application/story/kinds/meal_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/kinds/plan_kind.dart';
import 'package:lifeos/application/story/kinds/portfolio_kind.dart';
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
import 'package:lifeos/application/story/kinds/vitals_kind.dart';
import 'package:lifeos/application/story/kinds/workout_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/data/repositories/write/life_plan_story_writes.dart'
    show lifePlanTypes;
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/story/strip_words.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Every language the app builds (the 14 and the three aliases).
final _all = [
  for (final loc in AppLocalizations.supportedLocales)
    (loc.toLanguageTag(), lookupAppLocalizations(loc)),
];

/// What a person must never read on the strip.
String? rawReason(String shown, Set<String> ids) {
  final t = shown.trim();
  if (t.isEmpty) return 'empty';
  if (ids.contains(t)) return 'an id';
  if (t.contains('{') || t.contains('}')) return 'a placeholder';
  if (RegExp(r'\b(?:story|strip)[A-Z]\w*').hasMatch(t)) return 'a text key';
  if (RegExp(r'\b(?:asset|entity):').hasMatch(t)) return 'an option key';
  if (RegExp(r'\b[a-z]+_[a-z0-9_]+\b').hasMatch(t)) return 'a snake id';
  if (RegExp(r'\b[a-z]+[A-Z][A-Za-z]*\b').hasMatch(t)) return 'a camel id';
  if (t.contains('Instance of') || t.contains('EntityRef(')) {
    return 'an object';
  }
  return null;
}

void expectWords(String shown, Set<String> ids, String where) {
  final why = rawReason(shown, ids);
  expect(why, isNull, reason: '$where shows $why: "$shown"');
}

/// Kind id -> the source files that build its fields and problems.
const _sources = {
  'expense': ['expense_kind.dart'],
  'measure': ['measure_kind.dart'],
  'asset': ['asset_kind.dart'],
  'tracker': ['tracker_kind.dart'],
  'category': ['category_kind.dart'],
  'tracker_plan': ['plan_kind.dart'],
  'finance_rule': ['finance_rule_kind.dart', 'finance_story_words.dart'],
  'finance_budget': ['budget_kind.dart', 'finance_story_words.dart'],
  'finance_goal': ['finance_goal_kind.dart', 'finance_story_words.dart'],
  'finance_subscription': [
    'subscription_kind.dart',
    'finance_story_words.dart',
  ],
  'finance_asset': ['portfolio_kind.dart', 'finance_story_words.dart'],
  'study': ['study_kind.dart'],
  'workout': ['workout_kind.dart'],
  'meal': ['meal_kind.dart'],
  'body': ['body_kind.dart'],
  'vitals': ['vitals_kind.dart'],
  'task': ['task_kind.dart', 'task_reading.dart'],
  'routine': ['routine_kind.dart', 'routine_reading.dart'],
  'life_plan': ['life_plan_kind.dart'],
  'life_plan_progress': ['life_plan_kind.dart'],
  'habit_check': ['habit_check_kind.dart'],
  'journal_entry': ['journal_entry_kind.dart'],
};

/// Option lists the kinds name by an identifier (resolved to the real list).
final _namedOptions = <String, List<String>>{
  'budgetPeriods': budgetPeriods,
  'subscriptionPeriods': subscriptionPeriods,
  'portfolioTypes': portfolioTypes,
  'portfolioRoles': portfolioRoles,
  'assetClasses': assetClasses,
  'assetReminderKinds': assetReminderKinds,
  'lifePlanHorizons': lifePlanHorizons,
  'lifePlanTypes': lifePlanTypes,
  'planCadences': planCadences,
  'BodyMetric.options': BodyMetric.options,
  'MealTime.options': MealTime.options,
  'WorkoutCategory.options': WorkoutCategory.options,
  'VitalsMetric.pulseOptions': VitalsMetric.pulseOptions,
};

/// Every unit a kind's quantity can carry (a tracker's unit is the person's
/// own word and stays as written).
final _units = {
  for (final t in MeasureType.values) t.unit,
  for (final m in BodyMetric.values) m.unit,
  for (final m in VitalsMetric.values) m.unit,
  MealKind.kcalUnit,
  MealKind.gramUnit,
  WorkoutKind.unit,
  'min',
  'km',
  'percent',
  'gram',
  'unit',
};

/// The unit literals of the story kinds' source: `Quantity(x, 'km')` and
/// `...unit = 'kcal'` (a pattern of words, not a regular expression).
Set<String> _sourceUnits() {
  final out = <String>{};
  final quantity = RegExp(r"Quantity\([^;]*?,\s*'([A-Za-z%]+)'\s*\)");
  final constant = RegExp(r"[uU]nit\s*=\s*'([A-Za-z%]+)'");
  for (final dir in ['lib/application/story', 'lib/domain/story']) {
    for (final f in Directory(dir).listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final src = f.readAsStringSync();
      for (final m in quantity.allMatches(src)) {
        out.add(m.group(1)!);
      }
      for (final m in constant.allMatches(src)) {
        out.add(m.group(1)!);
      }
    }
  }
  return out;
}

class _Scan {
  final fields = <String>{};
  final problems = <(String?, String)>{};
  final options = <String, Set<String>>{};
  final unresolved = <String>[];
}

String _src(String file) =>
    File('lib/application/story/kinds/$file').readAsStringSync();

/// The text of the call starting at [open] (the index of its '('), with its
/// nested brackets.
String _call(String s, int open) {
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

_Scan _scan(List<String> files) {
  final out = _Scan();
  final consts = <String, List<String>>{};
  final text = files.map(_src).join('\n');
  // Private option lists of the file: `const _x = [ '...', ... ];`.
  for (final m in RegExp(
    r'(?:const|final)\s+(\w+)\s*=\s*(?:<String>)?\[([^\]]*)\]',
  ).allMatches(text)) {
    consts[m.group(1)!] = [for (final l in _lit.allMatches(m.group(2)!)) l[1]!];
  }
  for (final m in RegExp(
    r"(?:key:\s*|wordsField\(\s*|moneyField\(\s*)'(\w+)'",
  ).allMatches(text)) {
    out.fields.add(m[1]!);
  }
  for (final m in RegExp(
    r'askedProblems\(\s*\w+,\s*const\s*\[([^\]]*)\]',
  ).allMatches(text)) {
    for (final l in _lit.allMatches(m[1]!)) {
      out.fields.add(l[1]!);
      out.problems.add((l[1]!, 'asked'));
    }
  }
  for (final m in RegExp(r'FieldProblem\(').allMatches(text)) {
    final args = _call(text, m.end - 1).trim();
    final lits = [for (final l in _lit.allMatches(args)) l[1]!];
    if (lits.isEmpty) continue;
    final literalKey = args.startsWith("'");
    final key = literalKey ? lits.first : null;
    for (final code in literalKey ? lits.skip(1) : lits) {
      out.problems.add((key, code));
    }
    if (key != null) out.fields.add(key);
  }
  for (final m in RegExp(r'ChoiceSpec\(').allMatches(text)) {
    final args = _call(text, m.end - 1).trim();
    // The field key of this spec: the nearest `key: '...'` before it.
    final before = text.substring(0, m.start);
    final keys = RegExp(r"key:\s*'(\w+)'").allMatches(before).toList();
    final key = keys.isEmpty ? '?' : keys.last[1]!;
    final set = out.options.putIfAbsent(key, () => {});
    if (args.contains('names:')) continue; // the person's own names
    final head = args.split(',').first.trim();
    if (head.startsWith('[') && !head.contains('for (')) {
      set.addAll([for (final l in _lit.allMatches(args)) l[1]!]);
    } else if (_namedOptions[head] case final list?) {
      set.addAll(list);
    } else if (consts[head] case final list?) {
      set.addAll(list);
    } else if (head.isEmpty || head == '[]') {
      // no option
    } else {
      out.unresolved.add('$key: $head');
    }
  }
  return out;
}

void main() {
  final listed = allListedKinds();
  final ids = {for (final k in listed) k.id};

  test('the live list is the list the guard walks', () {
    expect(ids, isNotEmpty);
    expect(
      ids.difference(_sources.keys.toSet()),
      isEmpty,
      reason:
          'a new kind: give it words in StripWords and its source files here',
    );
    // Whatever the release switches say, the live list is a part of it.
    final live = StoryKinds.liveFrom(sliceOn: true, listed: () => listed);
    expect({for (final k in live.all) k.id}.difference(ids), isEmpty);
  });

  test('every kind has its word in every language', () {
    for (final (tag, l) in _all) {
      final w = StripWords(l, tag);
      for (final id in ids) {
        final word = w.kind(id);
        expect(word, isNotNull, reason: '$id has no word ($tag)');
        expectWords(word!, ids, '$id ($tag)');
      }
    }
  });

  for (final id in _sources.keys) {
    test('$id: every field, option and problem reads as words', () {
      final scan = _scan(_sources[id]!);
      expect(
        scan.unresolved,
        isEmpty,
        reason:
            'option lists the guard cannot read: name them in _namedOptions',
      );
      expect(scan.fields, isNotEmpty, reason: id);
      final keys = {
        ...scan.fields,
        ...scan.options.keys.where((k) => k != '?'),
      };
      // Problems with a key from a variable stand for every field.
      final problems = {
        for (final (k, code) in scan.problems)
          if (k != null) (k, code) else for (final f in keys) (f, code),
      };
      final raw = {...ids, ...keys, for (final (_, c) in problems) c};
      for (final (tag, l) in _all) {
        final w = StripWords(l, tag);
        for (final k in keys) {
          final word = w.field(id, k);
          expect(word, isNotNull, reason: '$id.$k has no word ($tag)');
          expectWords(word!, raw, '$id.$k ($tag)');
        }
        for (final (k, code) in problems) {
          final text = w.problem(id, FieldProblem(k, code));
          expectWords(text, raw, '$id.$k:$code ($tag)');
        }
        for (final MapEntry(key: k, value: opts) in scan.options.entries) {
          for (final o in opts) {
            final word = w.option(id, k, ChoiceSpec(opts.toList()), o);
            expect(word, isNotNull, reason: '$id.$k option $o ($tag)');
            expectWords(word!, {...raw, o}, '$id.$k option $o ($tag)');
          }
        }
      }
    });
  }

  test('every unit of every kind is a symbol or has its own words', () {
    // Also every unit written as a literal in the kinds' source, so a unit a
    // new kind brings is walked without anyone adding it to the list.
    final scanned = _sourceUnits();
    expect(scanned, containsAll(['km', 'min', 'percent', 'kcal', 'g']));
    for (final (tag, l) in _all) {
      final w = StripWords(l, tag);
      for (final u in {..._units, ...scanned}) {
        expect(
          stripSymbolUnits.contains(u) || w.hasUnitWords(u),
          isTrue,
          reason: 'unit "$u" has no words in StripWords.quantity ($tag)',
        );
        if (stripSymbolUnits.contains(u)) continue;
        for (final n in [1.0, 2.0, 5.0, 25.0]) {
          expectWords(w.quantity(Quantity(n, u)), {u}, 'unit $u x$n ($tag)');
        }
      }
    }
    // A unit nobody gave words falls to "number unit" and is caught above.
    expect(StripWords(_all.first.$2, 'en').hasUnitWords('fortnights'), false);
  });

  test('a name clash and the person\'s own things read their real names', () {
    final clash = EntitySpec(const [
      EntityRef(kind: EntityKind.person, id: 'p1', label: 'Ayşe K.'),
      EntityRef(kind: EntityKind.person, id: 'p2', label: 'Ayşe T.'),
    ]);
    const things = ChoiceSpec(
      ['asset:t1'],
      names: {'asset:t1': 'Red bike', 't1': 'Red bike'},
    );
    for (final (tag, l) in _all) {
      final w = StripWords(l, tag);
      expect(
        w.option('expense', 'entity', clash, 'entity:person:p1'),
        'Ayşe K.',
      );
      expect(
        w.option('expense', 'entity', clash, 'entity:person:p2'),
        'Ayşe T.',
      );
      final none = w.option('expense', 'entity', clash, noEntityOption)!;
      expectWords(none, ids, 'entity none ($tag)');
      expect(w.option(assetKindId, 'thing', things, 'asset:t1'), 'Red bike');
      expect(
        w.value(
          assetKindId,
          const SourcedField(key: 'thing', spec: things, value: 't1'),
        ),
        'Red bike',
      );
      expect(
        w.value(
          'expense',
          SourcedField(
            key: 'entity',
            spec: clash,
            value: clash.candidates.last,
          ),
        ),
        'Ayşe T.',
      );
      expectWords(
        w.value(
          'expense',
          SourcedField(key: 'entity', spec: clash, value: const NoEntity()),
        )!,
        ids,
        'entity none value ($tag)',
      );
    }
  });

  test('a saved record an item meets is told in words for every kind', () {
    const e = ExistingRecord(
      recordId: 'r1',
      kindId: 'x',
      summary: '45 min · tire_seasonal',
    );
    for (final (tag, l) in _all) {
      final w = StripWords(l, tag);
      for (final k in listed) {
        final p = _Bare(k.id);
        final text = w.existing(p, e);
        // A kind that keeps the summary shows the person's own record; the
        // others never show it (its words are not the language's).
        if (!{'task', 'routine'}.contains(k.id)) {
          expect(text, isNot(contains('tire_seasonal')), reason: k.id);
          expectWords(text, ids, '${k.id} existing ($tag)');
        }
      }
    }
  });

  test('a saved body measure and a refusal read in words', () {
    final e = BodyRecord(
      const BodyEntry(metric: 'weight', value: 72.5, unit: 'kg', day: 'd'),
    );
    for (final (tag, l) in _all) {
      final w = StripWords(l, tag);
      final text = w.existing(_Bare('body'), e);
      expect(text, contains(w.quantity(const Quantity(72.5, 'kg'))));
      expectWords(text, ids, 'body existing ($tag)');
      for (final k in listed) {
        for (final code in ['exists', 'currency', 'type', 'thing', 'x']) {
          final r = w.refusal(_Bare(k.id), code);
          if (r != null) expectWords(r, ids, '${k.id} refusal $code ($tag)');
        }
      }
    }
  });

  test('the neutral words are words, never ids', () {
    for (final (tag, l) in _all) {
      for (final s in [
        l.stripKindOther,
        l.stripFieldOther,
        l.stripValueUnreadable,
      ]) {
        expectWords(s, ids, 'neutral ($tag)');
      }
      final w = StripWords(l, tag);
      expect(w.kind('some_new_kind'), isNull);
      expect(w.fieldOrOther('some_new_kind', 'some_key'), l.stripFieldOther);
    }
  });

  test('the guard itself catches what a person must not read', () {
    for (final bad in [
      'finance_rule',
      'storyTaskStateOpen',
      'cadence',
      'asset:t1',
      'entity:person:p1',
      'oil_change',
      'notADay',
      'Check {field}',
      'EntityRef(person:p1)',
    ]) {
      expect(rawReason(bad, {'cadence'}), isNotNull, reason: bad);
    }
    for (final ok in ['Budget', 'Bütçe', '予算', 'Oil change', '12V battery']) {
      expect(rawReason(ok, {'cadence'}), isNull, reason: ok);
    }
  });

  test('locale tags the guard walks include all 14 languages', () {
    final tags = {for (final (t, _) in _all) t};
    for (final t in [
      'tr', 'en', 'es-419', 'pt-BR', 'de', 'fr', 'ja', 'ar', 'it', 'ko', //
      'id', 'pl', 'hi', 'zh-Hans',
    ]) {
      expect(tags, contains(t));
    }
    expect(const Locale('en'), isNotNull);
  });
}

/// A proposal of [kindId] with no fields (what a bare kind would show).
class _Bare extends Proposal {
  _Bare(this.kindId);
  @override
  final String kindId;
  @override
  int get partIndex => 0;
  @override
  SourceSpan get span => const SourceSpan(0, 0);
  @override
  List<SourcedField> get fields => const [];
  @override
  Proposal withField(String key, Object? value) => this;
  @override
  Map<String, Object?> toJson() => const {};
}

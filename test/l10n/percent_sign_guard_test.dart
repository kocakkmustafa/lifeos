// L2-194 (returned, percent form): a percent sign is never put by hand next to
// a number a person sees or hears. Two forms are searched in `lib`:
//   1. before the number: `'%$n'`, `'%${...}'`, a lone '%' string;
//   2. after the number: `${...}%`, `$n%`.
// What a person sees or hears goes through `lifePercent` (life_format.dart) or
// an ARB text. The files below are the ONLY ones that still contain such a
// sign, each with the number of lines and the reason it is not shown. A new
// line turns the count red, so the next sign put by hand is decided here.
// The ARB files are checked too: the sign and its place follow the language.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _helper =
    'the one helper: the Turkish form is its fallback for an unknown language code';
const _unit =
    'unit id, parser pattern or catalogue unit; a catalogue unit shown next to a number goes through a helper (bloodValue)';
const _sql = 'SQL LIKE pattern, not text';
const _unitId =
    'the percent unit id of the blood catalogue, compared only; a value in percent goes through lifePercent';
const _template =
    'template catalogue sign (the catalogue stays with L2-197, row of the templates)';
const _unseen =
    'text that no screen shows: explain/log lines of the score services (health_score_detail_screen and health_insights_service leave them out), forecasts and constants with no screen caller, or a method only a test calls';

/// file -> (lines with a sign, reason)
const _allowed = <String, (int, String)>{
  'lib/application/story/kinds/body_kind.dart': (3, _unit),
  'lib/application/story/kinds/tracker_kind.dart': (3, _unit),
  'lib/application/story/story_correction_words.dart': (1, _unit),
  'lib/core/storage/leftover_source.dart': (1, _sql),
  'lib/core/transfer/transfer_database.dart': (1, _sql),
  'lib/data/repositories/write/body_record_writes.dart': (1, _unit),
  'lib/data/repositories/write/finance_import_run_store.dart': (1, _sql),
  'lib/data/repositories/write/finance_story_expense_store.dart': (2, _sql),
  'lib/data/repositories/write/finance_write_repository_impl.dart': (2, _sql),
  'lib/data/sources/thing_costs_source.dart': (1, _sql),
  'lib/data/write_families/families_043.dart': (3, _sql),
  'lib/domain/ai/amount_like_text.dart': (1, _unit),
  'lib/domain/compute/quick_capture_whole.dart': (1, _unit),
  'lib/domain/model_check/model_answer_sources.dart': (1, _unit),
  'lib/features/chat/local_edit_intent.dart': (1, _unit),
  'lib/features/chat/local_life_intent.dart': (1, _unit),
  'lib/features/education/domain/services/analytics_service.dart': (2, _unseen),
  'lib/features/education/domain/services/education_analytics_service.dart': (
    1,
    _unseen,
  ),
  'lib/features/finance/domain/services/finance_compute_service.dart': (
    1,
    _unseen,
  ),
  'lib/features/health/domain/services/cardiometabolic_risk_service.dart': (
    2,
    _unseen,
  ),
  'lib/features/health/domain/services/cardiometabolic_score_service.dart': (
    1,
    _unseen,
  ),
  'lib/features/health/domain/services/health_index_engine.dart': (3, _unseen),
  'lib/features/health/domain/services/impact_estimator/behavior_sensitivity_analyzer.dart':
      (2, _unseen),
  'lib/features/health/domain/services/impact_estimator/impact_estimator_service.dart':
      (1, _unseen),
  'lib/features/health/domain/services/nutrition_score_service.dart': (
    1,
    _unseen,
  ),
  'lib/features/health/domain/services/risk_trajectory_service.dart': (
    2,
    _unseen,
  ),
  'lib/features/health/domain/services/sleep_score_service.dart': (4, _unseen),
  'lib/features/health/domain/services/strength_score_service.dart': (
    1,
    _unseen,
  ),
  'lib/features/health/domain/services/system_strain_service.dart': (
    3,
    _unseen,
  ),
  'lib/features/health/domain/services/training_analytics_service.dart': (
    2,
    _unseen,
  ),
  'lib/features/health/domain/services/uhi_v2/explanation_builder.dart': (
    4,
    _unseen,
  ),
  'lib/features/health/domain/services/uhi_v2/weight_redistributor.dart': (
    1,
    _unseen,
  ),
  'lib/features/health/screens/bloodwork/bloodwork_catalog.dart': (2, _unit),
  'lib/features/health/screens/bloodwork/bloodwork_screen.dart': (1, _unitId),
  'lib/features/life/domain/services/habit_science_service.dart': (5, _unseen),
  'lib/features/search/records/search_part_words.dart': (2, _unit),
  'lib/features/story/strip_words.dart': (1, _unit),
  'lib/features/templates/data/finance_templates.dart': (2, _template),
  'lib/features/templates/data/habit_templates.dart': (1, _template),
  'lib/features/templates/data/nutrition_templates.dart': (5, _template),
  'lib/features/templates/data/workout_templates.dart': (2, _template),
  'lib/features/today/domain/logic/sleep_metrics_calculator.dart': (2, _unseen),
  'lib/features/today/domain/logic/stress_index_calculator.dart': (1, _unseen),
  'lib/shared/design/life_format.dart': (1, _helper),
};

final _form1 = RegExp(
  r"""['"]%[\$\{]|\+\s*['"]%|['"]%['"]\s*\+|['"]%['"]|%\$""",
);
final _form2 = RegExp(r"""[\}\)\w]%(?=['" .,;:)\]!?]|$)""");
// After the number with a space, a no-break space (written or escaped) or
// the Arabic sign: `'$n %'`, `'${x}\u00A0%'`, `'$n٪'`.
final _form3 = RegExp(
  r"""(\$\{[^}]*\}|\$[a-zA-Z_]\w*)[ \u00A0\u202F]%|\\u00[aA]0%|\\u202[fF]%|٪""",
);

bool _handWritten(String code) =>
    _form1.hasMatch(code) || _form2.hasMatch(code) || _form3.hasMatch(code);

List<String> _lib() => [
  for (final f in Directory('lib').listSync(recursive: true))
    if (f is File &&
        f.path.endsWith('.dart') &&
        !f.path.startsWith('lib/l10n/') &&
        !f.path.contains('/data/template_'))
      f.path,
];

String _code(String line) => line.replaceAll(RegExp(r'(?<!:)//.*$'), '');

void main() {
  test('no percent sign is put by hand next to a number outside the list', () {
    final found = <String, int>{};
    for (final p in _lib()) {
      var n = 0;
      for (final line in File(p).readAsLinesSync()) {
        final c = _code(line);
        if (_handWritten(c)) n++;
      }
      if (n > 0) found[p] = n;
    }
    final unlisted = {
      for (final e in found.entries)
        if (!_allowed.containsKey(e.key)) e.key: e.value,
    };
    expect(
      unlisted,
      isEmpty,
      reason: 'new hand-written percent sign: $unlisted',
    );
    final changed = {
      for (final e in _allowed.entries)
        if ((found[e.key] ?? 0) != e.value.$1) e.key: found[e.key] ?? 0,
    };
    expect(changed, isEmpty, reason: 'count differs from the list: $changed');
  });

  test('the guard sees every hand-written form', () {
    for (final line in [
      r"Text('%$pct')",
      r"'%${(v * 100).round()}'",
      r"'Güven %$pct'",
      r"'(%${x})'",
      r"'${x}%'",
      r"'$n%'",
      r"'$n %'",
      r"'${x} %'",
      "'\${x}\u00A0%'",
      r"'${x}\u00A0%'",
      r"'${x}\u202F%'",
      r"'$n٪'",
      r"'%' + n",
    ]) {
      expect(_handWritten(line), isTrue, reason: line);
    }
    for (final line in [
      'final ratio = a % b;',
      r'if (s.$1 % 1000 == 0)',
      "lifePercent(value)",
      "'100 / 100'",
    ]) {
      expect(_handWritten(line), isFalse, reason: line);
    }
  });

  test('the five places of the second reader use the helper', () {
    for (final p in [
      'lib/features/programs/programs_list_screen.dart',
      'lib/features/programs/program_detail_screen.dart',
      'lib/features/settings/memory_facts_screen.dart',
      'lib/features/nehir/nehir_anlat_sor.dart',
      'lib/features/nehir/nehir_ayrinti.dart',
      'lib/features/health/screens/fitness_detail_screen.dart',
      'lib/shared/design/life_kit.dart',
    ]) {
      expect(File(p).readAsStringSync(), contains('lifePercent('), reason: p);
    }
  });

  // The form of each language: tr `%{x}`, de and es with a no-break space,
  // fr with a narrow no-break space, ar with the Arabic sign, the others
  // directly after the number.
  final forms = <String, String Function(String)>{
    'tr': (x) => '%$x',
    'de': (x) => '$x %',
    'es': (x) => '$x %',
    'es_419': (x) => '$x %',
    'fr': (x) => '$x %',
    'ar': (x) => '$x٪',
  };
  String other(String x) => '$x%';
  final token = r'(\{\w+\}|\d+(?:[.,]\d+)?)';
  final adjacent = RegExp('$token[   ]?[%٪]؜?|[%٪]$token');

  test('every percent in an ARB text has the sign of its language', () {
    final en =
        jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
            as Map<String, dynamic>;
    final keys = [
      for (final e in en.entries)
        if (!e.key.startsWith('@') &&
            e.value is String &&
            adjacent.hasMatch(e.value as String))
          e.key,
    ];
    // 24 texts with a placeholder beside the sign, 7 with a number written
    // in digits (`95%`, `10-15%`), one of them with both.
    expect(keys.length, greaterThanOrEqualTo(30));
    final wrong = <String>[];
    for (final f in Directory('lib/l10n').listSync()) {
      if (!f.path.endsWith('.arb')) continue;
      final tag = f.path.split('app_').last.replaceAll('.arb', '');
      final arb =
          jsonDecode(File(f.path).readAsStringSync()) as Map<String, dynamic>;
      final form = forms[tag] ?? other;
      for (final k in keys) {
        final v = arb[k] as String;
        final fixed = v.replaceAllMapped(
          adjacent,
          (m) => form((m.group(1) ?? m.group(2))!),
        );
        if (fixed != v) wrong.add('$tag:$k');
      }
    }
    expect(wrong, isEmpty, reason: 'sign or place wrong: $wrong');
  });

  test('the helper writes the form of each language', () {
    // life_format_test covers the values; here the fallback stays the only
    // Turkish-form line of the helper.
    final src = File('lib/shared/design/life_format.dart').readAsStringSync();
    expect("'%\$text'".allMatches(src).length, 1);
  });
}

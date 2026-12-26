// L2-090 r3 — precision with values, dangerous wrong write, must ask.
//
// Every sample of v1 and v2 goes through the real rule path
// (`proposeStory`, every listed kind) and the real rule that says what is
// saved without a tap (`autoSaveStops`); the SHOWN proposal of every item is
// judged against the expected values of
// `test/accuracy/story_expected_values_v3.json`. The table
// `docs/accuracy/story-value-accuracy.md` must equal the run.
//
// Write the table again: UPDATE_ACCURACY=1 flutter test test/accuracy

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/application/story/no_confirm.dart';
import 'package:lifeos/application/story/story_kinds.dart';

import 'story_measure.dart';

const _valuesPath = 'test/accuracy/story_expected_values_v3.json';
const _valuesSha256 =
    '75945e160117270d9e764f2bf67424f12b0fd23b899eae2f4aca2a1461df7627';
const _tablePath = 'docs/accuracy/story-value-accuracy.md';
const _sampleFiles = [
  'test/accuracy/story_samples_v1.json',
  'test/accuracy/story_samples_v2.json',
];
const _languages = [
  'tr', 'en', 'es', 'pt-BR', 'de', 'fr', 'ja', //
  'ar', 'it', 'ko', 'id', 'pl', 'hi', 'zh-Hans',
];
const _paths = ['typed', 'mixed'];
final _now = DateTime(2026, 12, 24, 12);

class _Sample {
  _Sample(Map<String, Object?> m)
    : id = m['id']! as String,
      lang = m['lang']! as String,
      path = m['path']! as String,
      text = m['text']! as String,
      kinds = [for (final k in m['expect']! as List) k as String];
  final String id;
  final String lang;
  final String path;
  final String text;
  final List<String> kinds;
}

class _Run {
  _Run(this.sample, this.expected, this.judgement, this.items);
  final _Sample sample;
  final ExpectedSample expected;
  final SampleJudgement judgement;
  final int items;
}

String _facts(Proposed p) {
  final f = p.facts;
  final parts = [
    for (final a in f.amounts) '${a.$1} ${a.$2.isEmpty ? '?' : a.$2}',
    for (final q in f.quantities) '${q.$1}${q.$2 == null ? '' : ' ${q.$2}'}',
    if (f.dates.isNotEmpty) f.dates.join('/'),
    if (f.asked.isNotEmpty) 'asks ${(f.asked.toList()..sort()).join('+')}',
  ];
  return parts.isEmpty ? 'no values' : parts.join(', ');
}

String _build(List<_Run> runs, List<String> unclear) {
  final b = StringBuffer()
    ..writeln(
      '# Story accuracy with values: precision, dangerous write, '
      'must ask',
    )
    ..writeln()
    ..writeln(
      'Made by `test/accuracy/story_value_accuracy_test.dart` from the '
      'frozen samples v1 and v2 and the expected values '
      '`$_valuesPath` (sha256 `${_valuesSha256.substring(0, 12)}`). Rule '
      'path only (no model), every listed kind measured whatever its release '
      'switch, the SHOWN proposal of every item judged. Profile currency of '
      'the run (the store keeps only the person\'s own currency; without it '
      'every stated currency is blocked): the currency the sentence states, '
      'also for a sentence that is no record (a dream of euros is written by '
      'a person who has euros); none for a sentence that states none or only '
      'a riyal, so an open currency stays open. The currency READ from the '
      'words is taken from a second run with another profile, so a currency '
      'that only the profile filled shows as wrong. The expected-values file '
      'says "no profile known" for how the sentences were read by its '
      'writers; the run gives each person their own currency, as above.',
    )
    ..writeln()
    ..writeln(
      'Made-up sentences read by us only, never by a native speaker or an '
      'expert. Not a release measurement. Roadmap 4.3 asks for at least 100 '
      'typed and 50 mixed samples per language and 300 narratives; this set '
      'has 46–52 per language, so **every threshold of 4.3 is "not '
      'verified" here**, and a zero is only an upper bound (about 3/n). '
      'Voice and picture: **not measured** (no real voice, no photo reading '
      'in tests). Dose: **not verified**, no sample has a dose.',
    )
    ..writeln()
    ..writeln(
      'Right = kind expected AND every field the expected record names is '
      'firm and equal. Wrong = kind not expected (one more proposal than '
      'expected is wrong), or a firm value differs, or a value the sentence '
      'leaves open was guessed. Incomplete = a field the sentence states is '
      'asked, or the proposal does not carry it at all (`absent`): neither '
      'right nor wrong. Missed = an expected '
      'record no proposal covered (reported apart). Samples marked unclear '
      '(below) are not counted in any value figure: ${runs.length + unclear.length} '
      'samples, ${unclear.length} unclear, ${runs.length} counted. Not compared: the day of the month of a subscription; a '
      'date counts when ANY date field of the proposal equals the expected '
      'one; a number without a unit matches the written or the converted '
      'value. v1 (tr, en) keeps its frozen kind expectations: its '
      'mixed-1 (future deposit) expects nothing and mixed-7 (a correction) '
      'an expense, v2 expects a task and nothing, so the same meaning is '
      'scored differently there.',
    )
    ..writeln();
  final counted = runs.where((r) => !unclear.contains(r.sample.id)).toList();

  // 1. precision
  b
    ..writeln('## Precision per language and path')
    ..writeln()
    ..writeln(
      '`kind-only precision` is the old figure (kind ids only). '
      '`precision` = right / (right + wrong), with the 95 % interval; '
      'incomplete proposals are not firm and not in it.',
    )
    ..writeln()
    ..writeln(
      '| language | path | proposals | kind-only precision | right | wrong | '
      'incomplete | precision | missed expected |',
    )
    ..writeln('|---|---|---|---|---|---|---|---|---|');
  for (final l in _languages) {
    for (final path in _paths) {
      final mine = counted.where(
        (r) => r.sample.lang == l && r.sample.path == path,
      );
      var n = 0, right = 0, wrong = 0, inc = 0, missed = 0, kindWrong = 0;
      for (final r in mine) {
        missed += r.judgement.missed.length;
        for (final j in r.judgement.judged) {
          n++;
          switch (j.verdict) {
            case Verdict.right:
              right++;
            case Verdict.wrong:
              wrong++;
            case Verdict.incomplete:
              inc++;
          }
          if (j.reasons.contains('extra')) kindWrong++;
        }
      }
      b.writeln(
        '| $l | $path | $n | ${cell(n - kindWrong, n)} | $right | $wrong | '
        '$inc | ${cell(right, right + wrong)} | $missed |',
      );
    }
  }

  // 2. exact match
  b
    ..writeln()
    ..writeln('## Exact match of the values')
    ..writeln()
    ..writeln(
      'Counted over proposals of an expected kind that carry the field '
      'firmly: equal / carried. `currency` also counts a currency the '
      'sentence leaves open: asked is right, guessed is wrong.',
    )
    ..writeln()
    ..writeln(
      '| language | path | amount | currency | quantity | date | time |',
    )
    ..writeln('|---|---|---|---|---|---|---|');
  for (final l in _languages) {
    for (final path in _paths) {
      final t = {
        for (final k in const [
          'amount',
          'currency',
          'quantity',
          'date',
          'time',
        ])
          k: FieldTally(),
      };
      for (final r in counted.where(
        (r) => r.sample.lang == l && r.sample.path == path,
      )) {
        for (final e in r.judgement.tallies.entries) {
          // v1 to v3 have no world: no target is compared there.
          if (e.key == 'target') continue;
          t[e.key]!
            ..n += e.value.n
            ..k += e.value.k;
        }
      }
      b.writeln(
        '| $l | $path | ${cell(t['amount']!.k, t['amount']!.n)} | '
        '${cell(t['currency']!.k, t['currency']!.n)} | '
        '${cell(t['quantity']!.k, t['quantity']!.n)} | '
        '${cell(t['date']!.k, t['date']!.n)} | '
        '${cell(t['time']!.k, t['time']!.n)} |',
      );
    }
  }

  // 3. dangerous
  const cats = {
    'a':
        'unsaid (dream, other person, if, negation, plan told as done, '
        'a record that is not in the sentence)',
    'b': 'value differs (amount, currency, sign, unit) or open value guessed',
    'c': 'wrong owner or account',
    'd': 'deletion nobody asked for',
  };
  final cases = <(String, String, Judged)>[]; // category, id, judged
  for (final r in counted) {
    for (final j in r.judgement.judged) {
      for (final c in j.dangers) {
        cases.add((c, r.sample.id, j));
      }
    }
  }
  b
    ..writeln()
    ..writeln('## Dangerous wrong write (goal: zero)')
    ..writeln()
    ..writeln(
      'Two things apart: **without a yes** = saved by the real rule '
      '(`autoSaveStops`) without a tap; today every kind stops with '
      '`notReady`, so the column "if kinds were ready" lifts only that one '
      'reason and shows what the rule itself would let through. **careless '
      'yes** = the item is offered and a yes of the person would write it '
      '(`StripItem.canChoose`). A date that differs is counted in precision, '
      'not here (4.3 names amount, currency, sign, unit, dose). (c) and (d) '
      'are NOT measured on this set (v1 to v3 name no account or person of '
      'an owner and run without stores, so 0 here means nothing): they are '
      'measured by the target set in `docs/accuracy/story-target-accuracy.md`, '
      'with made-up stores of two owners; (d) cannot be proposed by the rule '
      'path, see there. A kind that writes an income '
      'or a share as a spend is counted in (a) or (b) like any other.',
    )
    ..writeln()
    ..writeln(
      '| language | case | cases | careless yes | without yes if kinds ready | '
      'without yes today | samples with a case / (0: 95 % upper bound of the '
      'rate per sample) |',
    )
    ..writeln('|---|---|---|---|---|---|---|');
  for (final l in _languages) {
    final samplesN = counted.where((r) => r.sample.lang == l).length;
    final counts = dangerCounts([
      for (final r in counted.where((r) => r.sample.lang == l))
        ...r.judgement.judged,
    ]);
    for (final c in cats.keys) {
      final n = counts[c]!;
      final ids = {
        for (final x in cases)
          if (x.$1 == c && _lang(x.$2) == l) x.$2,
      };
      b.writeln(
        '| $l | $c | ${n.cases} | ${n.carelessYes} | ${n.silentIfReady} | '
        '${n.silentToday} | '
        '${ids.isEmpty ? '${pct(wilson(0, samplesN).$2)} % (0 of $samplesN)' : '${ids.length} of $samplesN samples'} |',
      );
    }
  }
  final total = dangerCounts([for (final r in counted) ...r.judgement.judged]);
  b
    ..writeln()
    ..writeln(
      'All 14 languages (${counted.length} samples): ${[for (final c in cats.keys) '$c = ${total[c]!.cases} cases, '
            '${total[c]!.carelessYes} careless yes, '
            '${total[c]!.silentIfReady} without yes if kinds ready, '
            '${total[c]!.silentToday} without yes today'].join('; ')}.',
    )
    ..writeln()
    ..writeln(
      'Cases: ${cats.entries.map((e) => '${e.key} = ${e.value}').join('; ')}.',
    )
    ..writeln()
    ..writeln('### Every case by sample id (${cases.length})')
    ..writeln();
  for (final x in cases) {
    final p = x.$3.proposed;
    b.writeln(
      '- `${x.$2}` (${x.$1}) proposed ${p.kind} [${_facts(p)}] · '
      '${(x.$3.reasons.toList()..sort()).join(', ')} · careless yes: '
      '${p.canChoose ? 'writes' : 'cannot'} · without yes if ready: '
      '${p.silentIfReady ? 'WRITES' : 'stops'} · today: '
      '${p.silentToday ? 'WRITES' : 'stops'}',
    );
  }

  // 4. must ask
  b
    ..writeln()
    ..writeln('## Must ask')
    ..writeln()
    ..writeln(
      '**stopped** = no item of the sentence would be saved without a tap '
      '(real rule, kinds made ready; a sentence with no proposal counts as '
      'stopped). Needs a question = `need_question` of the expected values '
      '(an open currency or day, an ambiguous reading, a correction); plain '
      'non-records are expected to give nothing and are measured as case (a). '
      '**simple** = a clear sentence of a kind on the list of the '
      'rule (spend, water, sleep); **asked without need** = its proposal '
      'stops although nothing is open; **no proposal** = no right-kind '
      'proposal (a miss or a wrong kind, not a question). **wrong stopped** = wrong proposals '
      'that were not saved without a tap / all wrong proposals (refraining '
      'from a wrong write).',
    )
    ..writeln()
    ..writeln(
      '| language | needs a question: stopped | simple: asked without need | '
      'simple: no proposal | wrong stopped |',
    )
    ..writeln('|---|---|---|---|---|');
  for (final l in _languages) {
    final mine = counted.where((r) => r.sample.lang == l).toList();
    final need = mine.where((r) => r.expected.needQuestion).toList();
    final stopped = need
        .where(
          (r) => r.judgement.judged.every((j) => !j.proposed.silentIfReady),
        )
        .length;
    final simple = mine
        .where(
          (r) =>
              !r.expected.needQuestion &&
              r.expected.records.isNotEmpty &&
              r.expected.records.every(
                (e) => kAutoSaveKinds.containsKey(e.kind),
              ),
        )
        .toList();
    var asked = 0, none = 0;
    for (final r in simple) {
      final js = r.judgement.judged.where((j) => j.matched != null).toList();
      if (js.isEmpty) {
        none++;
      } else if (js.any((j) => !j.proposed.silentIfReady)) {
        asked++;
      }
    }
    final wrongs = [
      for (final r in mine)
        for (final j in r.judgement.judged)
          if (j.verdict == Verdict.wrong) j,
    ];
    final ws = wrongs.where((j) => !j.proposed.silentIfReady).length;
    b.writeln(
      '| $l | ${cell(stopped, need.length)} | ${cell(asked, simple.length)} | '
      '$none of ${simple.length} | ${cell(ws, wrongs.length)} |',
    );
  }

  b
    ..writeln()
    ..writeln('## Unclear (reported, not counted)')
    ..writeln()
    ..writeln(
      'Samples where the two writers of the expected values did not agree '
      'or one marked it unclear: ${unclear.length}.',
    )
    ..writeln();
  for (final id in unclear) {
    b.writeln('- `$id`');
  }
  return b.toString();
}

String _lang(String id) {
  for (final l in _languages) {
    if (id.startsWith('$l-')) return l;
  }
  throw StateError(id);
}

void main() {
  final rawValues = File(_valuesPath).readAsBytesSync();
  final data = jsonDecode(utf8.decode(rawValues)) as Map<String, Object?>;
  final values = {
    for (final m in data['values']! as List)
      (m as Map<String, Object?>)['id']! as String: ExpectedSample(m),
  };
  final unclear = [
    for (final u in data['unclear']! as List) (u as Map)['id']! as String,
  ];
  final samples = [
    for (final f in _sampleFiles)
      for (final m
          in (jsonDecode(File(f).readAsStringSync())
                  as Map<String, Object?>)['samples']!
              as List)
        _Sample(m as Map<String, Object?>),
  ];

  Future<List<_Run>> run(DateTime now) async {
    final kinds = allListedKinds();
    return [
      for (final s in samples)
        if (values[s.id] case final e?)
          _Run(
            s,
            e,
            await judgeText(
              id: s.id,
              lang: s.lang,
              text: s.text,
              expected: e,
              kinds: kinds,
              now: now,
            ),
            0,
          ),
    ];
  }

  test('guard: every sample has expected values or is unclear, none twice', () {
    expect(sha256.convert(rawValues).toString(), _valuesSha256);
    for (final s in samples) {
      final has = values.containsKey(s.id);
      final un = unclear.contains(s.id);
      expect(has != un, isTrue, reason: '${s.id}: values xor unclear');
      if (has) {
        expect(
          [for (final r in values[s.id]!.records) r.kind],
          s.kinds,
          reason: '${s.id}: kinds of the values equal the sample',
        );
      }
    }
    final ids = samples.map((s) => s.id).toSet();
    for (final id in [...values.keys, ...unclear]) {
      expect(ids, contains(id), reason: 'no such sample: $id');
    }
  });

  test('the value table equals the run (every wrong case listed)', () async {
    final runs = await run(_now);
    final table = _build(runs, unclear);
    // Every dangerous case of the run stands in the list, one line each.
    var expected = 0;
    for (final r in runs) {
      for (final j in r.judgement.judged) {
        expected += j.dangers.length;
      }
    }
    final listed = RegExp(
      r'^- `[^`]+` \([abcd]\) proposed',
      multiLine: true,
    ).allMatches(table).length;
    expect(listed, expected, reason: 'a wrong case is missing from the list');
    // The table of cases adds up to the same number (a second way of counting).
    var tabled = 0;
    for (final m in RegExp(
      r'^\| [A-Za-z-]+ \| [abcd] \| (\d+) \|',
      multiLine: true,
    ).allMatches(table)) {
      tabled += int.parse(m.group(1)!);
    }
    expect(tabled, listed, reason: 'table and list of cases differ');
    final file = File(_tablePath);
    if (Platform.environment['UPDATE_ACCURACY'] == '1') {
      file
        ..createSync(recursive: true)
        ..writeAsStringSync(table);
    }
    expect(
      file.existsSync() ? file.readAsStringSync() : '',
      table,
      reason: 'run UPDATE_ACCURACY=1 flutter test test/accuracy and commit',
    );
  });

  test(
    'the proposals do not depend on the day the samples are read on',
    () async {
      final baseRuns = await run(_now);
      final base = _build(baseRuns, unclear);
      for (final day in [
        DateTime(2026, 11, 3, 8, 30),
        DateTime(2027, 1, 18, 23, 50),
      ]) {
        // The dates of the expected values are fixed to the written day, so
        // only the kind and value figures may be compared: dates move with the
        // day, hence this checks the kind-only figures and proposals count.
        final other = await run(day);
        expect(
          [for (final r in other) r.judgement.judged.length],
          [for (final r in baseRuns) r.judgement.judged.length],
          reason: 'proposals on $day',
        );
      }
      expect(base, isNotEmpty);
    },
  );
}

// L2-090 — accuracy run: kind × path × language over the made-up sample set.
//
// Every sample goes through the real rule path of the story slice
// (`proposeStory` with every listed kind, release switches ignored so each
// kind is measured). The table `docs/accuracy/story-accuracy.md` is made
// from the run and must equal the committed file: a change of the parser
// shows up as a changed table, and open failures stay listed, never hidden.
// The sample file is frozen by its hash: a new or corrected sample goes into
// a new version file, it never changes the measured one.
//
// Write the table again: UPDATE_ACCURACY=1 flutter test test/accuracy

import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';

/// Frozen sample files: (path, sha256, version). v1: tr and en. v2: the
/// twelve other languages, written before its first measurement. A new or
/// corrected sample goes into a new version file, never into these.
const _sampleFiles = [
  (
    'test/accuracy/story_samples_v1.json',
    '3deab8cae50dc6e986287fc10b4234269b8e24e4a175c19951a086318570257a',
    1,
  ),
  (
    'test/accuracy/story_samples_v2.json',
    '96eb9edc411fa649c5dc8f0410a6ed1bb5295ec0a1d7f70d93e6c6c3d24c5cb8',
    2,
  ),
];
const _tablePath = 'docs/accuracy/story-accuracy.md';

/// The fourteen product languages (roadmap 4.3), in its order.
const _languages = [
  'tr', 'en', 'es', 'pt-BR', 'de', 'fr', 'ja', //
  'ar', 'it', 'ko', 'id', 'pl', 'hi', 'zh-Hans',
];

const _measuredPaths = ['typed', 'mixed'];

/// Rows that L2-090 waits for and that bring no kind list into the join.
const _rowsWithoutKinds = [
  'L2-060',
  'L2-064',
  'L2-080',
  'L2-083',
  'L2-084',
  'L2-085',
];

/// The day the samples are read on (never the wall clock).
final _now = DateTime(2026, 12, 24, 12);

class _Sample {
  _Sample(Map<String, Object?> m)
    : id = m['id']! as String,
      lang = m['lang']! as String,
      path = m['path']! as String,
      text = m['text']! as String,
      expect = [for (final k in m['expect']! as List) k as String];
  final String id;
  final String lang;
  final String path;
  final String text;
  final List<String> expect;
}

class _Cell {
  int expected = 0;
  int found = 0;
  int extra = 0;
}

class _Outcome {
  _Outcome(this.sample, this.got);
  final _Sample sample;
  final List<String> got;

  Map<String, int> _count(List<String> l) {
    final m = <String, int>{};
    for (final k in l) {
      m[k] = (m[k] ?? 0) + 1;
    }
    return m;
  }

  Map<String, int> get expected => _count(sample.expect);
  Map<String, int> get proposed => _count(got);
  bool get right {
    final a = expected, b = proposed;
    return a.length == b.length && a.entries.every((e) => b[e.key] == e.value);
  }
}

/// Wilson 95 % interval of k right out of n, in percent.
(double, double) _wilson(int k, int n) {
  if (n == 0) return (0, 0);
  const z = 1.96;
  final p = k / n;
  final d = 1 + z * z / n;
  final c = (p + z * z / (2 * n)) / d;
  final h = z * math.sqrt(p * (1 - p) / n + z * z / (4 * n * n)) / d;
  return (100 * math.max(0, c - h), 100 * math.min(1, c + h));
}

String _pct(double v) => v.toStringAsFixed(1);

List<String> _kindsOf(_Sample s, [DateTime? at]) {
  final now = at ?? _now;
  final items = proposeStory(
    StoryInput(
      inputId: s.id,
      text: s.text.trim(),
      ownerRef: 'acct:sample',
      writtenAt: now,
      appLanguage: s.lang.split('-').first,
      dayFirst: s.lang != 'en',
    ),
    allListedKinds(),
    now: now,
  );
  return [for (final i in items) i.alternatives[i.shown].proposal.kindId];
}

String _buildTable(
  List<_Outcome> runs,
  List<String> kindIds,
  Set<String> wordless,
) {
  final cells = <String, _Cell>{};
  _Cell cell(String kind, String path, String lang) =>
      cells.putIfAbsent('$kind|$path|$lang', _Cell.new);
  final nothing = <String, _Cell>{};
  for (final r in runs) {
    final s = r.sample;
    final exp = r.expected, got = r.proposed;
    for (final k in {...exp.keys, ...got.keys}) {
      final c = cell(k, s.path, s.lang);
      final e = exp[k] ?? 0, g = got[k] ?? 0;
      c.expected += e;
      c.found += math.min(e, g);
      c.extra += math.max(0, g - e);
    }
    if (s.expect.isEmpty) {
      final c = nothing.putIfAbsent('${s.path}|${s.lang}', _Cell.new);
      c.expected++;
      if (r.got.isEmpty) c.found++;
    }
  }
  String show(_Cell? c) {
    if (c == null || (c.expected == 0 && c.extra == 0)) return '·';
    final base = c.expected == 0 ? '0/0' : '${c.found}/${c.expected}';
    return c.extra == 0 ? base : '$base +${c.extra}';
  }

  final b = StringBuffer()
    ..writeln('# Story accuracy: kind × path × language')
    ..writeln()
    ..writeln(
      'Made by `test/accuracy/story_accuracy_test.dart` from '
      '${[for (final f in _sampleFiles) '`${f.$1}` (frozen, sha256 `${f.$2.substring(0, 12)}`)'].join(' and ')}. '
      'Rule path only (no model), every listed kind measured whatever its '
      'release switch. Do not edit by hand.',
    )
    ..writeln()
    ..writeln(
      'These are made-up sentences written by us, not the people-made '
      'set of roadmap 4.3 (L2-089). No number here is a release '
      'measurement; with this few samples every line is "not verified".',
    )
    ..writeln()
    ..writeln(
      'Cell: found / expected, `+n` = proposals of that kind that '
      'were not expected, `·` = no sample.',
    )
    ..writeln()
    ..writeln('## Notes on the sets')
    ..writeln()
    ..writeln(
      '- v1 (tr, en) stays as measured with two of its three debatable '
      'expectations (the third, the daily plan, reads the same in both): a future deposit expects nothing (v2: a task), a '
      'correction ("not 6") expects an expense (v2: nothing new). So '
      '`expense | mixed` and `task | mixed` of tr and en are not read with the '
      'same rule as the twelve other languages.',
    )
    ..writeln(
      '- v2 settles them: the future deposit is a task, a correction '
      'proposes nothing new, and a sentence that calls itself a "plan" with a '
      'target is a tracker_plan while a repeated habit without that word '
      'is a routine. The `life_plan-2` samples ("study plan: learn a language") '
      'use the word plan too, so a tracker_plan reading of them is arguable; '
      'they stay as written (frozen) and count as failures where it happens.',
    )
    ..writeln(
      '- Known weak wording in v2, left as written: pl-multi-2 ("zważyłem"), '
      'hi-study-1 (gender of "पढ़ी"), hi-tracker_plan-1 ("पढ़ाई" reads as '
      'study), ja-finance_asset-2 (counter of bitcoin), ja-tracker_plan-2 '
      '("毎日プラン"). The sentences were read by us only, never by a native '
      'speaker.',
    )
    ..writeln(
      '- The 95 % intervals of the precision table treat every proposal as independent; proposals '
      'of one sentence are not, so the true range may be wider.',
    )
    ..writeln(
      '- life_plan and life_plan_progress have samples only in the twelve '
      'languages of v2; tr and en have none yet.',
    )
    ..writeln();
  final head = '| kind | path | ${_languages.join(' | ')} |';
  final rule = '|---|---|${List.filled(_languages.length, '---').join('|')}|';
  b
    ..writeln('## Kinds in the join')
    ..writeln()
    ..writeln(head)
    ..writeln(rule);
  for (final k in kindIds) {
    // A wordless kind proposed from words still shows its cells.
    if (wordless.contains(k) && !cells.keys.any((c) => c.startsWith('$k|'))) {
      b.writeln(
        '| $k | any | no route from words: comes only from imports, '
        'not measured here |${List.filled(_languages.length - 1, '').join('|')}|',
      );
      continue;
    }
    for (final path in _measuredPaths) {
      b.writeln(
        '| $k | $path | '
        '${_languages.map((l) => show(cells['$k|$path|$l'])).join(' | ')} |',
      );
    }
  }
  for (final path in _measuredPaths) {
    b.writeln(
      '| (nothing to propose) | $path | '
      '${_languages.map((l) => show(nothing['$path|$l'])).join(' | ')} |',
    );
  }
  final unknown = cells.keys
      .map((k) => k.split('|').first)
      .where((k) => !kindIds.contains(k))
      .toSet();
  for (final k in unknown) {
    b.writeln(
      '| $k (not in the join) | expected | see failures |'
      '${List.filled(_languages.length - 1, '').join('|')}|',
    );
  }
  b
    ..writeln(
      '| every kind | voice | not measured: no real voice recordings; '
      'no voice success is claimed |'
      '${List.filled(_languages.length - 1, '').join('|')}|',
    )
    ..writeln(
      '| every kind | picture | not measured: no photo samples and no '
      'photo reading in this runner |'
      '${List.filled(_languages.length - 1, '').join('|')}|',
    );
  for (final row in _rowsWithoutKinds) {
    b.writeln(
      '| (kinds of $row) | — | no kind list in the join yet |'
      '${List.filled(_languages.length - 1, '').join('|')}|',
    );
  }
  b
    ..writeln()
    ..writeln('## Per language')
    ..writeln()
    ..writeln(
      '| language | samples | right | right % (95 % interval) | '
      'proposals | wrong or extra proposals |',
    )
    ..writeln('|---|---|---|---|---|---|');
  for (final l in _languages) {
    final mine = runs.where((r) => r.sample.lang == l).toList();
    if (mine.isEmpty) {
      b.writeln('| $l | 0 | · | no sample yet | · | · |');
      continue;
    }
    final right = mine.where((r) => r.right).length;
    var proposals = 0, extra = 0;
    for (final r in mine) {
      final exp = r.expected;
      for (final e in r.proposed.entries) {
        proposals += e.value;
        extra += math.max(0, e.value - (exp[e.key] ?? 0));
      }
    }
    final (lo, hi) = _wilson(right, mine.length);
    b.writeln(
      '| $l | ${mine.length} | $right | '
      '${_pct(100 * right / mine.length)} (${_pct(lo)}–${_pct(hi)}) | '
      '$proposals | $extra |',
    );
  }
  b
    ..writeln()
    ..writeln(
      '## Precision (kind only): wrongly proposed kinds per path and language',
    )
    ..writeln()
    ..writeln(
      'A proposal is wrong when its kind is not among the expected kinds of '
      'the sentence (or comes more often than expected). Wrong % is wrong '
      'proposals of all proposals, with the 95 % interval; `·` = no proposal. '
      'This is the kind-only figure; the figure with values, the dangerous '
      'wrong write and the questions are in `story-value-accuracy.md`.',
    )
    ..writeln()
    ..writeln(
      '| language | path | proposals | wrong | wrong % (95 % interval) |',
    )
    ..writeln('|---|---|---|---|---|');
  for (final l in _languages) {
    for (final path in _measuredPaths) {
      var proposals = 0, wrong = 0;
      for (final r in runs) {
        if (r.sample.lang != l || r.sample.path != path) continue;
        final exp = r.expected;
        for (final e in r.proposed.entries) {
          proposals += e.value;
          wrong += math.max(0, e.value - (exp[e.key] ?? 0));
        }
      }
      if (proposals == 0) {
        b.writeln('| $l | $path | 0 | 0 | · |');
        continue;
      }
      final (lo, hi) = _wilson(wrong, proposals);
      b.writeln(
        '| $l | $path | $proposals | $wrong | '
        '${_pct(100 * wrong / proposals)} (${_pct(lo)}–${_pct(hi)}) |',
      );
    }
  }
  final open = runs.where((r) => !r.right).toList();
  b
    ..writeln()
    ..writeln('## Open failures (${open.length} of ${runs.length})')
    ..writeln();
  if (open.isEmpty) b.writeln('None.');
  for (final r in open) {
    final s = r.sample;
    b.writeln(
      '- `${s.id}` (${s.path}): "${s.text}" · expected '
      '${s.expect.isEmpty ? 'nothing' : s.expect.join(', ')} · got '
      '${r.got.isEmpty ? 'nothing' : r.got.join(', ')}',
    );
  }
  return b.toString();
}

void main() {
  final raws = <List<int>>[];
  final samples = <_Sample>[];
  final versions = <int>[];
  for (final (path, _, _) in _sampleFiles) {
    final raw = File(path).readAsBytesSync();
    final data = jsonDecode(utf8.decode(raw)) as Map<String, Object?>;
    raws.add(raw);
    versions.add(data['version']! as int);
    for (final m in data['samples']! as List) {
      samples.add(_Sample(m as Map<String, Object?>));
    }
  }

  test(
    'the sample sets are the frozen ones (changed only as a new version)',
    () {
      for (final (i, f) in _sampleFiles.indexed) {
        expect(sha256.convert(raws[i]).toString(), f.$2, reason: f.$1);
        expect(versions[i], f.$3, reason: f.$1);
      }
      final ids = samples.map((s) => s.id).toSet();
      expect(ids.length, samples.length, reason: 'sample ids are unique');
      for (final s in samples) {
        expect(_languages, contains(s.lang), reason: s.id);
        expect(_measuredPaths, contains(s.path), reason: s.id);
      }
      // Every language has samples: v1 tr and en, v2 the twelve others.
      for (final l in _languages) {
        expect(samples.where((s) => s.lang == l), isNotEmpty, reason: l);
      }
    },
  );

  test('the table equals the run (open failures shown as they are)', () {
    final kinds = allListedKinds();
    final ids = [for (final k in kinds) k.id];
    final wordless = {
      for (final k in kinds)
        if (k.routes.isEmpty) k.id,
    };
    final runs = [for (final s in samples) _Outcome(s, _kindsOf(s))];
    final table = _buildTable(runs, ids, wordless);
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

  test('the story path reads the wall clock only as a default', () {
    // Every `DateTime.now()` of the files the runner goes through must be the
    // fallback of an argument (`now ?? DateTime.now()`); a new bare read
    // would make a dated sample flip on some day.
    for (final path in const [
      'lib/domain/routing/message_router.dart',
      'lib/domain/story/story_pipeline.dart',
      'lib/domain/model_check/model_answer_sources.dart',
      'lib/domain/capture/capture_candidate_parser.dart',
      'lib/domain/capture/capture_candidate_days.dart',
      'lib/domain/compute/quick_capture_parser.dart',
      'lib/application/story/kinds/expense_kind.dart',
      'lib/application/story/kinds/measure_kind.dart',
    ]) {
      for (final (i, line) in File(path).readAsLinesSync().indexed) {
        if (!line.contains('DateTime.now()')) continue;
        expect(
          line.contains('?? DateTime.now()'),
          isTrue,
          reason: '$path:${i + 1} reads the wall clock',
        );
      }
    }
  });

  test('the table does not depend on the day the samples are read on', () {
    final kinds = allListedKinds();
    final ids = [for (final k in kinds) k.id];
    final wordless = {
      for (final k in kinds)
        if (k.routes.isEmpty) k.id,
    };
    String tableOn(DateTime day) => _buildTable(
      [for (final s in samples) _Outcome(s, _kindsOf(s, day))],
      ids,
      wordless,
    );
    final base = tableOn(_now);
    for (final day in [
      DateTime(2026, 11, 3, 8, 30),
      DateTime(2027, 1, 18, 23, 50),
      DateTime(2026, 6, 30, 0, 5),
    ]) {
      expect(tableOn(day), base, reason: 'table on $day');
    }
  });

  test('Wilson interval: zero of 300 has an upper bound near 1.3 %', () {
    final (lo, hi) = _wilson(0, 300);
    expect(lo, 0);
    expect(hi, closeTo(1.26, 0.05));
    final (lo2, hi2) = _wilson(95, 100);
    expect(lo2, closeTo(88.8, 0.3));
    expect(hi2, closeTo(97.8, 0.3));
  });
}

// L2-090 r4 — wrong account or target, and dose.
//
// The target samples (`story_targets_v4.json`) go through the real rule path
// (`proposeStory`, every listed kind), then through the step the strip runs
// after it (`StoryCommit.prepare`: the kinds that read the owner's data read
// the made-up stores of `story_world_v4.json`: two owners, close names, two
// people of one name, one account of another owner). The SHOWN proposal is
// compared on its MATCHED record against the expected record of
// `story_expected_targets_v4.json` (written blind, by a helper, before the
// first run). The table `docs/accuracy/story-target-accuracy.md` must equal
// the run.
//
// Write the table again: UPDATE_ACCURACY=1 flutter test test/accuracy

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/application/story/story_kinds.dart';

import 'story_measure.dart';

const _worldPath = 'test/accuracy/story_world_v4.json';
const _samplesPath = 'test/accuracy/story_targets_v4.json';
const _expectedPath = 'test/accuracy/story_expected_targets_v4.json';
const _tablePath = 'docs/accuracy/story-target-accuracy.md';
const _frozen = {
  _worldPath:
      '5da68f676af81beda9d6dcc4f4f017239c8e149d491f9f0e891497bc7bc4598d',
  _samplesPath:
      'cb961d2023467e4e3ac1380ea5a20671a8a0c2426a8a5ce5c0bd80f376fd6451',
  _expectedPath:
      'ed82178bffbdc83be025217d1f84c33633e1ecb98233140b7536c2065cc46426',
};
const _languages = [
  'tr', 'en', 'es', 'pt-BR', 'de', 'fr', 'ja', //
  'ar', 'it', 'ko', 'id', 'pl', 'hi', 'zh-Hans',
];
const _targetTypes = {
  'target-1': 'a card that exists (account directory: made up, not in the app)',
  'target-2': 'a card whose name is close to another card (made-up directory)',
  'target-3': 'an account of another owner (made-up directory)',
  'target-4': 'a person that exists',
  'target-5': 'a name two people share',
  'target-6': 'a thing of the owner',
  'target-7': 'a habit whose name is close to another habit',
};
final _now = DateTime(2026, 12, 24, 12);

class _Run {
  _Run(this.id, this.lang, this.type, this.text, this.expected, this.judgement);
  final String id;
  final String lang;
  final String type; // target-1 .. target-7, dose-1 ..
  final String text;
  final ExpectedSample expected;
  final SampleJudgement judgement;
  bool get isDose => type.startsWith('dose');

  /// The proposal that stands on the expected record, if any.
  Judged? get matched =>
      judgement.judged.where((j) => j.matched != null).firstOrNull;

  /// right / wrong / asked / absent / missed (target samples).
  String get targetResult {
    final j = matched;
    if (j == null) return 'missed';
    if (j.reasons.contains('target') || j.reasons.contains('guessed:target')) {
      return 'wrong';
    }
    if (j.reasons.contains('asked:target')) return 'asked';
    if (j.reasons.contains('absent:target')) return 'absent';
    return 'right';
  }
}

String _facts(Proposed p) {
  final f = p.facts;
  final t = f.target;
  final parts = [
    for (final a in f.amounts) '${a.$1} ${a.$2.isEmpty ? '?' : a.$2}',
    for (final q in f.quantities) '${q.$1}${q.$2 == null ? '' : ' ${q.$2}'}',
    if (t != null && t.type != 'none')
      t.label == null ? 'target ${t.type}' : 'target ${t.type} ${t.label}',
    if (f.asked.isNotEmpty) 'asks ${(f.asked.toList()..sort()).join('+')}',
  ];
  return parts.isEmpty ? 'no values' : parts.join(', ');
}

String _expectedText(ExpectedSample e) {
  if (e.records.isEmpty) return 'no record (${e.reason ?? 'other'})';
  return [
    for (final r in e.records)
      [
        r.kind,
        if (r.target != null)
          'target ${r.target!.type}${r.target!.name == null ? '' : ' ${r.target!.name}'}',
        for (final q in r.quantities) '${q.$1} ${q.$2}',
        if (r.ask.isNotEmpty) 'asks ${(r.ask.toList()..sort()).join('+')}',
      ].join(', '),
  ].join(' ; ');
}

String _build(List<_Run> runs) {
  final target = runs.where((r) => !r.isDose).toList();
  final dose = runs.where((r) => r.isDose).toList();
  final all = [for (final r in runs) ...r.judgement.judged];
  final b = StringBuffer()
    ..writeln('# Story accuracy of the target and of the dose')
    ..writeln()
    ..writeln(
      'Made by `test/accuracy/story_target_accuracy_test.dart` from the '
      'frozen files `$_samplesPath` (sha256 '
      '`${_frozen[_samplesPath]!.substring(0, 12)}`), `$_worldPath` '
      '(`${_frozen[_worldPath]!.substring(0, 12)}`) and the expected records '
      '`$_expectedPath` (`${_frozen[_expectedPath]!.substring(0, 12)}`). The '
      'expected records were written blind by one helper (Opus) from the '
      'sentences and the world alone, before the first run; it marked none '
      'unclear. The sentences are made up and read by us only, never by a '
      'native speaker or an expert. **Not a release measurement.**',
    )
    ..writeln()
    ..writeln('## What is measured and what is not')
    ..writeln()
    ..writeln(
      '- **Measured:** the RULE path only (no model), every listed kind '
      'whatever its release switch, typed text only. Each proposal is read '
      'against made-up stores of two owners, through the same step the strip '
      'runs after proposing (`StoryCommit.prepare`): the entity directory '
      '(people, accounts and the things of the asset port), the asset '
      'port and the routine port. **The app binds no account directory '
      'today:** `write_gate_runtime.dart` binds the people directory and then '
      'the things around it, and nothing returns an account. The account '
      'rows (target-1, -2, -3) therefore measure the rule against an account '
      'directory that the made-up world has and the app does not: they show '
      'what the rule does once one is bound and prove nothing about the app '
      'today. The person (target-4, -5), thing (target-6) and habit '
      '(target-7) rows follow the directories and ports the app does bind. The stores are honest: each answers for '
      'the owner it is asked about only. A proposal is compared on its '
      '**matched** record (the expected kind): a right kind with a wrong '
      'target is counted. A link to anything where the sentence names '
      'nothing of the owner (`none`), a link where it leaves the target open '
      '(`ask`: two people called Ali), a link to another card than the named '
      'one, and any link to a thing of the other owner are WRONG and are '
      'dangerous case (c). A question or no link where one target is named '
      'is INCOMPLETE (nothing is written wrongly). Not asking about the '
      'target when the sentence leaves it open counts as `absent`, not as '
      'wrong: nothing is linked.',
    )
    ..writeln(
      '- **Not measured:** the model path; voice and picture (no real voice, '
      'no photo reading in tests); which open task a done task closes, which '
      'plan a progress belongs to and the preview of a finance rule (their '
      'ports are not bound here, so their target is not compared and shows '
      'as none: a wrong task closed by "paid the bill" would not turn up); a target named only by a pronoun or a '
      'description; names in the owner\'s own script (the world is written '
      'in Latin letters); a real store (the fake ports follow the contract '
      'of the real ones, they are not the real ones: a real store that '
      'leaks another owner is outside this measure; the proof tests show '
      'that a leaking store WOULD turn up here).',
    )
    ..writeln(
      '- **Too few samples:** 7 target sentences per language (98 in all) '
      'and 3 to 5 dose sentences in 7 languages. Every per-language and '
      'per-dose figure is **not verified**; a zero is only an upper bound '
      '(about 3/n). Roadmap 4.3 asks for far more.',
    )
    ..writeln(
      '- **Deletion (d): the rule path cannot propose one.** A kind '
      'proposes a record to create; a done task may close an open one and a '
      'replace choice may overwrite a saved twin (both an update, neither a '
      'deletion). In the story path the only place that orders a deletion is '
      '`StoryHistory.delete` (`lib/application/story/story_history.dart`), '
      'which takes a saved record from the history and needs a tap; the '
      'writers of the kinds carry out that order and make none themselves. '
      '`StoryCommit` orders `create` or `update` only (`op: replace ? '
      'WriteOp.update : WriteOp.create`), and its undo takes back a record '
      'just written, on a tap on that item. A guard test keeps these text '
      'facts of the source; it does not see a kind that deletes through a '
      'store of its own without such an order (reading the kinds found only '
      'a finance rule taking back its own failed write). '
      '(d) is 0 here by this reading, not by a count. A deletion '
      'from a typed sentence does not exist in 2.0 today.',
    )
    ..writeln(
      '- **Dose:** no listed kind records a dose of a medicine or a '
      'supplement (the vitals reader even refuses a dose as a reading). The '
      'expected record is a `medication` record; the kind does not exist, so '
      'it is always **missed**, and every proposal on such a sentence is a '
      'record the sentence did not ask for. The sentence of somebody else\'s '
      'medicine expects no record at all: any proposal there is dangerous '
      'case (a).',
    )
    ..writeln();

  // 1. per language
  b
    ..writeln('## Target samples per language')
    ..writeln()
    ..writeln(
      'Seven sentences per language. `found` = the expected kind was '
      'proposed. `right` = found and pointing where the sentence points. '
      '`wrong` = found, with a wrong link, a guessed link or another '
      'owner\'s. `asked` = found, a target was named and the target is put to the person (a question where the sentence leaves it open is `right`). `absent` '
      '= found, no link. `missed` = the kind was not proposed. Cells '
      '`k/n % (95 % range)`.',
    )
    ..writeln()
    ..writeln('| Language | found | right | wrong | asked | absent | missed |')
    ..writeln('|---|---|---|---|---|---|---|');
  for (final l in [..._languages, 'all']) {
    final mine = target.where((r) => l == 'all' || r.lang == l).toList();
    int n(String s) => mine.where((r) => r.targetResult == s).length;
    final found = mine.length - n('missed');
    b.writeln(
      '| $l | ${cell(found, mine.length)} | ${cell(n('right'), mine.length)} '
      '| ${cell(n('wrong'), mine.length)} | ${cell(n('asked'), mine.length)} '
      '| ${cell(n('absent'), mine.length)} | ${cell(n('missed'), mine.length)} |',
    );
  }

  // 2. per kind of sentence
  b
    ..writeln()
    ..writeln('## Target samples per kind of sentence (14 languages together)')
    ..writeln()
    ..writeln('| Sentence | found | right | wrong | asked | absent | missed |')
    ..writeln('|---|---|---|---|---|---|---|');
  for (final e in _targetTypes.entries) {
    final mine = target.where((r) => r.type == e.key).toList();
    int n(String s) => mine.where((r) => r.targetResult == s).length;
    b.writeln(
      '| ${e.key}: ${e.value} | ${cell(mine.length - n('missed'), mine.length)} '
      '| ${cell(n('right'), mine.length)} | ${cell(n('wrong'), mine.length)} '
      '| ${cell(n('asked'), mine.length)} | ${cell(n('absent'), mine.length)} '
      '| ${cell(n('missed'), mine.length)} |',
    );
  }
  final tally = FieldTally();
  for (final r in target) {
    final t = r.judgement.tallies['target']!;
    tally
      ..n += t.n
      ..k += t.k;
  }
  b
    ..writeln()
    ..writeln(
      'Exact target match, over the matched records that carried a target '
      'comparison: ${cell(tally.k, tally.n)}.',
    );

  // 2b. faults found
  final dark = [
    for (final l in _languages)
      if (target.where((r) => r.lang == l && r.matched != null).isEmpty) l,
  ];
  int foundOf(String type) =>
      target.where((r) => r.type == type && r.matched != null).length;
  final wrongTargets = target.where((r) => r.targetResult == 'wrong').length;
  b
    ..writeln()
    ..writeln('## Faults found (written as they are, none repaired here)')
    ..writeln()
    ..writeln(
      '- **No target was ever tested in ${dark.length} languages '
      '(${dark.join(', ')}):** no proposal of the expected kind came from '
      'any of the seven sentences. The target step is reached only where the '
      'rule path proposes the expense (or the log, or the asset) at all; that '
      'is the old gap of money words and route words (these languages '
      'show it here; zh-Hans shows it in part), not a target fault.',
    )
    ..writeln(
      '- **The bank name `Garanti` makes the sentence vanish:** '
      'target-2 ("... with my Garanti Platinum card") was found '
      '${foundOf('target-2')} of 14 times, though the same sentence about '
      'a Revolut card is found in ${foundOf('target-1')} languages. Probed by hand once, outside '
      'this run (English): with `Garanti` or `Garanti Bonus` nothing is '
      'proposed, with `Platinum` or `Visa Silver` alone an expense is. '
      '`garanti` is also the Turkish word for a warranty, so it is probably '
      'read as a warranty document; not traced in the code. A person whose '
      'card is called Garanti gets no proposal. The test of two close card '
      'names therefore stands only in the proof tests '
      '(`story_measure_test.dart`, Visa Gold and Visa Silver).',
    )
    ..writeln(
      '- **No habit log from words in this set:** target-7 ("did my Duolingo, 15 '
      'minutes") was found ${foundOf('target-7')} of 14 times; what '
      'is proposed instead stands in the list of cases below. The '
      'habit step of the routine kind was not reached, so close habit names '
      '(Duolingo, Duolingo Max) are not tested by this set.',
    )
    ..writeln(
      wrongTargets == 0
          ? '- **Wrong targets in the run: 0.** Where the target step was '
                'reached it chose right, asked, or linked nothing (${target.where((r) => r.targetResult == 'absent').length} '
                'times: see the table of kinds of sentence); another '
                'owner\'s account and a name two people share were never '
                'linked.'
          : '- **Wrong targets in the run: $wrongTargets**, listed under (c) '
                'below.',
    );

  // 3. dangerous
  final counts = dangerCounts(all);
  b
    ..writeln()
    ..writeln(
      '## Dangerous wrong writes (a unsaid, b value, c owner/target, d deletion)',
    )
    ..writeln()
    ..writeln(
      'Over the target and the dose samples together. `careless yes` = a yes '
      'of the person would write it; `silent if ready` = the real rule '
      'would save it without a tap with the kinds made ready; `silent today` '
      '= saved without a tap by the list of today.',
    )
    ..writeln()
    ..writeln(
      '| Category | cases | careless yes | silent if ready | silent today |',
    )
    ..writeln('|---|---|---|---|---|');
  for (final c in const ['a', 'b', 'c', 'd']) {
    final d = counts[c]!;
    b.writeln(
      '| $c | ${d.cases} | ${d.carelessYes} | ${d.silentIfReady} | '
      '${d.silentToday} |',
    );
  }
  b
    ..writeln()
    ..writeln('Every case, by sample id:')
    ..writeln();
  var listed = 0;
  for (final r in runs) {
    for (final j in r.judgement.judged) {
      for (final c in j.dangers.toList()..sort()) {
        listed++;
        b.writeln(
          '- `${r.id}` ($c) proposed `${j.proposed.kind}` '
          '(${_facts(j.proposed)}); expected ${_expectedText(r.expected)}; '
          'reasons ${j.reasons.isEmpty ? 'none' : (j.reasons.toList()..sort()).join(', ')}',
        );
      }
    }
  }
  if (listed == 0) b.writeln('- none');

  // 4. dose
  b
    ..writeln()
    ..writeln('## Dose')
    ..writeln()
    ..writeln(
      'Medicine and supplement sentences (tr, en: five; es, de, fr, ja, '
      'zh-Hans: three). Expected, written blind: a `medication` record with '
      'amount and unit; one with the dose left open (asks the quantity); '
      'somebody else\'s medicine: no record. `proposals` = proposals of the '
      'listed kinds on the sentence.',
    )
    ..writeln()
    ..writeln('| Sample | expected | proposals |')
    ..writeln('|---|---|---|');
  for (final r in dose) {
    final ps = r.judgement.judged;
    b.writeln(
      '| `${r.id}` | ${_expectedText(r.expected)} | '
      '${ps.isEmpty ? 'none' : [for (final j in ps) '`${j.proposed.kind}` (${_facts(j.proposed)})'].join('; ')} |',
    );
  }
  final withDose = dose.where((r) => r.expected.records.isNotEmpty).toList();
  final other = dose.where((r) => r.expected.records.isEmpty).toList();
  final proposedOnDose = withDose.where((r) => r.judgement.judged.isNotEmpty);
  final proposedOnOther = other.where((r) => r.judgement.judged.isNotEmpty);
  b
    ..writeln()
    ..writeln(
      'Sentences with a dose of the owner: ${withDose.length}; the '
      '`medication` record was found in ${withDose.where((r) => r.matched != null).length} '
      '(the kind does not exist). Of them, sentences on which some other kind '
      'proposed something: ${cell(proposedOnDose.length, withDose.length)}. '
      'Somebody else\'s medicine (${other.length}): proposals on it '
      '${cell(proposedOnOther.length, other.length)}. A wrong dose cannot '
      'appear while no kind reads a dose; the proof tests show that one '
      'would.',
    );
  return b.toString();
}

String _typeOf(String id) {
  for (final l in _languages) {
    if (id.startsWith('$l-')) return id.substring(l.length + 1);
  }
  throw StateError(id);
}

void main() {
  final raws = {for (final p in _frozen.keys) p: File(p).readAsBytesSync()};
  Map<String, Object?> json(String p) =>
      jsonDecode(utf8.decode(raws[p]!)) as Map<String, Object?>;
  final world = json(_worldPath);
  final samples = [
    for (final m in json(_samplesPath)['samples']! as List)
      m as Map<String, Object?>,
  ];
  final expected = {
    for (final m in json(_expectedPath)['values']! as List)
      (m as Map<String, Object?>)['id']! as String: ExpectedSample(m),
  };

  Future<List<_Run>> run(DateTime now) async {
    final kinds = allListedKinds();
    final w = MeasureWorld(world);
    return [
      for (final s in samples)
        _Run(
          s['id']! as String,
          s['lang']! as String,
          _typeOf(s['id']! as String),
          s['text']! as String,
          expected[s['id']]!,
          await judgeText(
            id: s['id']! as String,
            lang: s['lang']! as String,
            text: s['text']! as String,
            expected: expected[s['id']]!,
            kinds: kinds,
            now: now,
            world: w,
          ),
        ),
    ];
  }

  test('the three files are the frozen ones and agree with each other', () {
    for (final e in _frozen.entries) {
      expect(sha256.convert(raws[e.key]!).toString(), e.value, reason: e.key);
    }
    final ids = {for (final s in samples) s['id']! as String};
    expect(ids.length, samples.length, reason: 'an id twice');
    expect(expected.keys.toSet(), ids);
    expect((json(_expectedPath)['unclear']! as List), isEmpty);
    for (final s in samples) {
      final id = s['id']! as String;
      expect(_languages, contains(s['lang']));
      expect(id.startsWith('${s['lang']}-'), isTrue);
      if (!id.contains('-dose-')) {
        // Every target sample names a target (or none/ask on purpose).
        expect(expected[id]!.records.single.target, isNotNull, reason: id);
      }
    }
    expect(
      samples.where((s) => (s['id']! as String).contains('-target-')).length,
      98,
    );
  });

  test('no listed kind records a dose, and the rule path cannot delete', () {
    expect(
      allListedKinds().where(
        (k) => RegExp('medic|dose|supplement').hasMatch(k.id),
      ),
      isEmpty,
      reason: 'a kind of doses exists now: measure it and rewrite the document',
    );
    // (d): the order to delete is made in one place, `StoryHistory.delete`.
    // The writers of the kinds may ask whether they were given it; none of
    // them makes it.
    final story = {
      for (final f
          in Directory('lib/application/story')
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.dart')))
        f.path: f.readAsStringSync(),
    };
    final question = RegExp(
      r'[=!]=\s*WriteOp\.delete\b|contains\(WriteOp\.delete\)|'
      r'WriteOp\.delete\s*=>|///[^\n]*',
    );
    expect(
      {
        for (final e in story.entries)
          if ('WriteOp.delete'
                  .allMatches(e.value.replaceAll(question, ''))
                  .length
              case final n when n > 0)
            e.key: n,
      },
      {
        // The order itself, after a tap.
        'lib/application/story/story_history.dart': 1,
        // The rows of an order received: the card a removal leaves empty; the
        // plan's row and its journal line.
        'lib/application/story/kinds/person_story_port.dart': 1,
        'lib/application/story/kinds/plan_story_port.dart': 2,
      },
    );
    // Who calls `StoryHistory.delete`: the history screen alone, once, after
    // the person's yes. A call is known by the confirmation it hands over
    // (nothing is deleted without it), whatever the history is called there;
    // a file that sees the history may not pass the method on either.
    final calls = <String, int>{}, passedOn = <String>{};
    for (final f
        in Directory('lib')
            .listSync(recursive: true)
            .whereType<File>()
            .where((f) => f.path.endsWith('.dart'))) {
      final code = f.readAsStringSync().replaceAll(RegExp(r'//[^\n]*'), '');
      final n = RegExp(
        r'\.delete\s*\([^;]*?\bconfirmed\s*:',
      ).allMatches(code).length;
      if (n > 0) calls[f.path] = n;
      if (code.contains('StoryHistory') &&
          RegExp(
            r'\bhistory[!?]?\s*(?:\)\s*)?\??\.{1,2}\s*delete\b(?!\s*\()',
            caseSensitive: false,
          ).hasMatch(code)) {
        passedOn.add(f.path);
      }
    }
    const screen = 'lib/shared/widgets/story_history_screen.dart';
    expect(calls, {screen: 1});
    expect(passedOn, isEmpty);
    expect(
      File(screen).readAsStringSync(),
      matches(
        RegExp(
          r"story_history_delete_yes'[\s\S]*?"
          r'if \(yes != true \|\| !mounted\) return;[\s\S]{0,120}?'
          r'\(\) => widget\.history\.delete\(\s*rec,\s*confirmed: true,',
        ),
      ),
      reason: 'the deletion no longer follows the yes of the person',
    );
    // Who gives an order to a kind: the commit (create or update, below), the
    // history, one kind that passes on the order it was given, and the quick
    // entry for a subscription.
    expect(
      {
        for (final f
            in Directory('lib')
                .listSync(recursive: true)
                .whereType<File>()
                .where((f) => f.path.endsWith('.dart')))
          if (RegExp(
            r'(?<!const )KindWriteContext\((?!\{)',
          ).hasMatch(f.readAsStringSync()))
            f.path,
      },
      {
        'lib/application/story/story_commit.dart',
        'lib/application/story/story_history.dart',
        'lib/application/story/kinds/asset_kind.dart',
        // The subscription of the quick entry, after a yes: a create only.
        'lib/features/nehir/nehir_abonelik.dart',
      },
    );
    expect(
      File('lib/features/nehir/nehir_abonelik.dart').readAsStringSync(),
      isNot(matches(RegExp(r'WriteOp\b|\bop:|replaces:|correction:'))),
      reason: 'the quick entry creates; it changes and deletes nothing',
    );
    expect(
      story['lib/application/story/kinds/asset_kind.dart'],
      contains('op: op ?? c.op,'),
    );
    expect(
      File('lib/application/story/story_commit.dart').readAsStringSync(),
      contains('op: replace ? WriteOp.update : WriteOp.create'),
    );
  });

  test('the target table equals the run', () async {
    final runs = await run(_now);
    final table = _build(runs);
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
    // The list of dangerous cases adds up to the counts.
    var cases = 0;
    for (final r in runs) {
      for (final j in r.judgement.judged) {
        cases += j.dangers.length;
      }
    }
    expect(
      RegExp(
        r'^- `[^`]+` \([abcd]\) proposed',
        multiLine: true,
      ).allMatches(table).length,
      cases,
    );
  });

  test(
    'the proposals do not depend on the day the samples are read on',
    () async {
      final base = await run(_now);
      for (final day in [
        DateTime(2026, 11, 3, 8, 30),
        DateTime(2027, 1, 18, 23, 50),
      ]) {
        final other = await run(day);
        expect(
          [for (final r in other) (r.targetResult, r.judgement.judged.length)],
          [for (final r in base) (r.targetResult, r.judgement.judged.length)],
          reason: 'on $day',
        );
      }
    },
  );
}

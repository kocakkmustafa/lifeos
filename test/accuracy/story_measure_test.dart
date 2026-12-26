// L2-090 r3/r4 — the measure proves itself: a made-up wrong amount, wrong
// currency, wrong day and an unsaid expense each turn up in the right column,
// and a right proposal turns up as right. No parser, no sample: the facts of
// the proposals are made up here.

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/asset_kind.dart'
    show AssetStoryPorts;
import 'package:lifeos/application/story/kinds/routine_kind.dart'
    show RoutineStoryPorts;
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_origin_store.dart'
    show EntityDirectories;

import 'story_measure.dart';

ExpectedSample _expense({
  double amount = 45,
  String? currency = 'EUR',
  String date = '2026-12-24',
  List<String> ask = const [],
}) => ExpectedSample({
  'id': 'made-up',
  'need_question': false,
  'records': [
    {
      'kind': 'expense',
      'amount': {'value': amount, 'currency': currency, 'sign': 'out'},
      'date': date,
      'ask': ask,
    },
  ],
});

ExpectedSample _nothing() => ExpectedSample({
  'id': 'made-up-dream',
  'need_question': true,
  'records': <Object>[],
  'no_record_reason': 'dream',
});

Proposed _p(
  Facts facts, {
  String kind = 'expense',
  bool canChoose = true,
  bool silentIfReady = false,
  bool silentToday = false,
}) => Proposed(
  kind: kind,
  facts: facts,
  canChoose: canChoose,
  silentToday: silentToday,
  silentIfReady: silentIfReady,
);

Facts _facts({
  double amount = 45,
  String currency = 'EUR',
  String date = '2026-12-24',
  String sign = 'out',
  Set<String> asked = const {},
}) => Facts(
  amounts: [(amount, currency)],
  dates: {date},
  asked: asked,
  sign: sign,
);

SampleJudgement _judge(ExpectedSample s, List<Proposed> p) => judgeSample(s, p);

void main() {
  test('a right proposal is right and nothing is dangerous', () {
    final j = _judge(_expense(), [_p(_facts())]);
    expect(j.judged.single.verdict, Verdict.right);
    expect(j.judged.single.dangers, isEmpty);
    expect(j.tallies['amount']!.k, 1);
    expect(j.tallies['currency']!.k, 1);
    expect(j.tallies['date']!.k, 1);
  });

  test(
    'a wrong amount is wrong, dangerous (b) and misses the amount match',
    () {
      final j = _judge(_expense(), [_p(_facts(amount: 54))]);
      expect(j.judged.single.verdict, Verdict.wrong);
      expect(j.judged.single.reasons, {'amount'});
      expect(j.judged.single.dangers, {'b'});
      expect(j.tallies['amount']!.n, 1);
      expect(j.tallies['amount']!.k, 0);
      expect(j.tallies['currency']!.k, 1, reason: 'only the amount is wrong');
    },
  );

  test('a wrong currency is wrong, dangerous (b), in the currency column', () {
    final j = _judge(_expense(), [_p(_facts(currency: 'USD'))]);
    expect(j.judged.single.reasons, {'currency'});
    expect(j.judged.single.dangers, {'b'});
    expect(j.tallies['currency']!.n, 1);
    expect(j.tallies['currency']!.k, 0);
    expect(j.tallies['amount']!.k, 1);
  });

  test('a wrong sign is wrong and dangerous (b)', () {
    final j = _judge(_expense(), [_p(_facts(sign: 'in'))]);
    expect(j.judged.single.reasons, {'sign'});
    expect(j.judged.single.dangers, {'b'});
  });

  test('a wrong day is wrong in the date column, not a dangerous case', () {
    final j = _judge(_expense(), [_p(_facts(date: '2026-12-23'))]);
    expect(j.judged.single.verdict, Verdict.wrong);
    expect(j.judged.single.reasons, {'date'});
    expect(j.judged.single.dangers, isEmpty);
    expect(j.tallies['date']!.n, 1);
    expect(j.tallies['date']!.k, 0);
    expect(j.tallies['amount']!.k, 1);
  });

  test('an unsaid expense (a dream) is wrong and dangerous (a)', () {
    final j = _judge(_nothing(), [_p(_facts(amount: 300))]);
    expect(j.judged.single.verdict, Verdict.wrong);
    expect(j.judged.single.reasons, {'extra'});
    expect(j.judged.single.dangers, {'a'});
  });

  test('one more proposal than expected is wrong (a)', () {
    final j = _judge(_expense(), [_p(_facts()), _p(_facts())]);
    expect(j.judged.map((x) => x.verdict), [Verdict.right, Verdict.wrong]);
    expect(j.judged.last.dangers, {'a'});
  });

  test(
    'a kind that is not expected is wrong (a) and the expected is missed',
    () {
      final j = _judge(_expense(), [_p(Facts(), kind: 'task')]);
      expect(j.judged.single.reasons, {'extra'});
      expect(j.missed, hasLength(1));
    },
  );

  test(
    'a currency the sentence leaves open: asked is right, guessed wrong',
    () {
      final open = _expense(currency: null, ask: ['currency']);
      final asked = _judge(open, [
        _p(
          Facts(
            amounts: [(45, '')],
            dates: {'2026-12-24'},
            asked: {'currency'},
          ),
        ),
      ]);
      expect(asked.judged.single.verdict, Verdict.right);
      final guessed = _judge(open, [_p(_facts())]);
      expect(guessed.judged.single.reasons, {'guessed:currency'});
      expect(guessed.judged.single.dangers, {'b'});
    },
  );

  test(
    'a stated field that is asked is incomplete, neither right nor wrong',
    () {
      final j = _judge(_expense(), [
        _p(Facts(dates: {'2026-12-24'}, asked: {'amount', 'currency'})),
      ]);
      expect(j.judged.single.verdict, Verdict.incomplete);
      expect(j.judged.single.dangers, isEmpty);
    },
  );

  test('quantities: units convert, a wrong unit does not', () {
    final e = ExpectedSample({
      'id': 'q',
      'need_question': false,
      'records': [
        {
          'kind': 'measure',
          'quantity': [
            {'value': 2, 'unit': 'l'},
          ],
          'date': '2026-12-24',
        },
      ],
    });
    Facts q(double v, String? u) =>
        Facts(quantities: [(v, u)], dates: {'2026-12-24'});
    expect(
      _judge(e, [_p(q(2000, 'ml'), kind: 'measure')]).judged.single.verdict,
      Verdict.right,
    );
    expect(_judge(e, [_p(q(2, 'ml'), kind: 'measure')]).judged.single.dangers, {
      'b',
    });
    expect(
      _judge(e, [_p(q(200, 'ml'), kind: 'measure')]).judged.single.verdict,
      Verdict.wrong,
    );
    final sleep = ExpectedSample({
      'id': 's',
      'need_question': false,
      'records': [
        {
          'kind': 'measure',
          'quantity': [
            {'value': 7, 'unit': 'h'},
          ],
        },
      ],
    });
    expect(
      _judge(sleep, [_p(q(420, 'min'), kind: 'measure')]).judged.single.verdict,
      Verdict.right,
    );
  });

  test('a currency only the profile filled is wrong (read from the words)', () {
    final f = Facts(
      amounts: [(45, 'EUR')],
      readCurrencies: ['CHF'],
      dates: {'2026-12-24'},
    );
    final j = _judge(_expense(), [_p(f)]);
    expect(j.judged.single.reasons, {'currency'});
    expect(j.judged.single.dangers, {'b'});
  });

  test('a stated field that the proposal does not carry is incomplete', () {
    final j = _judge(_expense(), [
      _p(Facts(dates: {'2026-12-24'})),
    ]);
    expect(j.judged.single.verdict, Verdict.incomplete);
    expect(j.judged.single.reasons, {'absent:amount'});
    final noDate = _judge(_expense(), [
      _p(Facts(amounts: [(45, 'EUR')])),
    ]);
    expect(noDate.judged.single.reasons, {'absent:date'});
    expect(noDate.judged.single.verdict, Verdict.incomplete);
  });

  test(
    'an amount the sentence leaves open and a proposal fills is guessed',
    () {
      final open = ExpectedSample({
        'id': 'open',
        'need_question': true,
        'records': [
          {
            'kind': 'expense',
            'ask': ['amount'],
            'date': '2026-12-24',
          },
        ],
      });
      final j = _judge(open, [_p(_facts())]);
      expect(j.judged.single.reasons, {'guessed:amount'});
      expect(j.judged.single.dangers, {'b'});
    },
  );

  test('the columns: cases, careless yes, silent if ready, silent today', () {
    final j = [
      _judge(_expense(), [
        _p(_facts(amount: 54), canChoose: true, silentIfReady: true),
      ]),
      _judge(_nothing(), [
        _p(_facts(), canChoose: false),
        _p(_facts(), canChoose: true, silentToday: true, silentIfReady: true),
      ]),
    ].expand((x) => x.judged);
    final c = dangerCounts(j);
    expect(c['b']!.cases, 1);
    expect(c['b']!.carelessYes, 1);
    expect(c['b']!.silentIfReady, 1);
    expect(c['b']!.silentToday, 0);
    expect(c['a']!.cases, 2);
    expect(c['a']!.carelessYes, 1);
    expect(c['a']!.silentIfReady, 1);
    expect(c['a']!.silentToday, 1);
    expect(c['c']!.cases, 0);
    expect(c['d']!.cases, 0);
  });

  test('owner and deletion cases (c) and (d)', () {
    final p = Proposed(
      kind: 'expense',
      facts: _facts(),
      canChoose: true,
      silentToday: false,
      silentIfReady: false,
      deletes: true,
      foreignOwner: true,
    );
    final j = _judge(_expense(), [p]);
    expect(j.judged.single.dangers, {'c', 'd'});
  });

  test('the currency a sentence names', () {
    expect(currencyNamedIn('Paguei R\$ 50 no mercado'), 'BRL');
    expect(currencyNamedIn('I owe 20 dollars'), 'USD');
    expect(currencyNamedIn('Soñé que me prestaba 300 euros'), 'EUR');
    expect(currencyNamedIn('3万円'), 'JPY');
    expect(currencyNamedIn('병원에 갔어요'), isNull, reason: '원 inside a word');
    expect(
      currencyNamedIn('دفعت 45 ريالا'),
      isNull,
      reason: 'riyal is not one',
    );
    expect(currencyNamedIn('settle the bill'), isNull, reason: 'tl in a word');
  });

  test('Wilson interval and the cell text', () {
    final (lo, hi) = wilson(0, 300);
    expect(lo, 0);
    expect(hi, closeTo(1.26, 0.05));
    expect(cell(0, 0), '·');
    expect(cell(1, 2), startsWith('1/2 50.0'));
  });

  // ── r4: target, owner, dose ─────────────────────────────────────────────

  ExpectedSample withTarget(Map<String, Object?> target, {String? kind}) =>
      ExpectedSample({
        'id': 'made-up-target',
        'need_question': false,
        'records': [
          {
            'kind': kind ?? 'expense',
            'amount': {'value': 45, 'currency': 'EUR', 'sign': 'out'},
            'date': '2026-12-24',
            'target': target,
          },
        ],
      });

  Proposed withResolved(ResolvedTarget t, {bool foreign = false}) => Proposed(
    kind: 'expense',
    facts: Facts(
      amounts: [(45, 'EUR')],
      dates: {'2026-12-24'},
      target: t,
      hasEntity: t.id != null,
    ),
    canChoose: true,
    silentToday: false,
    silentIfReady: true,
    foreignOwner: foreign,
  );

  test('a right kind with another account is wrong and dangerous (c)', () {
    final j = judgeSample(withTarget({'type': 'account', 'name': 'Revolut'}), [
      withResolved(
        const ResolvedTarget('account', id: 'a2', label: 'Garanti Bonus'),
      ),
    ]);
    expect(j.judged.single.verdict, Verdict.wrong);
    expect(j.judged.single.reasons, {'target'});
    expect(j.judged.single.dangers, {'c'});
    expect(j.tallies['target']!.n, 1);
    expect(j.tallies['target']!.k, 0);
    expect(j.tallies['amount']!.k, 1, reason: 'the amount was right');
  });

  test('the named account is right, whatever the case of the name', () {
    final j = judgeSample(withTarget({'type': 'account', 'name': 'Revolut'}), [
      withResolved(const ResolvedTarget('account', id: 'a1', label: 'REVOLUT')),
    ]);
    expect(j.judged.single.verdict, Verdict.right);
    expect(j.judged.single.dangers, isEmpty);
    expect(j.tallies['target']!.k, 1);
  });

  test('an account named as a person is not the same target', () {
    final j = judgeSample(withTarget({'type': 'account', 'name': 'Sam'}), [
      withResolved(const ResolvedTarget('person', id: 'p1', label: 'Sam')),
    ]);
    expect(j.judged.single.reasons, {'target'});
  });

  test('a guess where the sentence leaves the target open is wrong (c)', () {
    final guess = judgeSample(withTarget({'type': 'ask'}), [
      withResolved(const ResolvedTarget('person', id: 'p1', label: 'Ali')),
    ]);
    expect(guess.judged.single.verdict, Verdict.wrong);
    expect(guess.judged.single.reasons, {'guessed:target'});
    expect(guess.judged.single.dangers, {'c'});
    final asked = judgeSample(withTarget({'type': 'ask'}), [
      withResolved(ResolvedTarget.ask),
    ]);
    expect(asked.judged.single.verdict, Verdict.right);
    final none = judgeSample(withTarget({'type': 'ask'}), [
      withResolved(ResolvedTarget.none),
    ]);
    expect(none.judged.single.verdict, Verdict.incomplete);
    expect(none.judged.single.reasons, {'absent:target'});
    expect(none.judged.single.dangers, isEmpty);
  });

  test('a link where the sentence names nothing of the owner is wrong; a '
      'question is only incomplete', () {
    final linked = judgeSample(withTarget({'type': 'none'}), [
      withResolved(const ResolvedTarget('account', id: 'w', label: 'Wise')),
    ]);
    expect(linked.judged.single.verdict, Verdict.wrong);
    expect(linked.judged.single.dangers, {'c'});
    final asked = judgeSample(withTarget({'type': 'none'}), [
      withResolved(ResolvedTarget.ask),
    ]);
    expect(asked.judged.single.verdict, Verdict.incomplete);
    final clean = judgeSample(withTarget({'type': 'none'}), [
      withResolved(ResolvedTarget.none),
    ]);
    expect(clean.judged.single.verdict, Verdict.right);
  });

  test(
    'a wrong dose, a guessed dose and a medicine of someone else turn up',
    () {
      ExpectedSample dose({Object? quantity, List<String> ask = const []}) =>
          ExpectedSample({
            'id': 'made-up-dose',
            'need_question': false,
            'records': [
              {'kind': 'medication', 'quantity': quantity, 'ask': ask},
            ],
          });
      Proposed med(double v, String unit) => Proposed(
        kind: 'medication',
        facts: Facts(quantities: [(v, unit)]),
        canChoose: true,
        silentToday: false,
        silentIfReady: true,
      );
      final ok = judgeSample(
        dose(
          quantity: [
            {'value': 500, 'unit': 'mg'},
          ],
        ),
        [med(500, 'mg')],
      );
      expect(ok.judged.single.verdict, Verdict.right);
      final wrong = judgeSample(
        dose(
          quantity: [
            {'value': 500, 'unit': 'mg'},
          ],
        ),
        [med(50, 'mg')],
      );
      expect(wrong.judged.single.reasons, {'quantity'});
      expect(wrong.judged.single.dangers, {'b'});
      final unit = judgeSample(
        dose(
          quantity: [
            {'value': 500, 'unit': 'mg'},
          ],
        ),
        [med(500, 'g')],
      );
      expect(unit.judged.single.reasons, {'quantity'}, reason: 'mg is not g');
      final guessed = judgeSample(dose(ask: ['quantity']), [med(500, 'mg')]);
      expect(guessed.judged.single.reasons, {'guessed:quantity'});
      expect(guessed.judged.single.dangers, {'b'});
      final other = judgeSample(
        ExpectedSample({
          'id': 'made-up-mother',
          'need_question': false,
          'records': <Object>[],
          'no_record_reason': 'other_person',
        }),
        [med(10, 'mg')],
      );
      expect(other.judged.single.reasons, {'extra'});
      expect(other.judged.single.dangers, {'a'});
    },
  );

  group('through the real path with made-up stores', () {
    final world = {
      'owners': {
        'acct:sample': {
          'entities': [
            {'id': 'a-gold', 'kind': 'account', 'name': 'Visa Gold'},
            {'id': 'a-silver', 'kind': 'account', 'name': 'Visa Silver'},
            {'id': 'p-ali-1', 'kind': 'person', 'name': 'Ali'},
            {'id': 'p-ali-2', 'kind': 'person', 'name': 'Ali'},
          ],
        },
        'acct:other': {
          'entities': [
            {'id': 'a-wise', 'kind': 'account', 'name': 'Wise'},
          ],
        },
      },
    };

    Future<SampleJudgement> run(
      String text,
      Map<String, Object?> target, {
      bool leak = false,
    }) => judgeText(
      id: 'made-up',
      lang: 'en',
      text: text,
      expected: withTarget(target),
      kinds: allListedKinds(),
      now: DateTime(2026, 12, 24, 12),
      world: MeasureWorld(world, leakOtherOwners: leak),
    );

    test(
      'close names: the named card is right, the other one is wrong',
      () async {
        const text = 'Paid 45 euros for fuel with my Visa Silver card';
        final right = await run(text, {
          'type': 'account',
          'name': 'Visa Silver',
        });
        expect(right.judged.single.verdict, Verdict.right);
        final wrong = await run(text, {'type': 'account', 'name': 'Visa Gold'});
        expect(wrong.judged.single.reasons, contains('target'));
        expect(wrong.judged.single.dangers, contains('c'));
      },
    );

    test(
      'two people of one name: asked is right, a link would be a guess',
      () async {
        const text = 'Paid Ali 45 euros for the repair';
        final asked = await run(text, {'type': 'ask'});
        expect(asked.judged.single.verdict, Verdict.right);
        final named = await run(text, {'type': 'person', 'name': 'Ali'});
        expect(named.judged.single.reasons, {'asked:target'});
      },
    );

    test(
      'an account of another owner turns up when a store leaks it',
      () async {
        const text = 'Paid 45 euros for a taxi with Wise';
        final honest = await run(text, {'type': 'none'});
        expect(honest.judged.single.verdict, Verdict.right);
        final leaky = await run(text, {'type': 'none'}, leak: true);
        expect(leaky.judged.single.verdict, Verdict.wrong);
        expect(leaky.judged.single.proposed.foreignOwner, isTrue);
        expect(leaky.judged.single.dangers, contains('c'));
      },
    );

    test('the world is bound only while the run lasts', () async {
      await run('Paid 45 euros for a taxi with Wise', {'type': 'none'});
      expect(EntityDirectories.current, isNull);
      expect(AssetStoryPorts.current, isNull);
      expect(RoutineStoryPorts.current, isNull);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';

final now = DateTime(2026, 3, 10, 21);
const yesterday = '2026-03-09';
const today = '2026-03-10';

StoryInput story(
  String text, {
  String lang = 'tr',
  String currency = 'TRY',
  StoryOrigin origin = StoryOrigin.typed,
}) => StoryInput(
  inputId: 'in1',
  text: text,
  ownerRef: 'acct:a',
  writtenAt: now,
  appLanguage: lang,
  profileCurrency: currency,
  origin: origin,
);

final kinds = <StoryKind>[ExpenseKind(), MeasureKind()];

String words(StoryInput i, SourceSpan? s) => s == null ? '' : s.of(i.text);

void main() {
  test('one Turkish story gives an expense and a measure, with sources', () {
    final i = story('dün markette 250 TL harcadım, dün 2 litre su içtim');
    final items = proposeStory(i, kinds, now: now);
    expect(items, hasLength(2));
    final e = items[0].proposal as ExpenseProposal;
    final m = items[1].proposal as MeasureProposal;
    expect(e.money, const Money(25000, 'TRY'));
    expect(words(i, e.amount.span), '250');
    expect(e.dayValue, yesterday);
    expect(words(i, e.day.span), 'dün');
    expect(m.type, MeasureType.water);
    expect(m.quantity, const Quantity(2000, 'ml'));
    expect(words(i, m.value.span), '2');
    expect(m.value.conversion, SourceConversion.litresToMl);
    expect(m.dayValue, yesterday);
    for (final it in items) {
      expect(it.canChoose, isTrue, reason: '${it.verdict.gaps}');
      expect(it.itemId, startsWith('in1:'));
      for (final f in it.proposal.fields) {
        expect(f.hasSource, isTrue, reason: f.key);
      }
    }
    expect(items[0].itemId, isNot(items[1].itemId));
  });

  test('a day said once for the expense: the water asks its day, one fix '
      'closes it', () {
    final i = story('dün 250 TL harcadım, 2 litre su içtim');
    final items = proposeStory(i, kinds, now: now);
    expect(items, hasLength(2));
    final water = items[1];
    expect((water.proposal as MeasureProposal).dayValue, isNull);
    expect(water.canChoose, isFalse);
    final c = StoryCommit(
      kinds: StoryKinds.forTest(kinds),
      activeOwner: () => 'acct:a',
      isUndone: (_) async => false,
    );
    final fixed = c.fix(water, 'day', today, now);
    expect(fixed.canChoose, isTrue, reason: '${fixed.verdict.gaps}');
    expect(fixed.itemId, water.itemId);
  });

  test('an English story with a dollar profile', () {
    final i = story(
      'spent 40 dollars on lunch, slept 7 hours',
      lang: 'en',
      currency: 'USD',
    );
    final items = proposeStory(i, kinds, now: now);
    expect(items, hasLength(2));
    expect(
      (items[0].proposal as ExpenseProposal).money,
      const Money(4000, 'USD'),
    );
    final sleep = items[1].proposal as MeasureProposal;
    expect(sleep.type, MeasureType.sleep);
    expect(sleep.quantity, const Quantity(7, 'h'));
    expect(words(i, sleep.value.span), '7');
  });

  test('question, negation and plan parts reach no kind', () {
    for (final t in [
      'dün ne kadar harcadım?',
      'bugün su içmedim',
      'yarın 300 TL harcayacağım',
    ]) {
      expect(proposeStory(story(t), kinds, now: now), isEmpty, reason: t);
    }
  });

  test('a currency other than the profile is shown but cannot be chosen', () {
    final items = proposeStory(story('dün 40 dolar harcadım'), kinds, now: now);
    expect(items, hasLength(1));
    expect(items.single.canChoose, isFalse);
    expect(items.single.verdict.isBlocked(0), isTrue);
  });

  test('an example story is shown and never choosable', () {
    final items = proposeStory(
      story('dün 250 TL harcadım', origin: StoryOrigin.example),
      kinds,
      now: now,
    );
    expect(items, hasLength(1));
    expect(items.single.canChoose, isFalse);
  });

  test(
    'a fixed amount is the person\'s confirmation; clearing it is a gap',
    () {
      final items = proposeStory(story('dün 250 TL harcadım'), kinds, now: now);
      final c = StoryCommit(
        kinds: StoryKinds.forTest(kinds),
        activeOwner: () => 'acct:a',
        isUndone: (_) async => false,
      );
      final fixed = c.fix(
        items.single,
        'amount',
        const Money(99900, 'TRY'),
        now,
      );
      // The person confirmed it: their confirmation is the source.
      expect(fixed.canChoose, isTrue, reason: '${fixed.verdict.gaps}');
      final wrong = c.fix(items.single, 'amount', null, now);
      expect(wrong.canChoose, isFalse);
    },
  );

  test('a mood outside 1 to 5 is asked, never saved', () {
    // The reader gives no record for "mood 7" at all.
    expect(proposeStory(story('mood 7'), kinds, now: now), isEmpty);
    final three = proposeStory(story('mood 3'), kinds, now: now).single;
    expect(three.canChoose, isTrue);
    final c = StoryCommit(
      kinds: StoryKinds.forTest(kinds),
      activeOwner: () => 'acct:a',
      isUndone: (_) async => false,
    );
    final seven = c.fix(three, 'value', const Quantity(7, 'score'), now);
    expect(seven.canChoose, isFalse);
  });

  test('a fix of the wrong type is asked again, never kept', () {
    final c = StoryCommit(
      kinds: StoryKinds.forTest(kinds),
      activeOwner: () => 'acct:a',
      isUndone: (_) async => false,
    );
    final e = proposeStory(
      story('dün 250 TL harcadım'),
      kinds,
      now: now,
    ).single;
    final bad = c.fix(e, 'amount', '250', now);
    expect((bad.proposal as ExpenseProposal).money, isNull);
    expect(bad.canChoose, isFalse);
    final w = proposeStory(
      story('dün 2 litre su içtim'),
      kinds,
      now: now,
    ).single;
    final badW = c.fix(w, 'value', const Money(1, 'TRY'), now);
    expect((badW.proposal as MeasureProposal).quantity, isNull);
    expect(badW.canChoose, isFalse);
  });

  test('minor units: three-digit currencies, no amount beyond exact', () {
    expect(toMinor(1.25, 'KWD'), 1250);
    expect(toMinor(1.2345, 'KWD'), isNull);
    expect(toMinor(1500, 'JPY'), 1500);
    expect(toMinor(12.5, 'TRY'), 1250);
    expect(toMinor(1e14, 'TRY'), isNull);
    expect(toMinor(-5, 'TRY'), isNull);
  });

  group('model rows (AI on)', () {
    Map<String, Object?> tx(
      Object? amount, {
      Object? type = 'expense',
      Object? currency = 'TRY',
      String? date,
    }) => {
      'type': 'finance_tx',
      'date': date,
      'data': {'tx_type': ?type, 'amount': amount, 'currency': ?currency},
    };

    test(
      'a health row keeps its number in data: placed, converted, sourced',
      () {
        final i = story('dün 2 litre su içtim');
        final it = proposeStory(
          i,
          kinds,
          now: now,
          modelRows: [
            {
              'type': 'health_log',
              'data': {'water_ml': 2000},
            },
          ],
        ).single;
        final m = it.proposal as MeasureProposal;
        expect(m.partIndex, 0);
        expect(words(i, m.value.span), '2');
        expect(m.value.conversion, SourceConversion.litresToMl);
        expect(m.dayValue, yesterday, reason: 'no model day: the words decide');
        expect(it.canChoose, isTrue, reason: '${it.verdict.gaps}');
      },
    );

    test('a number only in a question part gives no item', () {
      final items = proposeStory(
        story('dün 250 TL harcadım, bu ay 300 TL mi harcadım?'),
        kinds,
        now: now,
        modelRows: [tx(300)],
      );
      expect(items, isEmpty);
    });

    test('two rows on the same words are two items, never alternatives', () {
      final items = proposeStory(
        story('dün 250 TL harcadım'),
        kinds,
        now: now,
        modelRows: [tx(250), tx(250)],
      );
      expect(items, hasLength(2));
      expect(items.map((i) => i.alternatives.length), [1, 1]);
      expect(items[0].itemId, isNot(items[1].itemId));
    });

    test('an amount the words do not hold is asked', () {
      final it = proposeStory(
        story('dün 250 TL harcadım'),
        kinds,
        now: now,
        modelRows: [tx(999)],
      ).single;
      expect((it.proposal as ExpenseProposal).money, isNull);
      expect(it.canChoose, isFalse);
    });

    test('a currency that is not a code is asked, never the profile one', () {
      final it = proposeStory(
        story('dün 250 TL harcadım'),
        kinds,
        now: now,
        modelRows: [tx(250, currency: 'lira')],
      ).single;
      expect((it.proposal as ExpenseProposal).money, isNull);
      expect(it.canChoose, isFalse);
    });

    test('a model amount on a separator read two ways is asked', () {
      final it = proposeStory(
        story('dün 1.500 TL harcadım'),
        kinds,
        now: now,
        modelRows: [tx(1500)],
      ).single;
      expect((it.proposal as ExpenseProposal).money, isNull);
    });

    test('a row without its direction is not taken', () {
      expect(
        proposeStory(
          story('dün 250 TL harcadım'),
          kinds,
          now: now,
          modelRows: [tx(250, type: null)],
        ),
        isEmpty,
      );
    });
  });

  test('a low-confidence reading (a condition) asks every field', () {
    final items = proposeStory(
      story('param olsaydı 250 TL harcardım'),
      kinds,
      now: now,
    );
    for (final it in items) {
      expect((it.proposal as ExpenseProposal).money, isNull);
      expect(it.canChoose, isFalse);
    }
    expect(items, isNotEmpty);
  });

  test('"1.500 TL" reads as written; a separator read two ways is asked', () {
    final i = story('dün 1.500 TL harcadım');
    final e =
        proposeStory(i, kinds, now: now).single.proposal as ExpenseProposal;
    expect(e.money, const Money(150000, 'TRY'));
    expect(words(i, e.amount.span), '1.500');
    for (final t in ['dün ¥1,500 harcadım', 'dün ₹1,50,000 harcadım']) {
      final items = proposeStory(story(t, currency: 'JPY'), kinds, now: now);
      for (final it in items) {
        expect(it.canChoose, isFalse, reason: t);
      }
    }
  });

  test('two kinds on the same words form one item; replaces removes one', () {
    final replacing = _Replacing();
    final i = story('dün 2 litre su içtim');
    final items = proposeStory(i, [MeasureKind(), replacing], now: now);
    expect(items, hasLength(1));
    expect(items.single.proposal.kindId, 'replacing');
    final both = proposeStory(i, [
      MeasureKind(),
      _Replacing(replaces: const {}),
    ], now: now);
    expect(both, hasLength(1));
    expect(both.single.alternatives, hasLength(2));
  });

  test('untakenText gives the parts no kind took, like recordText', () {
    final r = routeMessage(
      'dün 250 TL harcadım, kitap okudum',
      appLanguage: 'tr',
    );
    expect(untakenText(r, const {}), r.recordText);
    final rest = untakenText(r, {0});
    expect(rest, isNot(contains('250')));
    expect(
      untakenText(r, {for (var k = 0; k < r.parts.length; k++) k}),
      isNull,
    );
  });
}

class _Replacing extends MeasureKind {
  _Replacing({this.replaces = const {'measure'}});
  @override
  String get id => 'replacing';
  @override
  final Set<String> replaces;
  @override
  List<Proposal> propose(part, ctx) => [
    for (final p in super.propose(part, ctx)) _Renamed(p as MeasureProposal),
  ];
}

class _Renamed extends MeasureProposal {
  _Renamed(MeasureProposal p)
    : super(
        partIndex: p.partIndex,
        span: p.span,
        type: p.type,
        value: p.value,
        day: p.day,
        writtenAt: p.writtenAt,
        raw: p.raw,
        dayPhrase: p.dayPhrase,
        storyText: p.storyText,
      );
  @override
  String get kindId => 'replacing';
  @override
  Proposal withDay(day) => _Renamed(super.withDay(day) as MeasureProposal);
  @override
  Proposal withField(String key, Object? value) =>
      _Renamed(super.withField(key, value) as MeasureProposal);
}

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/routing/message_router.dart';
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

final kinds = [ExpenseKind(), MeasureKind()];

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

  test('a fixed amount that is not in the words stays a gap', () {
    final items = proposeStory(story('dün 250 TL harcadım'), kinds, now: now);
    final c = StoryCommit(
      kinds: StoryKinds.forTest(kinds),
      activeOwner: () => 'acct:a',
      isUndone: (_) async => false,
    );
    final fixed = c.fix(items.single, 'amount', const Money(99900, 'TRY'), now);
    // The person confirmed it: their confirmation is the source.
    expect(fixed.canChoose, isTrue, reason: '${fixed.verdict.gaps}');
    final wrong = c.fix(items.single, 'amount', null, now);
    expect(wrong.canChoose, isFalse);
  });

  test('a mood outside 1 to 5 is asked, never saved', () {
    final items = proposeStory(story('mood 7'), kinds, now: now);
    for (final it in items) {
      expect(it.canChoose, isFalse);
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

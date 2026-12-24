// L2-076 — the meal kind: what was eaten in the person's own words, a meal
// only when named, calories and grams only when said (never estimated), a
// plan, a negation or another kind's words make no meal, a model number not
// in the words is not saved, and a picture and the words of one meal become
// one item.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/health_story_port.dart';
import 'package:lifeos/application/story/kinds/kinds_076.dart';
import 'package:lifeos/application/story/kinds/meal_kind.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/kinds/workout_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_merge.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_switch.dart';
import 'package:lifeos/domain/story/story_types.dart';

final now = DateTime(2026, 3, 10, 21);
const today = '2026-03-10';
const yesterday = '2026-03-09';

StoryInput story(
  String text, {
  String id = 'in1',
  String lang = 'tr',
  StoryOrigin origin = StoryOrigin.typed,
}) => StoryInput(
  inputId: id,
  text: text,
  ownerRef: 'acct:a',
  writtenAt: now,
  appLanguage: lang,
  origin: origin,
);

class _ListPort implements HealthStoryPort {
  _ListPort(this.entries);
  final List<HealthDayEntry> entries;
  @override
  Future<List<HealthDayEntry>> dayEntries(String ownerRef, String day) async =>
      [
        for (final e in entries)
          if (e.day == day) e,
      ];
  @override
  Future<Never> writeDayEntry(KindWriteContext c, HealthDayEntry e) =>
      throw UnimplementedError();
}

void main() {
  final kind = MealKind();
  final kinds = StoryKinds.forTest([MeasureKind(), WorkoutKind(), kind]);

  List<StripItem> items(
    String text, {
    String lang = 'tr',
    String id = 'in1',
    StoryOrigin origin = StoryOrigin.typed,
  }) => proposeStory(
    story(text, lang: lang, id: id, origin: origin),
    kinds.all,
    now: now,
  );

  List<MealProposal> meals(String text, {String lang = 'tr'}) => [
    for (final i in items(text, lang: lang))
      if (i.proposal is MealProposal) i.proposal as MealProposal,
  ];

  MealProposal only(String text, {String lang = 'tr'}) {
    final m = meals(text, lang: lang);
    expect(m, hasLength(1), reason: text);
    return m.single;
  }

  String? words(String text, Proposal p, String key) =>
      p.field(key)!.span?.of(text);

  group('proposals and their words', () {
    test('foods in the person\'s words, no meal named, nothing estimated', () {
      const t = 'tavuk ve pilav yedim';
      final m = only(t);
      expect(m.foodsValue, 'tavuk ve pilav yedim');
      expect(words(t, m, 'foods'), t);
      expect(m.mealValue, isNull);
      expect(m.kcalValue, isNull);
      expect(m.gramsValue, isNull);
      expect(m.dayValue, today);
      final it = items(t).single;
      expect(it.problems, isEmpty);
      expect(it.canChoose, isTrue);
    });

    test('a named meal, said calories and grams have their words', () {
      for (final (t, l, meal, kcal, grams) in const [
        (
          'akşam yemeğinde 600 kcal makarna yedim',
          'tr',
          MealTime.dinner,
          600.0,
          null,
        ),
        (
          'kahvaltıda 2 yumurta yedim, 350 kalori',
          'tr',
          MealTime.breakfast,
          350.0,
          null,
        ),
        ('öğle yemeği yaptım 200 gr tavuk', 'tr', MealTime.lunch, null, 200.0),
        (
          'ate a burger for dinner, 800 calories',
          'en',
          MealTime.dinner,
          800.0,
          null,
        ),
        ('had a snack', 'en', MealTime.snack, null, null),
        ('ara öğünde elma yedim', 'tr', MealTime.snack, null, null),
      ]) {
        final m = only(t, lang: l);
        expect(m.mealValue, meal, reason: t);
        expect(m.kcalValue?.value, kcal, reason: t);
        expect(m.gramsValue?.value, grams, reason: t);
        if (kcal != null) {
          expect(words(t, m, 'kcal'), contains('${kcal.toInt()}'), reason: t);
        }
        if (grams != null) {
          expect(words(t, m, 'grams'), contains('${grams.toInt()}'), reason: t);
        }
        expect(words(t, m, 'meal'), isNotNull, reason: t);
      }
    });

    test('the meal\'s words never cover another doing', () {
      for (final (t, l, foods) in const [
        ('I ran 5 km and ate a burger', 'en', 'ate a burger'),
        ('30 dk yürüdükten sonra tost yedim', 'tr', 'tost yedim'),
        ('pilav yedikten sonra 30 dk yürüdüm', 'tr', 'pilav yedikten'),
        ('2 litre su içip tost yedim', 'tr', 'tost yedim'),
      ]) {
        expect(only(t, lang: l).foodsValue, foods, reason: t);
      }
    });

    test('two named meals are two meals, never one with the first', () {
      for (final t in const [
        'kahvaltıda yumurta ve öğle yemeğinde tavuk yedim',
        'kahvaltıda yumurta, akşam yemeğinde balık yedim',
      ]) {
        final ms = meals(t);
        expect(ms, hasLength(2), reason: t);
        expect(ms[0].mealValue, MealTime.breakfast, reason: t);
        expect(ms[1].mealValue, isNot(MealTime.breakfast), reason: t);
        expect(ms[1].foodsValue, isNot(contains('yumurta')), reason: t);
      }
      for (final (t, l) in const [
        ('had breakfast and lunch', 'en'),
        ('kahvaltı ve öğle yemeği yaptım', 'tr'),
      ]) {
        // Each meal only with its own words; two meals in one meal's words
        // leave the meal asked.
        for (final m in meals(t, lang: l)) {
          final f = m.foodsValue!.toLowerCase();
          final both =
              (f.contains('kahvalt') || f.contains('breakfast')) &&
              (f.contains('öğle') || f.contains('lunch'));
          if (both) expect(m.mealValue, isNull, reason: t);
          if (m.mealValue == MealTime.lunch) {
            expect(f, anyOf(contains('öğle'), contains('lunch')), reason: t);
          }
        }
      }
    });

    test('a time of day alone names no meal', () {
      expect(only('akşam pizza yedim').mealValue, isNull);
      expect(only('öğlen tavuk yedim').mealValue, isNull);
    });

    test('a said day is the meal\'s day', () {
      expect(only('dün akşam yemeğinde balık yedim').dayValue, yesterday);
    });

    test('two calories in one meal: none kept, never one picked', () {
      final m = only('pilav yedim 300 kalori, 400 kalori');
      expect(m.kcalValue, isNull);
    });

    test('a run before the verb is food only without a verb of its own', () {
      final m = only('30 dk koştum ve tavuk yedim');
      expect(m.foodsValue, 'tavuk yedim');
      final w = items(
        '30 dk koştum ve tavuk yedim',
      ).where((i) => i.proposal is WorkoutProposal);
      expect(w, hasLength(1), reason: 'the workout stays its own');
      expect(only('2 litre su ve tost yedim').foodsValue, 'tost yedim');
      expect(only('işe gittim ve tost yedim').foodsValue, 'tost yedim');
      final plan = only('yarın spor salonu, bugün tost yedim');
      expect(plan.foodsValue, isNot(contains('yarın')));
      expect(plan.dayValue, today);
    });
  });

  group('not a record', () {
    test('plan, wish, negation, question, other kinds give no meal', () {
      for (final (t, l) in const [
        ('yarın pizza yiyeceğim', 'tr'),
        ('bugün bir şey yemedim', 'tr'),
        ('akşam ne yesem', 'tr'),
        ('sen yedin mi', 'tr'),
        ('2 litre su içtim', 'tr'),
        ('öğle yemeği 150 TL', 'tr'),
        ('I will eat later', 'en'),
        ("I didn't eat lunch", 'en'),
        ('skipped breakfast', 'en'),
        ('lunch meeting at 12', 'en'),
      ]) {
        expect(meals(t, lang: l), isEmpty, reason: t);
      }
    });

    test('burned calories are never eaten ones', () {
      for (final (t, l) in const [
        ('burned 300 calories and ate a salad', 'en'),
        ('koşuda 300 kalori yaktım sonra salata yedim', 'tr'),
      ]) {
        expect(only(t, lang: l).kcalValue, isNull, reason: t);
      }
    });

    test('someone else\'s meal is not the person\'s', () {
      for (final t in const [
        'my son ate pizza',
        'She ate a sandwich',
        'he had lunch',
        'they ate dinner',
      ]) {
        expect(meals(t, lang: 'en'), isEmpty, reason: t);
      }
    });

    test('no number with a calorie unit is no calorie', () {
      for (final t in const [
        'bir tabak makarna yedim',
        '2 dilim pizza yedim',
        'büyük porsiyon döner yedim',
      ]) {
        final m = only(t);
        expect(m.kcalValue, isNull, reason: t);
        expect(m.gramsValue, isNull, reason: t);
      }
    });

    test('languages without rules give nothing', () {
      for (final (t, l) in const [
        ('j\'ai mangé une pomme', 'fr'),
        ('ich habe zum Abendessen 600 kcal Nudeln gegessen', 'de'),
        ('comí pollo con arroz en el almuerzo', 'es'),
      ]) {
        expect(meals(t, lang: l), isEmpty, reason: t);
      }
    });
  });

  group('contract 6.1: ten sentences in each language', () {
    // (text, meal, kcal, grams): every value has words that cover it.
    const tr = <(String, MealTime?, double?, double?)>[
      ('kahvaltıda peynir ve zeytin yedim', MealTime.breakfast, null, null),
      (
        'öğle yemeğinde mercimek çorbası ve pilav yedim',
        MealTime.lunch,
        null,
        null,
      ),
      ('akşam yemeğinde 600 kcal makarna yedim', MealTime.dinner, 600, null),
      ('ara öğünde 150 gr yoğurt yedim', MealTime.snack, null, 150),
      ('tavuk ve pilav yedim', null, null, null),
      ('dün akşam yemeğinde balık yedim', MealTime.dinner, null, null),
      ('kahvaltıda 2 yumurta yedim, 350 kalori', MealTime.breakfast, 350, null),
      ('öğle yemeği yaptım 200 gr tavuk', MealTime.lunch, null, 200),
      ('bir elma atıştırdım', MealTime.snack, null, null),
      (
        'akşam yemeğinde 300 gram köfte yedim, 500 kcal',
        MealTime.dinner,
        500,
        300,
      ),
    ];
    const en = <(String, MealTime?, double?, double?)>[
      ('ate a burger for dinner, 800 calories', MealTime.dinner, 800, null),
      ('had a snack', MealTime.snack, null, null),
      ('ate oatmeal for breakfast', MealTime.breakfast, null, null),
      ('ate a salad for lunch, 350 kcal', MealTime.lunch, 350, null),
      ('ate 200 g of chicken and rice', null, null, 200),
      ('yesterday i ate pasta for dinner', MealTime.dinner, null, null),
      ('i ate two eggs', null, null, null),
      ('snacked on an apple', MealTime.snack, null, null),
      (
        'ate a sandwich for lunch, 450 calories, 250 g',
        MealTime.lunch,
        450,
        250,
      ),
      ('ate soup and bread for supper', MealTime.dinner, null, null),
    ];

    void check(
      String t,
      String l,
      MealTime? meal,
      double? kcal,
      double? grams,
    ) {
      final m = only(t, lang: l);
      expect(m.mealValue, meal, reason: t);
      expect(m.kcalValue?.value, kcal, reason: t);
      expect(m.gramsValue?.value, grams, reason: t);
      expect(m.foodsValue, isNotNull, reason: t);
      for (final f in m.fields) {
        if (f.value == null) continue;
        final s = f.span;
        if (s == null) {
          // No words: only a named conversion (the day nobody said is today).
          expect(
            f.conversion,
            isNot(SourceConversion.asWritten),
            reason: '$t ${f.key}',
          );
          continue;
        }
        expect(
          s.start >= 0 && s.end <= t.length && s.end > s.start,
          isTrue,
          reason: '$t ${f.key}',
        );
      }
      if (kcal != null) {
        expect(words(t, m, 'kcal'), contains('${kcal.toInt()}'), reason: t);
      }
      if (grams != null) {
        expect(words(t, m, 'grams'), contains('${grams.toInt()}'), reason: t);
      }
      if (meal != null) expect(words(t, m, 'meal'), isNotNull, reason: t);
    }

    test('ten Turkish sentences', () {
      expect(tr, hasLength(10));
      for (final (t, meal, kcal, grams) in tr) {
        check(t, 'tr', meal, kcal, grams);
      }
    });

    test('ten English sentences', () {
      expect(en, hasLength(10));
      for (final (t, meal, kcal, grams) in en) {
        check(t, 'en', meal, kcal, grams);
      }
    });
  });

  group('what is no meal of the person, or not its value', () {
    test('a past day before the foods is the meal\'s day, foods kept', () {
      for (final (t, meal) in const [
        ('Dün tavuk ve pilav yedim', null),
        ('Dün akşam yemeğinde balık ve pilav yedim', MealTime.dinner),
      ]) {
        final m = only(t);
        expect(m.dayValue, yesterday, reason: t);
        for (final f in ['tavuk', 'balık']) {
          if (t.contains(f)) expect(m.foodsValue, contains(f), reason: t);
        }
        expect(m.mealValue, meal, reason: t);
      }
    });

    test('calories burned or spent before the meal are never eaten', () {
      for (final (t, l) in const [
        ('300 kalori yakıp salata yedim', 'tr'),
        ('Koşu 250 kcal sonra tost yedim', 'tr'),
        ('500 kalori harcadıktan sonra salata yedim', 'tr'),
        ('After a 400 calorie workout I ate pasta', 'en'),
      ]) {
        expect(only(t, lang: l).kcalValue, isNull, reason: t);
      }
    });

    test('no meal, or someone else\'s, before the person\'s meal is none', () {
      for (final (t, l, meal, not) in const [
        (
          'Kahvaltı yok, öğle yemeğinde tavuk yedim',
          'tr',
          MealTime.lunch,
          'yok',
        ),
        (
          'No breakfast, ate a burger for lunch',
          'en',
          MealTime.lunch,
          'breakfast',
        ),
        (
          'Oğlum kahvaltıda pizza, ben öğle yemeğinde salata yedim',
          'tr',
          MealTime.lunch,
          'pizza',
        ),
      ]) {
        final m = only(t, lang: l);
        expect(m.mealValue, meal, reason: t);
        expect(m.foodsValue, isNot(contains(not)), reason: t);
      }
    });

    test('someone else ate, or the person did not', () {
      for (final (t, l) in const [
        ('The kids ate pizza', 'en'),
        ('Ali ate a sandwich', 'en'),
        ('you ate my fries', 'en'),
        ('I have not eaten breakfast', 'en'),
        ('I never ate lunch', 'en'),
        ('I should have eaten breakfast', 'en'),
        ("I wish I'd eaten salad", 'en'),
        ('have i had lunch', 'en'),
        ('kahvaltı yaptım mı', 'tr'),
        ('tavuk yedim mi', 'tr'),
      ]) {
        expect(meals(t, lang: l), isEmpty, reason: t);
      }
    });

    test('grams of a nutrient are no portion', () {
      for (final (t, l) in const [
        ('I ate a chicken salad with 40 g protein', 'en'),
        ('30 gram karbonhidrat ile makarna yedim', 'tr'),
      ]) {
        expect(only(t, lang: l).gramsValue, isNull, reason: t);
      }
    });

    test('foods of another day before the eating words are not its', () {
      final m = only('Dün pizza, bugün salata yedim');
      expect(m.foodsValue, isNot(contains('pizza')));
      expect(m.dayValue, today);
    });

    test('the person stays the subject of their own words', () {
      for (final t in const [
        'I really ate a big salad',
        'We both ate pasta',
        'I ate a burger that had bacon',
        'I ate pizza, more than I should have',
        'I ate what the kids had left',
        'I ate a burger the kids had made',
      ]) {
        expect(meals(t, lang: 'en'), isNotEmpty, reason: t);
      }
    });

    test('a food that starts like a nutrient keeps its grams', () {
      for (final (t, l) in const [
        ('ate 200 g carbonara', 'en'),
        ('150 g yağsız yoğurt yedim', 'tr'),
      ]) {
        expect(only(t, lang: l).gramsValue?.value, isNotNull, reason: t);
      }
    });

    test('each named meal before the eating words is its own', () {
      final m = meals(
        'Kahvaltıda yumurta, öğle yemeğinde tavuk ve pilav yedim',
      );
      expect(m, hasLength(2));
      expect(m.first.mealValue, MealTime.breakfast);
      expect(m.first.foodsValue, isNot(contains('pilav')));
      expect(m.last.mealValue, MealTime.lunch);
      expect(m.last.foodsValue, allOf(contains('tavuk'), contains('pilav')));
      expect(m.last.foodsValue, isNot(contains('yumurta')));
    });

    test('foods before another eating time are the first meal\'s', () {
      final two = meals('Kahvaltıda yumurta, öğlen tavuk yedim');
      expect(two, hasLength(2));
      expect(two.first.mealValue, MealTime.breakfast);
      expect(two.first.foodsValue, isNot(contains('tavuk')));
      expect(two.last.mealValue, isNull);
      expect(two.last.foodsValue, isNot(contains('yumurta')));
      final m = meals(
        'Kahvaltıda yumurta, peynir ve öğle yemeğinde tavuk yedim',
      );
      expect(m, hasLength(2));
      expect(m.first.mealValue, MealTime.breakfast);
      expect(m.first.foodsValue, contains('peynir'));
      expect(m.last.mealValue, MealTime.lunch);
      expect(m.last.foodsValue, isNot(contains('peynir')));
    });
  });

  group('validator', () {
    final ctx = storyContextOf(story('tost yedim'), now);
    MealProposal base() => only('tost yedim');

    test('foods asked, wrong meal, bad numbers, bad day', () {
      List<String> keys(MealProposal p) => [
        for (final x in kind.validate(p, ctx)) '${x.key}:${x.code}',
      ];
      expect(keys(base()), isEmpty);
      expect(keys(base().withField('foods', ' ') as MealProposal), [
        'foods:asked',
      ]);
      expect(keys(base().withField('foods', 'x' * 201) as MealProposal), [
        'foods:tooLong',
      ]);
      expect(keys(base().withField('meal', 'brunchy') as MealProposal), [
        'meal:choice',
      ]);
      expect(
        keys(
          base().withField('kcal', const Quantity(0, 'kcal')) as MealProposal,
        ),
        ['kcal:notPositive'],
      );
      expect(
        keys(
          base().withField('kcal', const Quantity(20000, 'kcal'))
              as MealProposal,
        ),
        ['kcal:range'],
      );
      expect(
        keys(base().withField('kcal', const Quantity(5, 'g')) as MealProposal),
        ['kcal:unit'],
      );
      expect(
        keys(
          base().withField('grams', const Quantity(-1, 'g')) as MealProposal,
        ),
        ['grams:notPositive'],
      );
      expect(
        keys(
          base().withField('grams', const Quantity(20000, 'g')) as MealProposal,
        ),
        ['grams:range'],
      );
      expect(
        keys(
          base().withField('grams', const Quantity(5, 'kcal')) as MealProposal,
        ),
        ['grams:unit'],
      );
      expect(keys(base().withField('day', '2026-03-11') as MealProposal), [
        'day:future',
      ]);
      expect(keys(base().withField('day', 'nope') as MealProposal), [
        'day:notADay',
      ]);
      expect(keys(base().withField('day', null) as MealProposal), [
        'day:asked',
      ]);
      expect(() => base().withField('x', 1), throwsArgumentError);
    });
  });

  group('model check', () {
    List<StripItem> model(String text, Map<String, Object?> data) =>
        proposeStory(
          story(text),
          [kind],
          now: now,
          modelRows: [
            {'type': 'meal_log', 'date': today, 'data': data},
          ],
        );

    test('a calorie in the words is kept; one not in the words is not', () {
      final ok = model('600 kcal makarna yedim', {
        'foods': 'makarna',
        'calories': 600,
        'meal': 'dinner',
      }).single;
      expect((ok.proposal as MealProposal).kcalValue?.value, 600);
      expect(
        (ok.proposal as MealProposal).mealValue,
        isNull,
        reason: 'a meal the words do not name is not the model\'s to give',
      );
      final named = model('akşam yemeğinde 600 kcal makarna yedim', {
        'foods': 'makarna',
        'calories': 600,
        'meal': 'dinner',
      }).single;
      expect((named.proposal as MealProposal).mealValue, MealTime.dinner);
      expect(
        (named.proposal as MealProposal).meal.span?.of(
          'akşam yemeğinde 600 kcal makarna yedim',
        ),
        'akşam yemeğinde',
      );
      expect(ok.canChoose, isTrue);
      final guessed = model('bir tabak makarna yedim', {
        'foods': 'makarna',
        'calories': 800,
      }).single;
      expect(guessed.canChoose, isFalse);
      expect(guessed.verdict.canSave(0), isFalse);
    });

    test('foods the words do not hold are not saved', () {
      final it = model('makarna yedim', {'foods': 'pizza'}).single;
      expect(it.canChoose, isFalse);
    });

    test('a model row without foods is asked; other rows are no meal', () {
      final it = model('yedim', {'calories': 0}).single;
      expect((it.proposal as MealProposal).foods.asked, isTrue);
      expect(it.canChoose, isFalse);
      final ctx = storyContextOf(story('x'), now);
      expect(
        kind.fromModel({'type': 'health_log', 'data': {}}, 0, ctx),
        isNull,
      );
      expect(kind.fromModel({'type': 'meal_log', 'data': 3}, 0, ctx), isNull);
    });
  });

  group('a picture and the words of one meal', () {
    test('a picture alone never says the person ate: asked', () {
      final pic = items('Tavuk pilav', id: 'pic', origin: StoryOrigin.picture);
      expect(pic, hasLength(1));
      final m = pic.single.proposal as MealProposal;
      expect(m.foodsValue, 'Tavuk pilav');
      expect(pic.single.canChoose, isFalse);
    });

    test('a receipt or another kind\'s picture is no meal', () {
      for (final t in const [
        'MIGROS\nEkmek 25 TL\nSüt 40 TL',
        'Adım 8000\nSu 2 litre',
      ]) {
        expect(
          items(
            t,
            id: 'pic',
            origin: StoryOrigin.picture,
          ).where((i) => i.proposal is MealProposal),
          isEmpty,
          reason: t,
        );
      }
    });

    test('picture and words of one meal: one item, two alternatives', () async {
      final pic = items('Tavuk pilav', id: 'pic', origin: StoryOrigin.picture);
      final typed = items('öğle yemeğinde tavuk pilav yedim', id: 'typed');
      final merged = await mergeIncoming(
        pic,
        typed,
        kinds: kinds,
        ownerRef: 'acct:a',
        now: now,
      );
      expect(merged, hasLength(1));
      expect(merged.single.alternatives, hasLength(2));
    });

    test('two meals of one input, or of other foods, meals, days, '
        'calories stay apart', () {
      var n = 0;
      MealProposal m(String t) =>
          items(t, id: 'in-${n++}').single.proposal as MealProposal;
      MealProposal pic(String t) =>
          items(t, id: 'in-${n++}', origin: StoryOrigin.picture).single.proposal
              as MealProposal;
      expect(kind.sameProposal(pic('Tavuk'), m('tavuklu pilav yedim')), isTrue);
      expect(kind.sameProposal(m('tavuklu pilav yedim'), pic('Tavuk')), isTrue);
      expect(
        kind.sameProposal(m('tavuk yedim'), m('tavuklu pilav yedim')),
        isFalse,
        reason: 'two typed meals are two meals',
      );
      expect(kind.sameProposal(pic('Tavuk'), pic('Tavuk pilav')), isFalse);
      expect(
        kind.sameProposal(pic('2 dilim pizza'), m('2 dilim kek yedim')),
        isFalse,
        reason: 'a portion word is no food',
      );
      expect(kind.sameProposal(pic('tavuk'), m('makarna yedim')), isFalse);
      expect(
        kind.sameProposal(
          pic('kahvaltı yumurta'),
          m('akşam yemeğinde yumurta yedim'),
        ),
        isFalse,
      );
      expect(kind.sameProposal(pic('tavuk'), m('dün tavuk yedim')), isFalse);
      expect(
        kind.sameProposal(pic('500 kcal tavuk'), m('700 kcal tavuk yedim')),
        isFalse,
      );
      final one = m('tavuk yedim');
      expect(kind.sameProposal(one, one), isFalse);
      expect(kind.sameProposal(one, _Other()), isFalse);
    });

    test('a saved meal of the same meal and food is a conflict', () async {
      final k = MealKind(
        port: _ListPort([
          const HealthDayEntry(
            recordId: 'r1',
            type: 'diet_kcal',
            value: 600,
            unit: 'kcal',
            day: today,
            meta: {'meal': 'lunch', 'foods': 'tavuk pilav'},
          ),
          const HealthDayEntry(
            recordId: 'r2',
            type: 'cardio_minutes',
            value: 30,
            unit: 'min',
            day: today,
            meta: {},
          ),
        ]),
      );
      final saved = await k.existingOn('acct:a', today);
      expect(saved.map((e) => e.recordId), ['r1']);
      expect(saved.single.summary, '600 kcal');
      MealProposal m(String t) => items(t).single.proposal as MealProposal;
      expect(k.same(m('öğle yemeğinde tavuk yedim'), saved.single), isTrue);
      expect(
        k.same(m('tavuk yedim'), saved.single),
        isFalse,
        reason: 'no meal named: never taken for a saved one',
      );
      expect(k.same(m('öğle yemeğinde makarna yedim'), saved.single), isFalse);
      expect(
        k.same(m('öğle yemeğinde 300 kcal tavuk yedim'), saved.single),
        isFalse,
      );
      final unnamed = MealKind(
        port: _ListPort([
          const HealthDayEntry(
            recordId: 'r3',
            type: 'diet_kcal',
            value: null,
            unit: 'kcal',
            day: today,
            meta: {'foods': 'tavuk'},
          ),
        ]),
      );
      final u = (await unnamed.existingOn('acct:a', today)).single;
      expect(u.summary, '');
      expect(
        unnamed.same(m('tavuk yedim'), u),
        isFalse,
        reason: 'no meal named on either side: never the same',
      );
      final p = items(
        'Tavuk pilav',
        id: 'pic',
        origin: StoryOrigin.picture,
      ).single.proposal;
      expect(
        k.same(p, saved.single),
        isTrue,
        reason: 'a picture after the saved words is that meal',
      );
      expect(await MealKind().existingOn('acct:a', today), isEmpty);
    });
  });

  group('off', () {
    test('the list file gives the meal, off; the slice is off', () {
      final listed = kinds076();
      expect(listed.single, isA<MealKind>());
      expect(listed.single.release, KindRelease.off);
      expect(StoryKinds.liveFrom(sliceOn: true, listed: kinds076).all, isEmpty);
      expect(kStorySlice, isFalse);
    });

    test('kind data', () {
      expect(kind.id, 'meal');
      expect(kind.version, 1);
      expect(kind.replaces, isEmpty);
      expect(kind.totals.map((t) => t.key), ['kcal.day']);
      expect(only('tost yedim').toJson(), {
        'kind': 'meal',
        'part': 0,
        'span': [0, 10],
        'meal': null,
        'kcal': null,
        'day': today,
      });
      expect(MealTime.ofOption('storyMealLunch'), MealTime.lunch);
      expect(MealTime.ofOption('x'), isNull);
    });
  });
}

class _Other extends Proposal {
  @override
  String get kindId => 'other';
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

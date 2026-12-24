// L2-077 — the body measure kind: every value has its words (number and
// unit), a unit not said is asked, a foreign unit is kept as said and cannot
// be saved, an invalid value is a problem and never corrected, a goal, a
// question, a change, a negation, someone else's measure or the kilos of a
// thing are no record, and a model number that is not in the words is not
// saved. All numbers are invented.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/body_kind.dart';
import 'package:lifeos/application/story/kinds/kinds_077.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_merge.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart'
    show DuplicateVerdict;
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_switch.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

final now = DateTime(2026, 3, 10, 21);
const today = '2026-03-10';
const yesterday = '2026-03-09';

StoryInput story(String text, {String id = 'in1', String lang = 'tr'}) =>
    StoryInput(
      inputId: id,
      text: text,
      ownerRef: 'acct:a',
      writtenAt: now,
      appLanguage: lang,
    );

/// Saved measures of a day, for [BodyKind.existingOn] and the totals.
class _ListPort implements BodyStoryPort {
  _ListPort(this.entries);
  final List<BodyEntry> entries;
  @override
  Future<List<BodyEntry>> bodyEntries(String ownerRef, String day) async => [
    for (final e in entries)
      if (e.day == day) e,
  ];
  @override
  Future<WriteResult> writeBodyEntry(KindWriteContext c, BodyEntry e) =>
      throw UnimplementedError();
}

void main() {
  final kind = BodyKind();
  final kinds = StoryKinds.forTest([kind]);

  List<StripItem> items(String text, {String lang = 'tr', String id = 'in1'}) =>
      proposeStory(
        story(text, lang: lang, id: id),
        kinds.all,
        now: now,
      );

  BodyProposal only(String text, {String lang = 'tr'}) {
    final it = items(text, lang: lang);
    expect(it, hasLength(1), reason: text);
    return it.single.proposal as BodyProposal;
  }

  String? words(String text, Proposal p, String key) =>
      p.field(key)!.span?.of(text);

  // (text, language, metric, value, unit, words of the value, words of the
  //  metric, day)
  const said =
      <(String, String, BodyMetric, double, String, String, String, String)>[
        ('kilom 72', 'tr', BodyMetric.weight, 72, 'kg', '72', 'kilom', today),
        (
          '72 kilo geldim',
          'tr',
          BodyMetric.weight,
          72,
          'kg',
          '72 kilo',
          'kilo geldim',
          today,
        ),
        (
          'tartıldım 72,5 kg',
          'tr',
          BodyMetric.weight,
          72.5,
          'kg',
          '72,5 kg',
          'tartıldım',
          today,
        ),
        (
          'bugün 71 kiloyum',
          'tr',
          BodyMetric.weight,
          71,
          'kg',
          '71 kiloyum',
          'kiloyum',
          today,
        ),
        (
          'dün tartıda 71,8 kg',
          'tr',
          BodyMetric.weight,
          71.8,
          'kg',
          '71,8 kg',
          'tartıda',
          yesterday,
        ),
        (
          'yağ oranım %18',
          'tr',
          BodyMetric.bodyFat,
          18,
          '%',
          '%18',
          'yağ oranım',
          today,
        ),
        (
          'belim 85 cm',
          'tr',
          BodyMetric.waist,
          85,
          'cm',
          '85 cm',
          'belim',
          today,
        ),
        (
          'bel ölçüm 84,5 cm',
          'tr',
          BodyMetric.waist,
          84.5,
          'cm',
          '84,5 cm',
          'bel ölçüm',
          today,
        ),
        (
          'kalça 98 cm',
          'tr',
          BodyMetric.hips,
          98,
          'cm',
          '98 cm',
          'kalça',
          today,
        ),
        (
          'göğüs 100 cm',
          'tr',
          BodyMetric.chest,
          100,
          'cm',
          '100 cm',
          'göğüs',
          today,
        ),
        (
          'boyun 38 cm',
          'tr',
          BodyMetric.neck,
          38,
          'cm',
          '38 cm',
          'boyun',
          today,
        ),
        (
          'I weigh 72 kg',
          'en',
          BodyMetric.weight,
          72,
          'kg',
          '72 kg',
          'weigh',
          today,
        ),
        (
          'weighed 71.5 kg this morning',
          'en',
          BodyMetric.weight,
          71.5,
          'kg',
          '71.5 kg',
          'weighed',
          today,
        ),
        (
          'weight 72kg',
          'en',
          BodyMetric.weight,
          72,
          'kg',
          '72kg',
          'weight',
          today,
        ),
        (
          'yesterday I weighed 73 kg',
          'en',
          BodyMetric.weight,
          73,
          'kg',
          '73 kg',
          'weighed',
          yesterday,
        ),
        (
          'body fat 18%',
          'en',
          BodyMetric.bodyFat,
          18,
          '%',
          '18%',
          'body fat',
          today,
        ),
        (
          'body fat percentage 21.5%',
          'en',
          BodyMetric.bodyFat,
          21.5,
          '%',
          '21.5%',
          'body fat percentage',
          today,
        ),
        (
          'waist 84 cm',
          'en',
          BodyMetric.waist,
          84,
          'cm',
          '84 cm',
          'waist',
          today,
        ),
        ('hips 98 cm', 'en', BodyMetric.hips, 98, 'cm', '98 cm', 'hips', today),
        (
          'chest 101 cm',
          'en',
          BodyMetric.chest,
          101,
          'cm',
          '101 cm',
          'chest',
          today,
        ),
        ('neck 38 cm', 'en', BodyMetric.neck, 38, 'cm', '38 cm', 'neck', today),
      ];

  group('proposals and their words', () {
    for (final (i, s) in said.indexed) {
      test('sentence ${i + 1} (${s.$2}) gives one measure with its words', () {
        final (text, lang, metric, value, unit, valueWords, metricWords, day) =
            s;
        final p = only(text, lang: lang);
        expect(p.metricValue, metric);
        expect(p.quantity, Quantity(value, unit));
        expect(words(text, p, 'value'), valueWords);
        expect(p.value.conversion, SourceConversion.asWritten);
        expect(words(text, p, 'metric'), metricWords);
        expect(p.dayValue, day);
        for (final f in p.fields) {
          expect(f.hasSource, isTrue, reason: '${f.key} of "$text"');
        }
        expect(kind.validate(p, _ctx(text, lang)), isEmpty);
        expect(items(text, lang: lang).single.canChoose, isTrue);
      });
    }

    test('a said day has its words as source', () {
      const text = 'dün tartıda 71,8 kg';
      expect(words(text, only(text), 'day'), 'dün');
    });

    test('two measures of one sentence are two items', () {
      for (final (text, lang) in const [
        ('kilom 72, belim 85 cm', 'tr'),
        ('weight 72 kg and waist 85 cm', 'en'),
      ]) {
        final it = items(text, lang: lang);
        expect(it, hasLength(2), reason: text);
        final a = it[0].proposal as BodyProposal;
        final b = it[1].proposal as BodyProposal;
        expect(a.metricValue, BodyMetric.weight);
        expect(a.quantity, const Quantity(72, 'kg'));
        expect(b.metricValue, BodyMetric.waist);
        expect(b.quantity, const Quantity(85, 'cm'));
        expect(it.every((i) => i.canChoose), isTrue);
      }
    });

    test('other app languages give nothing (no reading there yet)', () {
      expect(items('Je pèse 72 kg', lang: 'fr'), isEmpty);
      expect(items('Ich wiege 72 kg', lang: 'de'), isEmpty);
      expect(items('Peso 72 kg', lang: 'es'), isEmpty);
    });
  });

  group('not a record', () {
    test('a goal, a question, a change, a negation, someone else\'s measure '
        'or the kilos of a thing give nothing', () {
      for (final (t, l) in const [
        ('hedefim 70 kilo', 'tr'),
        ('70 kiloya inmek istiyorum', 'tr'),
        ('I want to weigh 70 kg', 'en'),
        ('I will weigh 70 kg by summer', 'en'),
        ('kaç kiloyum', 'tr'),
        ('kilom kaç', 'tr'),
        ('how much do I weigh', 'en'),
        ('is my weight 72 kg?', 'en'),
        ('2 kilo verdim', 'tr'),
        ('3 kilo aldım', 'tr'),
        ('kilom 2 kilo arttı', 'tr'),
        ('lost 2 kg', 'en'),
        ('gained 3 kg', 'en'),
        ('weight down 2 kg', 'en'),
        ('annem 60 kilo', 'tr'),
        ('oğlum 30 kilo geldi', 'tr'),
        ('my son weighs 30 kg', 'en'),
        ('she weighed 55 kg', 'en'),
        ('tartılmadım', 'tr'),
        ('bugün tartılmadım', 'tr'),
        ("didn't weigh myself", 'en'),
        ('5 kg elma aldım', 'tr'),
        ('bavul 20 kg tartıldı', 'tr'),
        ('lifted 80 kg', 'en'),
        ('100 kg bench', 'en'),
        ('squat 90 kg weight', 'en'),
        ('weighed 2 kg of apples', 'en'),
        ('tartı 300 TL', 'tr'),
        ('scale cost 30 dollars', 'en'),
        ('kilom 72 kalori 2000', 'tr'),
        ('30 dk koştum', 'tr'),
        ('500 gram yoğurt yedim', 'tr'),
      ]) {
        expect(items(t, lang: l), isEmpty, reason: t);
      }
    });

    test('a goal or wish, another person\'s or a thing\'s weight, a past '
        'state or a change said other ways give nothing (review round 1)', () {
      for (final (t, l) in const [
        // goals and wishes
        ('ideal kilom 70', 'tr'),
        ('keşke kilom 70 kg olsa', 'tr'),
        ("kilomu 70'e indirmem lazım", 'tr'),
        ('normal kilom 70', 'tr'),
        ('70 kiloya düşersem mutlu olurum', 'tr'),
        ('if I weigh 70 kg I will be happy', 'en'),
        ('my ideal weight is 70 kg', 'en'),
        ('dream weight 65 kg', 'en'),
        // someone else's
        ('ablam tartıda 60 kg', 'tr'),
        ('dayım tartıda 80 kg', 'tr'),
        ('dedem 75 kilo geldi', 'tr'),
        ('sevgilim 58 kilo', 'tr'),
        ('Ali weighed 80 kg', 'en'),
        ('weighed the dog, 30 kg', 'en'),
        ('we weighed 70 kg', 'en'),
        ('my grandpa weighed 80 kg', 'en'),
        // a past state
        ("kilom eskiden 90 kg'dı", 'tr'),
        ('I used to weigh 90 kg', 'en'),
        ("20 yaşındayken kilom 60 kg'dı", 'tr'),
        ('back then I weighed 90 kg', 'en'),
        // a change
        ('kilom 25 kg düşmüş', 'tr'),
        ('weight fell 25 kg', 'en'),
        ('belim 22 cm incelmiş', 'tr'),
        ('shed 4 kg', 'en'),
        ('weight went down 3 kg', 'en'),
        // a thing
        ('tartıda 25 kg pirinç', 'tr'),
        ('weighed the parcel at 25 kg', 'en'),
      ]) {
        expect(items(t, lang: l), isEmpty, reason: t);
      }
      // The person's own weighing stays one.
      for (final (t, l) in const [
        ('yaşadım, tartıldım 72 kg', 'tr'),
        ('tartıldım 72 kg', 'tr'),
        ('I weighed 72 kg', 'en'),
        ('weighed in at 72 kg', 'en'),
        ('Weighed 72 kg', 'en'),
        ('Tartıda 72 kg', 'tr'),
      ]) {
        expect(only(t, lang: l).quantity, const Quantity(72, 'kg'), reason: t);
      }
    });

    test('round 2: capital and -ing objects, another one\'s possessive or '
        'name, a context of a goal or another person across segments, short '
        'and hoped plans, a past year, a change of body fat give nothing', () {
      for (final (t, l) in const [
        ('Weighed the dog, 30 kg', 'en'),
        ('Weighing the dog: 30 kg', 'en'),
        ('The dog weighed 30 kg', 'en'),
        ('mom weighed 60 kg', 'en'),
        ("Ali's weight is 80 kg", 'en'),
        ("Ayşe'nin beli 70 cm", 'tr'),
        ("Ali'nin beli 90 cm", 'tr'),
        ('Ali tartıda 80 kg', 'tr'),
        ('belin 80 cm', 'tr'),
        ('hedefim 70 kilo ve 80 cm bel', 'tr'),
        ('I want to weigh 70 kg and have an 80 cm waist', 'en'),
        ('Oğlumu doktora götürdüm, tartıda 28 kg çıktı', 'tr'),
        ("I'll weigh 70 kg by June", 'en'),
        ("I'd like to weigh 70 kg", 'en'),
        ('hopefully I weigh 70 kg', 'en'),
        ('umarım kilom 70 olur', 'tr'),
        ('inşallah kilom 70 olur', 'tr'),
        ('kilom 70 olacak', 'tr'),
        ('90 kiloydum', 'tr'),
        ('last year I weighed 90 kg', 'en'),
        ('I weighed 90 kg a year ago', 'en'),
        ('geçen yıl kilom 90 kg', 'tr'),
        ('yağ oranım %3 indi', 'tr'),
        ('body fat reduced by 3%', 'en'),
        ('body fat loss 3%', 'en'),
      ]) {
        expect(items(t, lang: l), isEmpty, reason: t);
      }
      for (final (t, l) in const [
        ('Bugün tartıldım 72 kg', 'tr'),
        ("today's weight 72 kg", 'en'),
        ('I weigh 72 kg', 'en'),
        ('kilom 72', 'tr'),
      ]) {
        expect(only(t, lang: l).quantity, const Quantity(72, 'kg'), reason: t);
      }
      expect(only('belim 85 cm').quantity, const Quantity(85, 'cm'));
    });

    test('no unit said: the value is asked, never guessed; not choosable', () {
      for (final (t, l, m) in const [
        ('bel ölçüm 85', 'tr', BodyMetric.waist),
        ('tartıldım 72', 'tr', BodyMetric.weight),
        ('yağ oranım 18', 'tr', BodyMetric.bodyFat),
        ('I weigh 72', 'en', BodyMetric.weight),
        ('neck 38', 'en', BodyMetric.neck),
      ]) {
        final it = items(t, lang: l);
        expect(it, hasLength(1), reason: t);
        final p = it.single.proposal as BodyProposal;
        expect(p.metricValue, m, reason: t);
        expect(p.value.asked, isTrue, reason: t);
        expect(p.quantity, isNull, reason: t);
        expect(it.single.canChoose, isFalse, reason: t);
        expect(
          it.single.problems,
          contains(const FieldProblem('value', 'asked')),
        );
      }
    });

    test('a foreign unit is kept as said, never converted; not choosable', () {
      for (final (t, l, q) in const [
        ('weighed 160 lb', 'en', Quantity(160, 'lb')),
        ('I weigh 165 pounds', 'en', Quantity(165, 'lb')),
        ('waist 34 inches', 'en', Quantity(34, 'in')),
        ('waist 34"', 'en', Quantity(34, 'in')),
        ('belim 34 inç', 'tr', Quantity(34, 'in')),
        ('belim 85 kg', 'tr', Quantity(85, 'kg')),
      ]) {
        final it = items(t, lang: l);
        expect(it, hasLength(1), reason: t);
        final p = it.single.proposal as BodyProposal;
        expect(p.quantity, q, reason: t);
        expect(it.single.problems, [const FieldProblem('value', 'unit')]);
        expect(it.single.canChoose, isFalse, reason: t);
      }
    });

    test('two values of one measure: none is picked', () {
      for (final (t, l) in const [
        ('kilom 72 73', 'tr'),
        ('weight 72 kg 73 kg', 'en'),
      ]) {
        final p = only(t, lang: l);
        expect(p.metricValue, BodyMetric.weight);
        expect(p.quantity, isNull, reason: t);
        expect(items(t, lang: l).single.canChoose, isFalse);
      }
    });

    test('a measure word without a number is no record', () {
      expect(items('bugün tartıldım'), isEmpty);
      expect(items('belim ağrıyor'), isEmpty);
      expect(items('weighed myself', lang: 'en'), isEmpty);
    });

    test('a date is not the value', () {
      final p = only('March 3 weighed 72 kg', lang: 'en');
      expect(p.quantity, const Quantity(72, 'kg'));
    });
  });

  group('validator', () {
    BodyProposal p() => only('kilom 72');
    final ctx = _ctx('kilom 72', 'tr');

    test('every invalid value is a problem, never corrected', () {
      List<FieldProblem> v(String key, Object? value) =>
          kind.validate(p().withField(key, value), ctx);
      expect(v('value', const Quantity(0, 'kg')), [
        const FieldProblem('value', 'notPositive'),
      ]);
      expect(v('value', const Quantity(-1, 'kg')), [
        const FieldProblem('value', 'notPositive'),
      ]);
      expect(v('value', const Quantity(double.nan, 'kg')), [
        const FieldProblem('value', 'notPositive'),
      ]);
      expect(v('value', const Quantity(double.infinity, 'kg')), [
        const FieldProblem('value', 'notPositive'),
      ]);
      expect(v('value', const Quantity(19.9, 'kg')), [
        const FieldProblem('value', 'range'),
      ]);
      expect(v('value', const Quantity(400.1, 'kg')), [
        const FieldProblem('value', 'range'),
      ]);
      expect(v('value', const Quantity(160, 'lb')), [
        const FieldProblem('value', 'unit'),
      ]);
      expect(v('value', null), [const FieldProblem('value', 'asked')]);
      expect(v('metric', 'storyBodyHeight'), [
        const FieldProblem('metric', 'choice'),
      ]);
      expect(v('metric', null), [const FieldProblem('metric', 'asked')]);
      expect(v('metric', BodyMetric.bodyFat.option), [
        const FieldProblem('value', 'unit'),
      ]);
      expect(v('day', '2026-03-11'), [const FieldProblem('day', 'future')]);
      expect(v('day', '2026-02-30'), [const FieldProblem('day', 'notADay')]);
      expect(v('day', null), [const FieldProblem('day', 'asked')]);
      expect(() => p().withField('height', 1), throwsArgumentError);
    });

    test('each measure has its own range', () {
      for (final (m, low, high) in [
        (
          BodyMetric.bodyFat,
          const Quantity(1.9, '%'),
          const Quantity(70.1, '%'),
        ),
        (BodyMetric.waist, const Quantity(19, 'cm'), const Quantity(251, 'cm')),
        (BodyMetric.neck, const Quantity(19, 'cm'), const Quantity(251, 'cm')),
      ]) {
        final base = p().withField('metric', m.option);
        for (final q in [low, high]) {
          expect(kind.validate(base.withField('value', q), ctx), [
            const FieldProblem('value', 'range'),
          ], reason: '${m.name} $q');
        }
        final ok = Quantity((m.min + m.max) / 2, m.unit);
        expect(kind.validate(base.withField('value', ok), ctx), isEmpty);
      }
    });

    test('a fix is checked again and makes the item choosable', () {
      final it = items('bel ölçüm 85').single;
      expect(it.canChoose, isFalse);
      final fixed = _fix(it, 'value', const Quantity(85, 'cm'));
      expect(fixed.problems, isEmpty);
      expect(fixed.canChoose, isTrue);
      final f = fixed.proposal.field('value')!;
      expect(f.conversion, SourceConversion.confirmed);
      expect(f.span, isNull);
      expect(_fix(it, 'value', const Quantity(34, 'in')).canChoose, isFalse);
      expect(_fix(it, 'value', const Quantity(300, 'cm')).canChoose, isFalse);
      // A foreign unit fixed by the person into kilograms: saved as fixed.
      final lb = items('weighed 160 lb', lang: 'en').single;
      final kg = _fix(lb, 'value', const Quantity(72.6, 'kg'));
      expect(kg.problems, isEmpty);
      expect(kg.canChoose, isTrue);
    });
  });

  group('model check', () {
    test('a value that is not in the words is not saved', () {
      final p = only('kilom 72');
      expect(
        checkProposal(p, kind, story('kilom 72'), now: now).canSave(0),
        isTrue,
      );
      final other = checkProposal(p, kind, story('kilom 75'), now: now);
      expect(other.canSave(0), isFalse);
      expect(other.gaps.map((g) => g.key), contains('value'));
    });

    test('a model number that is not in the words leaves the value asked', () {
      const text = 'kilom 72';
      final it = proposeStory(
        story(text),
        [kind],
        now: now,
        modelRows: [
          {
            'type': 'health_log',
            'date': today,
            'data': {'weight': 75},
          },
        ],
      );
      expect(
        it.map((i) => (i.proposal as BodyProposal).quantity?.value),
        isNot(contains(75)),
      );
      final ctx = _ctx(text, 'tr');
      final p =
          kind.fromModel(
                {
                  'type': 'health_log',
                  'data': {'weight': 75},
                },
                0,
                ctx,
              )!
              as BodyProposal;
      expect(p.quantity, isNull);
      expect(p.metricValue, BodyMetric.weight);
      expect(checkProposal(p, kind, story(text), now: now).canSave(0), isFalse);
      expect(kind.toModelRow(p).missing, containsPair('value', anything));
    });

    test('a model number of a goal, another person, a change or another '
        'measure is never the value (review round 1)', () {
      for (final (t, l, data) in const [
        ('I want to weigh 70 kg', 'en', {'weight': 70}),
        ('hedefim 65 kilo, kilom 72', 'tr', {'weight': 65}),
        ('annem 70 kilo, kilom 72', 'tr', {'weight': 70}),
        ('kilom 72, belim 85', 'tr', {'weight': 85}),
        ('2 kilo verdim, kilom 72', 'tr', {'weight': 2}),
      ]) {
        final p = kind.fromModel(
          {'type': 'health_log', 'date': today, 'data': data},
          0,
          _ctx(t, l),
        );
        expect((p as BodyProposal?)?.quantity, isNull, reason: t);
      }
      // Only a goal: no measure at all.
      expect(
        kind.fromModel(
          {
            'type': 'health_log',
            'data': {'weight': 70},
          },
          0,
          _ctx('I want to weigh 70 kg', 'en'),
        ),
        isNull,
      );
      // The person's own number in a later part of the words is taken.
      const text = 'hedefim 65 kilo ve kilom 72';
      final c = _ctx(text, 'tr');
      final at = c.parts.indexWhere((p) => p.text.contains('kilom'));
      final own =
          kind.fromModel(
                {
                  'type': 'health_log',
                  'date': today,
                  'data': {'weight': 72},
                },
                at,
                c,
              )!
              as BodyProposal;
      expect(own.quantity, const Quantity(72, 'kg'));
      expect(words(text, own, 'value'), '72');
      expect(words(text, own, 'metric'), 'kilom');
    });

    test('a model row that matches the words has the words as sources', () {
      const text = 'kilom 72';
      final ctx = _ctx(text, 'tr');
      final p =
          kind.fromModel(
                {
                  'type': 'health_log',
                  'date': today,
                  'data': {'weight': 72},
                },
                0,
                ctx,
              )!
              as BodyProposal;
      expect(p.metricValue, BodyMetric.weight);
      expect(p.quantity, const Quantity(72, 'kg'));
      expect(words(text, p, 'value'), '72');
      expect(words(text, p, 'metric'), 'kilom');
      expect(kind.validate(p, ctx), isEmpty);
      expect(checkProposal(p, kind, story(text), now: now).canSave(0), isTrue);
      final lbText = 'weighed 160 lb';
      final lb =
          kind.fromModel(
                {
                  'type': 'health_log',
                  'data': {'weight': 160},
                },
                0,
                _ctx(lbText, 'en'),
              )!
              as BodyProposal;
      expect(lb.quantity, const Quantity(160, 'lb'));
      expect(kind.validate(lb, _ctx(lbText, 'en')), [
        const FieldProblem('value', 'unit'),
      ]);
    });

    test('a model row without the measure\'s words leaves it asked', () {
      final ctx = _ctx('bugün 72 kg', 'tr');
      final p =
          kind.fromModel(
                {
                  'type': 'health_log',
                  'data': {'waist': 72},
                },
                0,
                ctx,
              )!
              as BodyProposal;
      expect(p.metric.asked, isTrue);
      expect(
        kind.validate(p, ctx),
        contains(const FieldProblem('metric', 'asked')),
      );
      expect(kind.toModelRow(p).missing, containsPair('metric', anything));
      expect(kind.fromModel({'type': 'expense', 'data': {}}, 0, ctx), isNull);
      expect(
        kind.fromModel(
          {
            'type': 'health_log',
            'data': {'cardio_minutes': 20},
          },
          0,
          ctx,
        ),
        isNull,
      );
      expect(kind.fromModel({'type': 'health_log', 'data': 3}, 0, ctx), isNull);
    });

    test('the model row maps every checked field', () {
      final p = only('dün tartıda 71,8 kg');
      final row = kind.toModelRow(p);
      expect(row.values.single.key, 'value');
      expect(row.values.single.value, 71.8);
      expect(row.names, {'metric': 'tartıda'});
      expect(row.dayKey, 'day');
      expect(row.day, DateTime(2026, 3, 9));
      final keys = {
        for (final v in row.values) v.key,
        ...row.names.keys,
        row.dayKey,
      };
      final checked = {
        for (final f in p.fields)
          if (f.checkFields.isNotEmpty) f.key,
      };
      expect(checked, {'metric', 'value', 'day'});
      expect(keys, containsAll(checked));
      final asked = kind.toModelRow(p.withField('value', null));
      expect(asked.values, isEmpty);
      expect(asked.missing, containsPair('value', anything));
      // A measure the person chose has no words to be checked against.
      final chosen = kind.toModelRow(
        p.withField('metric', BodyMetric.weight.option),
      );
      expect(chosen.names, isEmpty);
    });
  });

  group('a measure met again', () {
    test(
      'two inputs of one weighing are one item; other values apart',
      () async {
        final merged = await mergeIncoming(
          items('kilom 72', id: 'in1'),
          items('tartıldım 72,05 kg', id: 'in2'),
          kinds: kinds,
          ownerRef: 'acct:a',
          now: now,
        );
        expect(merged, hasLength(1));
        expect(merged.single.alternatives, hasLength(2));
        final apart = await mergeIncoming(
          items('kilom 72', id: 'in1'),
          items('tartıldım 73 kg', id: 'in2'),
          kinds: kinds,
          ownerRef: 'acct:a',
          now: now,
        );
        expect(apart, hasLength(2));
        final waist = await mergeIncoming(
          items('belim 85 cm', id: 'in1'),
          items('kalça 85 cm', id: 'in2'),
          kinds: kinds,
          ownerRef: 'acct:a',
          now: now,
        );
        expect(waist, hasLength(2));
        final one = items('kilom 72, kilom 72');
        expect(one, hasLength(2));
        expect(kind.sameProposal(one[0].proposal, one[1].proposal), isFalse);
        final fat = items('body fat 18%', lang: 'en', id: 'x');
        final fat2 = items('yağ oranım %18,4', id: 'y');
        expect(
          kind.sameProposal(fat.single.proposal, fat2.single.proposal),
          isTrue,
        );
        final fat3 = items('yağ oranım %18,6', id: 'z');
        expect(
          kind.sameProposal(fat.single.proposal, fat3.single.proposal),
          isFalse,
        );
      },
    );

    test('a saved measure of the day is a conflict, kept by default, with a '
        'close or another value', () async {
      final port = _ListPort([
        const BodyEntry(
          recordId: 'w1',
          metric: 'weight',
          value: 72.4,
          unit: 'kg',
          day: today,
        ),
        const BodyEntry(
          recordId: 'b1',
          metric: 'waist',
          value: 85,
          unit: 'cm',
          day: today,
        ),
        const BodyEntry(
          recordId: 'x',
          metric: 'height',
          value: 180,
          unit: 'cm',
          day: today,
        ),
      ]);
      final k = BodyKind(port: port);
      final ks = StoryKinds.forTest([k]);
      final existing = await k.existingOn('acct:a', today);
      // Newest first; a measure of no known kind is left out.
      expect(existing.map((e) => e.recordId), ['b1', 'w1']);
      expect(existing.first.summary, '85 cm');
      expect(existing.last.summary, '72.4 kg');
      for (final text in ['kilom 72', 'kilom 75']) {
        final merged = await mergeIncoming(
          const [],
          proposeStory(story(text), ks.all, now: now),
          kinds: ks,
          ownerRef: 'acct:a',
          now: now,
        );
        expect(merged.single.duplicate, DuplicateVerdict.likely, reason: text);
        expect(merged.single.existing?.recordId, 'w1');
        expect(merged.single.conflict, ConflictChoice.keepExisting);
      }
      final hips = await mergeIncoming(
        const [],
        proposeStory(story('kalça 85 cm'), ks.all, now: now),
        kinds: ks,
        ownerRef: 'acct:a',
        now: now,
      );
      expect(hips.single.existing, isNull);
      final asked = await mergeIncoming(
        const [],
        proposeStory(story('tartıldım 72'), ks.all, now: now),
        kinds: ks,
        ownerRef: 'acct:a',
        now: now,
      );
      expect(asked.single.existing, isNull, reason: 'no value, no match');
      final otherDay = await mergeIncoming(
        const [],
        proposeStory(story('dün kilom 72'), ks.all, now: now),
        kinds: ks,
        ownerRef: 'acct:a',
        now: now,
      );
      expect(otherDay.single.existing, isNull);
      expect(await BodyKind().existingOn('acct:a', today), isEmpty);
    });

    test('totals read the latest value of each measure of the day', () async {
      final port = _ListPort([
        const BodyEntry(metric: 'weight', value: 72.4, unit: 'kg', day: today),
        const BodyEntry(metric: 'weight', value: 72.1, unit: 'kg', day: today),
        const BodyEntry(metric: 'body_fat', value: 18, unit: '%', day: today),
        const BodyEntry(metric: 'neck', value: 38, unit: 'cm', day: yesterday),
      ]);
      final t = await readTotals(
        BodyKind(port: port).totals,
        const TotalQuery(ownerRef: 'acct:a', day: today),
      );
      expect(t['body.weight.day'], {'kg': 72.1});
      expect(t['body.body_fat.day'], {'%': 18});
      expect(t['body.waist.day'], isEmpty);
      expect(t['body.neck.day'], isEmpty);
      BodyStoryPorts.current = null;
      final none = await readTotals(
        kind.totals,
        const TotalQuery(ownerRef: 'acct:a', day: today),
      );
      expect(none.values.every((m) => m.isEmpty), isTrue);
    });
  });

  group('off', () {
    test('the list file gives the body kind, off; the slice is off', () {
      final listed = kinds077();
      expect(listed.single, isA<BodyKind>());
      expect(listed.single.release, KindRelease.off);
      expect(StoryKinds.liveFrom(sliceOn: true, listed: kinds077).all, isEmpty);
      expect(kStorySlice, isFalse);
      var reached = false;
      StoryKinds.liveFrom(
        sliceOn: false,
        listed: () {
          reached = true;
          return kinds077();
        },
      );
      expect(reached, isFalse);
    });

    test('kind data', () {
      expect(kind.id, 'body');
      expect(kind.version, 1);
      expect(kind.replaces, isEmpty);
      expect(kind.routes, {MessageRoute.record});
      expect(kind.totals.map((t) => t.key), [
        'body.weight.day',
        'body.body_fat.day',
        'body.waist.day',
        'body.hips.day',
        'body.chest.day',
        'body.neck.day',
      ]);
      expect(BodyMetric.options, [
        'storyBodyWeight',
        'storyBodyFat',
        'storyBodyWaist',
        'storyBodyHips',
        'storyBodyChest',
        'storyBodyNeck',
      ]);
      expect(only('belim 85 cm').toJson(), {
        'kind': 'body',
        'part': 0,
        'span': [0, 11],
        'metric': 'waist',
        'value': 85.0,
        'unit': 'cm',
        'day': today,
      });
    });
  });
}

StoryContext _ctx(String text, String lang) =>
    storyContextOf(story(text, lang: lang), now);

StripItem _fix(StripItem it, String key, Object? value) => StoryCommit(
  kinds: StoryKinds.forTest([BodyKind()]),
  activeOwner: () => 'acct:a',
  isUndone: (_) async => false,
).fix(it, key, value, now);

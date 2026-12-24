// L2-078 — the pulse and blood pressure kind: every number has its words,
// the two numbers of a pressure are one reading in the order said, a pair the
// wrong way round or out of range is asked and never swapped or converted, a
// pressure with one number leaves the unknown one asked, a goal, a limit, a
// question, a change, a dose, a negation, someone else's or a past reading is
// no record, and a model number that is not in the words is not saved. All
// numbers are invented.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/health_story_port.dart';
import 'package:lifeos/application/story/kinds/kinds_078.dart';
import 'package:lifeos/application/story/kinds/vitals_kind.dart';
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

/// Saved readings of a day, for [VitalsKind.existingOn] and the totals.
class _ListPort implements VitalsStoryPort {
  _ListPort(this.entries);
  final List<VitalsEntry> entries;
  @override
  Future<List<VitalsEntry>> vitalsEntries(String ownerRef, String day) async =>
      [
        for (final e in entries)
          if (e.day == day) e,
      ];
  @override
  Future<WriteResult> writeVitalsEntry(KindWriteContext c, VitalsEntry e) =>
      throw UnimplementedError();
}

StoryContext _ctx(String text, String lang) =>
    storyContextOf(story(text, lang: lang), now);

void main() {
  final kind = VitalsKind();
  final kinds = StoryKinds.forTest([kind]);

  List<StripItem> items(String text, {String lang = 'tr', String id = 'in1'}) =>
      proposeStory(
        story(text, lang: lang, id: id),
        kinds.all,
        now: now,
      );

  VitalsProposal only(String text, {String lang = 'tr'}) {
    final it = items(text, lang: lang);
    expect(it, hasLength(1), reason: text);
    return it.single.proposal as VitalsProposal;
  }

  String? words(String text, Proposal p, String key) =>
      p.field(key)!.span?.of(text);

  group('proposals and their words', () {
    // (text, language, metric, numbers, words of the numbers, day)
    const said =
        <(String, String, VitalsMetric, List<double>, List<String>, String)>[
          ('nabzım 72', 'tr', VitalsMetric.pulse, [72], ['72'], today),
          ('nabız 64 bpm', 'tr', VitalsMetric.pulse, [64], ['64 bpm'], today),
          (
            'dün nabzım 80 atım/dk',
            'tr',
            VitalsMetric.pulse,
            [80],
            ['80 atım/dk'],
            yesterday,
          ),
          (
            'dinlenik nabzım 58',
            'tr',
            VitalsMetric.restingPulse,
            [58],
            ['58'],
            today,
          ),
          (
            'tansiyonum 120/80',
            'tr',
            VitalsMetric.pressure,
            [120, 80],
            ['120', '80'],
            today,
          ),
          (
            'tansiyon 135 85',
            'tr',
            VitalsMetric.pressure,
            [135, 85],
            ['135', '85'],
            today,
          ),
          (
            "tansiyonum 130'a 85 çıktı",
            'tr',
            VitalsMetric.pressure,
            [130, 85],
            ['130', '85'],
            today,
          ),
          (
            'büyük tansiyonum 128 küçük 82',
            'tr',
            VitalsMetric.pressure,
            [128, 82],
            ['128', '82'],
            today,
          ),
          (
            'kan basıncım 118/76 mmHg',
            'tr',
            VitalsMetric.pressure,
            [118, 76],
            ['118', '76 mmHg'],
            today,
          ),
          (
            'dün akşam tansiyonum 125-82',
            'tr',
            VitalsMetric.pressure,
            [125, 82],
            ['125', '82'],
            yesterday,
          ),
          ('pulse 70', 'en', VitalsMetric.pulse, [70], ['70'], today),
          (
            'heart rate 88 bpm',
            'en',
            VitalsMetric.pulse,
            [88],
            ['88 bpm'],
            today,
          ),
          (
            'resting heart rate 55',
            'en',
            VitalsMetric.restingPulse,
            [55],
            ['55'],
            today,
          ),
          (
            'blood pressure 122/79',
            'en',
            VitalsMetric.pressure,
            [122, 79],
            ['122', '79'],
            today,
          ),
          (
            'bp 140 over 90',
            'en',
            VitalsMetric.pressure,
            [140, 90],
            ['140', '90'],
            today,
          ),
          (
            'my bp was 117/75 mmHg yesterday',
            'en',
            VitalsMetric.pressure,
            [117, 75],
            ['117', '75 mmHg'],
            yesterday,
          ),
          (
            'systolic 131 diastolic 84',
            'en',
            VitalsMetric.pressure,
            [131, 84],
            ['131', '84'],
            today,
          ),
          (
            'BP 126/81',
            'en',
            VitalsMetric.pressure,
            [126, 81],
            ['126', '81'],
            today,
          ),
          (
            'resting pulse 61 bpm',
            'en',
            VitalsMetric.restingPulse,
            [61],
            ['61 bpm'],
            today,
          ),
          ('kalp hızım 90', 'tr', VitalsMetric.pulse, [90], ['90'], today),
          (
            'bp 118 / 76',
            'en',
            VitalsMetric.pressure,
            [118, 76],
            ['118', '76'],
            today,
          ),
        ];
    for (final (i, s) in said.indexed) {
      test('sentence ${i + 1} (${s.$2}) gives one reading with its words', () {
        final (text, lang, metric, numbers, numberWords, day) = s;
        final p = only(text, lang: lang);
        expect(p.metricValue, metric);
        if (metric.isPressure) {
          expect(p.pressure, isTrue);
          expect(p.upperValue, Quantity(numbers[0], 'mmHg'));
          expect(p.lowerValue, Quantity(numbers[1], 'mmHg'));
          expect(words(text, p, 'upper'), numberWords[0]);
          expect(words(text, p, 'lower'), numberWords[1]);
        } else {
          expect(p.pressure, isFalse);
          expect(p.quantity, Quantity(numbers.single, 'bpm'));
          expect(words(text, p, 'value'), numberWords.single);
        }
        expect(p.dayValue, day);
        expect(kind.validate(p, _ctx(text, lang)), isEmpty, reason: text);
      });
    }

    test('a pressure and a pulse of one sentence are two items', () {
      const text = 'tansiyonum 124/78 nabzım 66';
      final it = items(text);
      expect(it, hasLength(2));
      final a = it[0].proposal as VitalsProposal;
      final b = it[1].proposal as VitalsProposal;
      expect((a.upperValue?.value, a.lowerValue?.value), (124, 78));
      expect(b.quantity, const Quantity(66, 'bpm'));
    });

    test('labels in the other order still give each number its own half', () {
      final p = only('küçük tansiyonum 84, büyük 129'.replaceAll(',', ''));
      expect((p.upperValue?.value, p.lowerValue?.value), (129, 84));
    });

    test('other app languages give nothing (no reading there yet)', () {
      expect(items('Ma tension 120/80', lang: 'fr'), isEmpty);
      expect(items('Mein Puls 72', lang: 'de'), isEmpty);
    });
  });

  group('not a record', () {
    test('a goal, a limit, a question, a change, a dose, a negation, someone '
        "else's or a past reading gives nothing", () {
      final read = <String>[];
      for (final (t, l) in const [
        ('tansiyon hedefim 120/80', 'tr'),
        ("tansiyonum 130'un altında olmalı", 'tr'),
        ('tansiyonum 140/90 normal mi?', 'tr'),
        ('nabzım kaç olmalı, 72 mi', 'tr'),
        ('nabzım 10 düştü', 'tr'),
        ('tansiyonum 150/95 e yükseldi', 'tr'),
        ('tansiyon ilacı 5 mg', 'tr'),
        ('tansiyon hapı 2 tablet', 'tr'),
        ('bugün tansiyonumu ölçmedim 120/80', 'tr'),
        ('annemin tansiyonu 150/90', 'tr'),
        ("Ayşe'nin nabzı 90", 'tr'),
        ("eskiden tansiyonum 150/95'ti", 'tr'),
        ('geçen yıl nabzım 85', 'tr'),
        ('my target bp is 120/80', 'en'),
        ('keep your blood pressure below 130/80', 'en'),
        ('is a pulse of 110 high?', 'en'),
        ('my heart rate went up by 20', 'en'),
        ('took 10 mg for blood pressure 140/90', 'en'),
        ("I didn't check my pulse 72", 'en'),
        ("my dad's blood pressure 160/95", 'en'),
        ('my pulse used to be 90', 'en'),
        ('blood pressure between 120 and 130', 'en'),
        // review round 1
        ('senin nabzın 92', 'tr'),
        ('nabzın 88', 'tr'),
        ('nabzımız 80', 'tr'),
        ('komşumun tansiyonu 150/95', 'tr'),
        ('mehmetin nabzı 96', 'tr'),
        ('nabzım için 25 aldım', 'tr'),
        ('took 50 for my heart rate', 'en'),
        ("nabız saati aldım 200'e", 'tr'),
        ('her pulse 80', 'en'),
        // review round 2
        ('Komşumu ölçtüm, tansiyonu 150/95.', 'tr'),
        ('Ahmet ölçtü, nabzı 110', 'tr'),
        ('nabzı 104', 'tr'),
        ('Checked my neighbor: bp 150/95', 'en'),
        ('measured my client, pulse 97', 'en'),
        ("Tansiyonum 120/80'e inmeli.", 'tr'),
        ("Nabzım 60'a düşmeli", 'tr'),
        ("Tansiyonum 120/80'e inecek", 'tr'),
        ('My bp needs to be 120/80.', 'en'),
        ('my pulse has to be 60', 'en'),
        ('my heart rate is supposed to be 70', 'en'),
        ('My pulse is high so I started metoprolol 50', 'en'),
        ('Nabzım için Beloc 50 kullanıyorum', 'tr'),
        ('My new pulse oximeter cost 45', 'en'),
        ('Heart rate monitor strap was 30', 'en'),
        ('paid 60 for a blood pressure cuff', 'en'),
      ]) {
        if (items(t, lang: l).isNotEmpty) read.add(t);
      }
      expect(read, isEmpty);
    });

    test('another person of an earlier part reaches a later one; own words '
        'after it still count (review round 1)', () {
      expect(
        items('Annemi doktora götürdüm. Çok bekledik. Tansiyonu 150/95 çıktı.'),
        isEmpty,
      );
      expect(only('her sabah nabzım 60').quantity, const Quantity(60, 'bpm'));
      // A resting pulse only when the words say rest.
      expect(only('uyanınca nabzım 58').metricValue, VitalsMetric.pulse);
      final p = only('dun aksam tansiyonum 125/82');
      expect((p.upperValue?.value, p.lowerValue?.value), (125, 82));
      final dot = only('Tansiyonum 120/80.');
      expect((dot.upperValue?.value, dot.lowerValue?.value), (120, 80));
    });

    test('a goal or another person reaches the next segment of the part', () {
      expect(items('annem ölçtü, tansiyonu 150/90'), isEmpty);
      expect(items('hedefim düşük nabız, 60'), isEmpty);
    });

    test('a measure word without a number is no record', () {
      expect(items('tansiyonum yüksek'), isEmpty);
      expect(items('nabzım hızlı', lang: 'tr'), isEmpty);
      expect(items('checked my blood pressure', lang: 'en'), isEmpty);
    });

    test('a time or a date is not a number of the reading', () {
      final p = only("saat 8'de tansiyonum 130/85");
      expect((p.upperValue?.value, p.lowerValue?.value), (130, 85));
      final q = only('10 mart nabzım 70');
      expect(q.quantity, const Quantity(70, 'bpm'));
    });
  });

  group('the two numbers of a pressure', () {
    test('a pair said the wrong way round is asked, never swapped', () {
      for (final t in ['tansiyonum 80/120', 'tansiyon 85 130']) {
        final it = items(t);
        final p = it.single.proposal as VitalsProposal;
        expect(
          (p.upperValue?.value, p.lowerValue?.value),
          (t.contains('80/') ? 80 : 85, t.contains('80/') ? 120 : 130),
        );
        expect(
          it.single.problems,
          contains(const FieldProblem('lower', 'order')),
        );
        expect(it.single.canChoose, isFalse);
      }
    });

    test(
      'out of the possible range: kept as said, never converted ("12/8")',
      () {
        final it = items("tansiyonum 12'ye 8");
        final p = it.single.proposal as VitalsProposal;
        expect(p.upperValue, const Quantity(12, 'mmHg'));
        expect(p.lowerValue, const Quantity(8, 'mmHg'));
        expect(
          it.single.problems,
          containsAll(const [
            FieldProblem('upper', 'range'),
            FieldProblem('lower', 'range'),
          ]),
        );
        expect(it.single.canChoose, isFalse);
        final pulse = items('nabzım 300');
        expect(
          pulse.single.problems,
          contains(const FieldProblem('value', 'range')),
        );
        expect(pulse.single.canChoose, isFalse);
      },
    );

    test(
      'one number of a pressure: the unknown half is asked, never filled',
      () {
        final it = items('tansiyonum 140');
        final p = it.single.proposal as VitalsProposal;
        expect(p.upperValue, isNull);
        expect(p.lowerValue, isNull);
        expect(
          it.single.problems,
          containsAll(const [
            FieldProblem('upper', 'asked'),
            FieldProblem('lower', 'asked'),
          ]),
        );
        final low = only('küçük tansiyonum 90');
        expect(low.upperValue, isNull);
        expect(low.lowerValue, const Quantity(90, 'mmHg'));
      },
    );

    test('two pairs or a pair and a loose number of one pressure: none is '
        'picked', () {
      for (final t in [
        'tansiyonum 130/85 sonra 125/80',
        'tansiyonum 130/85 140',
      ]) {
        final p = only(t);
        expect((p.upperValue, p.lowerValue), (null, null), reason: t);
      }
      final pulse = only('nabzım 72 80');
      expect(pulse.quantity, isNull);
    });

    test('a said other unit is kept and is a problem (cmHg)', () {
      final it = items('tansiyonum 12/8 cmHg');
      final p = it.single.proposal as VitalsProposal;
      expect(p.upperValue, const Quantity(12, 'cmHg'));
      expect(it.single.problems, contains(const FieldProblem('upper', 'unit')));
    });

    test(
      'a fix of one half is checked again; both must be right to choose',
      () {
        final ctx = _ctx('tansiyonum 80/120', 'tr');
        final p = only('tansiyonum 80/120');
        final up = p.withField('upper', const Quantity(120, 'mmHg'));
        expect(
          kind.validate(up, ctx),
          contains(const FieldProblem('lower', 'order')),
        );
        final both = up.withField('lower', const Quantity(80, 'mmHg'));
        expect(kind.validate(both, ctx), isEmpty);
        expect(
          () => p.withField('value', const Quantity(1, 'bpm')),
          throwsArgumentError,
        );
        expect(
          () => only('nabzım 70').withField('upper', const Quantity(1, 'mmHg')),
          throwsArgumentError,
        );
      },
    );

    test('a pulse may be chosen as resting or not; never as a pressure', () {
      final p = only('nabzım 60');
      final rest =
          p.withField('metric', VitalsMetric.restingPulse.option)
              as VitalsProposal;
      expect(rest.metricValue, VitalsMetric.restingPulse);
      expect(rest.metricWords, isNull);
      final wrong = p.withField('metric', VitalsMetric.pressure.option);
      expect(
        kind.validate(wrong, _ctx('nabzım 60', 'tr')),
        contains(const FieldProblem('metric', 'choice')),
      );
    });

    test('every invalid value is a problem; a future day too', () {
      final ctx = _ctx('nabzım 70', 'tr');
      final p = only('nabzım 70');
      for (final (key, v, code) in [
        ('value', null, 'asked'),
        ('value', const Quantity(70, 'mmHg'), 'unit'),
        ('value', const Quantity(-3, 'bpm'), 'notPositive'),
        ('value', const Quantity(double.nan, 'bpm'), 'notPositive'),
        ('value', const Quantity(19, 'bpm'), 'range'),
        ('day', null, 'asked'),
        ('day', 'dün', 'notADay'),
        ('day', '2026-03-11', 'future'),
        ('metric', null, 'asked'),
      ]) {
        expect(
          kind.validate(p.withField(key, v), ctx),
          contains(FieldProblem(key, code)),
          reason: '$key $v',
        );
      }
    });
  });

  group('model check', () {
    test('a value that is not in the words is not saved', () {
      final p = only('tansiyonum 120/80');
      expect(
        checkProposal(p, kind, story('tansiyonum 120/80'), now: now).canSave(0),
        isTrue,
      );
      final other = checkProposal(
        p,
        kind,
        story('tansiyonum 125/80'),
        now: now,
      );
      expect(other.canSave(0), isFalse);
    });

    test('a lower number after a "/" or a "-" is saved as said: the kind '
        'checks it against its own words', () {
      for (final t in [
        'tansiyonum 120/80',
        'tansiyonum 125-82',
        'bp 118 / 76',
      ]) {
        final lang = t.startsWith('bp') ? 'en' : 'tr';
        final p = only(t, lang: lang);
        expect(
          checkProposal(p, kind, story(t, lang: lang), now: now).canSave(0),
          isTrue,
          reason: t,
        );
        expect(kind.validate(p, _ctx(t, lang)), isEmpty, reason: t);
      }
      const text = 'tansiyonum 120/80';
      final p = only(text);
      // A lower number its words do not say is a problem, never saved.
      final wrong = VitalsProposal(
        partIndex: 0,
        span: p.span,
        pressure: true,
        metric: p.metric,
        value: p.value,
        upper: p.upper,
        lower: SourcedField(
          key: 'lower',
          spec: p.lower.spec,
          value: const Quantity(81, 'mmHg'),
          span: p.lower.span,
          checkFields: p.lower.checkFields,
        ),
        day: p.day,
        writtenAt: now,
        storyText: text,
      );
      expect(
        kind.validate(wrong, _ctx(text, 'tr')),
        contains(const FieldProblem('lower', 'source')),
      );
      final up = VitalsProposal(
        partIndex: 0,
        span: p.span,
        pressure: true,
        metric: p.metric,
        value: p.value,
        upper: SourcedField(
          key: 'upper',
          spec: p.upper.spec,
          value: const Quantity(121, 'mmHg'),
          span: const SourceSpan(11, 99),
          checkFields: p.upper.checkFields,
        ),
        lower: p.lower,
        day: p.day,
        writtenAt: now,
        storyText: text,
      );
      expect(
        kind.validate(up, _ctx(text, 'tr')),
        contains(const FieldProblem('upper', 'source')),
      );
    });

    test('a model number that is not in the words leaves it asked; a model '
        'row the words do not name gives nothing', () {
      const text = 'tansiyonum 120/80';
      final ctx = _ctx(text, 'tr');
      final p =
          kind.fromModel(
                {
                  'type': 'health_log',
                  'data': {'systolic': 125, 'diastolic': 80},
                },
                0,
                ctx,
              )!
              as VitalsProposal;
      expect((p.upperValue, p.lowerValue), (null, null));
      expect(kind.toModelRow(p).missing.keys, containsAll(['upper', 'lower']));
      final exact =
          kind.fromModel(
                {
                  'type': 'health_log',
                  'date': yesterday,
                  'data': {'systolic_bp': 120, 'diastolic_bp': 80},
                },
                0,
                ctx,
              )!
              as VitalsProposal;
      expect((exact.upperValue?.value, exact.lowerValue?.value), (120, 80));
      expect(exact.dayValue, yesterday);
      expect(words(text, exact, 'upper'), '120');
      // Only the upper number from the model: never a pair.
      final half =
          kind.fromModel(
                {
                  'type': 'health_log',
                  'data': {'systolic': 120},
                },
                0,
                ctx,
              )!
              as VitalsProposal;
      expect((half.upperValue, half.lowerValue), (null, null));
      for (final (t, data) in const [
        ('kilom 72', {'heart_rate': 72}),
        ('annemin tansiyonu 150/90', {'systolic': 150, 'diastolic': 90}),
        ('nabzım 72', {'systolic': 120, 'diastolic': 80}),
      ]) {
        expect(
          kind.fromModel(
            {'type': 'health_log', 'data': data},
            0,
            _ctx(t, 'tr'),
          ),
          isNull,
          reason: t,
        );
      }
      expect(kind.fromModel({'type': 'expense', 'data': {}}, 0, ctx), isNull);
      expect(kind.fromModel({'type': 'health_log', 'data': 1}, 0, ctx), isNull);
      expect(
        kind.fromModel(
          {
            'type': 'health_log',
            'data': {'weight': 72},
          },
          0,
          ctx,
        ),
        isNull,
      );
      final pulse =
          kind.fromModel(
                {
                  'type': 'health_log',
                  'data': {'resting_hr': 58},
                },
                0,
                _ctx('nabzım 58', 'tr'),
              )!
              as VitalsProposal;
      // The words name a pulse, not a resting one.
      expect(pulse.metricValue, VitalsMetric.pulse);
      expect(pulse.quantity, const Quantity(58, 'bpm'));
    });

    test('the model row maps every checked field', () {
      final p = only('tansiyonum 120 80');
      final row = kind.toModelRow(p);
      expect(row.values.map((v) => (v.key, v.value)), [
        ('upper', 120.0),
        ('lower', 80.0),
      ]);
      expect(row.names, {'metric': 'tansiyonum'});
      expect(row.missing, isEmpty);
      // After a '/', the lower number is checked by the kind, not the row.
      expect(
        kind.toModelRow(only('tansiyonum 120/80')).values.map((v) => v.key),
        ['upper'],
      );
      final q = kind.toModelRow(only('nabzım 72'));
      expect(q.values.map((v) => (v.key, v.value)), [('value', 72.0)]);
      expect(q.missing, isEmpty);
    });
  });

  group('a reading met again', () {
    test(
      'two inputs of one reading are one item; other numbers apart',
      () async {
        final merged = await mergeIncoming(
          items('tansiyonum 120/80', id: 'in1'),
          items('kan basıncım 120/80 mmHg', id: 'in2'),
          kinds: kinds,
          ownerRef: 'acct:a',
          now: now,
        );
        expect(merged, hasLength(1));
        expect(merged.single.alternatives, hasLength(2));
        final apart = await mergeIncoming(
          items('tansiyonum 120/80', id: 'in1'),
          items('tansiyonum 120/82', id: 'in2'),
          kinds: kinds,
          ownerRef: 'acct:a',
          now: now,
        );
        expect(apart, hasLength(2));
        final pulses = await mergeIncoming(
          items('nabzım 72', id: 'in1'),
          items('dinlenik nabzım 72', id: 'in2'),
          kinds: kinds,
          ownerRef: 'acct:a',
          now: now,
        );
        expect(pulses, hasLength(2));
        final one = items('nabzım 72, nabzım 72');
        expect(one, hasLength(2));
        expect(kind.sameProposal(one[0].proposal, one[1].proposal), isFalse);
      },
    );

    test('a saved reading of the day (typed or brought in, also a lone half) '
        'is a conflict kept by default', () async {
      final port = _ListPort([
        const VitalsEntry(
          recordId: 'p1',
          metric: 'pressure',
          values: [121, 79],
          day: today,
        ),
        const VitalsEntry(
          recordId: 'h1',
          metric: 'pulse',
          values: [70],
          day: today,
        ),
        const VitalsEntry(
          recordId: 'x',
          metric: 'spo2',
          values: [97],
          day: today,
        ),
      ]);
      final k = VitalsKind(port: port);
      final ks = StoryKinds.forTest([k]);
      final existing = await k.existingOn('acct:a', today);
      expect(existing.map((e) => e.recordId), ['h1', 'p1']);
      expect(existing.first.summary, '70 bpm');
      expect(existing.last.summary, '121/79 mmHg');
      for (final text in ['tansiyonum 121/79', 'tansiyonum 135/88']) {
        final merged = await mergeIncoming(
          const [],
          proposeStory(story(text), ks.all, now: now),
          kinds: ks,
          ownerRef: 'acct:a',
          now: now,
        );
        expect(merged.single.duplicate, DuplicateVerdict.likely, reason: text);
        expect(merged.single.existing?.recordId, 'p1');
        expect(merged.single.conflict, ConflictChoice.keepExisting);
      }
      final asked = await mergeIncoming(
        const [],
        proposeStory(story('tansiyonum 140'), ks.all, now: now),
        kinds: ks,
        ownerRef: 'acct:a',
        now: now,
      );
      expect(asked.single.existing, isNull, reason: 'no pair, no match');
      final rest = await mergeIncoming(
        const [],
        proposeStory(story('dinlenik nabzım 70'), ks.all, now: now),
        kinds: ks,
        ownerRef: 'acct:a',
        now: now,
      );
      expect(rest.single.existing, isNull);
      final lone = VitalsKind(
        port: _ListPort([
          const VitalsEntry(
            recordId: 'hk',
            metric: 'pressure',
            values: [null, 80],
            day: today,
          ),
        ]),
      );
      expect(
        (await lone.existingOn('acct:a', today)).single.summary,
        '–/80 mmHg',
      );
      expect(await VitalsKind().existingOn('acct:a', today), isEmpty);
    });

    test('totals read the latest reading of each measure of the day; a '
        'pressure only with both numbers', () async {
      final port = _ListPort([
        const VitalsEntry(metric: 'pulse', values: [70], day: today),
        const VitalsEntry(metric: 'pulse', values: [74], day: today),
        const VitalsEntry(metric: 'pressure', values: [120, 80], day: today),
        const VitalsEntry(metric: 'pressure', values: [null, 85], day: today),
        const VitalsEntry(
          metric: 'resting_pulse',
          values: [58],
          day: yesterday,
        ),
      ]);
      final t = await readTotals(
        VitalsKind(port: port).totals,
        const TotalQuery(ownerRef: 'acct:a', day: today),
      );
      expect(t['vitals.pulse.day'], {'bpm': 74});
      expect(t['vitals.pressure.day'], {'upper': 120, 'lower': 80});
      expect(t['vitals.resting_pulse.day'], isEmpty);
      VitalsStoryPorts.current = null;
      final none = await readTotals(
        kind.totals,
        const TotalQuery(ownerRef: 'acct:a', day: today),
      );
      expect(none.values.every((m) => m.isEmpty), isTrue);
    });
  });

  group('off', () {
    test('the list file gives the vitals kind, off; the slice is off', () {
      final listed = kinds078();
      expect(listed.single, isA<VitalsKind>());
      expect(listed.single.release, KindRelease.off);
      expect(StoryKinds.liveFrom(sliceOn: true, listed: kinds078).all, isEmpty);
      expect(kStorySlice, isFalse);
    });

    test('kind data', () {
      expect(kind.id, 'vitals');
      expect(kind.version, 1);
      expect(kind.replaces, isEmpty);
      expect(kind.routes, {MessageRoute.record});
      expect(kind.totals.map((t) => t.key), [
        'vitals.pulse.day',
        'vitals.resting_pulse.day',
        'vitals.pressure.day',
      ]);
      expect(VitalsMetric.pulseOptions, [
        'storyVitalsPulse',
        'storyVitalsRestingPulse',
      ]);
      expect(only('tansiyonum 120/80').toJson(), {
        'kind': 'vitals',
        'part': 0,
        'span': [0, 17],
        'metric': 'pressure',
        'upper': 120.0,
        'lower': 80.0,
        'unit': 'mmHg',
        'day': today,
      });
      expect(only('nabzım 72').toJson()['value'], 72.0);
      expect(kHealthNoGate, 'no_gate');
    });
  });

  group('the chat says nothing about health', () {
    test('no proposal carries a word about the number (high, low, normal)', () {
      for (final t in [
        'tansiyonum 165/105',
        'nabzım 140',
        'tansiyonum 90/55',
      ]) {
        final p = only(t);
        final shown = [
          for (final f in p.fields) '${f.value}',
          for (final it in items(t)) ...it.problems.map((x) => x.code),
        ].join(' ').toLowerCase();
        for (final w in [
          'high',
          'low',
          'normal',
          'yüksek',
          'düşük',
          'risk',
          'hipertansiyon',
          'hypertension',
          'doctor',
          'doktor',
        ]) {
          expect(RegExp('\\b$w\\b').hasMatch(shown), isFalse, reason: '$t $w');
        }
        expect(
          items(t).single.problems.map((x) => x.code),
          isNot(contains('range')),
        );
      }
    });
  });
}

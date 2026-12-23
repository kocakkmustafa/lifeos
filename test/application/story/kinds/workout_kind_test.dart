// L2-075 — the workout kind: every value has its words or a named
// conversion, cardio and stretch are separate, no time said is asked, it
// replaces the generic measure workout only on the same words, a model value
// that is not in the words is not saved, and two sources of one workout
// become one item.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/health_story_port.dart';
import 'package:lifeos/application/story/kinds/kinds_075.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/kinds/workout_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/application/story/story_merge.dart';
import 'package:lifeos/domain/sources/source_duplicates.dart'
    show DuplicateVerdict;
import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_switch.dart';
import 'package:lifeos/domain/story/story_types.dart';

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

/// Saved entries of one day, for [WorkoutKind.existingOn].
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
  final kind = WorkoutKind();
  final kinds = StoryKinds.forTest([MeasureKind(), kind]);

  List<StripItem> items(String text, {String lang = 'tr', String id = 'in1'}) =>
      proposeStory(
        story(text, lang: lang, id: id),
        kinds.all,
        now: now,
      );

  WorkoutProposal only(String text, {String lang = 'tr'}) {
    final it = items(text, lang: lang);
    expect(it, hasLength(1), reason: text);
    return it.single.proposal as WorkoutProposal;
  }

  String? words(String text, Proposal p, String key) =>
      p.field(key)!.span?.of(text);

  // (text, language, category, minutes, words of the minutes, conversion,
  //  words of the activity, day)
  final said =
      <
        (
          String,
          String,
          WorkoutCategory,
          double,
          String,
          SourceConversion,
          String,
          String,
        )
      >[
        (
          '30 dk koştum',
          'tr',
          WorkoutCategory.cardio,
          30,
          '30 dk',
          SourceConversion.asWritten,
          'koştum',
          today,
        ),
        (
          'dün 45 dakika yürüdüm',
          'tr',
          WorkoutCategory.cardio,
          45,
          '45 dakika',
          SourceConversion.asWritten,
          'yürüdüm',
          yesterday,
        ),
        (
          '20 dk esneme yaptım',
          'tr',
          WorkoutCategory.stretch,
          20,
          '20 dk',
          SourceConversion.asWritten,
          'esneme',
          today,
        ),
        (
          '1 saat bisiklet sürdüm',
          'tr',
          WorkoutCategory.cardio,
          60,
          '1 saat',
          SourceConversion.hoursToMinutes,
          'bisiklet',
          today,
        ),
        (
          'yarım saat yoga yaptım',
          'tr',
          WorkoutCategory.stretch,
          30,
          'yarım saat',
          SourceConversion.wordsToNumber,
          'yoga',
          today,
        ),
        (
          '45 dk ağırlık çalıştım',
          'tr',
          WorkoutCategory.strength,
          45,
          '45 dk',
          SourceConversion.asWritten,
          'ağırlık çalıştım',
          today,
        ),
        (
          '40 dakika yüzdüm',
          'tr',
          WorkoutCategory.cardio,
          40,
          '40 dakika',
          SourceConversion.asWritten,
          'yüzdüm',
          today,
        ),
        (
          '20 dk pilates',
          'tr',
          WorkoutCategory.stretch,
          20,
          '20 dk',
          SourceConversion.asWritten,
          'pilates',
          today,
        ),
        (
          'dün 50 dk spor yaptım',
          'tr',
          WorkoutCategory.other,
          50,
          '50 dk',
          SourceConversion.asWritten,
          'spor',
          yesterday,
        ),
        (
          '1,5 saat tenis oynadım',
          'tr',
          WorkoutCategory.other,
          90,
          '1,5 saat',
          SourceConversion.hoursToMinutes,
          'tenis',
          today,
        ),
        (
          'ran for 30 minutes',
          'en',
          WorkoutCategory.cardio,
          30,
          '30 minutes',
          SourceConversion.asWritten,
          'ran',
          today,
        ),
        (
          'walked 45 min yesterday',
          'en',
          WorkoutCategory.cardio,
          45,
          '45 min',
          SourceConversion.asWritten,
          'walked',
          yesterday,
        ),
        (
          'stretched for 10 minutes',
          'en',
          WorkoutCategory.stretch,
          10,
          '10 minutes',
          SourceConversion.asWritten,
          'stretched',
          today,
        ),
        (
          'did 20 minutes of yoga',
          'en',
          WorkoutCategory.stretch,
          20,
          '20 minutes',
          SourceConversion.asWritten,
          'yoga',
          today,
        ),
        (
          'cycled for an hour',
          'en',
          WorkoutCategory.cardio,
          60,
          'an hour',
          SourceConversion.wordsToNumber,
          'cycled',
          today,
        ),
        (
          'lifted weights for 50 minutes',
          'en',
          WorkoutCategory.strength,
          50,
          '50 minutes',
          SourceConversion.asWritten,
          'lifted weights',
          today,
        ),
        (
          'swam 40 minutes',
          'en',
          WorkoutCategory.cardio,
          40,
          '40 minutes',
          SourceConversion.asWritten,
          'swam',
          today,
        ),
        (
          'played tennis for 90 minutes',
          'en',
          WorkoutCategory.other,
          90,
          '90 minutes',
          SourceConversion.asWritten,
          'tennis',
          today,
        ),
        (
          'half an hour of pilates',
          'en',
          WorkoutCategory.stretch,
          30,
          'half an hour',
          SourceConversion.wordsToNumber,
          'pilates',
          today,
        ),
        (
          'gym 1 hour 15 minutes',
          'en',
          WorkoutCategory.other,
          75,
          '1 hour 15 minutes',
          SourceConversion.hoursToMinutes,
          'gym',
          today,
        ),
      ];

  group('proposals and their words', () {
    for (final (i, s) in said.indexed) {
      test('sentence ${i + 1} (${s.$2}) gives one workout with its words', () {
        final (text, lang, cat, min, minWords, conv, actWords, day) = s;
        final p = only(text, lang: lang);
        expect(p.categoryValue, cat);
        expect(p.quantity, Quantity(min, 'min'));
        expect(words(text, p, 'minutes'), minWords);
        expect(p.minutes.conversion, conv);
        expect(words(text, p, 'activity'), actWords);
        expect(words(text, p, 'category'), actWords);
        expect(p.dayValue, day);
        for (final f in p.fields) {
          expect(f.hasSource, isTrue, reason: '${f.key} of "$text"');
        }
        expect(kind.validate(p, _ctx(text, lang)), isEmpty);
        expect(items(text, lang: lang).single.canChoose, isTrue);
      });
    }

    test('a said day has its words as source', () {
      const text = 'dün 45 dakika yürüdüm';
      expect(words(text, only(text), 'day'), 'dün');
    });

    test('cardio and stretch of one story are two items, two kinds', () {
      for (final (text, lang) in const [
        ('30 dk koştum ve 10 dk esneme yaptım', 'tr'),
        ('ran for 30 minutes and stretched for 10 minutes', 'en'),
      ]) {
        final it = items(text, lang: lang);
        expect(it, hasLength(2), reason: text);
        final a = it[0].proposal as WorkoutProposal;
        final b = it[1].proposal as WorkoutProposal;
        expect(a.categoryValue, WorkoutCategory.cardio);
        expect(a.quantity!.value, 30);
        expect(b.categoryValue, WorkoutCategory.stretch);
        expect(b.quantity!.value, 10);
        expect(it.every((i) => i.canChoose), isTrue);
      }
    });

    test('two other languages give nothing (no reading there yet)', () {
      expect(items('Ich bin 30 Minuten gelaufen', lang: 'de'), isEmpty);
      expect(items("J'ai couru 30 minutes", lang: 'fr'), isEmpty);
    });
  });

  group('not a record', () {
    test('a negation, a plan and a question give nothing', () {
      for (final (t, l) in const [
        ('bugün koşmadım', 'tr'),
        ('yarın 30 dk koşacağım', 'tr'),
        ('did I run 30 min yesterday?', 'en'),
        ("I didn't run today", 'en'),
      ]) {
        expect(items(t, lang: l), isEmpty, reason: t);
      }
    });

    test('no time said: minutes asked, never guessed; cannot be chosen', () {
      for (final (t, l) in const [
        ('bugün spor yaptım', 'tr'),
        ('5 km koştum', 'tr'),
        ('ran 30 today', 'en'),
        ('went for a run', 'en'),
      ]) {
        final it = items(t, lang: l);
        expect(it, hasLength(1), reason: t);
        final p = it.single.proposal as WorkoutProposal;
        expect(p.minutes.asked, isTrue, reason: t);
        expect(it.single.canChoose, isFalse);
        expect(
          it.single.problems,
          contains(const FieldProblem('minutes', 'asked')),
        );
      }
    });

    test('steps stay a steps measure; money stays money', () {
      final steps = items('10000 adım yürüdüm');
      expect(steps.map((i) => i.proposal.kindId), isNot(contains('workout')));
      expect(
        items('spor salonuna 500 TL ödedim').map((i) => i.proposal.kindId),
        isNot(contains('workout')),
      );
    });
  });

  group('validator', () {
    WorkoutProposal p() => only('30 dk koştum');
    final ctx = _ctx('30 dk koştum', 'tr');

    test('every invalid value is a problem, never corrected', () {
      expect(
        kind.validate(p().withField('minutes', const Quantity(0, 'min')), ctx),
        [const FieldProblem('minutes', 'notPositive')],
      );
      expect(
        kind.validate(p().withField('minutes', const Quantity(-5, 'min')), ctx),
        [const FieldProblem('minutes', 'notPositive')],
      );
      expect(
        kind.validate(
          p().withField('minutes', const Quantity(1441, 'min')),
          ctx,
        ),
        [const FieldProblem('minutes', 'range')],
      );
      expect(
        kind.validate(p().withField('minutes', const Quantity(30, 'h')), ctx),
        [const FieldProblem('minutes', 'unit')],
      );
      expect(
        kind.validate(
          p().withField('minutes', const Quantity(double.nan, 'min')),
          ctx,
        ),
        [const FieldProblem('minutes', 'notPositive')],
      );
      expect(kind.validate(p().withField('minutes', null), ctx), [
        const FieldProblem('minutes', 'asked'),
      ]);
      expect(kind.validate(p().withField('category', 'running'), ctx), [
        const FieldProblem('category', 'choice'),
      ]);
      expect(kind.validate(p().withField('category', null), ctx), [
        const FieldProblem('category', 'asked'),
      ]);
      expect(kind.validate(p().withField('activity', 'x' * 81), ctx), [
        const FieldProblem('activity', 'tooLong'),
      ]);
      expect(kind.validate(p().withField('day', '2026-03-11'), ctx), [
        const FieldProblem('day', 'future'),
      ]);
      expect(kind.validate(p().withField('day', '2026-02-30'), ctx), [
        const FieldProblem('day', 'notADay'),
      ]);
      expect(kind.validate(p().withField('day', null), ctx), [
        const FieldProblem('day', 'asked'),
      ]);
      expect(() => p().withField('pace', 1), throwsArgumentError);
    });

    test('a fix is checked again and makes the item choosable', () {
      final it = items('bugün spor yaptım').single;
      expect(it.canChoose, isFalse);
      final commitless = _fix(it, 'minutes', const Quantity(40, 'min'));
      expect(commitless.problems, isEmpty);
      expect(commitless.canChoose, isTrue);
      final f = commitless.proposal.field('minutes')!;
      expect(f.conversion, SourceConversion.confirmed);
      expect(f.span, isNull);
      final bad = _fix(it, 'minutes', const Quantity(2000, 'min'));
      expect(bad.canChoose, isFalse);
    });
  });

  group('model check', () {
    test('a model number that is not in the words is not saved', () {
      const text = '30 dk koştum';
      final it = proposeStory(
        story(text),
        [kind],
        now: now,
        modelRows: [
          {
            'type': 'health_log',
            'date': today,
            'data': {'cardio_minutes': 45},
          },
        ],
      );
      final model = it.firstWhere(
        (i) => (i.proposal as WorkoutProposal).quantity?.value == 45,
      );
      expect(model.canChoose, isFalse);
      expect(model.verdict.canSave(0), isFalse);
    });

    test('a model row that matches the words has the words as sources', () {
      const text = '30 dk koştum';
      final ctx = _ctx(text, 'tr');
      final p =
          kind.fromModel(
                {
                  'type': 'health_log',
                  'date': today,
                  'data': {'cardio_minutes': 30},
                },
                0,
                ctx,
              )!
              as WorkoutProposal;
      expect(p.categoryValue, WorkoutCategory.cardio);
      expect(words(text, p, 'minutes'), '30');
      expect(words(text, p, 'activity'), 'koştum');
      expect(kind.validate(p, ctx), isEmpty);
      expect(checkProposal(p, kind, story(text), now: now).canSave(0), isTrue);
    });

    test('a model row without activity words leaves the kind asked', () {
      final ctx = _ctx('30 dakika yaptım', 'tr');
      final p =
          kind.fromModel(
                {
                  'type': 'health_log',
                  'data': {'stretch_minutes': 30},
                },
                0,
                ctx,
              )!
              as WorkoutProposal;
      expect(p.category.asked, isTrue);
      expect(
        kind.validate(p, ctx),
        contains(const FieldProblem('category', 'asked')),
      );
      expect(kind.toModelRow(p).missing, containsPair('category', anything));
      expect(kind.fromModel({'type': 'expense', 'data': {}}, 0, ctx), isNull);
      expect(
        kind.fromModel(
          {
            'type': 'health_log',
            'data': {'water_ml': 200},
          },
          0,
          ctx,
        ),
        isNull,
      );
      expect(kind.fromModel({'type': 'health_log', 'data': 3}, 0, ctx), isNull);
    });

    test('the model row maps every checked field', () {
      final p = only('dün 45 dakika yürüdüm');
      final row = kind.toModelRow(p);
      expect(row.values.single.key, 'minutes');
      expect(row.values.single.value, 45);
      expect(row.names, {'activity': 'yürüdüm'});
      expect(row.dayKey, 'day');
      expect(row.day, DateTime(2026, 3, 9));
      final keys = {
        for (final v in row.values) v.key,
        ...row.names.keys,
        'category',
        'day',
      };
      for (final f in p.fields) {
        if (f.checkFields.isNotEmpty) expect(keys, contains(f.key));
      }
      final asked = kind.toModelRow(p.withField('minutes', null));
      expect(asked.values, isEmpty);
      expect(asked.missing, containsPair('minutes', anything));
    });
  });

  group('overlap with the measure kind', () {
    test('the generic workout of measure is replaced on the same words', () {
      final it = items('30 dk koştum');
      expect(it.single.alternatives, hasLength(1));
      expect(it.single.proposal.kindId, 'workout');
      final measureOnly = proposeStory(story('30 dk koştum'), [
        MeasureKind(),
      ], now: now);
      expect(measureOnly.single.proposal.kindId, 'measure');
    });

    test('other words keep their measure', () {
      final it = items('30 dk koştum, 2 litre su içtim');
      expect(it.map((i) => i.proposal.kindId), ['workout', 'measure']);
    });
  });

  group('two sources of one workout', () {
    test('typed and a watch: one item with two alternatives', () async {
      final typed = items('30 dk koştum', id: 'typed');
      final watch = items('ran for 31 minutes', lang: 'en', id: 'watch');
      final merged = await mergeIncoming(
        typed,
        watch,
        kinds: kinds,
        ownerRef: 'acct:a',
        now: now,
      );
      expect(merged, hasLength(1));
      expect(merged.single.alternatives, hasLength(2));
    });

    test('another kind, day or length stays apart', () {
      WorkoutProposal w(String t, [String lang = 'tr']) => only(t, lang: lang);
      expect(kind.sameProposal(w('30 dk koştum'), w('30 dk yürüdüm')), isTrue);
      expect(kind.sameProposal(w('30 dk koştum'), w('30 dk esneme')), isFalse);
      expect(
        kind.sameProposal(w('30 dk koştum'), w('dün 30 dk koştum')),
        isFalse,
      );
      expect(kind.sameProposal(w('30 dk koştum'), w('60 dk koştum')), isFalse);
      expect(
        kind.sameProposal(w('30 dk koştum'), w('bugün spor yaptım')),
        isFalse,
      );
      expect(
        kind.sameProposal(w('45 dk ağırlık çalıştım'), w('45 dk spor yaptım')),
        isTrue,
        reason: 'strength and other are one day entry',
      );
    });

    test('a saved workout of the day is a conflict, kept by default', () async {
      final port = _ListPort([
        const HealthDayEntry(
          recordId: 'w1',
          type: 'cardio_minutes',
          value: 32,
          unit: 'min',
          day: today,
        ),
        const HealthDayEntry(
          recordId: 'w2',
          type: 'stretch_minutes',
          value: 30,
          unit: 'min',
          day: today,
        ),
        const HealthDayEntry(
          recordId: 'x',
          type: 'hydration_ml',
          value: 30,
          unit: 'ml',
          day: today,
        ),
      ]);
      final k = WorkoutKind(port: port);
      final ks = StoryKinds.forTest([k]);
      final existing = await k.existingOn('acct:a', today);
      expect(existing.map((e) => e.recordId), ['w1', 'w2']);
      expect(existing.first.summary, '32 min');
      final merged = await mergeIncoming(
        const [],
        proposeStory(story('30 dk koştum'), ks.all, now: now),
        kinds: ks,
        ownerRef: 'acct:a',
        now: now,
      );
      expect(merged.single.duplicate, DuplicateVerdict.likely);
      expect(merged.single.existing?.recordId, 'w1');
      expect(merged.single.conflict, ConflictChoice.keepExisting);
      final other = await mergeIncoming(
        const [],
        proposeStory(story('60 dk koştum'), ks.all, now: now),
        kinds: ks,
        ownerRef: 'acct:a',
        now: now,
      );
      expect(other.single.duplicate, isNot(DuplicateVerdict.likely));
      expect(await WorkoutKind().existingOn('acct:a', today), isEmpty);
    });
  });

  group('off', () {
    test('the list file gives the workout, off; the slice is off', () {
      final listed = kinds075();
      expect(listed.single, isA<WorkoutKind>());
      expect(listed.single.release, KindRelease.off);
      expect(StoryKinds.liveFrom(sliceOn: true, listed: kinds075).all, isEmpty);
      expect(kStorySlice, isFalse);
      var reached = false;
      StoryKinds.liveFrom(
        sliceOn: false,
        listed: () {
          reached = true;
          return kinds075();
        },
      );
      expect(reached, isFalse);
    });

    test('kind data', () {
      expect(kind.id, 'workout');
      expect(kind.version, 1);
      expect(kind.replaces, {'measure'});
      expect(kind.totals.map((t) => t.key), [
        'cardio.day',
        'stretch.day',
        'workout.day',
      ]);
      expect(only('30 dk koştum').toJson(), {
        'kind': 'workout',
        'part': 0,
        'span': [0, 12],
        'category': 'cardio',
        'minutes': 30.0,
        'day': today,
      });
    });
  });
}

StoryContext _ctx(String text, String lang) {
  final input = story(text, lang: lang);
  return storyContextOf(input, now);
}

StripItem _fix(StripItem it, String key, Object? value) => StoryCommit(
  kinds: StoryKinds.forTest([WorkoutKind()]),
  activeOwner: () => 'acct:a',
  isUndone: (_) async => false,
).fix(it, key, value, now);

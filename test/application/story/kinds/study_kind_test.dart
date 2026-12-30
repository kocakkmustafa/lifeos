// L2-074 — course and book from chat: the course or book as the person named
// it, the minutes as written and the day, each with its span; a session is
// the only record of that time (no second entry of the same minutes, a
// generic workout on the same words is replaced); nothing is guessed.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/kinds/study_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_switch.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

final now = DateTime(2026, 3, 10, 21);

StoryInput story(String text, {String lang = 'en'}) => StoryInput(
  inputId: 'in-1',
  text: text,
  ownerRef: 'acct:synthetic-a',
  writtenAt: now,
  appLanguage: lang,
);

List<StudyProposal> proposeAll(StudyKind k, StoryInput input) {
  final ctx = storyContextOf(input, now);
  return [
    for (final p in ctx.parts)
      if (k.routes.contains(p.route))
        for (final x in k.propose(p, ctx)) x as StudyProposal,
  ];
}

class _Port implements StudyStoryPort {
  _Port([this.sessions = const []]);
  final List<StudySession> sessions;
  @override
  Future<List<StudySession>> sessionsOn(String ownerRef, String day) async =>
      sessions;
  @override
  Future<Map<String, num>> minutesOn(String ownerRef, String day) async =>
      const {};
  @override
  Future<WriteResult> writeSession(
    KindWriteContext c, {
    required String course,
    required StudyType type,
    required int minutes,
    required String day,
  }) => throw UnimplementedError();
}

void main() {
  final kind = StudyKind(port: _Port());

  /// (sentence, language, name, type, minutes)
  const cases = <(String, String, String?, StudyType, int?)>[
    ('Python kursuna 45 dakika çalıştım', 'tr', 'Python', StudyType.course, 45),
    (
      'Dün akşam İngilizce dersine 1 saat çalıştım',
      'tr',
      'İngilizce',
      StudyType.course,
      60,
    ),
    ('Sefiller kitabından 40 dk okudum', 'tr', 'Sefiller', StudyType.book, 40),
    (
      'Bugün 2 saat Flutter kursu izledim',
      'tr',
      'Flutter',
      StudyType.course,
      120,
    ),
    ('1,5 saat ders çalıştım', 'tr', null, StudyType.course, 90),
    (
      'Makine Öğrenmesi kursunda 1 saat 20 dakika çalıştım',
      'tr',
      'Makine Öğrenmesi',
      StudyType.course,
      80,
    ),
    (
      '"Kürk Mantolu Madonna" kitabını 30 dk okudum',
      'tr',
      'Kürk Mantolu Madonna',
      StudyType.book,
      30,
    ),
    (
      'Udemy\'deki React kursuna 30 dk çalıştım',
      'tr',
      'React',
      StudyType.course,
      30,
    ),
    ('istatistik dersine çalıştım', 'tr', 'istatistik', StudyType.course, null),
    (
      'Kimya dersini 50 dakika tekrar çalıştım',
      'tr',
      'Kimya',
      StudyType.course,
      50,
    ),
    ('Nutuk kitabını 25 dakika okudum', 'tr', 'Nutuk', StudyType.book, 25),
    ('Studied Python for 45 minutes', 'en', 'Python', StudyType.course, 45),
    (
      'I did 30 minutes of my Spanish course',
      'en',
      'Spanish',
      StudyType.course,
      30,
    ),
    ('Read Dune for 30 min', 'en', 'Dune', StudyType.book, 30),
    (
      'Watched the Flutter course for 1 hour',
      'en',
      'Flutter',
      StudyType.course,
      60,
    ),
    ('studied for 2 hours', 'en', null, StudyType.course, 120),
    (
      'spent 1.5 hours on the machine learning course',
      'en',
      'machine learning',
      StudyType.course,
      90,
    ),
    (
      'Read the book Atomic Habits for 20 minutes',
      'en',
      'Atomic Habits',
      StudyType.book,
      20,
    ),
    (
      'yesterday I studied calculus for 50 mins',
      'en',
      'calculus',
      StudyType.course,
      50,
    ),
    (
      'finished my statistics lesson, 40 minutes',
      'en',
      'statistics',
      StudyType.course,
      40,
    ),
    ('attended a 90 min history class', 'en', 'history', StudyType.course, 90),
    ('studied biology', 'en', 'biology', StudyType.course, null),
    ('Heute 45 Minuten Python gelernt', 'de', 'Python', StudyType.course, 45),
    (
      'Ich habe 30 Minuten im Buch Faust gelesen',
      'de',
      'Faust',
      StudyType.book,
      30,
    ),
    ('Estudié Python 45 minutos', 'es', 'Python', StudyType.course, 45),
    (
      'Leí el libro Rayuela durante 30 minutos',
      'es',
      'Rayuela',
      StudyType.book,
      30,
    ),
  ];

  test('every case: name, type and minutes with their own words', () {
    for (final (text, lang, name, type, mins) in cases) {
      final ps = proposeAll(kind, story(text, lang: lang));
      expect(ps, hasLength(1), reason: text);
      final p = ps.single;
      expect(p.courseName, name, reason: text);
      expect(p.studyType, type, reason: text);
      expect(p.wholeMinutes, mins, reason: text);
      for (final f in p.fields) {
        expect(f.hasSource, isTrue, reason: '$text ${f.key}');
      }
      // The name and the type are the person's own words, exactly.
      if (name != null) expect(p.course.span!.of(text), name, reason: text);
      expect(p.type.span, isNotNull, reason: text);
      if (mins != null) {
        final words = p.minutes.span!.of(text);
        expect(RegExp(r'^\d').hasMatch(words), isTrue, reason: text);
        expect(
          p.minutes.conversion,
          RegExp(r'saat|hour|Stunde|hora').hasMatch(words)
              ? SourceConversion.hoursToMinutes
              : SourceConversion.asWritten,
          reason: text,
        );
      }
      expect(p.dayValue, isNotNull, reason: text);
    }
  });

  test('not a session: no proposal', () {
    for (final (text, lang) in const [
      ('3 saat çalıştım', 'tr'), // "I worked": no course or book word
      ('bugün çok çalıştım', 'tr'),
      ('I did 30 minutes of cardio', 'en'),
      ('read the news for 10 minutes', 'en'),
      ('I did not study today', 'en'),
      ("didn't read Dune for 30 min", 'en'),
      ('I will study Python for 2 hours', 'en'),
      ('going to read Dune for 30 min', 'en'),
      ('Python kursu 450 TL', 'tr'),
      ('Ich habe heute nicht gelernt', 'de'),
      ('No estudié Python', 'es'),
      ('ran 5 km in 30 minutes', 'en'),
      ('attended a 90 min yoga class', 'en'),
      ('pilates dersine 1 saat gittim, çalıştım', 'tr'),
    ]) {
      expect(proposeAll(kind, story(text, lang: lang)), isEmpty, reason: text);
    }
  });

  test('a question, a plan or a negation reaches no study proposal', () {
    for (final text in const [
      'Python kursuna ne kadar çalıştım?',
      'yarın Python kursuna 1 saat çalışacağım',
      'how long did I study Python?',
      'tomorrow I will study Python for 1 hour',
    ]) {
      final items = proposeStory(story(text), [kind], now: now);
      expect(items, isEmpty, reason: text);
    }
  });

  test(
    'two times in one sentence or a time that is no whole minute: asked',
    () {
      for (final text in const [
        'Python kursuna 30 dk sonra 20 dk çalıştım',
        'studied Python for 30 minutes and 20 minutes',
        'studied Python for 30 minutes, 1 hour',
        'studied Python for 0.33 hours',
        'studied Python for 25 hours',
        'studied Python for 1.000 minutes',
        'studied Python for twenty minutes',
      ]) {
        final p = proposeAll(kind, story(text)).single;
        expect(p.quantity, isNull, reason: text);
        expect(
          kind.validate(p, storyContextOf(story(text), now)),
          contains(const FieldProblem('minutes', 'asked')),
          reason: text,
        );
      }
    },
  );

  test(
    'validator: every invalid value is a problem, a fix is checked again',
    () {
      final ctx = storyContextOf(story('Studied Python for 45 minutes'), now);
      final p = proposeAll(kind, story('Studied Python for 45 minutes')).single;
      expect(kind.validate(p, ctx), isEmpty);
      FieldProblem? one(Proposal x) => kind.validate(x, ctx).singleOrNull;
      expect(
        one(p.withField('minutes', const Quantity(0, 'min'))),
        const FieldProblem('minutes', 'notPositive'),
      );
      expect(
        one(p.withField('minutes', const Quantity(1441, 'min'))),
        const FieldProblem('minutes', 'range'),
      );
      expect(
        one(p.withField('minutes', const Quantity(12.5, 'min'))),
        const FieldProblem('minutes', 'range'),
      );
      expect(
        one(p.withField('minutes', const Quantity(2, 'h'))),
        const FieldProblem('minutes', 'unit'),
      );
      expect(
        one(p.withField('minutes', 45)),
        const FieldProblem('minutes', 'asked'),
      );
      expect(
        one(p.withField('course', '  ')),
        const FieldProblem('course', 'asked'),
      );
      expect(
        one(p.withField('course', 'x' * (kStudyNameMax + 1))),
        const FieldProblem('course', 'tooLong'),
      );
      expect(
        one(p.withField('type', 'podcast')),
        const FieldProblem('type', 'asked'),
      );
      expect(
        one(p.withField('day', '2026-03-11')),
        const FieldProblem('day', 'future'),
      );
      expect(
        one(p.withField('day', '2026-02-30')),
        const FieldProblem('day', 'notADay'),
      );
      final fixed = p.withField('minutes', const Quantity(50, 'min'));
      expect(kind.validate(fixed, ctx), isEmpty);
      expect(fixed.field('minutes')!.conversion, SourceConversion.confirmed);
      expect(
        p.withField('type', StudyType.book.option),
        isA<StudyProposal>().having((x) => x.studyType, 'type', StudyType.book),
      );
      expect(() => p.withField('pages', 3), throwsArgumentError);
    },
  );

  test('day words: yesterday is kept, an open day is asked', () {
    final y =
        proposeStory(
              story('dün Python kursuna 45 dakika çalıştım', lang: 'tr'),
              [kind],
              now: now,
            ).single.proposal
            as StudyProposal;
    expect(y.dayValue, '2026-03-09');
    final t =
        proposeStory(story('Studied Python for 45 minutes'), [
              kind,
            ], now: now).single.proposal
            as StudyProposal;
    expect(t.dayValue, '2026-03-10');
  });

  test('model check: values not in the words stay gaps', () {
    final input = story('Studied Python for 45 minutes');
    final ok = proposeStory(input, [kind], now: now).single;
    expect(ok.verdict.gaps, isEmpty);
    // A model row with another course or other minutes.
    final items = proposeStory(
      input,
      [kind],
      now: now,
      modelRows: [
        {
          'type': 'education_log',
          'date': '2026-03-10',
          'data': {'course_name': 'Java', 'minutes_studied': 60},
        },
      ],
    );
    final p = items.single.proposal as StudyProposal;
    expect(p.courseName, isNull);
    expect(p.quantity, isNull);
    expect(items.single.verdict.gaps, isNotEmpty);
    // The same values as the words: kept with their spans.
    final same = proposeStory(
      input,
      [kind],
      now: now,
      modelRows: [
        {
          'type': 'education_log',
          'date': '2026-03-10',
          'data': {'course_name': 'python', 'minutes_studied': 45},
        },
      ],
    ).single;
    final s = same.proposal as StudyProposal;
    expect(s.courseName, 'Python');
    expect(s.course.span!.of(input.text), 'Python');
    expect(s.wholeMinutes, 45);
    expect(
      kind.fromModel({'type': 'health_log'}, 0, storyContextOf(input, now)),
      isNull,
    );
    // toModelRow names every checked field.
    final row = kind.toModelRow(s);
    expect(row.names, {'course': 'Python'});
    expect(row.values.single.key, 'minutes');
    expect(row.dayKey, 'day');
    final asked = kind.toModelRow(
      proposeAll(kind, story('studied for an hour')).single,
    );
    expect(asked.missing, {
      'course': SourceField.type,
      'minutes': SourceField.amount,
    });
  });

  test('focus time once: a generic workout on the same words is replaced', () {
    final items = proposeStory(
      story('studied Python for 45 minutes, then ran 30 minutes'),
      [kind, MeasureKind()],
      now: now,
    );
    final kinds = [for (final i in items) i.proposal.kindId];
    expect(kinds.where((k) => k == StudyKind.kindId), hasLength(1));
    // The run on other words stays a workout.
    expect(
      items
          .map((i) => i.proposal)
          .whereType<MeasureProposal>()
          .map((m) => m.type),
      everyElement(MeasureType.workout),
    );
    expect(kind.replaces, isEmpty);
  });

  test('a measure of other things told with the session stays', () {
    for (final text in const [
      'studied Python for 45 minutes and drank 2 glasses of water',
      'Python kursuna 1 saat çalıştım ve 1 litre su içtim',
    ]) {
      final alone = [
        for (final i in proposeStory(story(text), [MeasureKind()], now: now))
          (i.proposal as MeasureProposal).type,
      ];
      expect(alone, isNotEmpty, reason: text);
      final both = proposeStory(story(text), [kind, MeasureKind()], now: now);
      expect(
        [
          for (final i in both)
            if (i.proposal is MeasureProposal)
              (i.proposal as MeasureProposal).type,
        ],
        alone,
        reason: text,
      );
      expect(
        both.where((i) => i.proposal.kindId == StudyKind.kindId),
        hasLength(1),
        reason: text,
      );
    }
  });

  test('a word of when or of what kind is never the name', () {
    for (final (text, lang) in const [
      ('read a new book for 30 minutes', 'en'),
      ('studied last night for 3 hours', 'en'),
      ('Took an online course for 2 hours', 'en'),
      ('Bugün kütüphanede ders çalıştım', 'tr'),
      ('okulda 1 saat ders çalıştım', 'tr'),
      ('Arkadaşlarla 2 saat ders çalıştım', 'tr'),
      ('Ich habe gestern Abend 1 Stunde gelernt', 'de'),
      ('Estudié anoche 2 horas', 'es'),
    ]) {
      for (final p in proposeAll(kind, story(text, lang: lang))) {
        expect(p.courseName, isNull, reason: text);
      }
    }
    // A name after such a word is still the name.
    final p = proposeAll(
      kind,
      story('Bugün kütüphanede Matematik dersine 1 saat çalıştım', lang: 'tr'),
    ).single;
    expect((p.courseName, p.wholeMinutes), ('Matematik', 60));
  });

  test('the same time from a timer session is the same record', () async {
    final saved = const StudySession(
      recordId: 'log-1',
      courseName: 'python',
      minutes: 45,
    );
    final k = StudyKind(port: _Port([saved]));
    final p = proposeAll(k, story('Studied Python for 45 minutes')).single;
    expect(await k.existingOn('acct:synthetic-a', '2026-03-10'), [saved]);
    expect(k.same(p, saved), isTrue);
    expect(
      k.same(
        p,
        const StudySession(recordId: 'l', courseName: 'Python', minutes: 30),
      ),
      isFalse,
    );
    expect(
      k.same(
        p,
        const StudySession(recordId: 'l', courseName: 'Java', minutes: 45),
      ),
      isFalse,
    );
    final q = proposeAll(k, story('studied PYTHON for 45 min')).single;
    expect(k.sameProposal(p, q), isTrue);
    final r = proposeAll(k, story('studied Python for 40 min')).single;
    expect(k.sameProposal(p, r), isFalse);
    expect(
      await StudyKind().existingOn('acct:synthetic-a', '2026-03-10'),
      isEmpty,
    );
  });

  test('a time the router cut off: joined, taken, or asked', () {
    StudyProposal one(String text) =>
        proposeStory(story(text), [kind], now: now).single.proposal
            as StudyProposal;
    final joined = one('studied Python for 1 hour and 20 minutes');
    expect(joined.wholeMinutes, 80);
    expect(
      joined.minutes.span!.of('studied Python for 1 hour and 20 minutes'),
      '1 hour and 20 minutes',
    );
    expect(joined.minutes.conversion, SourceConversion.hoursToMinutes);
    final later = one('finished my statistics lesson, 40 minutes');
    expect(later.wholeMinutes, 40);
    expect(
      later.minutes.span!.of('finished my statistics lesson, 40 minutes'),
      '40 minutes',
    );
    // Never one of two times, never a part of a cut title.
    expect(
      one('studied Python for 30 minutes and 20 minutes').quantity,
      isNull,
    );
    expect(one('studied Python for 1 hour and 2.5 minutes').quantity, isNull);
  });

  test('a quoted title the router cut is asked, never half of it', () {
    final items = proposeStory(
      story('"Suç ve Ceza" kitabını 30 dk okudum', lang: 'tr'),
      [kind],
      now: now,
    );
    for (final i in items) {
      expect((i.proposal as StudyProposal).courseName, isNull);
    }
  });

  test('review round 1: no name, minutes or session from the wrong words', () {
    StudyReading? r(String t) => readStudy(t);
    // A Turkish apostrophe is no quote.
    expect(
      r("Ali'nin önerdiği Python kursuna Udemy'de 45 dakika çalıştım")!.name,
      isNot(contains('nin')),
    );
    // How, not what.
    for (final t in const [
      'studied hard for 2 hours',
      'studied late tonight',
      'estudié mucho 2 horas',
    ]) {
      expect(r(t)!.name, isNull, reason: t);
    }
    // A course word as a place or a time is no session.
    for (final t in const [
      'Watched Netflix for 2 hours after class',
      'spent 2 hours on the bus to class',
      'dersten sonra 2 saat dizi izledim',
      'Dershanede 8 saat çalıştım',
      'Eğitim departmanında 8 saat çalıştım',
    ]) {
      expect(r(t), isNull, reason: t);
    }
    // A number after a time is never dropped.
    for (final t in const [
      'studied Python 2h30',
      'Python kursuna 1 saat 30 çalıştım',
    ]) {
      expect(r(t)!.minutes, isNull, reason: t);
    }
    // Upper case Turkish reads; a title may begin with its article.
    expect(r('PYTHON KURSUNA 45 DAKİKA ÇALIŞTIM')!.minutes, 45);
    expect(r('read The Hobbit for 30 minutes')!.name, 'The Hobbit');
    // A model name that is only part of a word is not in the words.
    final input = story('Studied Python for 45 minutes');
    final m =
        kind.fromModel(
              {
                'type': 'education_log',
                'data': {'course_name': 'Py', 'minutes_studied': 45},
              },
              0,
              storyContextOf(input, now),
            )
            as StudyProposal;
    expect(m.courseName, isNull);
  });

  test('a model name is taken where it is spelled so', () {
    for (final (words, name) in [
      ('after Kar studied Kâr for 45 minutes', 'Kâr'),
      ('hâlâ studied Hala for 45 minutes', 'Hala'),
      ('studied Kâr for 45 minutes', 'Kar'),
    ]) {
      final input = story(words);
      final s =
          kind.fromModel(
                {
                  'type': 'education_log',
                  'data': {'course_name': name, 'minutes_studied': 45},
                },
                0,
                storyContextOf(input, now),
              )
              as StudyProposal?;
      final want = words.contains(name) ? name : 'Kâr';
      expect(s?.courseName, want, reason: words);
      expect(s?.course.span!.of(input.text), want, reason: words);
    }
  });

  test('off: the registry gives the kind to nobody', () {
    expect(StudyKind().release, KindRelease.off);
    final live = StoryKinds.liveFrom(
      sliceOn: true,
      listed: () => [StudyKind()],
    );
    expect(live.all, isEmpty);
    expect(kStorySlice, isFalse);
    expect(StoryKinds.forTest([StudyKind()]).byId('study'), isNotNull);
  });

  test('a part not found in the story: every field asked', () {
    final input = story('Studied Python for 45 minutes');
    final ctx = storyContextOf(input, now);
    final part = ctx.parts.first;
    final lost = StoryPart(part.part, part.index, -1);
    final p = kind.propose(lost, ctx).single as StudyProposal;
    expect(p.courseName, isNull);
    expect(p.quantity, isNull);
    expect(p.dayValue, isNull);
    expect(p.span, const SourceSpan(0, 0));
    expect(p.toJson()['kind'], 'study');
  });
}

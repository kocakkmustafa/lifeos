// L2-082 — routine and meditation from chat: a log of a routine the owner
// has (found by its name's words, never guessed), the story's own day, minutes
// only when said; a new routine with the frequency the words give; nothing
// from a negation, a question, a wish or another person's action. Invented
// values only.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/kinds_082.dart';
import 'package:lifeos/application/story/kinds/routine_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_switch.dart';
import 'package:lifeos/domain/story/story_types.dart';

/// A Tuesday evening.
final now = DateTime(2026, 3, 10, 21);
const today = '2026-03-10';
const owner = 'acct:synthetic-a';

StoryInput story(String text, {String lang = 'en', DateTime? at}) => StoryInput(
  inputId: 'in-1',
  text: text,
  ownerRef: owner,
  writtenAt: at ?? now,
  appLanguage: lang,
);

List<Proposal> proposeAll(RoutineKind k, StoryInput input, {DateTime? at}) {
  final ctx = storyContextOf(input, at ?? now);
  return [
    for (final p in ctx.parts)
      if (kindReads(k, p.route)) ...k.propose(p, ctx),
  ];
}

class _Port implements RoutineStoryPort {
  _Port(this.all, [this.logs = const []]);
  final List<RoutineRecord> all;
  final List<RoutineLogRecord> logs;
  @override
  Future<List<RoutineRecord>> routines(String ownerRef) async =>
      ownerRef == owner ? all : const [];
  @override
  Future<List<RoutineLogRecord>> logsOn(String ownerRef, String day) async =>
      logs;
  @override
  Future<Map<String, num>> numbersOn(String ownerRef, String day) async =>
      const {};
  @override
  Future<RoutineWriteAnswer> writeLog(
    KindWriteContext c, {
    required String routineId,
    required String day,
    required RoutineLogState state,
    int? minutes,
  }) => throw UnimplementedError();
  @override
  Future<RoutineWriteAnswer> createRoutine(
    KindWriteContext c, {
    required String name,
    required RoutineFrequency frequency,
    List<int> days = const [],
    int? minutes,
    String? time,
  }) => throw UnimplementedError();
}

const _names = [
  'Sabah yürüyüşü',
  'Akşam yürüyüşü',
  'Yoga',
  'Meditasyon',
  'Esneme',
  'Kitap okuma',
  'Morning stretch',
  'Evening walk',
  'Reading',
  'Journaling',
  'Meditation',
];

final routines = [
  for (final (i, n) in _names.indexed) RoutineRecord(id: 'r$i', name: n),
];

/// One person keeps one meditation routine: the Turkish one or the English
/// one (both would fit "meditated": asked).
final trRoutines = [
  for (final r in routines)
    if (r.name != 'Meditation') r,
];
final otherRoutines = [
  for (final r in routines)
    if (r.name != 'Meditasyon') r,
];

String? spanText(StoryInput s, SourcedField? f) =>
    f?.span == null ? null : f!.span!.of(s.text);

void main() {
  final kind = RoutineKind(port: _Port(otherRoutines));
  final trKind = RoutineKind(port: _Port(trRoutines));
  const d = RoutineLogState.done, k = RoutineLogState.skipped;

  /// (sentence, language, routine, state, state words, naming words,
  /// minutes, minute words)
  const logs =
      <
        (String, String, String, RoutineLogState, String, String, int?, String?)
      >[
        (
          'sabah yürüyüşümü yaptım',
          'tr',
          'Sabah yürüyüşü',
          d,
          'yaptım',
          'sabah yürüyüşümü',
          null,
          null,
        ),
        (
          'bugün yogamı yaptım',
          'tr',
          'Yoga',
          d,
          'yaptım',
          'yogamı',
          null,
          null,
        ),
        (
          '10 dakika meditasyon yaptım',
          'tr',
          'Meditasyon',
          d,
          'yaptım',
          'meditasyon',
          10,
          '10 dakika',
        ),
        (
          'meditasyonumu yaptım',
          'tr',
          'Meditasyon',
          d,
          'yaptım',
          'meditasyonumu',
          null,
          null,
        ),
        (
          'esnememi tamamladım',
          'tr',
          'Esneme',
          d,
          'tamamladım',
          'esnememi',
          null,
          null,
        ),
        (
          'akşam yürüyüşümü bitirdim',
          'tr',
          'Akşam yürüyüşü',
          d,
          'bitirdim',
          'akşam yürüyüşümü',
          null,
          null,
        ),
        (
          '20 dakika kitap okuma rutinimi yaptım',
          'tr',
          'Kitap okuma',
          d,
          'yaptım',
          'kitap okuma',
          20,
          '20 dakika',
        ),
        ('1 saat yoga yaptım', 'tr', 'Yoga', d, 'yaptım', 'yoga', 60, '1 saat'),
        (
          'bugün yogayı pas geçtim',
          'tr',
          'Yoga',
          k,
          'pas geçtim',
          'yogayı',
          null,
          null,
        ),
        (
          'Sabah yürüyüşümü yaptım',
          'tr',
          'Sabah yürüyüşü',
          d,
          'yaptım',
          'Sabah yürüyüşümü',
          null,
          null,
        ),
        (
          'I did my morning stretch',
          'en',
          'Morning stretch',
          d,
          'did',
          'morning stretch',
          null,
          null,
        ),
        (
          'meditated 15 minutes',
          'en',
          'Meditation',
          d,
          'meditated',
          'meditated',
          15,
          '15 minutes',
        ),
        (
          'I meditated for 20 minutes',
          'en',
          'Meditation',
          d,
          'meditated',
          'meditated',
          20,
          '20 minutes',
        ),
        ('I skipped yoga', 'tr', 'Yoga', k, 'skipped', 'yoga', null, null),
        (
          'I did my evening walk',
          'en',
          'Evening walk',
          d,
          'did',
          'evening walk',
          null,
          null,
        ),
        (
          'finished my reading routine',
          'en',
          'Reading',
          d,
          'finished',
          'reading',
          null,
          null,
        ),
        (
          'I completed my journaling',
          'en',
          'Journaling',
          d,
          'completed',
          'journaling',
          null,
          null,
        ),
        ('just did my yoga', 'en', 'Yoga', d, 'did', 'yoga', null, null),
        (
          'I meditated for 2 hours',
          'en',
          'Meditation',
          d,
          'meditated',
          'meditated',
          120,
          '2 hours',
        ),
        (
          'ich habe 15 Minuten meditiert',
          'de',
          'Meditation',
          d,
          'meditiert',
          'meditiert',
          15,
          '15 Minuten',
        ),
        (
          'medité 10 minutos',
          'es',
          'Meditation',
          d,
          'medité',
          'medité',
          10,
          '10 minutos',
        ),
      ];

  for (final (text, lang, name, state, stateWords, words, mins, minWords)
      in logs) {
    test('log: "$text"', () async {
      final s = story(text, lang: lang);
      final ps = proposeAll(kind, s);
      expect(ps, hasLength(1), reason: text);
      final p = ps.single as RoutineLogProposal;
      expect(p.logState, state);
      expect(spanText(s, p.state), stateWords);
      expect(p.dayValue, today);
      expect(p.day.conversion, SourceConversion.dayWords);
      expect(p.routineId, isNull);
      final m = p.field('minutes');
      if (mins == null) {
        expect(m, isNull);
      } else {
        expect(m!.value, Quantity(mins.toDouble(), 'min'));
        expect(spanText(s, m), minWords);
        expect(
          m.conversion,
          minWords!.contains(RegExp('saat|hour'))
              ? SourceConversion.hoursToMinutes
              : SourceConversion.asWritten,
        );
      }
      final ready =
          await (lang == 'tr' ? trKind : kind).prepare(p, owner)
              as RoutineLogProposal;
      expect(ready.routineName, name);
      expect(ready.routineId, routines.firstWhere((r) => r.name == name).id);
      expect(spanText(s, ready.routine), words);
      // Every shown value has a source.
      for (final f in ready.fields) {
        expect(f.hasSource, isTrue, reason: '${f.key} of $text');
      }
      expect(kind.validate(ready, storyContextOf(s, now)), isEmpty);
    });
  }

  /// (sentence, language, name, frequency, days, minutes, time)
  const plans =
      <(String, String, String, RoutineFrequency?, List<int>, int?, String?)>[
        (
          'her sabah 10 dakika meditasyon yapacağım',
          'tr',
          'meditasyon',
          RoutineFrequency.daily,
          [],
          10,
          null,
        ),
        (
          'her akşam esneme yapacağım',
          'tr',
          'esneme',
          RoutineFrequency.daily,
          [],
          null,
          null,
        ),
        (
          "hafta içi her gün 07:30'da yürüyüş yapacağım",
          'tr',
          'yürüyüş',
          RoutineFrequency.weekdays,
          [1, 2, 3, 4, 5],
          null,
          '07:30',
        ),
        (
          'her pazartesi yoga yapacağım',
          'tr',
          'yoga',
          RoutineFrequency.days,
          [1],
          null,
          null,
        ),
        ('her hafta yüzme yapacağım', 'tr', 'yüzme', null, [], null, null),
        (
          'every evening stretch',
          'en',
          'stretch',
          RoutineFrequency.daily,
          [],
          null,
          null,
        ),
        (
          'every weekday walk at 7:30',
          'en',
          'walk',
          RoutineFrequency.weekdays,
          [1, 2, 3, 4, 5],
          null,
          '07:30',
        ),
        (
          'I will meditate every morning for 10 minutes',
          'en',
          'meditate',
          RoutineFrequency.daily,
          [],
          10,
          null,
        ),
        (
          'every monday and thursday yoga',
          'en',
          'yoga',
          RoutineFrequency.days,
          [1, 4],
          null,
          null,
        ),
      ];

  for (final (text, lang, name, freq, days, mins, time) in plans) {
    test('plan: "$text"', () {
      final s = story(text, lang: lang);
      final ps = proposeAll(kind, s);
      expect(ps, hasLength(1), reason: text);
      final p = ps.single as RoutinePlanProposal;
      expect(p.nameValue, name);
      expect(spanText(s, p.name), name);
      expect(p.freq, freq);
      if (freq == RoutineFrequency.days) expect(p.dayList, days);
      expect(_minutes(p.minutes), mins);
      expect(p.timeValue, time);
      for (final f in p.fields) {
        expect(f.hasSource, isTrue, reason: '${f.key} of $text');
      }
      final problems = kind.validate(p, storyContextOf(s, now));
      expect(
        problems,
        freq == null ? [const FieldProblem('frequency', 'asked')] : isEmpty,
      );
    });
  }

  test('not a record: negation, question, wish, someone else', () {
    for (final (text, lang) in const [
      ('yürüyüş yapmadım', 'tr'),
      ('meditasyon yapmalı mıyım?', 'tr'),
      ('Ali meditasyon yaptı', 'tr'),
      ('keşke meditasyon yapsaydım', 'tr'),
      ('bugün yogamı yapamadım', 'tr'),
      ('Ali her sabah yürüyecek', 'tr'),
      ('her sabah meditasyon yapmayacağım', 'tr'),
      ("I didn't meditate", 'en'),
      ('should I meditate?', 'en'),
      ('Ali meditated', 'en'),
      ('I want to meditate', 'en'),
      ('I want to meditate every day', 'en'),
      ('did you meditate today?', 'en'),
      ('Ali hat meditiert', 'de'),
    ]) {
      expect(proposeAll(kind, story(text, lang: lang)), isEmpty, reason: text);
    }
  });

  test('no routine of those words: the routine is asked, never guessed; '
      'two that fit: asked', () async {
    final s = story('bugün yüzmemi yaptım', lang: 'tr');
    final p = proposeAll(kind, s).single as RoutineLogProposal;
    final ready = await kind.prepare(p, owner) as RoutineLogProposal;
    expect(ready.routineId, isNull);
    expect(ready.routine.value, isNull);
    final ctx = storyContextOf(s, now);
    expect(kind.validate(ready, ctx), [const FieldProblem('routine', 'asked')]);
    final item = proposeStory(s, [kind], now: now).single;
    expect(item.proposal, isA<RoutineLogProposal>());

    final two = RoutineKind(
      port: _Port(const [
        RoutineRecord(id: 'a', name: 'Morning stretch'),
        RoutineRecord(id: 'b', name: 'Evening stretch'),
      ]),
    );
    final q = proposeAll(two, story('I did my stretch')).single;
    expect(
      ((await two.prepare(q, owner)) as RoutineLogProposal).routineId,
      isNull,
    );
    // Two names stand whole in the words: asked, never one of them.
    expect(
      matchRoutine(
        ['yoga'],
        const [
          RoutineRecord(id: 'a', name: 'Yoga'),
          RoutineRecord(id: 'b', name: 'yoga'),
        ],
      ),
      isNull,
    );
    // The name with exactly these words wins over a longer one.
    expect(
      matchRoutine(
        ['yoga', 'flow'],
        const [
          RoutineRecord(id: 'a', name: 'Yoga'),
          RoutineRecord(id: 'b', name: 'Yoga flow'),
        ],
      )?.id,
      'b',
    );
    // Another owner has no routines here.
    expect(
      ((await kind.prepare(
                proposeAll(kind, story('just did my yoga')).single,
                'acct:synthetic-b',
              ))
              as RoutineLogProposal)
          .routineId,
      isNull,
    );

    // Named on the strip: matched by its whole name, checked again.
    final named = ready.withField('routine', 'yoga') as RoutineLogProposal;
    final hit = await kind.prepare(named, owner) as RoutineLogProposal;
    expect((hit.routineId, hit.routineName), ('r2', 'Yoga'));
    expect(hit.routine.conversion, SourceConversion.confirmed);
    expect(kind.validate(hit, ctx), isEmpty);
    final miss =
        await kind.prepare(ready.withField('routine', 'Yüzme'), owner)
            as RoutineLogProposal;
    expect(miss.routineId, isNull);
    // Without a port nothing is matched.
    expect(
      ((await RoutineKind().prepare(p, owner)) as RoutineLogProposal).routineId,
      isNull,
    );
  });

  test('minutes only when said: a duration without digits is asked', () async {
    final s = story('yarım saat meditasyon yaptım', lang: 'tr');
    final p = proposeAll(trKind, s).single as RoutineLogProposal;
    expect(p.field('minutes')!.value, isNull);
    final ready = await trKind.prepare(p, owner);
    expect(trKind.validate(ready, storyContextOf(s, now)), [
      const FieldProblem('minutes', 'asked'),
    ]);
    final fixed = ready.withField('minutes', const Quantity(30, 'min'));
    expect(kind.validate(fixed, storyContextOf(s, now)), isEmpty);
    // Two durations: asked, never one of them.
    final two = proposeAll(kind, story('1 hour 20 minutes I meditated')).single;
    expect(two.field('minutes')!.value, isNull);
  });

  test('the day: said day words, or the story\'s own day; a story of 23:59 '
      'chosen at 00:01 keeps its day', () async {
    final y = proposeAll(
      kind,
      story('dün akşam yürüyüşümü yaptım', lang: 'tr'),
    );
    final item = proposeStory(
      story('dün akşam yürüyüşümü yaptım', lang: 'tr'),
      [kind],
      now: now,
    ).single;
    expect(y, hasLength(1));
    expect(item.proposal.field('day')!.value, '2026-03-09');

    final late = DateTime(2026, 3, 10, 23, 59);
    final after = DateTime(2026, 3, 11, 0, 1);
    final s = story('I did my evening walk', at: late);
    final it = proposeStory(s, [kind], now: after).single;
    expect(it.proposal.field('day')!.value, today);
    final ready = await kind.prepare(it.proposal, owner);
    expect(kind.validate(ready, storyContextOf(s, after)), isEmpty);
  });

  test(
    'validator: every invalid value is a problem, a fix is checked again',
    () async {
      final s = story('I meditated for 20 minutes');
      final ctx = storyContextOf(s, now);
      final p = await kind.prepare(proposeAll(kind, s).single, owner);
      expect(kind.validate(p, ctx), isEmpty);
      expect(
        kind.validate(p.withField('minutes', const Quantity(0, 'min')), ctx),
        [const FieldProblem('minutes', 'range')],
      );
      expect(
        kind.validate(p.withField('minutes', const Quantity(2000, 'min')), ctx),
        [const FieldProblem('minutes', 'range')],
      );
      expect(
        kind.validate(p.withField('minutes', const Quantity(1.5, 'min')), ctx),
        [const FieldProblem('minutes', 'range')],
      );
      // A wrong unit is never converted silently: asked.
      expect(
        kind.validate(p.withField('minutes', const Quantity(1, 'h')), ctx),
        [const FieldProblem('minutes', 'asked')],
      );
      expect(kind.validate(p.withField('day', '2026-02-30'), ctx), [
        const FieldProblem('day', 'notADay'),
      ]);
      expect(kind.validate(p.withField('day', '2026-03-11'), ctx), [
        const FieldProblem('day', 'future'),
      ]);
      expect(kind.validate(p.withField('day', 3), ctx), [
        const FieldProblem('day', 'asked'),
      ]);
      expect(kind.validate(p.withField('state', 'x'), ctx), [
        const FieldProblem('state', 'asked'),
      ]);
      expect(
        kind.validate(p.withField('state', 'storyRoutineStateSkipped'), ctx),
        isEmpty,
      );
      expect(() => p.withField('x', 1), throwsArgumentError);

      final plan = proposeAll(kind, story('every evening stretch')).single;
      expect(kind.validate(plan.withField('name', ' '), ctx), [
        const FieldProblem('name', 'asked'),
      ]);
      expect(kind.validate(plan.withField('name', 'x' * 81), ctx), [
        const FieldProblem('name', 'tooLong'),
      ]);
      expect(kind.validate(plan.withField('frequency', 'weekly'), ctx), [
        const FieldProblem('frequency', 'asked'),
      ]);
      final days = plan.withField('frequency', 'storyRoutineFreqDays');
      expect(kind.validate(days, ctx), [const FieldProblem('days', 'asked')]);
      expect(kind.validate(days.withField('days', <int>[]), ctx), [
        const FieldProblem('days', 'asked'),
      ]);
      expect(kind.validate(days.withField('days', [2, 9]), ctx), [
        const FieldProblem('days', 'asked'),
      ]);
      expect(kind.validate(days.withField('days', [2, 5]), ctx), isEmpty);
      expect(kind.validate(plan.withField('time', '25:00'), ctx), [
        const FieldProblem('time', 'notATime'),
      ]);
      expect(kind.validate(plan.withField('time', '06:45'), ctx), isEmpty);
      expect(
        kind.validate(
          plan.withField('minutes', const Quantity(-5, 'min')),
          ctx,
        ),
        [const FieldProblem('minutes', 'range')],
      );
      expect(() => plan.withField('x', 1), throwsArgumentError);
      final wrongTime = proposeAll(
        kind,
        story('every evening stretch at 25:10'),
      ).single;
      expect(kind.validate(wrongTime, ctx), [
        const FieldProblem('time', 'notATime'),
      ]);
    },
  );

  test('model check: a number or a routine the words do not hold leaves a '
      'gap; toModelRow names every checked field', () async {
    final s = story('I meditated for 20 minutes');
    final ctx = storyContextOf(s, now);
    Map<String, Object?> row(
      Map<String, Object?> data, [
      String type = 'routine',
    ]) => {'type': type, 'data': data};
    final same =
        kind.fromModel(
              row({'routine': 'Meditation', 'state': 'done', 'minutes': 20}),
              0,
              ctx,
            )
            as RoutineLogProposal;
    expect(_minutes(same.minutes), 20);
    final other =
        kind.fromModel(
              row({'routine': 'Meditation', 'state': 'done', 'minutes': 35}),
              -1,
              ctx,
            )
            as RoutineLogProposal;
    expect(other.field('minutes')!.value, isNull);
    expect(
      kind.validate(other, ctx),
      contains(const FieldProblem('minutes', 'asked')),
    );
    // A state against the words, another type: not this kind.
    expect(kind.fromModel(row({'state': 'skipped'}), 0, ctx), isNull);
    expect(kind.fromModel(row({'state': 'done'}, 'task'), 0, ctx), isNull);
    expect(kind.fromModel({'type': 'routine', 'data': 3}, 0, ctx), isNull);
    expect(kind.fromModel(row({'state': 'done'}), 5, ctx), isNull);

    // Through the pipeline: the item with a number not in the words cannot
    // be chosen.
    final items = proposeStory(
      s,
      [kind],
      now: now,
      modelRows: [
        row({'routine': 'Meditation', 'state': 'done', 'minutes': 35}),
      ],
    );
    expect(items.single.canChoose, isFalse);

    final logRow = kind.toModelRow(same);
    expect(logRow.values.single.key, 'minutes');
    expect(logRow.values.single.value, 20);
    expect(logRow.names, {'routine': 'meditated'});
    expect(logRow.dayKey, 'day');
    expect(logRow.day, DateTime(2026, 3, 10));

    final ps = story(
      "hafta içi her gün 07:30'da 10 dakika yürüyüş yapacağım",
      lang: 'tr',
    );
    final pctx = storyContextOf(ps, now);
    final plan = proposeAll(kind, ps).single as RoutinePlanProposal;
    final planRow = kind.toModelRow(plan);
    expect(planRow.names, {'name': 'yürüyüş'});
    expect(planRow.times, {'time': '07:30'});
    expect(planRow.values.single.value, 10);
    expect(planRow.checkDay, isFalse);
    expect(
      kind.fromModel(row({'name': 'yürüyüş'}, 'routine_new'), 0, pctx),
      isA<RoutinePlanProposal>(),
    );
    final renamed =
        kind.fromModel(row({'name': 'koşu'}, 'routine_new'), 0, pctx)
            as RoutinePlanProposal;
    expect(renamed.nameValue, isNull);
    expect(kind.toModelRow(renamed).missing, {'name': SourceField.type});
    expect(kind.fromModel(row({'name': 'x'}, 'routine_new'), 0, ctx), isNull);
  });

  test('duplicates: a done log meets a done log of the routine that day, a '
      'skip meets any log', () async {
    final s = story('just did my yoga');
    final p = await kind.prepare(proposeAll(kind, s).single, owner);
    const done = RoutineLogRecord(
      recordId: 'l1',
      routineId: 'r2',
      routineName: 'Yoga',
      day: today,
      completed: true,
      skipped: false,
    );
    const skippedLog = RoutineLogRecord(
      recordId: 'l2',
      routineId: 'r2',
      routineName: 'Yoga',
      day: today,
      completed: false,
      skipped: true,
    );
    expect(kind.same(p, done), isTrue);
    expect(kind.same(p, skippedLog), isFalse);
    final skip = await kind.prepare(
      proposeAll(kind, story('bugün yogayı pas geçtim', lang: 'tr')).single,
      owner,
    );
    expect(kind.same(skip, skippedLog), isTrue);
    expect(kind.same(skip, done), isTrue);
    expect(kind.sameProposal(p, p), isTrue);
    expect(kind.sameProposal(p, skip), isFalse);
    final plan = proposeAll(kind, story('every evening stretch')).single;
    expect(
      kind.sameProposal(
        plan,
        proposeAll(kind, story('every morning stretch')).single,
      ),
      isTrue,
    );
    expect(kind.sameProposal(plan, p), isFalse);
    expect(kind.same(plan, done), isFalse);
    final dup = RoutineKind(port: _Port(routines, [done]));
    expect(await dup.existingOn(owner, today), [done]);
    expect(await RoutineKind().existingOn(owner, today), isEmpty);
  });

  test('a part not found in the story gives nothing', () {
    final input = story('I did my evening walk');
    final ctx = storyContextOf(input, now);
    final part = ctx.parts.first;
    expect(kind.propose(StoryPart(part.part, part.index, -1), ctx), isEmpty);
  });

  test('routes: plans and records, never questions or negations', () {
    expect(kind.routes, {MessageRoute.plan, MessageRoute.record});
    expect(kind.replaces, isEmpty);
    expect(kind.id, 'routine');
    expect(kind.version, 1);
    expect(kind.totals.map((t) => t.key), [
      'routine.done',
      'routine.skipped',
      'routine.min',
      'routine.active',
    ]);
  });

  test('off: the registry gives the kind to nobody', () {
    expect(RoutineKind().release, KindRelease.off);
    expect(kinds082().single, isA<RoutineKind>());
    expect(kinds082().single.release, KindRelease.off);
    expect(StoryKinds.liveFrom(sliceOn: true, listed: kinds082).all, isEmpty);
    expect(kStorySlice, isFalse);
    // With the switch off the list file is not reached.
    expect(
      StoryKinds.liveFrom(
        sliceOn: false,
        listed: () => throw StateError('reached'),
      ).all,
      isEmpty,
    );
  });

  test('json of the draft holds no name, no words of the story', () async {
    final s = story('I meditated for 20 minutes');
    final p = await kind.prepare(proposeAll(kind, s).single, owner);
    final j = p.toJson();
    expect(j['mode'], 'log');
    expect(j['minutes'], 20);
    expect(j['routineId'], 'r10');
    expect(
      j.values.whereType<String>().any((v) => v.contains('medit')),
      isFalse,
    );
    final plan = proposeAll(kind, story('every evening stretch')).single;
    expect(plan.toJson()['frequency'], 'daily');
  });

  test(
    'no notification layer anywhere in the kind, its port or its writes',
    () {
      for (final f in const [
        'lib/application/story/kinds/routine_kind.dart',
        'lib/application/story/kinds/routine_reading.dart',
        'lib/application/story/kinds/routine_story_port.dart',
        'lib/data/repositories/write/routine_story_writes.dart',
      ]) {
        final src = File(f).readAsStringSync();
        for (final bad in const [
          'routine_notification_service',
          'awesome_notifications',
          'requestPermission',
          'debugPrint',
          'print(',
        ]) {
          expect(src.contains(bad), isFalse, reason: '$bad in $f');
        }
      }
    },
  );

  group('review round 1', () {
    bool reaches(String text, String lang) => storyContextOf(
      story(text, lang: lang),
      now,
    ).parts.any((p) => kindReads(kind, p.route));

    test('R2 a cancel, a delay, forgetting, missing, a wish or an attempt '
        'is never done', () {
      const sentences = [
        ('yürüyüşümü iptal ettim', 'tr'),
        ('yürüyüşümü erteledim', 'tr'),
        ('yürüyüşümü kaçırdım', 'tr'),
        ('yürüyüşümü unuttum', 'tr'),
        ('yürüyüşümü ihmal ettim', 'tr'),
        ('yürüyüş yapmadan uyudum', 'tr'),
        ('yürüyüş yapmak istedim', 'tr'),
        ('yürüyüş yapmaya çalıştım', 'tr'),
        ('I cancelled my evening walk', 'en'),
        ('I postponed my walk', 'en'),
        ('I forgot my walk', 'en'),
        ('I missed my walk', 'en'),
        ('I wanted to meditate', 'en'),
        ('I tried to meditate', 'en'),
        ('went to bed without my walk', 'en'),
        ('olvidé mi meditación', 'es'),
        ('cancelé mi yoga', 'es'),
      ];
      var reached = 0;
      for (final (text, lang) in sentences) {
        expect(readRoutineLogs(text), isEmpty, reason: text);
        expect(
          proposeAll(kind, story(text, lang: lang)),
          isEmpty,
          reason: text,
        );
        if (reaches(text, lang)) reached++;
      }
      // Most reach the kind on a record route: its own words decide.
      expect(reached, greaterThanOrEqualTo(8));
    });

    test('R3 decimal hours are 90 minutes, never 300; a number is never read '
        'from inside another', () {
      expect(readRoutineMinutes('I meditated for 1.5 hours')?.minutes, 90);
      expect(readRoutineMinutes('1,5 saat meditasyon yaptım')?.minutes, 90);
      expect(readRoutineMinutes('1,25 saat yoga')?.minutes, 75);
      expect(readRoutineMinutes('meditated 10.5 minutes')?.minutes, isNull);
      expect(readRoutineMinutes('meditated 1.333 hours')?.minutes, isNull);
      final s = story('I meditated for 1.5 hours');
      final p = proposeAll(kind, s).single;
      expect(p.field('minutes')!.value, const Quantity(90, 'min'));
      expect(spanText(s, p.field('minutes')), '1.5 hours');
    });

    test('R4 a negation, a condition, a goal or another person sets up no '
        'routine', () {
      const sentences = [
        ("I won't meditate every morning", 'en'),
        ('I can’t stretch every evening', 'en'),
        ('I cannot walk every day', 'en'),
        ("I shouldn't meditate every day", 'en'),
        ('every morning I walk without music', 'en'),
        ('if I have time I will walk every evening', 'en'),
        ('vaktim olursa her akşam yürüyüş yapacağım', 'tr'),
        ('my goal is to meditate every day', 'en'),
        ('hedefim her gün meditasyon yapmak', 'tr'),
        ('my wife will walk every morning', 'en'),
        ('she meditates every morning', 'en'),
        ('Ali walks every morning', 'en'),
        ('every morning Ali walks', 'en'),
        ('eşim her sabah yürüyüş yapacak', 'tr'),
      ];
      var reached = 0;
      for (final (text, lang) in sentences) {
        expect(readRoutinePlan(text), isNull, reason: text);
        expect(
          proposeAll(kind, story(text, lang: lang)),
          isEmpty,
          reason: text,
        );
        if (reaches(text, lang)) reached++;
      }
      expect(reached, greaterThanOrEqualTo(6));
      final clean = readRoutinePlan('every morning at 7am I will stretch')!;
      expect((clean.name, clean.time), ('stretch', '07:00'));
    });

    test('R5 a question without "?" gives nothing', () {
      for (final (text, lang) in const [
        ('did I do my walk', 'en'),
        ('did I meditate today', 'en'),
        ('yürüyüşümü yaptım mı', 'tr'),
        ('bugün meditasyon yaptım mı', 'tr'),
        ('Ali yürüyüşünü yaptı mı', 'tr'),
      ]) {
        expect(readRoutineLogs(text), isEmpty, reason: text);
        expect(
          proposeAll(kind, story(text, lang: lang)),
          isEmpty,
          reason: text,
        );
      }
      // Spanish "mi" (my) is no question.
      expect(readRoutineLogs('medité mi rato'), hasLength(1));
    });

    test('R6 frequency only from the words; times kept, never in the name', () {
      final weekend = readRoutinePlan(
        'Hafta sonları her sabah yürüyüş yapacağım',
      )!;
      expect(
        (weekend.frequency, weekend.name),
        (RoutineFrequency.days, 'yürüyüş'),
      );
      expect(weekend.days, [6, 7]);
      final except = readRoutinePlan('every morning except Sunday walk')!;
      expect((except.frequency, except.name), (null, 'walk'));
      final list = readRoutinePlan('every Monday, Wednesday and Friday yoga')!;
      expect((list.frequency, list.name), (RoutineFrequency.days, 'yoga'));
      expect(list.days, [1, 3, 5]);
      final tr = readRoutinePlan(
        'her pazartesi, çarşamba ve cuma yoga yapacağım',
      )!;
      expect(tr.days, [1, 3, 5]);
      expect(tr.name, 'yoga');
      final saat = readRoutinePlan("her sabah saat 7'de yürüyüş yapacağım")!;
      expect((saat.time, saat.name), ('07:00', 'yürüyüş'));
      final am = readRoutinePlan('every morning at 7am stretch')!;
      expect((am.time, am.name), ('07:00', 'stretch'));
      final pm = readRoutinePlan('every evening at 9 pm stretch')!;
      expect(pm.time, '21:00');
      // "at 7": morning or evening? Asked, never dropped.
      final bare = readRoutinePlan('every evening at 7 stretch')!;
      expect(
        (bare.time, bare.timeSpan != null, bare.name),
        (null, true, 'stretch'),
      );
      final s = story('every evening at 7 stretch');
      final p = proposeAll(kind, s).single;
      expect(kind.validate(p, storyContextOf(s, now)), [
        const FieldProblem('time', 'notATime'),
      ]);
      final weekendEn =
          proposeAll(kind, story('every weekend yoga')).single
              as RoutinePlanProposal;
      expect(weekendEn.freq, RoutineFrequency.days);
      expect(weekendEn.dayList, [6, 7]);
      // A one-off day is no routine.
      expect(readRoutinePlan('on monday yoga'), isNull);
    });

    test('R7 a short name never matches a longer other word', () {
      expect(routineSameWord('kosu', 'kosucu'), isFalse);
      expect(routineSameWord('spor', 'sporcu'), isFalse);
      expect(routineSameWord('yuruyusu', 'yuruyusumu'), isTrue);
      expect(routineSameWord('yoga', 'yogayi'), isTrue);
      expect(routineSameWord('meditation', 'meditated'), isTrue);
      final words = readRoutineLogs('koşu bandında yürüdüm').single.words;
      expect(
        matchRoutine(words, const [RoutineRecord(id: 'k', name: 'Koşu')]),
        isNull,
      );
      final spor = readRoutineLogs('sporcu antrenmanı yaptım').single.words;
      expect(
        matchRoutine(spor, const [RoutineRecord(id: 's', name: 'Spor')]),
        isNull,
      );
    });

    test(
      'R8 done and skipped in one part: each clause its own state',
      () async {
        const mine = [
          RoutineRecord(id: 'w', name: 'Evening walk'),
          RoutineRecord(id: 'y', name: 'Yoga'),
          RoutineRecord(id: 'k', name: 'Koşu'),
        ];
        final k2 = RoutineKind(port: _Port(mine));
        // The router may split it; one routed part holding both clauses is
        // read clause by clause.
        final s = story('I skipped my walk and did yoga');
        final ctx = storyContextOf(s, now);
        final ps = k2.propose(
          StoryPart(RoutedPart(s.text, MessageRoute.record, 'en'), 0, 0),
          ctx,
        );
        expect(ps, hasLength(2));
        final a = await k2.prepare(ps[0], owner) as RoutineLogProposal;
        final b = await k2.prepare(ps[1], owner) as RoutineLogProposal;
        expect((a.routineId, a.logState), ('w', RoutineLogState.skipped));
        expect((b.routineId, b.logState), ('y', RoutineLogState.done));
        expect(a.span.of(s.text), 'I skipped my walk');
        expect(b.span.of(s.text), 'did yoga');
        final tr = readRoutineLogs('Yoga yaptım, koşuyu atladım');
        expect(
          [for (final r in tr) '${r.words.join(' ')}:${r.state.name}'],
          ['yoga:done', 'kosuyu:skipped'],
        );
        // Both in one clause: not clear, nothing.
        expect(readRoutineLogs('yogayı atladım yaptım'), isEmpty);
      },
    );
  });
}

int? _minutes(SourcedField? f) {
  final q = f?.value;
  return q is Quantity ? q.value.toInt() : null;
}

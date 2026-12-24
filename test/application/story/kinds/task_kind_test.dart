// L2-081 — tasks and the week plan from chat: open and done apart, the task
// as written, the due day from forward day words read from the story's own
// time, nothing guessed; a done sentence closes the one open task its words
// name. Invented values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/kinds_081.dart';
import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_switch.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// A Tuesday evening.
final now = DateTime(2026, 3, 10, 21);

StoryInput story(String text, {String lang = 'en', DateTime? at}) => StoryInput(
  inputId: 'in-1',
  text: text,
  ownerRef: 'acct:synthetic-a',
  writtenAt: at ?? now,
  appLanguage: lang,
);

List<TaskProposal> proposeAll(TaskKind k, StoryInput input, {DateTime? at}) {
  final ctx = storyContextOf(input, at ?? now);
  return [
    for (final p in ctx.parts)
      if (kindReads(k, p.route))
        for (final x in k.propose(p, ctx)) x as TaskProposal,
  ];
}

class _Port implements TaskStoryPort {
  _Port([this.open = const [], this.saved = const []]);
  final List<TaskRecord> open;
  final List<TaskRecord> saved;
  @override
  Future<List<TaskRecord>> openTasks(String ownerRef) async => open;
  @override
  Future<List<TaskRecord>> openOn(String ownerRef, String day) async => [
    for (final t in saved)
      if (!t.done) t,
  ];
  @override
  Future<List<TaskRecord>> doneOn(String ownerRef, String day) async => [
    for (final t in saved)
      if (t.done) t,
  ];
  @override
  Future<WriteResult> write(
    KindWriteContext c, {
    required String title,
    required TaskState state,
    required String day,
    String? week,
    String? closes,
  }) => throw UnimplementedError();
}

void main() {
  final kind = TaskKind(port: _Port());
  const o = TaskState.open, d = TaskState.done;

  /// (sentence, language, title, state, day)
  const cases = <(String, String, String, TaskState, String)>[
    ('yarın raporu yaz', 'tr', 'raporu yaz', o, '2026-03-11'),
    ('Yarın raporu yazacağım', 'tr', 'raporu yazacağım', o, '2026-03-11'),
    ('cuma annemi ara', 'tr', 'annemi ara', o, '2026-03-13'),
    ('bu hafta sunumu bitir', 'tr', 'sunumu bitir', o, '2026-03-15'),
    ('pazartesi dişçiye git', 'tr', 'dişçiye git', o, '2026-03-16'),
    ('görev: faturayı öde', 'tr', 'faturayı öde', o, '2026-03-10'),
    (
      'yapılacak: kitapları kütüphaneye götür',
      'tr',
      'kitapları kütüphaneye götür',
      o,
      '2026-03-10',
    ),
    ('haftaya cuma vergiyi öde', 'tr', 'vergiyi öde', o, '2026-03-20'),
    ('raporu bitirdim', 'tr', 'raporu', d, '2026-03-10'),
    ('dün raporu bitirdim', 'tr', 'raporu', d, '2026-03-09'),
    ('sunumu tamamladım', 'tr', 'sunumu', d, '2026-03-10'),
    (
      'tomorrow I need to write the report',
      'en',
      'write the report',
      o,
      '2026-03-11',
    ),
    ('I will call mom on Friday', 'en', 'call mom', o, '2026-03-13'),
    (
      'this week: finish the slides',
      'en',
      'finish the slides',
      o,
      '2026-03-15',
    ),
    ('remind me to buy milk tomorrow', 'en', 'buy milk', o, '2026-03-11'),
    ('todo: return the books', 'en', 'return the books', o, '2026-03-10'),
    ('plan for next week: gym on Monday', 'en', 'gym', o, '2026-03-16'),
    (
      'the day after tomorrow I have to renew my passport',
      'en',
      'renew my passport',
      o,
      '2026-03-12',
    ),
    ('I finished the slides', 'en', 'the slides', d, '2026-03-10'),
    ('I completed the tax form', 'en', 'the tax form', d, '2026-03-10'),
    ('yesterday I finished the slides', 'en', 'the slides', d, '2026-03-09'),
    (
      'morgen den Bericht schreiben',
      'de',
      'den Bericht schreiben',
      o,
      '2026-03-11',
    ),
    ('Ich habe den Bericht erledigt', 'de', 'den Bericht', d, '2026-03-10'),
    ('mañana llamar a mamá', 'es', 'llamar a mamá', o, '2026-03-11'),
    ('terminé el informe', 'es', 'el informe', d, '2026-03-10'),
  ];

  test('every case: the task, open or done and the day, each with its own '
      'words', () {
    expect(cases.where((c) => c.$2 == 'tr').length, greaterThanOrEqualTo(10));
    expect(cases.where((c) => c.$2 == 'en').length, greaterThanOrEqualTo(10));
    for (final (text, lang, title, state, day) in cases) {
      final input = story(text, lang: lang);
      final items = proposeStory(input, [kind], now: now);
      expect(items, hasLength(1), reason: text);
      final it = items.single;
      final p = it.proposal as TaskProposal;
      expect(p.titleValue, title, reason: text);
      expect(p.title.span!.of(text), title, reason: text);
      expect(p.taskState, state, reason: text);
      expect(p.state.span, isNotNull, reason: text);
      expect(p.state.span!.of(text).trim(), isNotEmpty, reason: text);
      expect(p.dayValue, day, reason: text);
      for (final f in p.fields) {
        expect(f.hasSource, isTrue, reason: '$text ${f.key}');
      }
      expect(it.problems, isEmpty, reason: text);
      expect(it.verdict.gaps, isEmpty, reason: text);
      expect(it.state, StripItemState.open, reason: text);
    }
  });

  test('this week and next week: the last day of that week, the week kept; '
      'a weekday of a later part keeps the week said before', () {
    final p = proposeAll(kind, story('bu hafta sunumu bitir', lang: 'tr'));
    expect((p.single.dayValue, p.single.week), ('2026-03-15', '2026-W11'));
    final n = proposeAll(kind, story('next week: renew the passport'));
    expect((n.single.dayValue, n.single.week), ('2026-03-22', '2026-W12'));
    final two = proposeAll(
      kind,
      story('plan for next week: gym on Monday, call the dentist on Wednesday'),
    );
    expect(
      [for (final x in two) (x.titleValue, x.dayValue)],
      [('gym', '2026-03-16'), ('call the dentist', '2026-03-18')],
    );
    // A weekday that is today is today, not next week's.
    final tue = proposeAll(kind, story('salı annemi ara', lang: 'tr'));
    expect(tue.single.dayValue, '2026-03-10');
  });

  test('open and done apart: a plan never gives done, a done sentence never '
      'gives open, a question or a negation gives nothing', () {
    for (final (text, lang, _, state, _) in cases) {
      final input = story(text, lang: lang);
      final route = storyContextOf(input, now).parts.single.route;
      final p = proposeAll(kind, input).single;
      if (route == MessageRoute.plan) {
        expect(p.taskState, TaskState.open, reason: text);
      }
      expect(p.taskState, state, reason: text);
    }
    final plan = proposeAll(
      kind,
      story('yarın raporu bitireceğim', lang: 'tr'),
    ).single;
    expect(plan.taskState, TaskState.open);
    for (final (text, lang) in [
      ('raporu yazmadım', 'tr'),
      ('annemi arayayım mı?', 'tr'),
      ('should I call mom?', 'en'),
      ('I did not call mom', 'en'),
      ('I did not finish the slides', 'en'),
      ('sunumu bitirmedim', 'tr'),
    ]) {
      expect(
        proposeStory(story(text, lang: lang), [kind], now: now),
        isEmpty,
        reason: text,
      );
    }
  });

  test('not a task: a past event, money, a bare order, another kind\'s '
      'record', () {
    for (final (text, lang) in [
      ('bugün 5 km koştum', 'tr'),
      ('I walked 5 km today', 'en'),
      ('called mom', 'en'),
      ('yarın markete 500 lira harcayacağım', 'tr'),
      ('tomorrow I will spend 40 dollars on books', 'en'),
      ('dün 2 litre su içtim', 'tr'),
      ('bugün kahve içtim', 'tr'),
    ]) {
      expect(
        proposeStory(story(text, lang: lang), [kind], now: now),
        isEmpty,
        reason: text,
      );
    }
  });

  test('a day the words do not read as one forward day is asked', () {
    for (final (text, lang) in [
      ("3 Nisan'da beyannameyi vereceğim", 'tr'),
      ('yarın veya cuma annemi ara', 'tr'),
      ('next month I will renew the passport', 'en'),
      ('this week or next week: clean the garage', 'en'),
    ]) {
      final it = proposeStory(story(text, lang: lang), [kind], now: now).single;
      final p = it.proposal as TaskProposal;
      expect(p.dayValue, isNull, reason: text);
      expect(it.problems, contains(const FieldProblem('day', 'asked')));
      expect(it.canChoose, isFalse, reason: text);
    }
  });

  test('validator: every invalid value is a problem, never corrected; a fix '
      'is checked again', () {
    final input = story('tomorrow I need to write the report');
    final ctx = storyContextOf(input, now);
    final p = proposeAll(kind, input).single;
    expect(kind.validate(p, ctx), isEmpty);
    List<FieldProblem> v(String key, Object? value) =>
        kind.validate(p.withField(key, value), ctx);
    expect(v('title', ''), [const FieldProblem('title', 'asked')]);
    expect(v('title', 'x' * 121), [const FieldProblem('title', 'tooLong')]);
    expect(v('title', 'x' * 120), isEmpty);
    expect(v('state', 'nope'), [const FieldProblem('state', 'asked')]);
    expect(v('day', '2026-02-30'), [const FieldProblem('day', 'notADay')]);
    expect(v('day', 42), [const FieldProblem('day', 'asked')]);
    // An open task due before the story's day.
    expect(v('day', '2026-03-09'), [const FieldProblem('day', 'past')]);
    expect(v('day', '2026-03-10'), isEmpty);
    // A done task on a day after the story's day.
    final done = p.withField('state', TaskState.done.option);
    expect(kind.validate(done.withField('day', '2026-03-11'), ctx), [
      const FieldProblem('day', 'future'),
    ]);
    expect(kind.validate(done.withField('day', '2026-03-10'), ctx), isEmpty);
    // The fixed value is kept as given and marked confirmed.
    final fixed = p.withField('title', 'Write the report') as TaskProposal;
    expect(fixed.titleValue, 'Write the report');
    expect(fixed.title.conversion, SourceConversion.confirmed);
    expect(fixed.title.span, isNull);
    expect(() => p.withField('other', 1), throwsArgumentError);
  });

  test('the change of day: a story of 23:59 checked after midnight keeps its '
      'day and stays valid', () {
    final late = DateTime(2026, 3, 10, 23, 59);
    final after = DateTime(2026, 3, 11, 0, 1);
    final open = story('bugün raporu yaz', lang: 'tr', at: late);
    final done = story('raporu bitirdim', lang: 'tr', at: late);
    for (final input in [open, done]) {
      // Proposed and checked with the clock already in the next day.
      final it = proposeStory(input, [kind], now: after).single;
      final p = it.proposal as TaskProposal;
      expect(p.dayValue, '2026-03-10', reason: input.text);
      expect(it.problems, isEmpty, reason: input.text);
      expect(
        kind.validate(p, storyContextOf(input, after)),
        isEmpty,
        reason: input.text,
      );
    }
    // "Yarın" of a story of 23:59 is the next day, also after midnight.
    final tomorrow = proposeAll(
      kind,
      story('yarın raporu yaz', lang: 'tr', at: late),
      at: after,
    ).single;
    expect(tomorrow.dayValue, '2026-03-11');
  });

  test('model check: a title not in the words is asked, a state against the '
      'words is not this kind', () {
    final input = story('tomorrow I need to write the report');
    final ok = proposeStory(input, [kind], now: now).single;
    expect(ok.verdict.gaps, isEmpty);
    List<StripItem> model(Map<String, Object?> data, {String type = 'task'}) =>
        proposeStory(
          input,
          [kind],
          now: now,
          modelRows: [
            {'type': type, 'data': data},
          ],
        );
    final other = model({'title': 'call the bank', 'state': 'open'});
    final p = other.single.proposal as TaskProposal;
    expect(p.titleValue, isNull);
    expect(other.single.verdict.gaps.map((g) => g.key), contains('title'));
    expect(other.single.canChoose, isFalse);
    final same = model({'title': 'Write the report', 'state': 'open'}).single;
    final s = same.proposal as TaskProposal;
    expect(s.titleValue, 'write the report');
    expect(s.title.span!.of(input.text), 'write the report');
    expect(s.dayValue, '2026-03-11');
    expect(same.verdict.gaps, isEmpty);
    // "done" for a plan, "open" for a done sentence: not a task row.
    expect(model({'title': 'write the report', 'state': 'done'}), isEmpty);
    final doneIn = story('I finished the slides');
    expect(
      proposeStory(
        doneIn,
        [kind],
        now: now,
        modelRows: [
          {
            'type': 'task',
            'data': {'title': 'the slides', 'state': 'open'},
          },
        ],
      ),
      isEmpty,
    );
    expect(model({'title': 'write the report'}), isEmpty);
    expect(model({'title': 'x', 'state': 'open'}, type: 'note'), isEmpty);
    // toModelRow names every checked field.
    final row = kind.toModelRow(s);
    expect(row.names, {'title': 'write the report'});
    expect(row.dayKey, 'day');
    expect(row.day, DateTime(2026, 3, 11));
    expect(row.checkDay, isFalse);
    final doneRow = kind.toModelRow(proposeAll(kind, doneIn).single);
    expect(doneRow.checkDay, isTrue);
    expect(kind.toModelRow(p).missing, {'title': SourceField.type});
  });

  test('a done task closes the ONE open task its words name', () async {
    TaskRecord open(String id, String title) =>
        TaskRecord(recordId: id, title: title, done: false, day: '2026-03-10');
    Future<TaskProposal> prepared(
      List<TaskRecord> tasks,
      String text, {
      String lang = 'tr',
    }) async {
      final k = TaskKind(port: _Port(tasks));
      final p = proposeAll(k, story(text, lang: lang)).single;
      return await k.prepare(p, 'acct:synthetic-a') as TaskProposal;
    }

    final one = await prepared([
      open('t1', 'raporu yaz'),
      open('t2', 'annemi ara'),
    ], 'raporu bitirdim');
    expect((one.closes, one.closesTitle), ('t1', 'raporu yaz'));
    // Case endings meet: "sunumu" closes "sunum hazırla".
    final ending = await prepared([
      open('t3', 'sunum hazırla'),
    ], 'sunumu tamamladım');
    expect(ending.closes, 't3');
    // The close respects the action: a generic completion or the task's
    // own verb, never another action on the same thing.
    for (final (task, text, closes, lang) in [
      ('raporu yaz', 'raporu yazdım', true, 'tr'),
      ('raporu yaz', 'Raporu gönderdim', false, 'tr'),
      ('maili gönder', 'maili yazdım', false, 'tr'),
      ('maili gönder', 'maili gönderdim', true, 'tr'),
      ('annemi ara', 'annemi aradım', true, 'tr'),
      ('kitapları götür', 'kitapları götürdüm', true, 'tr'),
      ('raporu yazacağım', 'raporu yazdım', true, 'tr'),
      ('Write the report', 'I printed the report', false, 'en'),
      ('Write the report', 'I wrote the report', true, 'en'),
      ('Write the report', 'I finished the report', true, 'en'),
      ('den Bericht schreiben', 'Ich habe den Bericht geschrieben', true, 'de'),
      ('den Bericht schreiben', 'Ich habe den Bericht geschickt', false, 'de'),
      ('llamar a Juan', 'llamé a Juan', true, 'es'),
    ]) {
      final p = await prepared([open('t9', task)], text, lang: lang);
      expect(p.closes, closes ? 't9' : isNull, reason: '$task / $text');
    }
    // Two open tasks fit: it closes none (a done task of its own).
    final two = await prepared([
      open('t1', 'raporu yaz'),
      open('t4', 'raporu gönder'),
    ], 'raporu bitirdim');
    expect(two.closes, isNull);
    // No open task fits.
    final none = await prepared([open('t2', 'annemi ara')], 'raporu bitirdim');
    expect(none.closes, isNull);
    // An open proposal never closes anything.
    final plan = await prepared([open('t1', 'raporu yaz')], 'yarın raporu yaz');
    expect(plan.closes, isNull);
    // A fix of the title drops the closed task until prepared again.
    expect((one.withField('title', 'annemi') as TaskProposal).closes, isNull);
    // Without a port nothing is closed.
    final bare = TaskKind();
    final p = proposeAll(bare, story('raporu bitirdim', lang: 'tr')).single;
    expect(
      ((await bare.prepare(p, 'acct:synthetic-a')) as TaskProposal).closes,
      isNull,
    );
    expect(taskWordsMeet(const {}, const {'rapor'}), isFalse);
    expect(taskWordsMeet(const {'ab'}, const {'abc'}), isFalse);
  });

  test('told twice: a saved task of the same name, state and day is the '
      'same; a done one closing an open task is not', () async {
    const savedOpen = TaskRecord(
      recordId: 't1',
      title: 'Raporu yaz',
      done: false,
      day: '2026-03-11',
    );
    final k = TaskKind(port: _Port(const [], const [savedOpen]));
    final p = proposeAll(k, story('yarın raporu yaz', lang: 'tr')).single;
    expect(await k.existingOn('acct:synthetic-a', '2026-03-11'), [savedOpen]);
    expect(await k.existingOn('acct:synthetic-a', '2026-03-12'), isEmpty);
    expect(k.same(p, savedOpen), isTrue);
    expect(k.same(p.withField('day', '2026-03-12'), savedOpen), isFalse);
    final done = proposeAll(k, story('raporu bitirdim', lang: 'tr')).single;
    expect(k.same(done, savedOpen), isFalse);
    expect(k.same(done.closing('t1', 'Raporu yaz'), savedOpen), isFalse);
    final again = proposeAll(k, story('Yarın raporu yaz', lang: 'tr')).single;
    expect(k.sameProposal(p, again), isTrue);
    expect(k.sameProposal(p, done), isFalse);
    expect(await TaskKind().existingOn('acct:synthetic-a', '2026-03-11'), []);
  });

  test('two tasks in one story are two items', () {
    final items = proposeStory(
      story('Yarın raporu yaz ve cuma annemi ara', lang: 'tr'),
      [kind],
      now: now,
    );
    expect(
      [
        for (final i in items)
          (
            (i.proposal as TaskProposal).titleValue,
            i.proposal.field('day')!.value,
          ),
      ],
      [('raporu yaz', '2026-03-11'), ('annemi ara', '2026-03-13')],
    );
  });

  test('replaces nothing, reads plan and record parts only', () {
    expect(kind.replaces, isEmpty);
    expect(kind.routes, {MessageRoute.plan, MessageRoute.record});
    expect(kindReads(kind, MessageRoute.question), isFalse);
    expect(kindReads(kind, MessageRoute.negation), isFalse);
    expect(
      readTask('raporu yaz', MessageRoute.question, DateTime(2026, 3, 10)),
      isNull,
    );
  });

  test('off: the registry gives the kind to nobody', () {
    expect(TaskKind().release, KindRelease.off);
    expect(kinds081().single, isA<TaskKind>());
    expect(kinds081().single.release, KindRelease.off);
    final live = StoryKinds.liveFrom(sliceOn: true, listed: kinds081);
    expect(live.all, isEmpty);
    expect(kStorySlice, isFalse);
    expect(StoryKinds.forTest([TaskKind()]).byId('task'), isNotNull);
  });

  test('a part not found in the story gives no task; a model row without '
      'a number is placed by its title', () {
    final input = story('tomorrow I need to write the report');
    final ctx = storyContextOf(input, now);
    final part = ctx.parts.first;
    expect(kind.propose(StoryPart(part.part, part.index, -1), ctx), isEmpty);
    Map<String, Object?> row(String title) => {
      'type': 'task',
      'data': {'title': title, 'state': 'open'},
    };
    final placed = kind.fromModel(row('write the report'), -1, ctx);
    expect((placed! as TaskProposal).partIndex, 0);
    // Two task parts and a title in neither: no part is guessed.
    final two = storyContextOf(
      story('Yarın raporu yaz ve cuma annemi ara', lang: 'tr'),
      now,
    );
    expect(kind.fromModel(row('call the bank'), -1, two), isNull);
    final second = kind.fromModel(row('annemi ara'), -1, two) as TaskProposal;
    expect(second.partIndex, 1);
    expect(second.titleValue, 'annemi ara');
  });

  group('review round 1', () {
    TaskProposal? one(String text, {String lang = 'tr'}) {
      final all = proposeAll(kind, story(text, lang: lang));
      return all.isEmpty ? null : all.single;
    }

    test('R1 only the person\'s own to-do: no wish, goal, condition, regret, '
        'forecast or other person\'s action', () {
      for (final (text, lang) in [
        ('Yarın yağmur yağacak', 'tr'),
        ('Annem yarın gelecek', 'tr'),
        ('I should have called mom', 'en'),
        ('If it rains I will stay home', 'en'),
        ('Eğer yağmur yağarsa evde kalacağım', 'tr'),
        ('My goal is 10000 steps a day', 'en'),
        ('Haftaya 70 kiloya inmek istiyorum', 'tr'),
        ('I want to learn French next week', 'en'),
        ('Tomorrow will be sunny', 'en'),
        ('call mom if it rains', 'en'),
        ('Hedefim: her gün kitap oku', 'tr'),
        ('yağmur yağarsa annemi ara', 'tr'),
      ]) {
        expect(one(text, lang: lang), isNull, reason: text);
      }
      for (final (text, lang, title) in [
        ('raporu yazmam lazım', 'tr', 'raporu yazmam'),
        ('raporu yazmalıyım', 'tr', 'raporu yazmalıyım'),
        ("I'll call mom tomorrow", 'en', 'call mom'),
        ('I have to call the bank', 'en', 'call the bank'),
        ('I should call the bank', 'en', 'call the bank'),
        ('Yarın annemi arayacağım', 'tr', 'annemi arayacağım'),
      ]) {
        final p = one(text, lang: lang);
        expect(p?.titleValue, title, reason: text);
        expect(p?.taskState, TaskState.open, reason: text);
      }
    });

    test('R2 done only as the person\'s own completion', () {
      for (final (text, lang) in [
        ('Deterjan bitti', 'tr'),
        ('Maç bitti', 'tr'),
        ('Okul bitti', 'tr'),
        ("I'm done for today", 'en'),
        ('I finished it', 'en'),
        ("I'm done", 'en'),
        ('Ali finished the report', 'en'),
        ('The meeting is over', 'en'),
      ]) {
        expect(one(text, lang: lang), isNull, reason: text);
      }
      for (final (text, lang, title) in [
        ('tamamladim raporu', 'tr', 'raporu'),
        ('raporu bitirdim', 'tr', 'raporu'),
        ('yapıldı: kitapları geri götür', 'tr', 'kitapları geri götür'),
        ('done: return the books', 'en', 'return the books'),
        ("I'm done with the slides", 'en', 'the slides'),
      ]) {
        final p = one(text, lang: lang);
        expect(p?.titleValue, title, reason: text);
        expect(p?.taskState, TaskState.done, reason: text);
      }
    });

    test(
      'R3 a close needs the same thing, nothing missing and nothing more',
      () {
        bool meets(String done, String open) =>
            taskWordsMeet(taskWords(done), taskWords(open));
        expect(meets('the car wash', 'wash the carpet'), isFalse);
        expect(meets('Yemek', 'yemek siparişi ver'), isFalse);
        expect(meets('raporu', 'raporu yaz'), isTrue);
        expect(meets('the report', 'write the report'), isTrue);
        expect(meets('sunumu', 'sunum hazırla'), isTrue);
        expect(meets('the report and the slides', 'write the report'), isFalse);
        expect(meets('car', 'carpet'), isFalse);
      },
    );

    test('R3 R13 prepare: the car wash and the meal close nothing; "raporu '
        'bitirdim ve gönderdim" closes the report', () async {
      TaskRecord open(String id, String title) => TaskRecord(
        recordId: id,
        title: title,
        done: false,
        day: '2026-03-10',
      );
      Future<TaskProposal> prepared(
        List<TaskRecord> tasks,
        String text, {
        String lang = 'tr',
      }) async {
        final k = TaskKind(port: _Port(tasks));
        final p = proposeAll(k, story(text, lang: lang)).single;
        return await k.prepare(p, 'acct:synthetic-a') as TaskProposal;
      }

      expect(
        (await prepared(
          [open('t1', 'wash the carpet')],
          'I finished the car wash',
          lang: 'en',
        )).closes,
        isNull,
      );
      expect(
        (await prepared([
          open('t2', 'yemek siparişi ver'),
        ], 'Yemek yaptım')).closes,
        isNull,
      );
      final both = await prepared([
        open('t3', 'raporu yaz'),
      ], 'raporu bitirdim ve gönderdim');
      expect(both.titleValue, 'raporu');
      expect(both.closes, 't3');
    });

    test(
      'R4 the closed task is shown, and clearing it closes nothing',
      () async {
        final k = TaskKind(
          port: _Port(const [
            TaskRecord(
              recordId: 't1',
              title: 'raporu yaz',
              done: false,
              day: '2026-03-10',
            ),
          ]),
        );
        final p0 = proposeAll(k, story('raporu bitirdim', lang: 'tr')).single;
        expect(p0.field('closes'), isNull);
        final p = await k.prepare(p0, 'acct:synthetic-a') as TaskProposal;
        final f = p.field('closes')!;
        expect(
          (f.value, f.span, f.conversion),
          ('raporu yaz', null, SourceConversion.confirmed),
        );
        expect(f.hasSource, isTrue);
        expect(p.toJson()['closes'], 't1');
        expect(p.toJson()['closesTitle'], 'raporu yaz');
        final cleared = p.withField('closes', null) as TaskProposal;
        expect(cleared.closes, isNull);
        expect(cleared.field('closes'), isNull);
        expect((p.withField('closes', 'başka') as TaskProposal).closes, isNull);
        expect(identical(p.withField('closes', 'raporu yaz'), p), isTrue);
      },
    );

    test('R6 "bu haftaya" is this week; "bu hafta sonu" is this Sunday', () {
      final w = one('bu haftaya raporu bitir')!;
      expect(
        (w.dayValue, w.week, w.titleValue),
        ('2026-03-15', '2026-W11', 'raporu bitir'),
      );
      final end = one('bu hafta sonu annemi ara')!;
      expect((end.dayValue, end.titleValue), ('2026-03-15', 'annemi ara'));
      expect(end.day.span!.of('bu hafta sonu annemi ara'), 'bu hafta sonu');
      final next = one('next weekend clean the garage', lang: 'en')!;
      expect(next.dayValue, '2026-03-22');
    });

    test('R7 a date the reader cannot place beside a weekday is asked', () {
      for (final (text, lang) in [
        ('3 Nisan cuma vergiyi öde', 'tr'),
        ('next month on Monday renew the passport', 'en'),
        ("3 Nisan'da beyannameyi vereceğim", 'tr'),
      ]) {
        final p = one(text, lang: lang)!;
        expect(p.dayValue, isNull, reason: text);
        expect(p.week, isNull, reason: text);
        expect(p.titleValue!.contains('3'), isFalse, reason: text);
      }
    });

    test('R8 a week is carried only to a later weekday', () {
      final a = proposeAll(
        kind,
        story('Haftaya tatile gideceğim. Yarın annemi ara.', lang: 'tr'),
      );
      expect(a.last.titleValue, 'annemi ara');
      expect(a.last.dayValue, '2026-03-11');
      final b = proposeAll(
        kind,
        story('Bu hafta çok yoğun. Annemi arayacağım.', lang: 'tr'),
      );
      final t = b.single;
      expect((t.dayValue, t.week, t.day.span), ('2026-03-10', null, null));
    });

    test('R9 the model path has the rule path\'s filters', () {
      Proposal? model(String text, Map<String, Object?> data) {
        final ctx = storyContextOf(story(text, lang: 'en'), now);
        return kind.fromModel({'type': 'task', 'data': data}, -1, ctx);
      }

      expect(
        model('tomorrow I will spend 40 dollars on books', {
          'title': 'spend 40 dollars on books',
          'state': 'open',
        }),
        isNull,
      );
      expect(
        model('I finished a 5 km run today', {
          'title': 'a 5 km run',
          'state': 'done',
        }),
        isNull,
      );
      expect(
        model('If it rains I will stay home', {
          'title': 'stay home',
          'state': 'open',
        }),
        isNull,
      );
      final ctx = storyContextOf(
        story('tomorrow I need to write the report'),
        now,
      );
      final port =
          kind.fromModel(
                {
                  'type': 'task',
                  'data': {'title': 'port', 'state': 'open'},
                },
                0,
                ctx,
              )
              as TaskProposal;
      expect(port.titleValue, isNull);
    });

    test('R10 a day set by hand drops the week; a day outside the week is a '
        'problem', () {
      final input = story('bu hafta sunumu bitir', lang: 'tr');
      final ctx = storyContextOf(input, now);
      final p = proposeAll(kind, input).single;
      expect(p.week, '2026-W11');
      final moved = p.withField('day', '2026-03-22') as TaskProposal;
      expect(moved.week, isNull);
      expect(kind.validate(moved, ctx), isEmpty);
      final kept = TaskProposal(
        partIndex: p.partIndex,
        span: p.span,
        title: p.title,
        state: p.state,
        day: moved.day,
        writtenAt: p.writtenAt,
        week: '2026-W11',
      );
      expect(kind.validate(kept, ctx), [const FieldProblem('day', 'week')]);
    });

    test('R11 the day span holds every word that decides the day', () {
      const tr = 'haftaya cuma vergiyi öde';
      expect(one(tr)!.day.span!.of(tr), 'haftaya cuma');
      const en = 'next week on Monday call the bank';
      expect(one(en, lang: 'en')!.day.span!.of(en), 'next week on Monday');
    });

    test('R12 a past-looking word inside the clause is no past verb', () {
      for (final (text, title) in [
        ('bugün sütü al', 'sütü al'),
        ('cuma toplantı notlarını gönder', 'toplantı notlarını gönder'),
        ('bugün kedi maması al', 'kedi maması al'),
      ]) {
        expect(one(text)?.titleValue, title, reason: text);
      }
    });

    test('R13 day words inside the task are not its name', () {
      const text = 'raporu yarın yaz';
      final it = proposeStory(story(text, lang: 'tr'), [kind], now: now).single;
      final p = it.proposal as TaskProposal;
      expect(p.titleValue, 'raporu yaz');
      expect(p.title.span!.of(text), 'raporu yarın yaz');
      expect(p.dayValue, '2026-03-11');
      expect(it.verdict.gaps, isEmpty);
      expect(kind.toModelRow(p).names, {'title': 'raporu', 'title.1': 'yaz'});
    });

    test('R14 the ISO week from the calendar day only', () {
      expect(taskWeekOf(DateTime(2026, 3, 10)), '2026-W11');
      expect(taskWeekOf(DateTime(2026, 3, 29, 23, 30)), '2026-W13');
      expect(taskWeekOf(DateTime(2026, 1, 1)), '2026-W01');
      expect(taskWeekOf(DateTime(2027, 1, 1)), '2026-W53');
      expect(taskWeekOf(DateTime(2024, 12, 30)), '2025-W01');
      expect(taskWeekOf(DateTime.utc(2026, 10, 25)), '2026-W43');
    });

    test('R15 Turkish I folding only in Turkish', () {
      expect(taskLower('Invoice'), 'invoice');
      expect(taskLower('Invoice', tr: true), 'ınvoice');
      final ctx = storyContextOf(story('Invoice the client tomorrow'), now);
      final p =
          kind.fromModel(
                {
                  'type': 'task',
                  'data': {'title': 'invoice the client', 'state': 'open'},
                },
                -1,
                ctx,
              )
              as TaskProposal;
      expect(p.titleValue, 'Invoice the client');
    });

    test('R16 a done sentence holding another kind\'s record is no task; '
        'done words count only on the record route', () {
      expect(one('I finished my coffee', lang: 'en'), isNull);
      expect(
        one('I finished the report', lang: 'en')?.titleValue,
        'the report',
      );
      final plan = readTask(
        'raporu bitirdim',
        MessageRoute.plan,
        DateTime(2026, 3, 10),
        language: 'tr',
      );
      expect(plan?.state, isNot(TaskState.done));
      final record = readTask(
        'raporu bitirdim',
        MessageRoute.record,
        DateTime(2026, 3, 10),
        language: 'tr',
      );
      expect(record?.state, TaskState.done);
    });
  });

  group('review round 2', () {
    TaskProposal? one(String text, {String lang = 'tr', DateTime? at}) {
      final all = proposeAll(
        kind,
        story(text, lang: lang, at: at),
        at: at,
      );
      return all.isEmpty ? null : all.single;
    }

    test('R2-1 a negated plan is no task', () {
      for (final (text, lang) in [
        ('I will not call mom tomorrow', 'en'),
        ("I'll never call him again", 'en'),
        ("I won't call the bank tomorrow", 'en'),
        ('Yarın raporu yazmayacağım', 'tr'),
        ("Yarın Ahmet'i aramayacağım", 'tr'),
        ('Tatlı yememeliyim', 'tr'),
        ('Bir daha kahve içmemeliyim', 'tr'),
        ('Ich werde morgen nicht arbeiten', 'de'),
        ('Ich werde morgen keinen Kuchen kaufen', 'de'),
        ('Mañana nunca voy a llamar a Juan', 'es'),
      ]) {
        expect(one(text, lang: lang), isNull, reason: text);
      }
      // A plain plan and "don't forget to" stay tasks.
      expect(
        one("don't forget to call mom tomorrow", lang: 'en')?.titleValue,
        'call mom',
      );
      expect(one('Yarın raporu yazacağım')?.titleValue, 'raporu yazacağım');
      expect(one('namaz kılacağım')?.titleValue, 'namaz kılacağım');
    });

    test('R2-2 a modal before a state is no task', () {
      for (final (text, lang) in [
        ('I will be late tomorrow', 'en'),
        ("I'll be in Berlin next week", 'en'),
        ('I need to stay home tomorrow', 'en'),
        ('Yarın evde olacağım', 'tr'),
        ('Yarın işte geç kalacağım', 'tr'),
        ('Ich werde morgen zu Hause sein', 'de'),
        ('Mañana voy a estar en casa', 'es'),
      ]) {
        expect(one(text, lang: lang), isNull, reason: text);
      }
      // An action after the modal stays a task.
      expect(
        one('I will book the flight tomorrow', lang: 'en')?.titleValue,
        'book the flight',
      );
      expect(
        one('Yarın raporu oluşturacağım')?.titleValue,
        'raporu oluşturacağım',
      );
      expect(one('Yarın erken kalkacağım')?.titleValue, 'erken kalkacağım');
    });

    test('R2-3 a Turkish condition in any form is no task; each stop word '
        'stops its own sentence', () {
      for (final text in [
        'Yağmur yağmazsa yürüyüşe git',
        'Maaş yattıysa kirayı öde',
        'Toplantı bittiyse raporu gönder',
        'Kargo geldiyse paketi aç',
      ]) {
        expect(one(text), isNull, reason: text);
      }
      // Each sentence below is a task but for its one word.
      for (final (text, lang) in [
        ('Eğer müsaitsem yarın annemi ara', 'tr'),
        ('yağmur yağarsa annemi ara', 'tr'),
        ('todo: want to learn French', 'en'),
        ('Call mom every day is my goal', 'en'),
        ('görev: kilo vermek istiyorum', 'tr'),
        ('Hedefim: her gün kitap oku', 'tr'),
      ]) {
        expect(one(text, lang: lang), isNull, reason: text);
      }
    });

    test('R2-4 a past form without a subject is never an open task', () {
      for (final (text, lang) in [
        ('Heute den Bericht geschrieben', 'de'),
        ('Heute das Auto gewaschen', 'de'),
        ('Heute die Wohnung geputzt', 'de'),
        ('Gestern den Bericht schreiben', 'de'),
        ('Ayer fui al cine', 'es'),
        ('Anoche ver una película', 'es'),
        ('Hoy hice la compra', 'es'),
      ]) {
        expect(
          one(text, lang: lang)?.taskState,
          isNot(TaskState.open),
          reason: text,
        );
      }
      expect(
        one('morgen das Auto waschen', lang: 'de')?.titleValue,
        'das Auto waschen',
      );
      expect(one('mañana ver a Juan', lang: 'es')?.titleValue, 'ver a Juan');
    });

    test('R2-5 a word that is a noun and a verb is an order only on the plan '
        'route or after a list mark', () {
      for (final text in [
        'Order arrived today',
        'Study group was cancelled today',
        'Read two chapters today',
        'Mail came today',
        'Book club was fun today',
      ]) {
        expect(one(text, lang: 'en'), isNull, reason: text);
      }
      for (final (text, title) in [
        ('read two chapters tomorrow', 'read two chapters'),
        ('order the cake tomorrow', 'order the cake'),
        ('todo: read two chapters', 'read two chapters'),
        ('call mom today', 'call mom'),
      ]) {
        expect(one(text, lang: 'en')?.titleValue, title, reason: text);
      }
    });

    test('R2-9 "next <weekday>" on that weekday is the same weekday next '
        'week, in every language', () {
      final monday = DateTime(2026, 12, 21, 10);
      for (final (text, lang, title) in [
        ('gelecek pazartesi dişçiye git', 'tr', 'dişçiye git'),
        ('önümüzdeki pazartesi dişçiye git', 'tr', 'dişçiye git'),
        ('haftaya pazartesi dişçiye git', 'tr', 'dişçiye git'),
        (
          'nächsten Montag den Bericht schreiben',
          'de',
          'den Bericht schreiben',
        ),
        ('el próximo lunes llamar a mamá', 'es', 'llamar a mamá'),
        ('next monday call mom', 'en', 'call mom'),
      ]) {
        final p = one(text, lang: lang, at: monday);
        expect(
          (p?.titleValue, p?.dayValue),
          (title, '2026-12-28'),
          reason: text,
        );
      }
      // A bare weekday on its own day is that day.
      expect(one('pazartesi dişçiye git', at: monday)?.dayValue, '2026-12-21');
    });

    test('R2-10 another person\'s action after "dass" and an order under a '
        'condition in an earlier part are no task', () {
      for (final (text, lang) in [
        ('Ich habe gehört, dass Anna morgen den Bericht schreiben muss', 'de'),
        ('Ich habe gehört dass Anna den Bericht erledigt hat', 'de'),
        ('Ich habe gehört, dass der Bericht erledigt ist', 'de'),
        ('If it rains tomorrow, call mom', 'en'),
        ('Call mom, if it rains', 'en'),
        ('Wenn es morgen regnet, Mama anrufen', 'de'),
        ('Si llueve mañana, llamar a mamá', 'es'),
      ]) {
        final ctx = storyContextOf(story(text, lang: lang), now);
        expect(ctx.parts, isNotEmpty, reason: text);
        expect(one(text, lang: lang), isNull, reason: text);
      }
      // A condition in another sentence keeps an order of its own.
      final all = proposeAll(
        kind,
        story('Buy milk tomorrow. If it rains, take the umbrella.'),
      );
      expect([for (final p in all) p.titleValue], ['Buy milk']);
    });
  });
}

// L2-069 — category and plan from chat: the category's name and the plan's
// category, cadence and words come from the person's sentence (each with its
// span); the owner's names are the dictionary, so no category is doubled and a
// plan names only an existing one; nothing is guessed.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/category_kind.dart';
import 'package:lifeos/application/story/kinds/kinds_069.dart';
import 'package:lifeos/application/story/kinds/plan_kind.dart';
import 'package:lifeos/application/story/kinds/tracker_kind.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

class _Port implements CategoryStoryPort, PlanStoryPort {
  _Port([this.known = const [], this.known2 = const []]);
  List<KnownTracker>? known;
  List<KnownPlan>? known2;
  bool throws = false;
  int limit = 5;
  final writes = <String>[];

  @override
  List<KnownTracker>? existing(String ownerRef) {
    if (throws) throw StateError('closed');
    return known;
  }

  @override
  List<KnownTracker>? categories(String ownerRef) => existing(ownerRef);

  @override
  List<KnownPlan>? plans(String ownerRef) {
    if (throws) throw StateError('closed');
    return known2;
  }

  @override
  bool allowsAnother(int activeNow) => activeNow < limit;

  WriteResult answer = const WriteResult(
    status: WriteStatus.applied,
    journalId: 'j-1',
  );

  @override
  Future<WriteResult> writeCategory(
    KindWriteContext c, {
    required String title,
  }) async {
    writes.add('category:$title');
    return answer;
  }

  @override
  Future<WriteResult> writePlan(
    KindWriteContext c, {
    required String trackerId,
    required String cadence,
    required String title,
  }) async {
    writes.add('plan:$trackerId:$cadence:$title');
    return answer;
  }
}

final now = DateTime(2026, 3, 10, 21);

/// The kinds' writers here call their port, never the gate itself.
class _NoGate implements JournaledWriter {
  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

KindWriteContext writeContext() => KindWriteContext(
  key: 'k-1',
  recordId: 'in-1:0:0',
  ownerRef: 'acct:synthetic-a',
  source: WriteSource.chat,
  occurredAt: now,
  gate: _NoGate(),
);
const owner = 'acct:synthetic-a';

StoryInput story(String text, {String lang = 'en'}) => StoryInput(
  inputId: 'in-1',
  text: text,
  ownerRef: owner,
  writtenAt: now,
  appLanguage: lang,
);

List<Proposal> proposeAll(StoryKind k, StoryInput input) {
  final ctx = storyContextOf(input, now);
  return [
    for (final p in ctx.parts)
      if (kindReads(k, p.route)) ...k.propose(p, ctx),
  ];
}

String said(StoryInput input, SourcedField f) =>
    input.text.substring(f.span!.start, f.span!.end);

const reading = KnownTracker(id: 't-read', title: 'Reading', unit: 'pages');
const meditasyon = KnownTracker(
  id: 't-med',
  title: 'Meditasyon',
  unit: '',
  yesNo: true,
);
const okuma = KnownTracker(id: 't-oku', title: 'okuma', unit: 'sayfa');
const readingList = KnownTracker(
  id: 't-rl',
  title: 'reading list',
  unit: '',
  yesNo: true,
);
const car = KnownTracker(id: 't-car', title: 'car', unit: '', yesNo: true);
const oldOne = KnownTracker(
  id: 't-old',
  title: 'running',
  unit: 'km',
  archived: true,
);

void main() {
  group('category', () {
    final port = _Port([reading, meditasyon]);
    final kind = CategoryKind(port: port);

    /// (sentence, language, name)
    const cases = <(String, String, String)>[
      ('new category: gratitude', 'en', 'gratitude'),
      ('add a category called journaling', 'en', 'journaling'),
      ('add category stretching', 'en', 'stretching'),
      ('create a new category named cold shower', 'en', 'cold shower'),
      ('yeni kategori: şükür', 'tr', 'şükür'),
      ('kategori ekle: soğuk duş', 'tr', 'soğuk duş'),
      ('günlük yazma kategorisi ekle', 'tr', 'günlük yazma'),
      ('lütfen esneme adında bir kategori oluştur', 'tr', 'esneme'),
      ('yeni kategori ekle: okuma', 'tr', 'okuma'),
      ('yeni bir kategori oluştur: yoga', 'tr', 'yoga'),
      ('yeni kategori aç: spor', 'tr', 'spor'),
      ('şimdi yürüyüş kategorisi ekle', 'tr', 'yürüyüş'),
      ('I want a new category for drawing', 'en', 'drawing'),
      ('yeni bir kategori eklemek istiyorum: yüzme', 'tr', 'yüzme'),
      ('yeni kategori açmak istiyorum: spor', 'tr', 'spor'),
      ('yeni kategori: güve', 'tr', 'güve'),
      ('Sağlık için yeni kategori ekle', 'tr', 'Sağlık'),
      ('ben de dans kategorisi ekle', 'tr', 'dans'),
      ('yeni kategori: açık hava', 'tr', 'açık hava'),
      ('yeni kategori açık hava', 'tr', 'açık hava'),
    ];
    for (final (s, lang, name) in cases) {
      test('$lang: "$s" gives "$name", from its own words', () {
        final input = story(s, lang: lang);
        final ps = proposeAll(kind, input).cast<CategoryProposal>();
        expect(ps, hasLength(1), reason: s);
        final p = ps.single;
        expect(p.titleValue, name);
        expect(said(input, p.title), name);
        expect(p.title.hasSource, isTrue);
        final ctx = storyContextOf(input, now);
        expect(kind.validate(p, ctx), isEmpty);
      });
    }

    test('words that start no category give nothing', () {
      for (final s in const [
        'I read 20 pages',
        'category theory is hard',
        'new categories: reading',
        'yeni kategoriler: yoga',
        'yeni kategori ekle',
        'yeni kategori ekledim',
        'kategori ekleyelim',
        'yeni kategori açtım',
        'yeni kategori eklemek istiyorum',
        'track my weight in kg',
        'bugün kategori yok',
      ]) {
        expect(proposeAll(kind, story(s)), isEmpty, reason: s);
      }
    });

    test('a name the owner has (any case, Turkish I) is never doubled', () {
      for (final (s, lang) in const [
        ('new category: reading', 'en'),
        ('new category: READING', 'en'),
        ('yeni kategori: MEDİTASYON', 'tr'),
        ('meditasyon kategorisi ekle', 'tr'),
      ]) {
        final input = story(s, lang: lang);
        final p = proposeAll(kind, input).single;
        expect(
          kind.validate(p, storyContextOf(input, now)),
          contains(const FieldProblem('title', 'exists')),
          reason: s,
        );
      }
    });

    test('unread store and the product limit are problems', () {
      final input = story('new category: gratitude');
      final p = proposeAll(kind, input).single;
      final ctx = storyContextOf(input, now);
      port.throws = true;
      expect(
        kind.validate(p, ctx),
        contains(const FieldProblem('title', 'unchecked')),
      );
      port.throws = false;
      port.limit = 2;
      expect(
        kind.validate(p, ctx),
        contains(const FieldProblem('title', 'limit')),
      );
      port.limit = 5;
    });

    test('a fixed name is confirmed; an empty or long one is asked', () {
      final input = story('new category: gratitude');
      final p = proposeAll(kind, input).single as CategoryProposal;
      final ctx = storyContextOf(input, now);
      final fixed = p.withField('title', 'thanks') as CategoryProposal;
      expect(fixed.titleValue, 'thanks');
      expect(fixed.title.conversion, SourceConversion.confirmed);
      expect(
        kind.validate(p.withField('title', ''), ctx),
        contains(const FieldProblem('title', 'asked')),
      );
      expect(
        kind.validate(p.withField('title', 'x' * 61), ctx),
        contains(const FieldProblem('title', 'tooLong')),
      );
      expect(() => p.withField('unit', 'x'), throwsArgumentError);
      expect(p.toJson(), containsPair('title', 'gratitude'));
      expect(kind.toModelRow(p).values, isEmpty);
      expect(kind.fromModel(const {}, 0, ctx), isNull);
    });

    test('writer: one write; same name made meanwhile refused', () async {
      final w = _Port([reading]);
      final writer = CategoryWriter(w);
      final input = story('new category: gratitude');
      final p = proposeAll(CategoryKind(port: w), input).single;
      final c = writeContext();
      final r = await writer.write(p, c);
      expect(r.status, StoryWriteStatus.applied);
      expect(w.writes, ['category:gratitude']);
      w.known = [
        reading,
        const KnownTracker(id: 'x', title: 'Gratitude', unit: ''),
      ];
      final again = await writer.write(p, c);
      expect(again.status, StoryWriteStatus.rejected);
      expect(again.error, 'exists');
      expect(w.writes, hasLength(1));
      w.known = null;
      final unread = await writer.write(p, c);
      expect(unread.status, StoryWriteStatus.failed);
      expect(unread.keySpent, isFalse);
      expect(
        (await CategoryWriter().write(p, c)).status,
        StoryWriteStatus.noGate,
      );
    });

    test('count: active yes/no categories only', () async {
      final w = _Port([reading, meditasyon, car, oldOne]);
      final t = CategoryKind(port: w).totals.single;
      expect(t.key, 'categories.active');
      expect(
        await t.read(const TotalQuery(ownerRef: owner, day: '2026-03-10')),
        {'count': 2},
      );
      w.known = null;
      expect(
        await t.read(const TotalQuery(ownerRef: owner, day: '2026-03-10')),
        isEmpty,
      );
    });
  });

  group('plan', () {
    final port = _Port([reading, meditasyon, okuma, readingList, car, oldOne]);
    final kind = PlanKind(port: port);

    /// (sentence, language, category, cadence, words)
    const cases = <(String, String, String?, String?, String?)>[
      (
        'weekly plan for reading: finish one book',
        'en',
        'Reading',
        'weekly',
        'finish one book',
      ),
      (
        'add a daily plan to meditasyon: ten minutes before bed',
        'en',
        'Meditasyon',
        'daily',
        'ten minutes before bed',
      ),
      (
        'okuma için haftalık plan: bir kitap bitir',
        'tr',
        'okuma',
        'weekly',
        'bir kitap bitir',
      ),
      (
        'okumaya aylık plan ekle: iki kitap',
        'tr',
        'okuma',
        'monthly',
        'iki kitap',
      ),
      (
        'meditasyonun her gün planı: on dakika.',
        'tr',
        'Meditasyon',
        'daily',
        'on dakika',
      ),
      (
        'monthly plan for my reading list: clear three items',
        'en',
        'reading list',
        'monthly',
        'clear three items',
      ),
      // No cadence said: asked, never daily by default.
      ('plan for reading: one chapter', 'en', 'Reading', null, 'one chapter'),
      // A name the owner does not have: asked, never created.
      ('weekly plan for chess: one game', 'en', null, 'weekly', 'one game'),
      // An archived one is not in the dictionary.
      ('weekly plan for running: 3 runs', 'en', null, 'weekly', '3 runs'),
      // "cardio" is no "car".
      (
        'weekly plan for cardio: 3 sessions',
        'en',
        null,
        'weekly',
        '3 sessions',
      ),
      // No colon: the plan's words are asked.
      ('yearly plan for reading', 'en', 'Reading', 'yearly', null),
    ];
    for (final (s, lang, cat, cad, words) in cases) {
      test('$lang: "$s"', () {
        final input = story(s, lang: lang);
        final ps = proposeAll(kind, input).cast<PlanProposal>();
        expect(ps, hasLength(1), reason: s);
        final p = ps.single;
        expect(p.categoryValue, cat);
        expect(p.cadenceValue, cad);
        expect(p.titleValue, words);
        for (final f in p.fields) {
          expect(f.hasSource, isTrue, reason: f.key);
        }
        if (words != null) expect(said(input, p.title), words);
        final problems = kind.validate(p, storyContextOf(input, now));
        expect(
          problems.contains(const FieldProblem('category', 'asked')),
          cat == null,
        );
        expect(
          problems.contains(const FieldProblem('cadence', 'asked')),
          cad == null,
        );
        expect(
          problems.contains(const FieldProblem('title', 'asked')),
          words == null,
        );
        if (cat != null && cad != null && words != null) {
          expect(problems, isEmpty);
        }
      });
    }

    test(
      'two separate names of different length are asked; short names take no endings',
      () {
        final w = _Port([
          const KnownTracker(id: 'y', title: 'Yoga', unit: ''),
          const KnownTracker(id: 'r', title: 'Running', unit: ''),
          const KnownTracker(id: 'o', title: 'Okuma', unit: ''),
          const KnownTracker(id: 'w', title: 'Yürüyüş', unit: ''),
          const KnownTracker(id: 'e', title: 'Ev', unit: ''),
        ]);
        final k = PlanKind(port: w);
        PlanProposal one(String s, [String lang = 'en']) =>
            proposeAll(k, story(s, lang: lang)).single as PlanProposal;
        expect(
          one('weekly plan for yoga after running: stretch').categoryValue,
          isNull,
        );
        expect(
          one(
            'yürüyüşten sonra okuma için günlük plan: 10 sayfa',
            'tr',
          ).categoryValue,
          isNull,
        );
        expect(one('Eva için haftalık plan: ara', 'tr').categoryValue, isNull);
        final rl = PlanKind(port: _Port([reading, readingList]));
        expect(
          (proposeAll(
                    rl,
                    story('weekly plan for reading list and reading: x'),
                  ).single
                  as PlanProposal)
              .categoryValue,
          isNull,
        );
        expect(
          (proposeAll(rl, story('weekly plan for my reading list: x')).single
                  as PlanProposal)
              .categoryValue,
          'reading list',
        );
        expect(
          one('ev için haftalık plan: temizlik', 'tr').categoryValue,
          'Ev',
        );
        expect(
          one('okumaya haftalık plan: iki kitap', 'tr').categoryValue,
          'Okuma',
        );
      },
    );

    test('a record kept only as deleted in an old field is no category', () {
      // Read through the port: see the writer test; here the dictionary.
      final w = _Port([
        const KnownTracker(id: 'x', title: 'Chess', unit: '', archived: true),
      ]);
      expect(
        (proposeAll(
                  PlanKind(port: w),
                  story('weekly plan for chess: a game'),
                ).single
                as PlanProposal)
            .categoryValue,
        isNull,
      );
    });

    test('a cadence word inside the category name is the name', () {
      final w = _Port([
        const KnownTracker(id: 'g', title: 'Günlük', unit: '', yesNo: true),
        const KnownTracker(id: 'd', title: 'daily walk', unit: 'km'),
      ]);
      final k = PlanKind(port: w);
      final tr =
          proposeAll(k, story('günlük planı: her akşam yaz', lang: 'tr')).single
              as PlanProposal;
      expect(tr.categoryValue, 'Günlük');
      expect(tr.cadenceValue, isNull);
      final en =
          proposeAll(k, story('plan for daily walk: 5 km')).single
              as PlanProposal;
      expect(en.categoryValue, 'daily walk');
      expect(en.cadenceValue, isNull);
      final both =
          proposeAll(k, story('weekly plan for daily walk: 3 walks')).single
              as PlanProposal;
      expect(both.cadenceValue, 'weekly');
    });

    test(
      'names with signs, capital Turkish cadence, a time before the colon',
      () {
        final w = _Port([
          const KnownTracker(id: 's', title: 'Self-care', unit: ''),
          const KnownTracker(id: 'r', title: 'R&D (#1)', unit: ''),
          const KnownTracker(id: 'e', title: 'okuma 📚', unit: ''),
          okuma,
        ]);
        final k = PlanKind(port: w);
        PlanProposal one(String s, [String lang = 'en']) =>
            proposeAll(k, story(s, lang: lang)).single as PlanProposal;
        expect(
          one('weekly plan for self-care: a bath').categoryValue,
          'Self-care',
        );
        expect(
          one('weekly plan for r&d (#1): one paper').categoryValue,
          'R&D (#1)',
        );
        expect(
          one('okuma 📚 için aylık plan: iki kitap', 'tr').categoryValue,
          'okuma 📚',
        );
        final caps = one('OKUMA İÇİN HAFTALIK PLAN: BİR KİTAP', 'tr');
        expect(caps.categoryValue, 'okuma');
        expect(caps.cadenceValue, 'weekly');
        expect(
          one('YILLIK plan for okuma: 20 kitap', 'tr').cadenceValue,
          'yearly',
        );
        final timed = one("okuma için günlük plan 21:30'da: 20 sayfa", 'tr');
        expect(timed.titleValue, '20 sayfa');
        expect(timed.cadenceValue, 'daily');
      },
    );

    test('"I plan to ..." and sentences without a plan give nothing', () {
      for (final s in const [
        'I plan to run tomorrow',
        'read 20 pages',
        'weekly review done',
        'plan to read more',
      ]) {
        expect(proposeAll(kind, story(s)), isEmpty, reason: s);
      }
    });

    test('two cadences or two names of one length are asked', () {
      final two =
          proposeAll(
                kind,
                story('daily or weekly plan for reading: one chapter'),
              ).single
              as PlanProposal;
      expect(two.cadenceValue, isNull);
      final w = _Port([
        const KnownTracker(id: 'a', title: 'yoga', unit: ''),
        const KnownTracker(id: 'b', title: 'swim', unit: ''),
      ]);
      final both =
          proposeAll(
                PlanKind(port: w),
                story('weekly plan for yoga and swim: twice'),
              ).single
              as PlanProposal;
      expect(both.categoryValue, isNull);
    });

    test('two names that differ by the circumflex are two', () {
      final k = PlanKind(
        port: _Port([
          const KnownTracker(id: 'a', title: 'Kar', unit: ''),
          const KnownTracker(id: 'b', title: 'Kâr', unit: ''),
        ]),
      );
      String? category(String s) =>
          (proposeAll(k, story(s)).single as PlanProposal).categoryValue;
      expect(category('weekly plan for Kar and Kâr: twice'), isNull);
      expect(category('weekly plan for Kâr: twice'), 'Kâr');
      expect(category('weekly plan for Kar: twice'), 'Kar');
    });

    test('the same plan again is refused before and at the write', () async {
      final w = _Port(
        [reading],
        [
          const KnownPlan(
            id: 'p-1',
            trackerId: 't-read',
            cadence: 'weekly',
            title: 'Finish ONE book',
          ),
        ],
      );
      final k = PlanKind(port: w);
      final input = story('weekly plan for reading: finish one book');
      final p = proposeAll(k, input).single;
      expect(
        k.validate(p, storyContextOf(input, now)),
        contains(const FieldProblem('title', 'exists')),
      );
      final c = writeContext();
      final r = await PlanWriter(w).write(p, c);
      expect(r.status, StoryWriteStatus.rejected);
      expect(r.error, 'exists');
      expect(w.writes, isEmpty);
      // Another cadence is another plan.
      final monthly = p.withField('cadence', 'monthly');
      final ok = await PlanWriter(w).write(monthly, c);
      expect(ok.status, StoryWriteStatus.applied);
      expect(w.writes, ['plan:t-read:monthly:finish one book']);
    });

    test('writer never creates a category and needs every field', () async {
      final w = _Port([reading]);
      final input = story('weekly plan for reading: finish one book');
      final p = proposeAll(PlanKind(port: w), input).single;
      final c = writeContext();
      final gone = p.withField('category', 'chess');
      final r = await PlanWriter(w).write(gone, c);
      expect(r.status, StoryWriteStatus.rejected);
      expect(r.error, 'noCategory');
      for (final (k, v) in const [
        ('cadence', null),
        ('cadence', 'hourly'),
        ('title', ' '),
        ('category', null),
      ]) {
        final x = await PlanWriter(w).write(p.withField(k, v), c);
        expect(x.status, StoryWriteStatus.rejected, reason: '$k $v');
        expect(x.error, 'asked');
      }
      expect(w.writes, isEmpty);
      expect(
        kind.validate(
          p.withField('category', 'chess'),
          storyContextOf(input, now),
        ),
        contains(const FieldProblem('category', 'notFound')),
      );
      expect(
        kind.validate(
          p.withField('cadence', 'hourly'),
          storyContextOf(input, now),
        ),
        contains(const FieldProblem('cadence', 'unknown')),
      );
      w.known2 = null;
      final unread = await PlanWriter(w).write(p, c);
      expect(unread.status, StoryWriteStatus.failed);
      expect(unread.keySpent, isFalse);
      expect((await PlanWriter().write(p, c)).status, StoryWriteStatus.noGate);
    });

    test('a closed store: unchecked, nothing proposed from the dictionary', () {
      final w = _Port([reading])..throws = true;
      final k = PlanKind(port: w);
      final input = story('weekly plan for reading: one chapter');
      final p = proposeAll(k, input).single as PlanProposal;
      expect(p.categoryValue, isNull);
      expect(
        k.validate(p, storyContextOf(input, now)),
        contains(const FieldProblem('category', 'unchecked')),
      );
      expect(p.toJson(), containsPair('cadence', 'weekly'));
      expect(k.toModelRow(p).values, isEmpty);
    });

    test('count of plans', () async {
      final w = _Port([], [
        const KnownPlan(id: 'p', trackerId: 't', cadence: 'daily', title: 'x'),
      ]);
      final t = PlanKind(port: w).totals.single;
      expect(t.key, 'plans.all');
      expect(
        await t.read(const TotalQuery(ownerRef: owner, day: '2026-03-10')),
        {'count': 1},
      );
    });
  });

  test('the list holds both kinds, off; both read record and plan', () {
    final ks = kinds069();
    expect(ks.map((k) => k.id), ['category', 'tracker_plan']);
    expect(ks.every((k) => k.release == KindRelease.off), isTrue);
    expect(ks[0].routes, {MessageRoute.record, MessageRoute.plan});
    expect(ks[1].routes, {MessageRoute.record, MessageRoute.plan});
  });
}

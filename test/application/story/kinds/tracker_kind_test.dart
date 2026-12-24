// L2-068 — tracker from chat: name, unit and target come from the person's
// words (each with its span), a tracker of the same name is never made twice,
// the unit of an existing tracker is never changed silently, and nothing is
// guessed.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/tracker_kind.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

class _Port implements TrackerStoryPort {
  _Port([this.known = const []]);
  List<KnownTracker>? known;
  int limit = 5;
  @override
  List<KnownTracker>? existing(String ownerRef) => known;
  @override
  bool allowsAnother(int activeNow) => activeNow < limit;
  @override
  Future<WriteResult> writeTracker(
    KindWriteContext c, {
    required String title,
    required String unit,
    double? target,
  }) => throw UnimplementedError();
}

final now = DateTime(2026, 3, 10, 21);

StoryInput story(String text, {String lang = 'en'}) => StoryInput(
  inputId: 'in-1',
  text: text,
  ownerRef: 'acct:synthetic-a',
  writtenAt: now,
  appLanguage: lang,
);

List<TrackerProposal> proposeAll(TrackerKind k, StoryInput input) {
  final ctx = storyContextOf(input, now);
  return [
    for (final p in ctx.parts)
      if (k.routes.contains(p.route))
        for (final x in k.propose(p, ctx)) x as TrackerProposal,
  ];
}

void main() {
  final kind = TrackerKind(port: _Port());

  /// (sentence, language, title, unit, target)
  const cases = <(String, String, String, String?, double?)>[
    ('track my weight in kg, target 70', 'en', 'weight', 'kg', 70),
    ('start tracking reading in pages', 'en', 'reading', 'pages', null),
    ('track push ups, goal 50', 'en', 'push ups', null, 50),
    (
      'new tracker: meditation, unit: minutes',
      'en',
      'meditation',
      'minutes',
      null,
    ),
    ('track water in glasses, target 8', 'en', 'water', 'glasses', 8),
    ('Track my weight in kg', 'en', 'weight', 'kg', null),
    ('start tracking steps, goal 10000 steps', 'en', 'steps', 'steps', 10000),
    (
      'track screen time in minutes, target 90',
      'en',
      'screen time',
      'minutes',
      90,
    ),
    ('track coffee in cups', 'en', 'coffee', 'cups', null),
    ('track my mood', 'en', 'mood', null, null),
    ('kilo takibi başlat, kg cinsinden, hedef 70', 'tr', 'kilo', 'kg', 70),
    ('kitap okuma takip et, birim: sayfa', 'tr', 'kitap okuma', 'sayfa', null),
    (
      'takipçi kur: meditasyon, hedef 20 dakika',
      'tr',
      'meditasyon',
      'dakika',
      20,
    ),
    ('şınav takibi başlat, hedef 50', 'tr', 'şınav', null, 50),
    ('su takibi başlat, bardak cinsinden', 'tr', 'su', 'bardak', null),
    ('adım takibi kur, hedef 8000 adım', 'tr', 'adım', 'adım', 8000),
    ('kahve takip et', 'tr', 'kahve', null, null),
    (
      'ekran süresi takibi başlat, dakika cinsinden',
      'tr',
      'ekran süresi',
      'dakika',
      null,
    ),
    ('takipçi ekle: yürüyüş, birim: km', 'tr', 'yürüyüş', 'km', null),
    ('uyku takibi aç, saat cinsinden, hedef 8', 'tr', 'uyku', 'saat', 8),
  ];

  for (final (text, lang, title, unit, target) in cases) {
    test('proposes with spans: "$text"', () {
      final input = story(text, lang: lang);
      final ps = proposeAll(kind, input);
      expect(ps, hasLength(1), reason: text);
      final p = ps.single;
      expect(p.titleValue, title);
      expect(p.title.span!.of(input.text), title);
      expect(p.unitValue, unit);
      if (unit != null) expect(p.unit.span!.of(input.text), unit);
      expect(p.targetValue, target);
      if (target != null) {
        expect(double.parse(p.target!.span!.of(input.text)), target);
      }
      for (final f in p.fields) {
        expect(f.hasSource, isTrue, reason: '${f.key} of "$text"');
      }
    });
  }

  test('other languages and plain records give no tracker', () {
    for (final (text, lang) in const [
      ('Gewicht verfolgen in kg', 'de'),
      ('suivre mon poids en kg', 'fr'),
      ('slept 7 hours', 'en'),
      ('2 litre su içtim', 'tr'),
      ('250 TL market', 'tr'),
    ]) {
      expect(proposeAll(kind, story(text, lang: lang)), isEmpty, reason: text);
    }
  });

  test('a question or a negation reaches no tracker', () {
    final input = story('should I track my weight in kg?');
    final ctx = storyContextOf(input, now);
    expect(
      ctx.parts.where((p) => p.route == MessageRoute.question),
      isNotEmpty,
    );
    expect(proposeAll(kind, input), isEmpty);
  });

  group('validate', () {
    StoryContext ctxOf(StoryInput i) => storyContextOf(i, now);

    test('no unit is asked, never guessed', () {
      final i = story('track my mood');
      final p = proposeAll(kind, i).single;
      expect(p.unitValue, isNull);
      expect(
        kind.validate(p, ctxOf(i)),
        contains(const FieldProblem('unit', 'asked')),
      );
      final fixed = p.withField('unit', 'score') as TrackerProposal;
      expect(fixed.unit.conversion, SourceConversion.confirmed);
      expect(kind.validate(fixed, ctxOf(i)), isEmpty);
    });

    test(
      'same name already there: exists, also with other case and spaces',
      () {
        final k = TrackerKind(
          port: _Port([
            const KnownTracker(id: 't1', title: '  Weight ', unit: 'kg'),
          ]),
        );
        final i = story('track my weight in kg');
        final p = proposeAll(k, i).single;
        expect(
          k.validate(p, ctxOf(i)),
          contains(const FieldProblem('title', 'exists')),
        );
        // Counter example: another name is free.
        final j = story('track my reading in pages');
        expect(k.validate(proposeAll(k, j).single, ctxOf(j)), isEmpty);
      },
    );

    test('unit of an existing tracker is never changed silently', () {
      final k = TrackerKind(
        port: _Port([
          const KnownTracker(id: 't1', title: 'weight', unit: 'kg'),
        ]),
      );
      final i = story('track my weight in lb');
      final ps = k.validate(proposeAll(k, i).single, ctxOf(i));
      expect(ps, contains(const FieldProblem('unit', 'differsFromHistory')));
    });

    test(
      'the product limit is shown before a choose; archived ones do not count',
      () {
        final port = _Port([
          for (var n = 0; n < 2; n++)
            KnownTracker(id: 't$n', title: 'old $n', unit: 'x'),
          const KnownTracker(
            id: 'ta',
            title: 'gone',
            unit: 'x',
            archived: true,
          ),
        ])..limit = 2;
        final k = TrackerKind(port: port);
        final i = story('track my weight in kg');
        expect(
          k.validate(proposeAll(k, i).single, ctxOf(i)),
          contains(const FieldProblem('title', 'limit')),
        );
        port.limit = 3;
        expect(k.validate(proposeAll(k, i).single, ctxOf(i)), isEmpty);
      },
    );

    test('store not readable: unchecked, cannot be chosen', () {
      final port = _Port()..known = null;
      final k = TrackerKind(port: port);
      final i = story('track my weight in kg');
      expect(
        k.validate(proposeAll(k, i).single, ctxOf(i)),
        contains(const FieldProblem('title', 'unchecked')),
      );
    });

    test('target: not positive and another unit are problems', () {
      final i = story('track my weight in kg, target 70');
      final p = proposeAll(kind, i).single;
      final zero = p.withField('target', const Quantity(0, 'kg'));
      expect(
        kind.validate(zero, ctxOf(i)),
        contains(const FieldProblem('target', 'notPositive')),
      );
      final lb = p.withField('target', const Quantity(150, 'lb'));
      expect(
        kind.validate(lb, ctxOf(i)),
        contains(const FieldProblem('target', 'unit')),
      );
      final empty = p.withField('target', null);
      expect(
        kind.validate(empty, ctxOf(i)),
        contains(const FieldProblem('target', 'asked')),
      );
    });
  });

  test(
    'model row carries the target as written; the AI path takes nothing',
    () {
      final i = story('track my weight in kg, target 70');
      final p = proposeAll(kind, i).single;
      final row = kind.toModelRow(p);
      expect(row.values.single.key, 'target');
      final wrong = p.withField('target', const Quantity(75, 'kg'));
      expect(kind.toModelRow(wrong).values.single.value, 75);
      expect(
        kind.fromModel(const {'type': 'tracker'}, 0, storyContextOf(i, now)),
        isNull,
      );
    },
  );

  test('json carries no more than the proposal', () {
    final i = story('track my weight in kg, target 70');
    expect(proposeAll(kind, i).single.toJson(), {
      'kind': 'tracker',
      'part': 0,
      'span': [0, i.text.length],
      'title': 'weight',
      'unit': 'kg',
      'target': 70.0,
    });
  });

  group('review round 1', () {
    test('a target that reads two ways is asked; one way is taken', () {
      TrackerProposal p(String t) => proposeAll(kind, story(t)).single;
      expect(p('start tracking steps, goal 10.000').target!.value, isNull);
      expect(p('start tracking steps, goal 10,000').target!.value, isNull);
      expect(p('start tracking steps, goal 10000').targetValue, 10000);
      expect(p('track my weight in kg, target 70,5').targetValue, 70.5);
      expect(
        p('adım takibi başlat, hedef 10.000').target!.value,
        isNull,
        reason: 'ten or ten thousand: asked, never 10',
      );
    });

    test('Turkish I and İ: the same name', () {
      expect(trackerNameKey('İlaç'), trackerNameKey('ilaç'));
      expect(trackerNameKey('KILO'), trackerNameKey('kılo'));
      expect(trackerNameKey('Kilo'), trackerNameKey('kilo'));
      final k = TrackerKind(
        port: _Port([const KnownTracker(id: 't1', title: 'ilaç', unit: 'kez')]),
      );
      final i = story('İlaç takibi başlat', lang: 'tr');
      expect(
        k.validate(proposeAll(k, i).single, storyContextOf(i, now)),
        contains(const FieldProblem('title', 'exists')),
      );
    });

    test('Turkish: a past or a forgotten tracking is no tracker', () {
      for (final t in const [
        'kilo takip etmeyi unuttum',
        'dün kilo takip ettim',
        'kilo takip edemedim',
      ]) {
        expect(proposeAll(kind, story(t, lang: 'tr')), isEmpty, reason: t);
      }
      // Counter example: the request itself.
      expect(
        proposeAll(kind, story('kilo takip et', lang: 'tr')),
        hasLength(1),
      );
    });

    test('Turkish: words of when are not the name', () {
      final p = proposeAll(
        kind,
        story('bugünden itibaren kilo takibi başlat', lang: 'tr'),
      ).single;
      expect(p.titleValue, 'kilo');
      final i = story('bugünden itibaren kilo takibi başlat', lang: 'tr');
      expect(i.text.substring(p.title.span!.start, p.title.span!.end), 'kilo');
    });

    test('a word that is no unit is not taken as the unit', () {
      final mood = proposeAll(kind, story('track my mood in the morning'));
      expect(mood.single.unitValue, isNull);
      final tr = proposeAll(
        kind,
        story('kilo takibi başlat, hedef 70 olsun', lang: 'tr'),
      ).single;
      expect(tr.targetValue, 70);
      expect((tr.target!.value! as Quantity).unit, '');
      // Counter example: a real unit is taken.
      expect(
        proposeAll(kind, story('track my weight in kg')).single.unitValue,
        'kg',
      );
    });

    test('a following record part is not swallowed by the tracker', () {
      final i = story('track my weight in kg, I drank 2 glasses of water');
      final p = proposeAll(kind, i).single;
      expect(p.span.end, lessThanOrEqualTo(i.text.indexOf(',')));
      // Counter example: a part that only carries the target belongs to it.
      final j = story('track my weight in kg, target 70');
      expect(proposeAll(kind, j).single.span.end, j.text.length);
    });

    test('the tracker id is a UUID, the same for the same key', () {
      final a = trackerIdOf('tracker:story:in-1:x:1');
      expect(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-5[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
        ).hasMatch(a),
        isTrue,
        reason: a,
      );
      expect(trackerIdOf('tracker:story:in-1:x:1'), a);
      expect(trackerIdOf('tracker:story:in-1:x:2'), isNot(a));
    });
  });

  test('every sentence with a unit can be chosen (model check passes)', () {
    final kinds = [TrackerKind(port: _Port())];
    for (final (text, lang, _, unit, _) in cases) {
      final items = proposeStory(story(text, lang: lang), kinds, now: now);
      expect(items, hasLength(1), reason: text);
      if (unit != null) {
        expect(
          items.single.canChoose,
          isTrue,
          reason: '$text ${items.single.problems} ${items.single.verdict.gaps}',
        );
      }
    }
    for (final t in const [
      'takipçi kur: meditasyon, hedef 20 dakika',
      'uyku takibi başlat, saat cinsinden, hedef 8 saat',
      'start tracking meditation, goal 30 min',
    ]) {
      final items = proposeStory(
        story(t, lang: t.startsWith('start') ? 'en' : 'tr'),
        kinds,
        now: now,
      );
      expect(
        items.single.canChoose,
        isTrue,
        reason: '$t ${items.single.problems} ${items.single.verdict.gaps}',
      );
    }
  });
}

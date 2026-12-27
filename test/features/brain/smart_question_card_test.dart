// LIFE-118c: akıllı soru balonu. Soru varken görünür, yokken yok; hassas alan
// anahtarı kapalıyken ya da alan bilinmiyorken hiç çıkmaz; kapatma yeniden
// kurulumdan sonra da kalır; en çok bir balon; büyük metinde taşma yok.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/smart_question_draft_wiring.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/in_memory_brain_repository.dart';
import 'package:lifeos/domain/insights/smart_question.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_switch.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/features/chat/chat_draft.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/brain/presentation/smart_question_card.dart';
import 'package:lifeos/features/brain/presentation/insight_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/chat_entry/chat_entry_request.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../../support/stable_text_contrast_guideline.dart';

final _now = DateTime(2026, 12, 16, 12);

String _key(int daysAgo) {
  final d = DateTime(_now.year, _now.month, _now.day - daysAgo);
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}

Map<String, double> _shift(double today) => {
  for (var i = 1; i <= 28; i++) _key(i): 6.0 + (i % 3),
  _key(0): today,
};

Map<String, double> _gap() => {
  for (var i = 1; i <= 14; i++)
    if (i != 5) _key(i): 7.0,
};

BrainInsightsView _view(
  Map<String, Map<String, double>> byKindDay,
  Map<String, LifeDomain> domains, {
  Map<String, Set<LifeDomain>>? areas,
  Set<String> routine = const {},
  Map<String, String> labels = const {},
}) => BrainInsightsView(
  insights: const [],
  labels: labels,
  domains: domains,
  series: const {},
  byKindDay: byKindDay,
  kindAreas:
      areas ??
      {
        for (final e in domains.entries) e.key: {e.value},
      },
  routineKinds: routine,
);

/// Bellek içi defter (iki "oturum" arasında paylaşılır); hesap kapsamı başına.
class _Ledger {
  final by = <String, List<AskedQuestion>>{};
  List<AskedQuestion> get items => by['guest'] ?? [];
  Future<List<AskedQuestion>> load(String scope) async =>
      List.of(by[scope] ?? const []);
  Future<void> record(String scope, AskedQuestion q) async =>
      (by[scope] ??= []).add(q);
}

/// L2-096: memory asks first; these tests start from a person who said yes
/// to every sensitive category, and an entry in `prefs` overrides it.
final Map<String, Object> _answeredYes = {
  for (final c in MemoryCategoryPreferences.categories)
    MemoryCategoryPreferences.key(c): true,
};

Widget _app(
  BrainInsightsView view,
  _Ledger ledger, {
  Map<String, Object> prefs = const {},
  bool dark = false,
  double scale = 1,
  Locale locale = const Locale('tr'),
  VoidCallback? onAnswer,
  Object? key,
  bool draftOn = false,
  bool aiOn = false,
}) {
  SharedPreferences.setMockInitialValues({..._answeredYes, ...prefs});
  return ProviderScope(
    key: ValueKey(key ?? 'scope'),
    overrides: [
      brainCrossMetricInsightsProvider.overrideWith((_) async => view),
      smartQuestionNowProvider.overrideWithValue(() => _now),
      smartQuestionAskedLoaderProvider.overrideWithValue(ledger.load),
      smartQuestionAskedRecorderProvider.overrideWithValue(ledger.record),
      ...smartQuestionDraftOverrides(on: draftOn),
      aiAvailableProvider.overrideWith((_) async => aiOn),
    ],
    child: MaterialApp(
      theme: buildAppTheme(
        brightness: dark ? Brightness.dark : Brightness.light,
      ),
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
          disableAnimations: true,
        ),
        child: child!,
      ),
      home: Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [SmartQuestionCard(onAnswer: onAnswer)],
        ),
      ),
    ),
  );
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

final _card = find.byKey(const ValueKey('smart-question-card'));
final _tr = lookupAppLocalizations(const Locale('tr'));
final _water = canonicalInsightLabel(_tr, 'water')!;

void main() {
  final shiftWater = _view({'water': _shift(40)}, {'water': LifeDomain.life});

  testWidgets('soru varken balon görünür, metin ölçüm adını taşır', (t) async {
    await t.pumpWidget(_app(shiftWater, _Ledger()));
    await _settle(t);
    expect(_card, findsOneWidget);
    expect(find.textContaining(_tr.smartQuestionShift(_water)), findsOneWidget);
    expect(find.text(_tr.smartQuestionAnswer), findsOneWidget);
    expect(find.text(_tr.smartQuestionDismiss), findsOneWidget);
  });

  testWidgets('boşluk sorusu görünür', (t) async {
    await t.pumpWidget(
      _app(_view({'water': _gap()}, {'water': LifeDomain.life}), _Ledger()),
    );
    await _settle(t);
    expect(find.textContaining(_tr.smartQuestionGap(_water)), findsOneWidget);
  });

  testWidgets('soru yokken balon yok', (t) async {
    await t.pumpWidget(
      _app(_view({'water': _shift(7)}, {'water': LifeDomain.life}), _Ledger()),
    );
    await _settle(t);
    expect(_card, findsNothing);
  });

  group('hassas kategori', () {
    final sleep = _view({'sleep': _shift(40)}, {'sleep': LifeDomain.health});

    testWidgets('anahtar kapalı: balon yok', (t) async {
      await t.pumpWidget(
        _app(
          sleep,
          _Ledger(),
          prefs: {MemoryCategoryPreferences.key('health'): false},
        ),
      );
      await _settle(t);
      expect(_card, findsNothing);
    });

    testWidgets('anahtar açık: balon var', (t) async {
      await t.pumpWidget(_app(sleep, _Ledger()));
      await _settle(t);
      expect(_card, findsOneWidget);
    });

    testWidgets('finans anahtarı kapalı: balon yok', (t) async {
      await t.pumpWidget(
        _app(
          _view(
            {'spend': _shift(40)},
            {'spend': LifeDomain.finance},
            labels: {'spend': 'Spend'},
          ),
          _Ledger(),
          prefs: {MemoryCategoryPreferences.key('finance'): false},
        ),
      );
      await _settle(t);
      expect(_card, findsNothing);
    });
  });

  testWidgets('bilinmeyen alan: balon yok', (t) async {
    await t.pumpWidget(_app(_view({'mystery': _shift(40)}, {}), _Ledger()));
    await _settle(t);
    expect(_card, findsNothing);
  });

  testWidgets('kapat: gizlenir, yeniden kurulunca da gizli kalır', (t) async {
    final ledger = _Ledger();
    await t.pumpWidget(_app(shiftWater, ledger));
    await _settle(t);
    await t.tap(find.byKey(const ValueKey('smart-question-dismiss')));
    await _settle(t);
    expect(_card, findsNothing);
    expect(ledger.items, hasLength(1));
    expect(ledger.items.single.metricKey, 'water');

    // Yeni oturum: aynı defter, sıfırdan kurulan ağaç.
    await t.pumpWidget(_app(shiftWater, ledger, key: 'second'));
    await _settle(t);
    expect(_card, findsNothing);
  });

  testWidgets('yanıtla: sohbet açılır, soru sorulmuş sayılır', (t) async {
    final ledger = _Ledger();
    var opened = 0;
    await t.pumpWidget(_app(shiftWater, ledger, onAnswer: () => opened++));
    await _settle(t);
    await t.tap(find.byKey(const ValueKey('smart-question-answer')));
    await _settle(t);
    expect(opened, 1);
    expect(_card, findsNothing);
    expect(ledger.items, hasLength(1));
  });

  group('L2-100: one answer, one record; closed does not come again', () {
    ProviderContainer box(WidgetTester t) =>
        ProviderScope.containerOf(t.element(find.byType(SmartQuestionCard)));
    final answer = find.byKey(const ValueKey('smart-question-answer'));
    final dismiss = find.byKey(const ValueKey('smart-question-dismiss'));
    final line = '${_tr.smartQuestionDraft(_water)} ';
    final gapWater = _view({'water': _gap()}, {'water': LifeDomain.life});

    testWidgets('slice on: the answer leaves ONE draft line naming the '
        'metric, never sent', (t) async {
      final ledger = _Ledger();
      var opened = 0;
      await t.pumpWidget(
        _app(gapWater, ledger, onAnswer: () => opened++, draftOn: true),
      );
      await _settle(t);
      final c = box(t);
      c.read(chatDraftProvider.notifier).set('half a thought');
      await t.tap(answer);
      await _settle(t);
      expect(c.read(chatDraftProvider), 'half a thought\n$line');
      expect(opened, 1);
      expect(ledger.items, hasLength(1));
      expect(_card, findsNothing);
    });

    testWidgets('a double tap gives one draft line, one chat page and one '
        'ledger entry', (t) async {
      final ledger = _Ledger();
      var opened = 0;
      await t.pumpWidget(
        _app(gapWater, ledger, onAnswer: () => opened++, draftOn: true),
      );
      await _settle(t);
      final c = box(t);
      await t.tap(answer);
      await t.tap(answer, warnIfMissed: false);
      await _settle(t);
      expect(c.read(chatDraftProvider), line);
      expect(opened, 1);
      expect(ledger.items, hasLength(1));
    });

    testWidgets('a shift question has its value already: its answer leaves '
        'no draft', (t) async {
      final ledger = _Ledger();
      var opened = 0;
      await t.pumpWidget(
        _app(shiftWater, ledger, onAnswer: () => opened++, draftOn: true),
      );
      await _settle(t);
      final c = box(t);
      await t.tap(answer);
      await _settle(t);
      expect(c.read(chatDraftProvider), '');
      expect(opened, 1);
      expect(ledger.items, hasLength(1));
    });

    testWidgets('closed stays closed in the session when the ledger could '
        'not keep it and a value changed meanwhile', (t) async {
      var view = shiftWater;
      final lost = _Ledger();
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            brainCrossMetricInsightsProvider.overrideWith((_) async => view),
            smartQuestionNowProvider.overrideWithValue(() => _now),
            smartQuestionAskedLoaderProvider.overrideWithValue(lost.load),
            smartQuestionAskedRecorderProvider.overrideWithValue(
              (_, _) async {},
            ),
          ],
          child: const MaterialApp(
            locale: Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: SmartQuestionCard()),
          ),
        ),
      );
      await _settle(t);
      final c = box(t);
      await t.tap(dismiss);
      await _settle(t);
      expect(_card, findsNothing);
      view = _view({'water': _shift(45)}, {'water': LifeDomain.life});
      c.invalidate(brainCrossMetricInsightsProvider);
      await _settle(t);
      expect(c.read(smartQuestionProvider).asData?.value, isNotNull);
      expect(_card, findsNothing);
    });

    testWidgets('a double tap on dismiss records it once', (t) async {
      final ledger = _Ledger();
      await t.pumpWidget(_app(shiftWater, ledger));
      await _settle(t);
      await t.tap(dismiss);
      await t.tap(dismiss, warnIfMissed: false);
      await _settle(t);
      expect(ledger.items, hasLength(1));
      expect(_card, findsNothing);
    });

    testWidgets('slice off: the chat draft stays as it was', (t) async {
      final ledger = _Ledger();
      var opened = 0;
      await t.pumpWidget(_app(shiftWater, ledger, onAnswer: () => opened++));
      await _settle(t);
      final c = box(t);
      await t.tap(answer);
      await _settle(t);
      expect(c.read(chatDraftProvider), '');
      expect(opened, 1);
    });

    testWidgets('an answered question does not come again on the next start '
        'nor later that day', (t) async {
      final ledger = _Ledger();
      await t.pumpWidget(
        _app(shiftWater, ledger, onAnswer: () {}, draftOn: true),
      );
      await _settle(t);
      await t.tap(answer);
      await _settle(t);
      await t.pumpWidget(_app(shiftWater, ledger, key: 'next', draftOn: true));
      await _settle(t);
      expect(_card, findsNothing);
    });

    for (final kind in const [
      'caffeine',
      'steps',
      'mood',
      'water',
      'sleep',
      'workout',
      'weight',
    ]) {
      testWidgets('$kind: asked only when the chat can store it, with AI as '
          'without, slice off as before', (t) async {
        final view = _view({kind: _gap()}, {kind: LifeDomain.health});
        final card = find.byKey(const ValueKey('smart-question-card'));
        final stored = kind != 'weight';
        for (final (draftOn, aiOn, shown) in [
          (true, false, stored),
          (true, true, stored),
          (false, false, true),
        ]) {
          await t.pumpWidget(
            _app(
              view,
              _Ledger(),
              draftOn: draftOn,
              aiOn: aiOn,
              key: '$draftOn$aiOn',
            ),
          );
          await t.pumpAndSettle();
          expect(
            card,
            shown ? findsOneWidget : findsNothing,
            reason: 'slice $draftOn, AI $aiOn',
          );
        }
      });
    }

    testWidgets('without AI a storable metric is asked although another one '
        'comes first', (t) async {
      await t.pumpWidget(
        _app(
          _view(
            {'weight': _gap(), 'water': _gap()},
            {'weight': LifeDomain.health, 'water': LifeDomain.health},
          ),
          _Ledger(),
          draftOn: true,
        ),
      );
      await t.pumpAndSettle();
      expect(
        find.text(_tr.smartQuestionGap(canonicalInsightLabel(_tr, 'water')!)),
        findsOneWidget,
      );
    });

    test('the storable metrics are exactly the measures a story keeps', () {
      expect(storyStorableMetrics, {
        'water',
        'sleep',
        'caffeine',
        'steps',
        'mood',
        'workout',
      });
    });

    test('the root binds the draft only with the story slice on', () {
      expect(smartQuestionDraftOverrides(on: false), isEmpty);
      expect(smartQuestionDraftOverrides(), hasLength(kStorySlice ? 2 : 0));
      final c = ProviderContainer(
        overrides: smartQuestionDraftOverrides(on: true),
      );
      addTearDown(c.dispose);
      c.read(smartQuestionDraftSinkProvider)!('Su bugün');
      c.read(smartQuestionDraftSinkProvider)!('Su bugün');
      expect(c.read(chatDraftProvider), 'Su bugün ');
      expect(ProviderContainer().read(smartQuestionDraftSinkProvider), isNull);
    });

    test('the draft line is added once and keeps what was written', () {
      expect(smartQuestionDraftWith('', 'Su bugün'), 'Su bugün ');
      expect(smartQuestionDraftWith('x  ', 'Su bugün'), 'x\nSu bugün ');
      expect(smartQuestionDraftWith('Su bugün ', 'Su bugün'), 'Su bugün ');
      expect(smartQuestionDraftWith('a\nSu bugün', 'Su bugün'), 'a\nSu bugün');
    });

    test('the finished line is one story item of one kind', () {
      final now = DateTime(2026, 12, 16, 12);
      final en = lookupAppLocalizations(const Locale('en'));
      for (final (text, lang) in [
        (
          '$line'
              '500 ml',
          'tr',
        ),
        (
          '${_tr.smartQuestionDraft(canonicalInsightLabel(_tr, 'sleep')!)} '
              '7 saat',
          'tr',
        ),
        (
          '${en.smartQuestionDraft(canonicalInsightLabel(en, 'water')!)} '
              '500 ml',
          'en',
        ),
        for (final (kind, tr, inEnglish) in const [
          ('caffeine', '2 fincan', '2 cups'),
          ('steps', '8000', '8000'),
          ('mood', '4', '4'),
          ('workout', '30 dk', '30 min'),
        ]) ...[
          (
            '${_tr.smartQuestionDraft(canonicalInsightLabel(_tr, kind)!)} $tr',
            'tr',
          ),
          (
            '${en.smartQuestionDraft(canonicalInsightLabel(en, kind)!)} '
                '$inEnglish',
            'en',
          ),
        ],
      ]) {
        final items = proposeStory(
          StoryInput(
            inputId: 'in-1',
            text: text,
            ownerRef: 'guest',
            writtenAt: now,
            appLanguage: lang,
          ),
          allListedKinds(),
          now: now,
        );
        expect(items, hasLength(1), reason: text);
        expect(
          {for (final a in items.single.alternatives) a.proposal.kindId},
          // A workout is read by its own kind, which keeps the day's minutes.
          {
            text.endsWith('30 dk') || text.endsWith('30 min')
                ? 'workout'
                : 'measure',
          },
          reason: text,
        );
      }
    });
  });

  testWidgets('varsayılan yanıt yolu /chat', (t) async {
    final ledger = _Ledger();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: SmartQuestionCard()),
        ),
        GoRoute(
          path: '/chat',
          builder: (_, _) => const Scaffold(body: Text('chat-page')),
        ),
      ],
    );
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          brainCrossMetricInsightsProvider.overrideWith(
            (_) async => shiftWater,
          ),
          smartQuestionNowProvider.overrideWithValue(() => _now),
          smartQuestionAskedLoaderProvider.overrideWithValue(ledger.load),
          smartQuestionAskedRecorderProvider.overrideWithValue(ledger.record),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await _settle(t);
    await t.tap(find.byKey(const ValueKey('smart-question-answer')));
    await _settle(t);
    expect(find.text('chat-page'), findsOneWidget);
  });

  testWidgets('L2-086: the answer goes through the one way into the chat', (
    t,
  ) async {
    final seen = <ChatEntryRequest>[];
    ChatEntryPort.bind((_, request) => seen.add(request));
    addTearDown(ChatEntryPort.unbind);
    final ledger = _Ledger();
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(body: SmartQuestionCard()),
        ),
      ],
    );
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          brainCrossMetricInsightsProvider.overrideWith(
            (_) async => shiftWater,
          ),
          smartQuestionNowProvider.overrideWithValue(() => _now),
          smartQuestionAskedLoaderProvider.overrideWithValue(ledger.load),
          smartQuestionAskedRecorderProvider.overrideWithValue(ledger.record),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await _settle(t);
    await t.tap(find.byKey(const ValueKey('smart-question-answer')));
    await _settle(t);
    expect(seen, [const ChatEntryRequest(origin: ChatEntryOrigin.question)]);
  });

  testWidgets('iki ölçümde de soru olsa tek balon', (t) async {
    await t.pumpWidget(
      _app(
        _view(
          {'water': _shift(40), 'reading': _shift(0.5)},
          {'water': LifeDomain.life, 'reading': LifeDomain.education},
        ),
        _Ledger(),
      ),
    );
    await _settle(t);
    expect(_card, findsOneWidget);
  });

  for (final dark in [false, true]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('erişilebilirlik: ${dark ? 'koyu' : 'açık'} x$scale', (
        t,
      ) async {
        final handle = t.ensureSemantics();
        await t.pumpWidget(
          _app(shiftWater, _Ledger(), dark: dark, scale: scale),
        );
        await _settle(t);
        expect(t.takeException(), isNull, reason: 'taşma yok');
        expect(_card, findsOneWidget);
        // Metin bir kez okunur (üst düğümde yinelenen etiket yok) ve "yanıtla"
        // düğmesi "seçili" diye duyurulmaz.
        expect(
          find.bySemanticsLabel(
            RegExp(RegExp.escape(_tr.smartQuestionGap(_water))),
          ),
          findsNothing,
        );
        expect(
          find.semantics.byLabel(
            RegExp(RegExp.escape(_tr.smartQuestionShift(_water))),
          ),
          findsOneWidget,
        );
        expect(
          t.getSemantics(find.byKey(const ValueKey('smart-question-answer'))),
          isNot(isSemantics(isSelected: true)),
        );
        await expectLater(t, meetsGuideline(androidTapTargetGuideline));
        await expectLater(t, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(
          t,
          meetsGuideline(const StableTextContrastGuideline()),
        );
        handle.dispose();
      });
    }
  }

  testWidgets('İngilizce 2x metin: taşma yok', (t) async {
    await t.pumpWidget(
      _app(shiftWater, _Ledger(), scale: 2, locale: const Locale('en')),
    );
    await _settle(t);
    expect(t.takeException(), isNull);
    final l = lookupAppLocalizations(const Locale('en'));
    expect(find.text(l.smartQuestionDismiss), findsOneWidget);
  });

  // ── tür bazında kapalı varsayılan ────────────────────────────────────
  group('tür alanı: tüm hücreler', () {
    // Sağlık hücreleri + sonradan yazılmış bir `life` rutin hücresi.
    final mixed = _view(
      {'sleep': _shift(40)},
      {'sleep': LifeDomain.life},
      areas: {
        'sleep': {LifeDomain.health, LifeDomain.life},
      },
      routine: {'sleep'},
    );
    final healthOff = {MemoryCategoryPreferences.key('health'): false};

    testWidgets('sağlık kapalı: karışık alanlı tür sorulmaz', (t) async {
      await t.pumpWidget(_app(mixed, _Ledger(), prefs: healthOff));
      await _settle(t);
      expect(_card, findsNothing);
    });

    testWidgets('sağlık açık: aynı tür sorulabilir', (t) async {
      await t.pumpWidget(_app(mixed, _Ledger()));
      await _settle(t);
      expect(_card, findsOneWidget);
    });

    testWidgets('rutin adlı tür: sağlık kapalıyken yok, açıkken var', (
      t,
    ) async {
      final habit = _view(
        {'routine_alkol': _shift(40)},
        {'routine_alkol': LifeDomain.life},
        routine: {'routine_alkol'},
        labels: {'routine_alkol': 'Alkol İçilmeyen Günler'},
      );
      await t.pumpWidget(_app(habit, _Ledger(), prefs: healthOff));
      await _settle(t);
      expect(_card, findsNothing);
      await t.pumpWidget(_app(habit, _Ledger(), key: 'on'));
      await _settle(t);
      expect(_card, findsOneWidget);
    });

    testWidgets('etiketi olmayan tür sorulmaz', (t) async {
      await t.pumpWidget(
        _app(
          _view({'zr_kind': _shift(40)}, {'zr_kind': LifeDomain.life}),
          _Ledger(),
        ),
      );
      await _settle(t);
      expect(_card, findsNothing);
    });
  });

  testWidgets('tercih okunamıyor: balon yok', (t) async {
    SharedPreferences.setMockInitialValues({});
    final ledger = _Ledger();
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          brainCrossMetricInsightsProvider.overrideWith(
            (_) async => shiftWater,
          ),
          smartQuestionNowProvider.overrideWithValue(() => _now),
          smartQuestionAskedLoaderProvider.overrideWithValue(ledger.load),
          smartQuestionAskedRecorderProvider.overrideWithValue(ledger.record),
          memoryCategoryPreferencesProvider.overrideWith(_BrokenPrefs.new),
        ],
        child: const MaterialApp(
          locale: Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: SmartQuestionCard()),
        ),
      ),
    );
    await _settle(t);
    expect(_card, findsNothing);
  });

  testWidgets('içgörü hesabı hata verir: balon yok, ham hata metni yok', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final ledger = _Ledger();
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          brainCrossMetricInsightsProvider.overrideWith(
            (_) async => throw StateError('secret-detail-xyz'),
          ),
          smartQuestionNowProvider.overrideWithValue(() => _now),
          smartQuestionAskedLoaderProvider.overrideWithValue(ledger.load),
          smartQuestionAskedRecorderProvider.overrideWithValue(ledger.record),
        ],
        child: const MaterialApp(
          locale: Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: SmartQuestionCard()),
        ),
      ),
    );
    await _settle(t);
    expect(_card, findsNothing);
    expect(find.textContaining('secret-detail'), findsNothing);
    expect(find.textContaining('StateError'), findsNothing);
  });

  group('hesap kapsamı', () {
    tearDown(() => ScopeService.setCurrentUserId(null));

    testWidgets('A kapatır, B sorusunu yine görür', (t) async {
      final ledger = _Ledger();
      ScopeService.setCurrentUserId('acc-a');
      await t.pumpWidget(_app(shiftWater, ledger, key: 'a'));
      await _settle(t);
      await t.tap(find.byKey(const ValueKey('smart-question-dismiss')));
      await _settle(t);
      expect(_card, findsNothing);
      expect(ledger.by.keys, ['acc-a']);

      ScopeService.setCurrentUserId('acc-b');
      await t.pumpWidget(_app(shiftWater, ledger, key: 'b'));
      await _settle(t);
      expect(_card, findsOneWidget);

      ScopeService.setCurrentUserId('acc-a');
      await t.pumpWidget(_app(shiftWater, ledger, key: 'a2'));
      await _settle(t);
      expect(_card, findsNothing, reason: 'A için kapatma kalıcı');
    });
  });

  testWidgets('Arapça (RTL) 2x: taşma yok', (t) async {
    await t.pumpWidget(
      _app(shiftWater, _Ledger(), scale: 2, locale: const Locale('ar')),
    );
    await _settle(t);
    expect(t.takeException(), isNull);
    final l = lookupAppLocalizations(const Locale('ar'));
    expect(find.text(l.smartQuestionDismiss), findsOneWidget);
  });

  group('ekranın gerçek sağlayıcı bağlantısı', () {
    // Sağlık hücreleri + bugün `life` alanında yazılmış rutin hücresi.
    Future<InMemoryBrainRepository> repo() async {
      final r = InMemoryBrainRepository();
      Future<void> put(
        int daysAgo,
        double v,
        LifeDomain d, {
        bool routine = false,
      }) {
        final at = DateTime(_now.year, _now.month, _now.day - daysAgo, 8);
        return r.upsertCell(
          Cell(
            id: '${routine ? 'rt:' : 'h'}-$daysAgo',
            family: CellFamily.measurement,
            domain: d,
            kind: 'sleep',
            label: 'sleep',
            occurredAt: at,
            recordedAt: at,
            provenance: Provenance.userStated,
            data: {'value': v, if (routine) 'source': 'routine'},
          ),
        );
      }

      for (var i = 1; i <= 28; i++) {
        await put(i, 6.0 + (i % 3), LifeDomain.health);
      }
      await put(0, 40, LifeDomain.life, routine: true);
      return r;
    }

    Future<void> pumpScreen(WidgetTester t, Map<String, Object> prefs) async {
      t.view.physicalSize = const Size(1200, 4000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({..._answeredYes, ...prefs});
      final ledger = _Ledger();
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            brainRepositoryProvider.overrideWithValue(await repo()),
            smartQuestionNowProvider.overrideWithValue(() => _now),
            smartQuestionAskedLoaderProvider.overrideWithValue(ledger.load),
            smartQuestionAskedRecorderProvider.overrideWithValue(ledger.record),
          ],
          child: const MaterialApp(
            locale: Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BrainInsightsScreen(asTab: true),
          ),
        ),
      );
      await t.pump();
      await _settle(t);
    }

    testWidgets('sağlık kapalı: sağlık değerli tür balon üretmez', (t) async {
      await pumpScreen(t, {MemoryCategoryPreferences.key('health'): false});
      expect(_card, findsNothing);
    });

    testWidgets('sağlık açık: aynı veriyle balon çıkar', (t) async {
      await pumpScreen(t, {});
      expect(_card, findsOneWidget);
    });
  });

  group('rutin işaretleri (yalnız life hücreleri, sağlık kapalı)', () {
    // Sağlık hücresi YOK: tek başına işaret kararı belirler. Bugünkü hücre
    // işaret taşıyabilir; 'water' türü yalnız `life` alanındadır.
    Future<void> pumpLife(
      WidgetTester t, {
      bool source = false,
      bool routineId = false,
      bool idPrefix = false,
    }) async {
      t.view.physicalSize = const Size(1200, 4000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      SharedPreferences.setMockInitialValues({
        MemoryCategoryPreferences.key('health'): false,
      });
      final r = InMemoryBrainRepository();
      for (var i = 0; i <= 28; i++) {
        final at = DateTime(_now.year, _now.month, _now.day - i, 8);
        final marked = i == 0;
        await r.upsertCell(
          Cell(
            id: marked && idPrefix ? 'rt:water-0' : 'w-$i',
            family: CellFamily.measurement,
            domain: LifeDomain.life,
            kind: 'water',
            label: 'water',
            occurredAt: at,
            recordedAt: at,
            provenance: Provenance.userStated,
            data: {
              'value': i == 0 ? 40.0 : 6.0 + (i % 3),
              if (marked && source) 'source': 'routine',
              if (marked && routineId) 'routineId': 'r1',
            },
          ),
        );
      }
      final ledger = _Ledger();
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            brainRepositoryProvider.overrideWithValue(r),
            smartQuestionNowProvider.overrideWithValue(() => _now),
            smartQuestionAskedLoaderProvider.overrideWithValue(ledger.load),
            smartQuestionAskedRecorderProvider.overrideWithValue(ledger.record),
          ],
          child: const MaterialApp(
            locale: Locale('tr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: BrainInsightsScreen(asTab: true),
          ),
        ),
      );
      await t.pump();
      await _settle(t);
    }

    for (final c in <(String, bool, bool, bool)>[
      ('yalnız source: routine', true, false, false),
      ('yalnız routineId', false, true, false),
      ('yalnız rt: kimlik öneki', false, false, true),
    ]) {
      testWidgets('${c.$1}: balon yok', (t) async {
        await pumpLife(t, source: c.$2, routineId: c.$3, idPrefix: c.$4);
        expect(_card, findsNothing);
        // Ekranın kendi ölçüm listesi "Su" yazar; soru metni çıkmamalı.
        expect(
          find.textContaining(_tr.smartQuestionShift(_water)),
          findsNothing,
        );
      });
    }

    testWidgets('işaret yok: aynı life hücreleri balon üretir (kontrol)', (
      t,
    ) async {
      await pumpLife(t);
      expect(_card, findsOneWidget);
      expect(
        find.textContaining(_tr.smartQuestionShift(_water)),
        findsOneWidget,
      );
    });
  });
}

/// Tercih okunamıyor.
class _BrokenPrefs extends MemoryCategoryPreferences {
  @override
  Future<Set<String>> build() async => throw StateError('prefs unreadable');
}

// LIFE-118c: akıllı soru balonu. Soru varken görünür, yokken yok; hassas alan
// anahtarı kapalıyken ya da alan bilinmiyorken hiç çıkmaz; kapatma yeniden
// kurulumdan sonra da kalır; en çok bir balon; büyük metinde taşma yok.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/domain/insights/smart_question.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/presentation/brain_insights_screen.dart';
import 'package:lifeos/features/brain/presentation/smart_question_card.dart';
import 'package:lifeos/features/brain/presentation/insight_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';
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
  Map<String, LifeDomain> domains,
) => BrainInsightsView(
  insights: const [],
  labels: const {},
  domains: domains,
  series: const {},
  byKindDay: byKindDay,
);

/// Bellek içi defter (iki "oturum" arasında paylaşılır).
class _Ledger {
  final items = <AskedQuestion>[];
  Future<List<AskedQuestion>> load() async => List.of(items);
  Future<void> record(AskedQuestion q) async => items.add(q);
}

Widget _app(
  BrainInsightsView view,
  _Ledger ledger, {
  Map<String, Object> prefs = const {},
  bool dark = false,
  double scale = 1,
  Locale locale = const Locale('tr'),
  VoidCallback? onAnswer,
  Object? key,
}) {
  SharedPreferences.setMockInitialValues(prefs);
  return ProviderScope(
    key: ValueKey(key ?? 'scope'),
    overrides: [
      brainCrossMetricInsightsProvider.overrideWith((_) async => view),
      smartQuestionNowProvider.overrideWithValue(() => _now),
      smartQuestionAskedLoaderProvider.overrideWithValue(ledger.load),
      smartQuestionAskedRecorderProvider.overrideWithValue(ledger.record),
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
    expect(
      find.textContaining(_tr.smartQuestionShiftUp(_water)),
      findsOneWidget,
    );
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
          _view({'spend': _shift(40)}, {'spend': LifeDomain.finance}),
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
        expect(
          find.bySemanticsLabel(
            RegExp('^${RegExp.escape(_tr.smartQuestionTitle)}\\. '),
          ),
          findsOneWidget,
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
}

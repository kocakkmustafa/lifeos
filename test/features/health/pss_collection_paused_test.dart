// Candidate only: SDK/gen-l10n/widget execution UNRUN.
// Actual product providers/screens/routes; synthetic memory records, no Hive or
// account access. Screen remount/fresh ProviderContainer != process/disk recovery.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/routes/health_routes.dart';
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';
import 'package:lifeos/features/health/domain/services/stress_score_service.dart';
import 'package:lifeos/features/health/presentation/pss10_collection_policy.dart';
import 'package:lifeos/features/health/presentation/screens/pss10_screen.dart';
import 'package:lifeos/features/health/presentation/screens/stress_mind_screen.dart';
import 'package:lifeos/features/health/presentation/widgets/shared/glass_health_card.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/providers/health_viewmodels_provider.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/presentation/screens/stress_front_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

// This is a test-only gate for one stale-frame race, not a production setting.
final _testCollectionEnabledProvider = StateProvider<bool>((ref) => true);

const _targetLocales = <(Locale, String)>[
  (Locale('en'), 'en'),
  (Locale('tr'), 'tr'),
  (Locale('es', '419'), 'es_419'),
  (Locale('pt', 'BR'), 'pt_BR'),
  (Locale('de'), 'de'),
  (Locale('fr'), 'fr'),
  (Locale('ja'), 'ja'),
  (Locale('ar'), 'ar'),
  (Locale('it'), 'it'),
  (Locale('ko'), 'ko'),
  (Locale('id'), 'id'),
  (Locale('pl'), 'pl'),
  (Locale('hi'), 'hi'),
  (Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'), 'zh_Hans'),
];

List<int> _responsesForTotal(int total) {
  var remaining = total;
  return List<int>.generate(10, (index) {
    final points = remaining > 4 ? 4 : remaining;
    remaining -= points;
    return {3, 4, 6, 7}.contains(index) ? 4 - points : points;
  });
}

PSS10Result _previous(int total) => PSS10Result(
  id: 'existing-pause-$total',
  date: DateTime(2026, 10, 19, 9, 17),
  responses: _responsesForTotal(total),
  totalScore: total,
);

Map<String, dynamic> _jsonSnapshot(PSS10Result result) =>
    jsonDecode(jsonEncode(result.toJson())) as Map<String, dynamic>;

Widget _harness(
  ProviderContainer container,
  Widget home, {
  Locale locale = const Locale('en'),
}) => UncontrolledProviderScope(
  container: container,
  child: MaterialApp(
    locale: locale,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

AppLocalizations _l10n(WidgetTester tester, Type screen) =>
    AppLocalizations.of(tester.element(find.byType(screen)))!;

void _expectPausedQuestionnaire(WidgetTester tester, AppLocalizations l10n) {
  expect(find.text(l10n.healthPss10CollectionPaused), findsOneWidget);
  expect(find.text(l10n.healthPss10Submit), findsNothing);
  expect(find.byType(Wrap), findsNothing);
  expect(find.byType(LinearProgressIndicator), findsNothing);
  for (final text in [
    l10n.healthPss10Question1,
    l10n.healthPss10Question2,
    l10n.healthPss10Question3,
    l10n.healthPss10Question4,
    l10n.healthPss10Question5,
    l10n.healthPss10Question6,
    l10n.healthPss10Question7,
    l10n.healthPss10Question8,
    l10n.healthPss10Question9,
    l10n.healthPss10Question10,
  ]) {
    expect(find.text(text), findsNothing);
  }
}

void _expectNoCategory(WidgetTester tester, AppLocalizations l10n) {
  for (final label in [
    l10n.healthPss10InterpretLow,
    l10n.healthPss10InterpretModerate,
    l10n.healthPss10InterpretHigh,
    l10n.healthStressPss10InterpretLow,
    l10n.healthStressPss10InterpretModerate,
    l10n.healthStressPss10InterpretHigh,
  ].toSet()) {
    expect(find.text(label), findsNothing);
  }
}

GoRoute _actualRoute(String path) => healthRoutes
    .whereType<GoRoute>()
    .singleWhere((route) => route.path == path);

GoRouter _router({String initialLocation = '/'}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => Scaffold(
        body: ElevatedButton(
          onPressed: () => context.push('/health/pss10'),
          child: const Text('Open questionnaire route'),
        ),
      ),
    ),
    _actualRoute('/health/pss10'),
    _actualRoute('/health/stress-analytics'),
    _actualRoute('/today/health/stress'),
  ],
);

Widget _routerHarness(ProviderContainer container, GoRouter router) =>
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );

Future<void> _answer(WidgetTester tester, List<int> responses) async {
  for (var index = 0; index < responses.length; index++) {
    final option = find
        .descendant(
          of: find.byType(Wrap).at(index),
          matching: find.byType(GestureDetector),
        )
        .at(responses[index]);
    await tester.ensureVisible(option);
    await tester.tap(option);
    await tester.pump();
  }
}

// Real HealthEntriesNotifier drives the real StressFrontScreen; only its storage
// boundary is synthetic. No durable write/reopen/restore acceptance is inferred.
class _MemoryDailyEntries extends DailyEntryRepository {
  final records = <DailyEntry>[];

  @override
  bool get isReady => true;

  @override
  List<DailyEntry> listEntriesByDate(
    DateTime date, {
    String module = 'health',
  }) => records
      .where(
        (entry) =>
            entry.dateBucket == DateTime(date.year, date.month, date.day) &&
            entry.module == module,
      )
      .toList();

  @override
  List<DailyEntry> listEntriesByDateRange(
    DateTime start,
    DateTime end,
    String trackerType,
  ) => records
      .where(
        (entry) =>
            entry.trackerType == trackerType &&
            !entry.dateBucket.isBefore(
              DateTime(start.year, start.month, start.day),
            ) &&
            !entry.dateBucket.isAfter(DateTime(end.year, end.month, end.day)),
      )
      .toList();

  @override
  Future<DailyEntry> addEntry(DailyEntry entry) async {
    records.add(entry);
    return entry;
  }
}

void main() {
  test('fresh production policy defaults false without an opt-in', () {
    final first = ProviderContainer();
    final second = ProviderContainer();
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    expect(first.read(pss10CollectionEnabledProvider), isFalse);
    expect(second.read(pss10CollectionEnabledProvider), isFalse);
    expect(first.read(latestPSS10Provider), isNull);
    expect(second.read(latestPSS10Provider), isNull);
  });

  // Requires all14 ARBs + the new canonical pause key to be generated first.
  // localeName prevents an English fallback from being counted as a new locale.
  for (final (locale, expectedLocaleName) in _targetLocales) {
    testWidgets(
      '$expectedLocaleName direct screen has pause copy and no collection',
      (tester) async {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        await tester.pumpWidget(
          _harness(container, const PSS10Screen(), locale: locale),
        );
        await tester.pumpAndSettle();
        final l10n = _l10n(tester, PSS10Screen);
        expect(l10n.localeName, expectedLocaleName);
        expect(l10n.healthPss10CollectionPaused.trim(), isNotEmpty);
        _expectPausedQuestionnaire(tester, l10n);
        expect(container.read(latestPSS10Provider), isNull);
        expect(find.text(l10n.healthStressPss10LatestScore(0)), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final total in [0, 13, 14, 26, 27, 40]) {
    testWidgets(
      'paused existing total $total stays numeric and retake is disabled',
      (tester) async {
        final previous = _previous(total);
        final jsonBefore = _jsonSnapshot(previous);
        final scoreBefore = StressScoreService.compute(latestPSS: previous);
        final container = ProviderContainer(
          overrides: [moodRecordsProvider.overrideWith((ref) async => [])],
        );
        addTearDown(container.dispose);
        container.read(latestPSS10Provider.notifier).state = previous;
        await tester.pumpWidget(_harness(container, const StressMindScreen()));
        await tester.pumpAndSettle();
        final l10n = _l10n(tester, StressMindScreen);
        final scoreLabel = l10n.healthStressPss10LatestScore(total);
        expect(find.text(scoreLabel), findsOneWidget);
        expect(
          tester.widget<Text>(find.text(scoreLabel)).style!.color,
          LifePalette.of(
            tester.element(find.byType(StressMindScreen)),
          ).inkPrimary,
        );
        expect(
          find.text(l10n.healthStressPss10Completed('19/10/2026')),
          findsOneWidget,
        );
        expect(find.text(l10n.healthPss10CollectionPaused), findsOneWidget);
        expect(find.text(l10n.healthPss10ResultDisclaimer), findsOneWidget);
        final retake = find.widgetWithText(
          ElevatedButton,
          l10n.healthStressPss10Retake,
        );
        expect(tester.widget<ElevatedButton>(retake).onPressed, isNull);
        _expectNoCategory(tester, l10n);
        expect(container.read(latestPSS10Provider), same(previous));
        expect(container.read(stressAnalyticsVMProvider).pss10, same(previous));
        expect(previous.toJson(), jsonBefore);
        final scoreAfter = StressScoreService.compute(
          latestPSS: container.read(latestPSS10Provider),
        );
        expect(scoreAfter.value, scoreBefore.value);
        expect(scoreAfter.confidence, scoreBefore.confidence);
        expect(scoreAfter.explain, scoreBefore.explain);
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets(
    'empty StressMind disables take without inventing a zero result',
    (tester) async {
      final container = ProviderContainer(
        overrides: [moodRecordsProvider.overrideWith((ref) async => [])],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(_harness(container, const StressMindScreen()));
      await tester.pumpAndSettle();
      final l10n = _l10n(tester, StressMindScreen);
      final take = find.widgetWithText(
        ElevatedButton,
        l10n.healthStressPss10Take,
      );
      expect(tester.widget<ElevatedButton>(take).onPressed, isNull);
      expect(find.text(l10n.healthPss10CollectionPaused), findsOneWidget);
      expect(find.text(l10n.healthStressPss10LatestScore(0)), findsNothing);
      expect(container.read(latestPSS10Provider), isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('actual route push back and reopen preserve the old RAM result', (
    tester,
  ) async {
    final container = ProviderContainer();
    final router = _router();
    addTearDown(container.dispose);
    addTearDown(router.dispose);
    final previous = _previous(27);
    final jsonBefore = _jsonSnapshot(previous);
    container.read(latestPSS10Provider.notifier).state = previous;
    await tester.pumpWidget(_routerHarness(container, router));
    await tester.pumpAndSettle();
    for (var reopen = 0; reopen < 2; reopen++) {
      await tester.tap(find.text('Open questionnaire route'));
      await tester.pumpAndSettle();
      final l10n = _l10n(tester, PSS10Screen);
      _expectPausedQuestionnaire(tester, l10n);
      expect(find.text(l10n.healthStressPss10LatestScore(27)), findsOneWidget);
      expect(
        find.text(l10n.healthStressPss10Completed('19/10/2026')),
        findsOneWidget,
      );
      expect(container.read(latestPSS10Provider), same(previous));
      expect(previous.toJson(), jsonBefore);
      expect(router.canPop(), isTrue);
      final back = find.byType(BackButton);
      expect(back, findsOneWidget);
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(find.text('Open questionnaire route'), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'actual direct deep link cannot enable collection with query flags',
    (tester) async {
      final container = ProviderContainer();
      final router = _router(
        initialLocation: '/health/pss10?enabled=true&collect=1',
      );
      addTearDown(container.dispose);
      addTearDown(router.dispose);
      await tester.pumpWidget(_routerHarness(container, router));
      await tester.pumpAndSettle();
      _expectPausedQuestionnaire(tester, _l10n(tester, PSS10Screen));
      expect(container.read(pss10CollectionEnabledProvider), isFalse);
      expect(container.read(latestPSS10Provider), isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'fresh scope stays paused and synthetic old JSON is not reclassified',
    (tester) async {
      final previous = _previous(14);
      final jsonBefore = _jsonSnapshot(previous);
      final first = ProviderContainer();
      first.read(latestPSS10Provider.notifier).state = previous;
      await tester.pumpWidget(_harness(first, const PSS10Screen()));
      await tester.pumpAndSettle();
      _expectPausedQuestionnaire(tester, _l10n(tester, PSS10Screen));
      await tester.pumpWidget(const SizedBox());
      first.dispose();

      final fresh = ProviderContainer();
      addTearDown(fresh.dispose);
      expect(fresh.read(pss10CollectionEnabledProvider), isFalse);
      // The current product provider is RAM-only. No disk restoration is claimed.
      expect(fresh.read(latestPSS10Provider), isNull);
      final syntheticRestored = PSS10Result.fromJson(jsonBefore);
      fresh.read(latestPSS10Provider.notifier).state = syntheticRestored;
      await tester.pumpWidget(_harness(fresh, const PSS10Screen()));
      await tester.pumpAndSettle();
      final l10n = _l10n(tester, PSS10Screen);
      _expectPausedQuestionnaire(tester, l10n);
      expect(find.text(l10n.healthStressPss10LatestScore(14)), findsOneWidget);
      expect(fresh.read(latestPSS10Provider), same(syntheticRestored));
      expect(syntheticRestored.toJson(), jsonBefore);
      _expectNoCategory(tester, l10n);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'stale answered frame cannot submit after its test-only gate closes',
    (tester) async {
      final previous = _previous(20);
      final jsonBefore = _jsonSnapshot(previous);
      final container = ProviderContainer(
        overrides: [
          pss10CollectionEnabledProvider.overrideWith(
            (ref) => ref.watch(_testCollectionEnabledProvider),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.read(latestPSS10Provider.notifier).state = previous;
      await tester.pumpWidget(_harness(container, const PSS10Screen()));
      await tester.pumpAndSettle();
      final l10n = _l10n(tester, PSS10Screen);
      await _answer(tester, _responsesForTotal(40));
      final submit = find.widgetWithText(
        ElevatedButton,
        l10n.healthPss10Submit,
      );
      await tester.ensureVisible(submit);
      expect(tester.widget<ElevatedButton>(submit).onPressed, isNotNull);
      // Deliberately no pump between gate change and a genuine tap on the old
      // rendered button: _submit must re-read policy, not trust the old frame.
      container.read(_testCollectionEnabledProvider.notifier).state = false;
      await tester.tap(submit);
      expect(container.read(latestPSS10Provider), same(previous));
      expect(previous.toJson(), jsonBefore);
      await tester.pumpAndSettle();
      _expectPausedQuestionnaire(tester, l10n);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'daily slider logging still changes its real provider while PSS is paused',
    (tester) async {
      final previous = _previous(26);
      final container = ProviderContainer(
        overrides: [moodRecordsProvider.overrideWith((ref) async => [])],
      );
      addTearDown(container.dispose);
      container.read(latestPSS10Provider.notifier).state = previous;
      container.read(dailyStressValuesProvider.notifier).state = [2, 4];
      await tester.pumpWidget(_harness(container, const StressMindScreen()));
      await tester.pumpAndSettle();
      final l10n = _l10n(tester, StressMindScreen);
      final slider = find.byType(Slider);
      await tester.ensureVisible(slider);
      await tester.drag(slider, const Offset(55, 0));
      await tester.pump();
      final selected = tester.widget<Slider>(slider).value;
      final log = find.widgetWithText(
        ElevatedButton,
        l10n.healthStressLogToday,
      );
      await tester.ensureVisible(log);
      await tester.tap(log);
      await tester.pumpAndSettle();
      expect(container.read(dailyStressValuesProvider), [2.0, 4.0, selected]);
      expect(container.read(stressAnalyticsVMProvider).dailyStressHistory, [
        2.0,
        4.0,
        selected,
      ]);
      expect(container.read(latestPSS10Provider), same(previous));
      expect(container.read(pss10CollectionEnabledProvider), isFalse);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'breathwork controls still update their real provider while PSS is paused',
    (tester) async {
      final container = ProviderContainer(
        overrides: [moodRecordsProvider.overrideWith((ref) async => [])],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(_harness(container, const StressMindScreen()));
      await tester.pumpAndSettle();
      final l10n = _l10n(tester, StressMindScreen);
      final card = find.ancestor(
        of: find.text(l10n.healthStressBreathworkTitle),
        matching: find.byType(GlassHealthCard),
      );
      expect(card, findsOneWidget);
      final plus = find.descendant(
        of: card,
        matching: find.widgetWithIcon(IconButton, Icons.add_circle_outline),
      );
      await tester.ensureVisible(plus);
      await tester.tap(plus);
      await tester.pumpAndSettle();
      expect(container.read(breathworkSessionsWeekProvider), 1);
      final minus = find.descendant(
        of: card,
        matching: find.widgetWithIcon(IconButton, Icons.remove_circle_outline),
      );
      await tester.tap(minus);
      await tester.pumpAndSettle();
      expect(container.read(breathworkSessionsWeekProvider), 0);
      expect(container.read(latestPSS10Provider), isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'actual today route and daily check-in remain usable with memory storage',
    (tester) async {
      final previous = _previous(13);
      final jsonBefore = _jsonSnapshot(previous);
      final day = DateTime(2026, 10, 19);
      final repo = _MemoryDailyEntries();
      final container = ProviderContainer(
        overrides: [
          moodRecordsProvider.overrideWith((ref) async => []),
          dailyEntryRepositoryProvider.overrideWithValue(repo),
          todayDateProvider.overrideWith((ref) => day),
        ],
      );
      final router = _router(initialLocation: '/health/stress-analytics');
      addTearDown(container.dispose);
      addTearDown(router.dispose);
      container.read(latestPSS10Provider.notifier).state = previous;
      await tester.pumpWidget(_routerHarness(container, router));
      await tester.pumpAndSettle();
      final stressL10n = _l10n(tester, StressMindScreen);
      final openToday = find.byTooltip(stressL10n.healthStressLogTooltip);
      await tester.tap(openToday);
      await tester.pumpAndSettle();
      expect(find.byType(StressFrontScreen), findsOneWidget);
      final l10n = _l10n(tester, StressFrontScreen);
      final frontList = find.descendant(
        of: find.byType(StressFrontScreen),
        matching: find.byType(ListView),
      );
      expect(frontList, findsOneWidget);
      final scrollable = find.descendant(
        of: frontList,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      );
      expect(scrollable, findsOneWidget);
      final save = find.descendant(
        of: frontList,
        matching: find.widgetWithText(ElevatedButton, l10n.todayStressSave),
      );
      await tester.scrollUntilVisible(
        save.hitTestable(),
        200,
        scrollable: scrollable,
        maxScrolls: 12,
      );
      await tester.pump();
      expect(save, findsOneWidget);
      expect(save.hitTestable(), findsOneWidget);
      expect(tester.widget<ElevatedButton>(save).onPressed, isNotNull);
      await tester.tap(save);
      await tester.pumpAndSettle();
      final scores = repo.records
          .where((entry) => entry.trackerType == TrackerTypes.stressScore)
          .toList();
      expect(scores, hasLength(1));
      expect(scores.single.date, day);
      expect(scores.single.value.isFinite, isTrue);
      expect(scores.single.source, EntrySources.manual);
      expect(container.read(healthEntriesProvider(day)), isNotEmpty);
      expect(find.text(l10n.todaySaved), findsOneWidget);
      expect(container.read(latestPSS10Provider), same(previous));
      expect(previous.toJson(), jsonBefore);
      expect(container.read(pss10CollectionEnabledProvider), isFalse);
      expect(tester.takeException(), isNull);
    },
  );
}

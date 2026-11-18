// LIFE-UI-08d (founder decision 2026-11-18, "a seçelim"): the 2026-10-21 pause
// is lifted. Collection happens in chat, not on these screens; the screens stay
// read-only, show the persisted result and link to chat. These cover them.
// Actual product providers/screens/routes; synthetic memory records, no Hive or
// account access. Screen remount/fresh ProviderContainer != process/disk recovery.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/routes/health_routes.dart';
import 'package:lifeos/features/health/data/repositories/pss10_repository.dart';
import 'package:lifeos/features/health/domain/entities/questionnaire.dart';
import 'package:lifeos/features/health/domain/services/stress_score_service.dart';
import 'package:lifeos/features/health/presentation/screens/pss10_screen.dart';
import 'package:lifeos/features/health/presentation/screens/stress_mind_screen.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/health/providers/health_viewmodels_provider.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/data/repositories/daily_entry_repository.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/presentation/screens/stress_front_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';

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
  expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
  expect(find.byType(Wrap), findsNothing);
  expect(find.byType(LinearProgressIndicator), findsNothing);
  expect(
    find.descendant(
      of: find.byType(PSS10Screen),
      matching: find.byType(ElevatedButton),
    ),
    findsNothing,
  );
}

void _expectNoCategory() {
  for (final label in const [
    'Low perceived stress',
    'Moderate perceived stress',
    'High perceived stress',
  ]) {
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

// LIFE-UI-08d: PSS-10 artık kalıcı depodan okunur (tek kaynak). Test deposu
// bellek içi sahte; Hive/hesap yok. Gerçek Hive turu: pss10_persistence_test.
class _MemPss extends Pss10Repository {
  List<PSS10Result> items = [];
  @override
  Future<List<PSS10Result>> getAll() async => items;
}

final _mem = _MemPss();
final _memOverride = pss10RepoProvider.overrideWithValue(_mem);

void main() {
  setUp(() => _mem.items = []);
  test('fresh scopes start without an invented result', () {
    final first = ProviderContainer(overrides: [_memOverride]);
    final second = ProviderContainer(overrides: [_memOverride]);
    addTearDown(first.dispose);
    addTearDown(second.dispose);
    expect(first.read(latestPSS10Provider), isNull);
    expect(second.read(latestPSS10Provider), isNull);
  });

  // localeName prevents an English fallback from being counted as a new locale.
  for (final (locale, expectedLocaleName) in _targetLocales) {
    testWidgets(
      '$expectedLocaleName direct screen has pause copy and no collection',
      (tester) async {
        final container = ProviderContainer(overrides: [_memOverride]);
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
      'paused existing total $total stays numeric with no collection entry',
      (tester) async {
        final previous = _previous(total);
        final jsonBefore = _jsonSnapshot(previous);
        final scoreBefore = StressScoreService.compute(latestPSS: previous);
        final container = ProviderContainer(
          overrides: [
            _memOverride,
            moodRecordsProvider.overrideWith((ref) async => []),
          ],
        );
        addTearDown(container.dispose);
        _mem.items = [previous];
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
        expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
        expect(find.text(l10n.healthPss10ResultDisclaimer), findsOneWidget);
        expect(find.byIcon(Icons.edit_note), findsNothing);
        _expectNoCategory();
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
    'empty StressMind offers no collection and invents no zero result',
    (tester) async {
      final container = ProviderContainer(
        overrides: [
          _memOverride,
          moodRecordsProvider.overrideWith((ref) async => []),
        ],
      );
      addTearDown(container.dispose);
      await tester.pumpWidget(_harness(container, const StressMindScreen()));
      await tester.pumpAndSettle();
      final l10n = _l10n(tester, StressMindScreen);
      expect(find.byIcon(Icons.edit_note), findsNothing);
      expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
      expect(find.text(l10n.healthStressPss10LatestScore(0)), findsNothing);
      expect(container.read(latestPSS10Provider), isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('actual route push back and reopen preserve the old RAM result', (
    tester,
  ) async {
    final container = ProviderContainer(overrides: [_memOverride]);
    final router = _router();
    addTearDown(container.dispose);
    addTearDown(router.dispose);
    final previous = _previous(27);
    final jsonBefore = _jsonSnapshot(previous);
    _mem.items = [previous];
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
      final back = find.byTooltip('Back');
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
      final container = ProviderContainer(overrides: [_memOverride]);
      final router = _router(
        initialLocation: '/health/pss10?enabled=true&collect=1',
      );
      addTearDown(container.dispose);
      addTearDown(router.dispose);
      await tester.pumpWidget(_routerHarness(container, router));
      await tester.pumpAndSettle();
      _expectPausedQuestionnaire(tester, _l10n(tester, PSS10Screen));
      expect(container.read(latestPSS10Provider), isNull);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'fresh scope reads the persisted result from the store (single source)',
    (tester) async {
      final previous = _previous(14);
      final jsonBefore = _jsonSnapshot(previous);
      _mem.items = [previous];
      final first = ProviderContainer(overrides: [_memOverride]);
      await tester.pumpWidget(_harness(first, const PSS10Screen()));
      await tester.pumpAndSettle();
      _expectPausedQuestionnaire(tester, _l10n(tester, PSS10Screen));
      await tester.pumpWidget(const SizedBox());
      first.dispose();

      final fresh = ProviderContainer(overrides: [_memOverride]);
      addTearDown(fresh.dispose);
      await tester.pumpWidget(_harness(fresh, const PSS10Screen()));
      await tester.pumpAndSettle();
      final l10n = _l10n(tester, PSS10Screen);
      _expectPausedQuestionnaire(tester, l10n);
      expect(find.text(l10n.healthStressPss10LatestScore(14)), findsOneWidget);
      expect(fresh.read(latestPSS10Provider)!.toJson(), jsonBefore);
      _expectNoCategory();
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'LIFE-UI-04: stress screen is read-only (no slider, no counters) and links to chat',
    (tester) async {
      final previous = _previous(26);
      final container = ProviderContainer(
        overrides: [
          _memOverride,
          moodRecordsProvider.overrideWith((ref) async => []),
        ],
      );
      addTearDown(container.dispose);
      _mem.items = [previous];
      container.read(dailyStressValuesProvider.notifier).state = [2, 4];
      await tester.pumpWidget(_harness(container, const StressMindScreen()));
      await tester.pumpAndSettle();
      expect(find.byType(Slider), findsNothing);
      expect(find.byType(ElevatedButton), findsNothing);
      expect(find.byIcon(Icons.add_circle_outline), findsNothing);
      expect(find.byIcon(Icons.remove_circle_outline), findsNothing);
      expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
      expect(container.read(dailyStressValuesProvider), [2.0, 4.0]);
      expect(container.read(breathworkSessionsWeekProvider), 0);
      expect(container.read(latestPSS10Provider), same(previous));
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
          _memOverride,
          moodRecordsProvider.overrideWith((ref) async => []),
          dailyEntryRepositoryProvider.overrideWithValue(repo),
          todayDateProvider.overrideWith((ref) => day),
        ],
      );
      final router = _router(initialLocation: '/today/health/stress');
      addTearDown(container.dispose);
      addTearDown(router.dispose);
      _mem.items = [previous];
      await tester.pumpWidget(_routerHarness(container, router));
      await tester.pumpAndSettle();
      expect(find.byType(StressFrontScreen), findsOneWidget);
      final l10n = _l10n(tester, StressFrontScreen);
      // LIFE-UI-04: ön ekran yalnız gösterir; "Kaydet" ve elle girişler kalktı,
      // yerine "Sohbette ekle" satırı geldi. Ekran hiçbir kayıt yazmaz.
      await tester.scrollUntilVisible(find.byType(LifeChatLink), 300);
      expect(find.byType(LifeChatLink), findsOneWidget);
      expect(find.text(l10n.todayStressSave), findsNothing);
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(ElevatedButton), findsNothing);
      expect(
        repo.records.where((e) => e.trackerType == TrackerTypes.stressScore),
        isEmpty,
      );
      await container.read(pss10ResultsProvider.future);
      expect(container.read(latestPSS10Provider), same(previous));
      expect(previous.toJson(), jsonBefore);
      expect(tester.takeException(), isNull);
    },
  );
}

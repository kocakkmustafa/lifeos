// L2-231: what the store build gives a person. Every switch of
// tool/policy/build_settings.json is named here, on or off; one that is off
// has its reason in the list. Then the screens of each switch that is on are
// opened the way the app opens them: the real start, the real router and the
// switch values of the store build, with an entry saved by the writer of
// the money screens.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/decision_providers.dart';
import 'package:lifeos/app/router.dart';
import 'package:lifeos/core/auth/auth_link.dart';
import 'package:lifeos/core/config/runtime_flags.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/decisions/experiment.dart';
import 'package:lifeos/core/search/period_answer.dart' show periodDayKey;
import 'package:lifeos/core/services/memory_category_preferences.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/discover/discover_lens.dart';
import 'package:lifeos/domain/memory/memory_command.dart';
import 'package:lifeos/features/decisions/decision_switches.dart';
import 'package:lifeos/features/decisions/experiment_card.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/providers/cashflow_scenario_providers.dart';
import 'package:lifeos/features/health/health_analysis_switch.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/presentation/screens/health_analytics_screen.dart';
import 'package:lifeos/features/home/start_screen_choice.dart';
import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/today/domain/quick_capture_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/l10n/app_localizations_en.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'di/story_binding_harness.dart';

/// Every switch of the list: true = on in the store build.
const _store = <String, bool>{
  'ENABLE_CASHFLOW_FORECAST': true,
  'captureFillsPastWeekday': true,
  'kExperiment': true,
  'kMemoryChatCommands': true,
  'kPremiumGatingEnabled': true,
  'kProgressiveStart': true,
  'E2E': false,
  'ENABLE_AI_GATEWAY': false,
  'ENABLE_CLOUD_SYNC': false,
  'ENABLE_EVENT_BRIDGE': false,
  'ENABLE_MCP': false,
  'ENABLE_NEHIR': false,
  'ENABLE_USAGE_COUNTING': false,
  'CLOSE_OLD_AUTH_LINKS': false,
  'LIFEOS_LEGACY_COPY': false,
  'LIFEOS_LEGACY_HANDOVER': false,
  'kAffordCheck': false,
  'kChatEntryContext': false,
  'kCorrectionLearning': false,
  'kDevMode': false,
  'kHealthAnalysis': false,
  'kImageTextReading': false,
  'kImageTextReadingAndroid': false,
  'kMcpHealthOpen': false,
  'kMeaningRemote': false,
  'kMeaningSearch': false,
  'kMentorLimits': false,
  'kPeriodAiSummary': false,
  'kQuickIntents': false,
  'kRecordSearch': false,
  'kRelatedRecords': false,
  'kRitual': false,
  'kSourceStrip': false,
  'kStorySlice': false,
  'kWatchIntents': false,
  'kWeeklySupport': false,
};

final _list =
    jsonDecode(File('tool/policy/build_settings.json').readAsStringSync())
        as Map<String, dynamic>;

Map<String, dynamic> _part(String name) => _list[name] as Map<String, dynamic>;

final _en = AppLocalizationsEn();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every switch is named, on or off; each one off has its reason', () {
    final listed = <String, bool>{
      for (final MapEntry(:key, :value) in _part('defines').entries)
        if ((value as Map)['type'] == 'switch') key: value['store'] == 'on',
      for (final MapEntry(:key, :value) in _part('constants').entries)
        key: (value as Map)['value'] as bool,
    };
    expect(listed, _store);
    final held = _part('store_off')['switches'] as Map<String, dynamic>;
    for (final MapEntry(:key, :value) in _store.entries) {
      if (value) {
        expect(held, isNot(contains(key)), reason: '$key is on');
        continue;
      }
      final why = held[key] as Map<String, dynamic>?;
      expect(why, isNotNull, reason: '$key is off without a reason');
      for (final field in ['held_by', 'reason', 'until', 'moment']) {
        expect(why![field], isNotEmpty, reason: '$key, $field');
      }
    }
  });

  test('the code of the switches that are on says the same', () {
    expect(kMemoryChatCommands, isTrue);
    expect(kProgressiveStart, isTrue);
    expect(kExperiment, isTrue);
    expect(kHealthAnalysis, isFalse);
    // Built with the settings file of the store, the setting itself is on.
    if (const String.fromEnvironment('BUILD_ENV') == 'production') {
      expect(kCashflowForecast, isTrue);
    }
  });

  group('opened as in the store build', () {
    final h = StoryBindingHarness();
    late ProviderContainer container;
    late GoRouter router;

    setUp(() async {
      await h.setUp();
      SharedPreferences.setMockInitialValues({
        for (final c in MemoryCategoryPreferences.categories)
          MemoryCategoryPreferences.key(c): true,
      });
      await HiveService.writeAgeDeclaration('adult');
      await HiveService.writeMedicalDisclaimerAccepted(true);
      await HiveService.writeOnboardingCompleted(true);
      // As at start: open before any screen.
      await HabitRepository().ensureBoxOpen();
    });

    tearDown(h.tearDown);

    /// Frames in the real zone: a box or a table a screen opens is then really
    /// opened, and closed again at the end.
    Future<void> settle(WidgetTester t, [int rounds = 30]) =>
        t.runAsync(() async {
          for (var i = 0; i < rounds; i++) {
            await Future<void>.delayed(const Duration(milliseconds: 10));
            await t.pump(const Duration(milliseconds: 50));
          }
        });

    Future<void> tap(WidgetTester t, Finder what) async {
      await t.runAsync(() => t.tap(what));
      await settle(t);
    }

    /// An expense of ten days ago, saved by the writer of the money screens.
    Future<void> spend(double amount) => container
        .read(financeEntryServiceProvider)
        .record(
          type: 'expense',
          amount: amount,
          note: 'market',
          date: DateTime.now().subtract(const Duration(days: 10)),
        );

    /// [body] on the whole app at [start]; the tree and the providers end
    /// inside the test, so no timer outlives it.
    void opens(
      String name,
      String start,
      Future<void> Function(WidgetTester t) body, {
      double? saved,
    }) => testWidgets(name, (t) async {
      t.view.physicalSize = const Size(1000, 6000);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(h.db),
          aiAvailableProvider.overrideWith((ref) async => false),
          healthPlatformServiceProvider.overrideWithValue(
            HealthPlatformServiceStub(),
          ),
          cashflowForecastEnabledProvider.overrideWithValue(
            _store['ENABLE_CASHFLOW_FORECAST']!,
          ),
        ],
      );
      if (saved != null) await t.runAsync(() => spend(saved));
      router = buildAppRouter(
        nehirEnabled: _store['ENABLE_NEHIR']!,
        cashflowForecastEnabled: _store['ENABLE_CASHFLOW_FORECAST']!,
        mcpEnabled: _store['ENABLE_MCP']!,
        unlinkedScreens: false,
      );
      await t.runAsync(
        () => t.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              routerConfig: router,
              theme: buildAppTheme(),
              locale: const Locale('en'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
            ),
          ),
        ),
      );
      router.go(start);
      try {
        await settle(t);
        await body(t);
      } finally {
        await t.pumpWidget(const SizedBox());
        container.dispose();
        router.dispose();
        await settle(t, 5);
      }
    });

    opens('the cash flow from the finance screen', '/finance', (t) async {
      await tap(t, find.text('Cash flow'));
      expect(
        router.routerDelegate.currentConfiguration.last.matchedLocation,
        '/finance/forecast',
      );
      expect(find.byKey(const Key('forecast-disclaimer')), findsOneWidget);
      expect(find.byKey(const Key('forecast-error')), findsNothing);
      // The entry saved ten days ago is what the forecast is made of.
      expect(find.byKey(const Key('forecast-empty')), findsNothing);
      expect(find.text(_en.financeForecastVar), findsOneWidget);
    }, saved: 900);

    opens(
      'an update keeps the start screen it knows, with the way to the '
          'simpler one',
      '/home',
      (t) async {
        for (final lens in discoverLenses) {
          expect(
            find.byKey(ValueKey('area-row:${lens.route}')),
            findsOneWidget,
          );
        }
        await tap(t, find.text(_en.startShowSimple));
        expect(find.text(_en.startSimpleIntro), findsOneWidget);
        // The river is not in the store build: never offered.
        expect(find.text(_en.startShowRiver), findsNothing);
        await tap(t, find.text(_en.startShowFormer));
        expect(find.text(_en.startSimpleIntro), findsNothing);
      },
    );

    opens(
      'a personal experiment over entries saved by the chat, from the consent '
          'to the stop',
      '/brain/insights',
      (t) async {
        final today = DateTime.now();
        DateTime ago(int days) =>
            DateTime(today.year, today.month, today.day - days, 9);
        Future<void> say(CaptureType type, double amount, int daysAgo) =>
            container.read(quickCaptureApplyProvider).apply([
              CapturedEntry(type: type, amount: amount, raw: 'x'),
            ], ago(daysAgo));
        await t.runAsync(() async {
          // Two days with water, each drunk in two parts, two without.
          for (final (day, sleep) in [(5, 8.0), (4, 5.0), (3, 6.0), (2, 7.0)]) {
            await say(CaptureType.sleep, sleep, day);
          }
          for (final day in [5, 3]) {
            await say(CaptureType.water, 500, day);
            await say(CaptureType.water, 1500, day);
          }
        });
        // Before the consent nothing is read or shown.
        expect(find.byKey(const ValueKey('experiment-none')), findsOneWidget);
        expect(find.textContaining('on average'), findsNothing);

        Future<void> started(String condition, String outcome) async {
          await t.runAsync(
            () => container
                .read(experimentStoreProvider)
                .start(
                  ExperimentPlan(
                    condition: condition,
                    outcome: outcome,
                    startDay: periodDayKey(ago(6)),
                  ),
                  scope: ScopeService.currentScope(),
                ),
          );
          container.invalidate(experimentPlanProvider);
          await settle(t);
        }

        await started('water', 'sleep');
        expect(find.text('Sleep: 7 on average'), findsOneWidget);
        expect(find.text('Sleep: 6 on average'), findsOneWidget);
        // What adds up over a day is the average of the days, not of the
        // single entries.
        await started('sleep', 'water');
        expect(find.text('Water: 2,000 on average'), findsOneWidget);

        await tap(t, find.byKey(const ValueKey('experiment-stop')));
        expect(find.byKey(const ValueKey('experiment-none')), findsOneWidget);
        expect(
          container
              .read(experimentStoreProvider)
              .current(scope: ScopeService.currentScope()),
          isNull,
        );
      },
    );

    opens('the health analysis cannot be reached', '/health', (t) async {
      // The screen is there with its other rows, this one is not offered.
      expect(
        find.byKey(const ValueKey('health-row:/health/timeline')),
        findsOneWidget,
      );
      expect(find.text(_en.healthStringsAreaHealthAnalytics), findsNothing);
      // Typed, kept from an earlier version, or from a link.
      for (final address in [
        '/health/analytics',
        '/health/analytics/',
        '/health/analytics?from=link',
        'lifeos://app/health/analytics',
      ]) {
        router.go(address);
        await settle(t, 10);
        expect(
          router.routerDelegate.currentConfiguration.isError,
          isTrue,
          reason: address,
        );
        expect(find.byType(HealthAnalyticsScreen), findsNothing);
        expect(
          find.text(_en.paywallLabelHealthAnalytics),
          findsNothing,
          reason: address,
        );
      }
      // A web link is refused like every foreign one.
      router.go('https://lifeos.app/health/analytics');
      await settle(t, 10);
      expect(
        router.routerDelegate.currentConfiguration.last.matchedLocation,
        kAuthLinkRefusedPath,
      );
      expect(find.byType(HealthAnalyticsScreen), findsNothing);
      // The screen that holds no such warnings still opens.
      router.go('/health/biology');
      await settle(t, 10);
      expect(router.routerDelegate.currentConfiguration.isError, isFalse);
    });

    opens('a memory command in the chat is answered there', '/chat', (t) async {
      await t.enterText(
        find.byKey(const ValueKey('chat-input')),
        'forget that I live in Ankara',
      );
      await t.pump();
      await tap(t, find.byKey(const ValueKey('chat-send')));
      expect(find.text(_en.memoryChatNotFound), findsOneWidget);
    });

    opens(
      'a first setup on an empty phone starts simple; an area comes with '
          'its first entry',
      '/today',
      (t) async {
        await t.runAsync(
          () => container.read(startNewPersonMarkProvider)(
            setupFinished: false,
            setupLoggedWater: false,
          ),
        );
        container.invalidate(startScreenChoiceProvider);
        router.go('/home');
        await settle(t);
        final money = find.byKey(const ValueKey('area-row:/finance'));
        expect(find.text(_en.startSimpleIntro), findsOneWidget);
        expect(money, findsNothing);
        await t.runAsync(() => spend(900));
        router.go('/today');
        await settle(t);
        router.go('/home');
        await settle(t);
        expect(money, findsOneWidget);
        expect(find.text(_en.startHiddenAreas(4)), findsOneWidget);
      },
    );
  });
}

// L2-088: the progressive start screen. A new person sees the chat and the
// areas they use; more appears as they use the app; one row leads back to the
// former start screen at any time and changes no record; a person who
// updates keeps the former start screen until they choose; with the switch
// off `/home` is the former start screen.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/domain/discover/discover_lens.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/home/home_screen.dart';
import 'package:lifeos/features/home/start_screen_choice.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

final _en = lookupAppLocalizations(const Locale('en'));

Map<String, Set<String>> _days({
  int health = 0,
  int finance = 0,
  int education = 0,
  int journal = 0,
}) {
  Set<String> n(int c, int from) => {
    for (var i = 0; i < c; i++)
      '2026-${(1 + (from + i) ~/ 28).toString().padLeft(2, '0')}-'
          '${(1 + (from + i) % 28).toString().padLeft(2, '0')}',
  };
  return {
    'health': n(health, 0),
    'finance': n(finance, 100),
    'education': n(education, 200),
    'journal': n(journal, 300),
  };
}

Future<void> _pump(
  WidgetTester t, {
  required bool progressive,
  Map<String, Set<String>>? days,
  List<Override> extra = const [],
}) async {
  t.view.physicalSize = const Size(900, 3200);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      GoRoute(
        path: '/home',
        builder: (_, _) => HomeScreen(progressive: progressive),
      ),
      GoRoute(
        path: '/chat',
        builder: (_, _) => const Scaffold(key: ValueKey('chat')),
      ),
      for (final lens in discoverLenses)
        GoRoute(
          path: lens.route,
          builder: (_, _) => Scaffold(key: ValueKey('area:${lens.route}')),
        ),
    ],
  );
  addTearDown(router.dispose);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        healthPlatformServiceProvider.overrideWithValue(
          HealthPlatformServiceStub(),
        ),
        startRecordDaysProvider.overrideWithValue(days ?? _days()),
        ...extra,
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: buildAppTheme(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  await t.pump(const Duration(milliseconds: 300));
}

class _Choice extends StartScreenChoiceNotifier {
  _Choice(this.initial);
  final StartScreenChoice initial;
  @override
  Future<StartScreenChoice> build() async => initial;
}

Override _choice(StartScreenChoice c) =>
    startScreenChoiceProvider.overrideWith(() => _Choice(c));

Finder _row(String route) => find.byKey(ValueKey('area-row:$route'));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('StartScreenStore', () {
    test('nothing stored is the former start screen (an update keeps it)', () {
      SharedPreferences.setMockInitialValues({});
      return SharedPreferences.getInstance().then((p) {
        expect(StartScreenStore.read(p), StartScreenChoice.former);
      });
    });

    test('a new install starts simple; finished setup or switch off does '
        'not; an earlier choice is never overwritten', () async {
      SharedPreferences.setMockInitialValues({});
      final p = await SharedPreferences.getInstance();
      await StartScreenStore.markNewPerson(setupFinished: true, on: true);
      expect(p.containsKey(StartScreenStore.key), isFalse);
      await StartScreenStore.markNewPerson(setupFinished: false, on: false);
      expect(p.containsKey(StartScreenStore.key), isFalse);
      await StartScreenStore.markNewPerson(setupFinished: false, on: true);
      expect(StartScreenStore.read(p), StartScreenChoice.simple);
      await p.setString(StartScreenStore.key, 'former');
      await StartScreenStore.markNewPerson(setupFinished: false, on: true);
      expect(StartScreenStore.read(p), StartScreenChoice.former);
    });

    test(
      'switch off reads the former start screen whatever is stored',
      () async {
        SharedPreferences.setMockInitialValues({
          StartScreenStore.key: 'simple',
        });
        final p = await SharedPreferences.getInstance();
        expect(StartScreenStore.read(p, on: false), StartScreenChoice.former);
        expect(StartScreenStore.read(p), StartScreenChoice.simple);
      },
    );
  });

  group('StartUsage', () {
    test('areas in use come from their own records; all after 14 days', () {
      var u = StartUsage.of(dayKeysByModule: _days(), habits: 0, assets: 0);
      expect(u.visibleLenses, isEmpty);
      u = StartUsage.of(
        dayKeysByModule: _days(finance: 2, journal: 1),
        habits: 0,
        assets: 1,
      );
      expect(u.visibleLenses.map((l) => l.id), [
        DiscoverLensId.life,
        DiscoverLensId.finance,
        DiscoverLensId.assets,
      ]);
      expect(u.recordDays, 3);
      u = StartUsage.of(
        dayKeysByModule: _days(health: 13),
        habits: 0,
        assets: 0,
      );
      expect(u.showsAll, isFalse);
      u = StartUsage.of(
        dayKeysByModule: _days(health: 14),
        habits: 0,
        assets: 0,
      );
      expect(u.showsAll, isTrue);
      expect(u.visibleLenses, discoverLenses);
      // The same day in two areas counts once.
      u = StartUsage.of(
        dayKeysByModule: {
          'health': {'2026-01-01'},
          'journal': {'2026-01-01'},
        },
        habits: 0,
        assets: 0,
      );
      expect(u.recordDays, 1);
      u = StartUsage.of(dayKeysByModule: _days(), habits: 2, assets: 0);
      expect(u.areasInUse, {DiscoverLensId.life});
      u = StartUsage.of(
        dayKeysByModule: _days(education: 1),
        habits: 0,
        assets: 0,
      );
      expect(u.areasInUse, {DiscoverLensId.educationWork});
    });
  });

  testWidgets('switch off: the former start screen, no choice row', (t) async {
    await _pump(
      t,
      progressive: false,
      extra: [_choice(StartScreenChoice.simple)],
    );
    for (final lens in discoverLenses) {
      expect(_row(lens.route), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('start-choice')), findsNothing);
    expect(find.text(_en.startSimpleIntro), findsNothing);
    expect(find.byKey(const ValueKey('start-hidden-areas')), findsNothing);
  });

  testWidgets('former choice (an update): all five areas and one row to the '
      'simple start', (t) async {
    await _pump(
      t,
      progressive: true,
      extra: [_choice(StartScreenChoice.former)],
    );
    for (final lens in discoverLenses) {
      expect(_row(lens.route), findsOneWidget);
    }
    expect(find.text(_en.startShowSimple), findsOneWidget);
    expect(find.text(_en.startSimpleIntro), findsNothing);
  });

  testWidgets('a new person sees the chat first and no area yet; the chat '
      'link opens the chat', (t) async {
    await _pump(
      t,
      progressive: true,
      extra: [_choice(StartScreenChoice.simple)],
    );
    expect(find.text(_en.startSimpleIntro), findsOneWidget);
    for (final lens in discoverLenses) {
      expect(_row(lens.route), findsNothing);
    }
    expect(find.text(_en.startHiddenAreas(5)), findsOneWidget);
    expect(find.text(_en.startShowFormer), findsOneWidget);
    await t.tap(find.byKey(const ValueKey('life-chat-link')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat')), findsOneWidget);
  });

  testWidgets('more appears as they use it: the areas with records, their '
      'old links still open', (t) async {
    await _pump(
      t,
      progressive: true,
      days: _days(finance: 3),
      extra: [_choice(StartScreenChoice.simple)],
    );
    expect(_row('/finance'), findsOneWidget);
    expect(_row('/health'), findsNothing);
    expect(find.text(_en.startHiddenAreas(4)), findsOneWidget);
    await t.tap(_row('/finance'));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('area:/finance')), findsOneWidget);
  });

  testWidgets('after 14 record days everything shows', (t) async {
    await _pump(
      t,
      progressive: true,
      days: _days(journal: 14),
      extra: [_choice(StartScreenChoice.simple)],
    );
    for (final lens in discoverLenses) {
      expect(_row(lens.route), findsOneWidget);
    }
    expect(find.byKey(const ValueKey('start-hidden-areas')), findsNothing);
  });

  testWidgets('release switch off: a stored simple choice is not used', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({StartScreenStore.key: 'simple'});
    // The real notifier reads kProgressiveStart (off): former start screen.
    await _pump(t, progressive: true);
    expect(find.text(_en.startSimpleIntro), findsNothing);
    for (final lens in discoverLenses) {
      expect(_row(lens.route), findsOneWidget);
    }
  });

  testWidgets('the way back through the real store', (t) async {
    SharedPreferences.setMockInitialValues({
      StartScreenStore.key: 'simple',
      'streak.enabled': true,
    });
    await _pump(t, progressive: true, extra: [_storeChoice()]);
    expect(find.text(_en.startSimpleIntro), findsOneWidget);
    await t.tap(find.text(_en.startShowFormer));
    await t.pumpAndSettle();
    for (final lens in discoverLenses) {
      expect(_row(lens.route), findsOneWidget);
    }
    final p = await SharedPreferences.getInstance();
    expect(p.getString(StartScreenStore.key), 'former');
    expect(p.getBool('streak.enabled'), isTrue);
    expect(p.getKeys(), {StartScreenStore.key, 'streak.enabled'});
    await t.tap(find.text(_en.startShowSimple));
    await t.pumpAndSettle();
    expect(find.text(_en.startSimpleIntro), findsOneWidget);
    expect(p.getString(StartScreenStore.key), 'simple');
  });
}

/// The real notifier's save path, read from the store as with the switch on.
class _StoreChoice extends StartScreenChoiceNotifier {
  @override
  Future<StartScreenChoice> build() async =>
      StartScreenStore.read(await SharedPreferences.getInstance());
}

Override _storeChoice() =>
    startScreenChoiceProvider.overrideWith(_StoreChoice.new);

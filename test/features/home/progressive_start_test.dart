// L2-088: the progressive start screen. A new person sees the chat and the
// areas they use; more appears as they use the app; one row leads back to the
// former start screen at any time and changes no record; a person who
// updates keeps the former start screen until they choose; with the switch
// off `/home` is the former start screen.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/data/database/app_database.dart' show PhysicalAssetData;
import 'package:lifeos/domain/discover/discover_lens.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/life/data/repositories/habit_repository.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/widgets/health_connect_card.dart';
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
  bool river = false,
  Map<String, Set<String>>? days,
  Map<String, Set<String>> Function()? readDays,
  List<Override> extra = const [],
}) async {
  t.view.physicalSize = const Size(900, 3200);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  // As in the app: /home and the areas inside a shell, the chat outside.
  final router = GoRouter(
    initialLocation: '/home',
    routes: [
      ShellRoute(
        builder: (_, _, child) => child,
        routes: [
          GoRoute(
            path: '/home',
            builder: (_, _) => HomeScreen(
              progressive: progressive,
              river: river,
              riverBuilder: (_) => const ColoredBox(
                key: ValueKey('day-river'),
                color: Color(0xFF000000),
              ),
            ),
          ),
          for (final lens in discoverLenses)
            GoRoute(
              path: lens.route,
              builder: (_, _) => Scaffold(key: ValueKey('area:${lens.route}')),
            ),
        ],
      ),
      GoRoute(
        path: '/chat',
        builder: (_, _) => const Scaffold(key: ValueKey('chat')),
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
        startRecordDaysProvider.overrideWith(
          (ref) => readDays?.call() ?? days ?? _days(),
        ),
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

    test('a new person starts simple; finished setup or switch off does '
        'not; an earlier choice is never overwritten', () async {
      SharedPreferences.setMockInitialValues({});
      final p = await SharedPreferences.getInstance();
      var asked = 0;
      Future<bool> none() async {
        asked++;
        return false;
      }

      await StartScreenStore.markNewPerson(
        setupFinished: true,
        hasOwnData: none,
        on: true,
      );
      expect(p.containsKey(StartScreenStore.key), isFalse);
      await StartScreenStore.markNewPerson(
        setupFinished: false,
        hasOwnData: none,
        on: false,
      );
      expect(p.containsKey(StartScreenStore.key), isFalse);
      expect(asked, 0);
      await StartScreenStore.markNewPerson(
        setupFinished: false,
        hasOwnData: none,
        on: true,
      );
      expect(StartScreenStore.read(p), StartScreenChoice.simple);
      expect(asked, 1);
      await p.setString(StartScreenStore.key, 'former');
      await StartScreenStore.markNewPerson(
        setupFinished: false,
        hasOwnData: none,
        on: true,
      );
      expect(StartScreenStore.read(p), StartScreenChoice.former);
    });

    test('records on the phone (restore, transfer, sign-in) or a failed '
        'check keep the former start screen', () async {
      SharedPreferences.setMockInitialValues({});
      final p = await SharedPreferences.getInstance();
      await StartScreenStore.markNewPerson(
        setupFinished: false,
        hasOwnData: () async => true,
        on: true,
      );
      expect(p.containsKey(StartScreenStore.key), isFalse);
      await StartScreenStore.markNewPerson(
        setupFinished: false,
        hasOwnData: () async => throw StateError('box closed'),
        on: true,
      );
      expect(p.containsKey(StartScreenStore.key), isFalse);
      expect(StartScreenStore.read(p), StartScreenChoice.former);
    });

    test(
      'the own-data check: habits and assets count, nothing is none',
      () async {
        Future<bool> check({int habits = 0, int assets = 0}) async {
          final c = ProviderContainer(
            overrides: [
              habitRepositoryProvider.overrideWithValue(_Habits(habits)),
              assetsRepositoryProvider.overrideWithValue(_Assets(assets)),
            ],
          );
          addTearDown(c.dispose);
          return c.read(startOwnDataCheckProvider)(setupLoggedWater: true);
        }

        expect(await check(), isFalse);
        expect(await check(habits: 1), isTrue);
        expect(await check(assets: 1), isTrue);
      },
    );

    test("record days: the setup's own water of today alone is no data; "
        'any other day or area is', () {
      const today = '2026-12-25';
      bool own(Map<String, Set<String>> d, {bool water = true}) =>
          startDaysHoldOwnData(d, setupLoggedWater: water, today: today);
      expect(own(_days()), isFalse);
      expect(
        own({
          'health': {today},
        }),
        isFalse,
      );
      expect(
        own({
          'health': {today},
        }, water: false),
        isTrue,
      );
      expect(
        own({
          'health': {today, '2026-12-24'},
        }),
        isTrue,
      );
      expect(
        own({
          'finance': {today},
        }),
        isTrue,
      );
      expect(
        own({
          'journal': {'2019-03-01'},
        }),
        isTrue,
      );
      expect(kStartOwnDataDaysBack, greaterThan(365 * 50));
    });

    test(
      'the default mark asks nothing while the release switch is off',
      () async {
        SharedPreferences.setMockInitialValues({});
        final c = ProviderContainer(
          overrides: [
            startOwnDataCheckProvider.overrideWithValue(
              ({required bool setupLoggedWater}) async =>
                  throw StateError('must not be asked'),
            ),
          ],
        );
        addTearDown(c.dispose);
        await c.read(startNewPersonMarkProvider)(
          setupFinished: false,
          setupLoggedWater: false,
        );
        final p = await SharedPreferences.getInstance();
        expect(p.containsKey(StartScreenStore.key), isFalse);
      },
    );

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

  testWidgets('release switch on: a stored simple choice is used', (t) async {
    SharedPreferences.setMockInitialValues({StartScreenStore.key: 'simple'});
    // The real notifier reads kProgressiveStart (on).
    await _pump(t, progressive: true);
    expect(find.text(_en.startSimpleIntro), findsOneWidget);
    for (final lens in discoverLenses) {
      expect(_row(lens.route), findsNothing);
    }
  });

  test('switch off: a stored simple choice is not used', () async {
    SharedPreferences.setMockInitialValues({StartScreenStore.key: 'simple'});
    final p = await SharedPreferences.getInstance();
    expect(StartScreenStore.read(p, on: false), StartScreenChoice.former);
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

  testWidgets('a record added meanwhile shows its area on coming back', (
    t,
  ) async {
    var current = _days();
    await _pump(
      t,
      progressive: true,
      readDays: () => current,
      extra: [_choice(StartScreenChoice.simple)],
    );
    expect(_row('/finance'), findsNothing);
    await t.tap(find.byKey(const ValueKey('life-chat-link')));
    await t.pumpAndSettle();
    expect(find.byKey(const ValueKey('chat')), findsOneWidget);
    current = _days(finance: 1);
    GoRouter.of(t.element(find.byKey(const ValueKey('chat')))).pop();
    await t.pumpAndSettle();
    expect(_row('/finance'), findsOneWidget);
    expect(find.text(_en.startHiddenAreas(4)), findsOneWidget);
  });

  testWidgets('a choice that is not saved: the screen stays, the person is '
      'told', (t) async {
    await _pump(t, progressive: true, extra: [_failingChoice()]);
    expect(find.text(_en.startSimpleIntro), findsOneWidget);
    await t.tap(find.text(_en.startShowFormer));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text(_en.genericError), findsOneWidget);
    expect(find.text(_en.startSimpleIntro), findsOneWidget);
    expect(find.text(_en.startShowFormer), findsOneWidget);
    for (final lens in discoverLenses) {
      expect(_row(lens.route), findsNothing);
    }
  });

  testWidgets('while the choice loads nothing of the areas shows', (t) async {
    final gate = Completer<StartScreenChoice>();
    await _pump(
      t,
      progressive: true,
      extra: [startScreenChoiceProvider.overrideWith(() => _Pending(gate))],
    );
    for (final lens in discoverLenses) {
      expect(_row(lens.route), findsNothing);
    }
    expect(find.byKey(const ValueKey('life-chat-link')), findsNothing);
    expect(find.byKey(const ValueKey('start-choice')), findsNothing);
    expect(find.byKey(const ValueKey('start-hidden-areas')), findsNothing);
    expect(find.text(_en.discoverAreaCount(5).toUpperCase()), findsNothing);
    gate.complete(StartScreenChoice.former);
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    for (final lens in discoverLenses) {
      expect(_row(lens.route), findsOneWidget);
    }
  });

  testWidgets('a choice that cannot be read is the former start screen, '
      'with its row', (t) async {
    await _pump(
      t,
      progressive: true,
      extra: [startScreenChoiceProvider.overrideWith(_Broken.new)],
    );
    for (final lens in discoverLenses) {
      expect(_row(lens.route), findsOneWidget);
    }
    expect(find.text(_en.startShowSimple), findsOneWidget);
  });

  testWidgets('the choice row stands above the legal line', (t) async {
    await _pump(
      t,
      progressive: true,
      extra: [_choice(StartScreenChoice.former)],
    );
    final row = t.getTopLeft(find.byKey(const ValueKey('start-choice')));
    final legal = t.getTopLeft(
      find.text('${_en.discoverNotMedical} ${_en.discoverNotInvestment}'),
    );
    expect(row.dy, lessThan(legal.dy));
  });

  group('L2-224 c: the Day River as a third start screen', () {
    test('a stored river is read only where the river is built in', () async {
      SharedPreferences.setMockInitialValues({StartScreenStore.key: 'river'});
      final p = await SharedPreferences.getInstance();
      expect(StartScreenStore.read(p, river: true), StartScreenChoice.river);
      expect(StartScreenStore.read(p, river: false), StartScreenChoice.former);
      expect(StartScreenStore.read(p), StartScreenChoice.former);
      expect(
        StartScreenStore.read(p, on: false, river: true),
        StartScreenChoice.former,
      );
    });

    testWidgets('without the river no river choice is offered', (t) async {
      await _pump(
        t,
        progressive: true,
        extra: [_choice(StartScreenChoice.former)],
      );
      expect(find.byKey(const ValueKey('start-choice-river')), findsNothing);
      expect(find.text(_en.startShowRiver), findsNothing);
    });

    testWidgets('a stored river without the river built in is the former '
        'start screen', (t) async {
      await _pump(
        t,
        progressive: true,
        extra: [_choice(StartScreenChoice.river)],
      );
      expect(find.byKey(const ValueKey('day-river')), findsNothing);
      for (final lens in discoverLenses) {
        expect(_row(lens.route), findsOneWidget);
      }
    });

    testWidgets('to the river and back through the real store, no record '
        'touched', (t) async {
      SharedPreferences.setMockInitialValues({
        StartScreenStore.key: 'former',
        'streak.enabled': true,
      });
      await _pump(t, progressive: true, river: true, extra: [_riverStore()]);
      expect(find.text(_en.startShowSimple), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('start-choice-river')));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('day-river')), findsOneWidget);
      for (final lens in discoverLenses) {
        expect(_row(lens.route), findsNothing);
      }
      final p = await SharedPreferences.getInstance();
      expect(p.getString(StartScreenStore.key), 'river');
      // The way back: one row, one tap.
      expect(find.byKey(const ValueKey('start-choice-river')), findsNothing);
      await t.tap(find.text(_en.startShowFormer));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('day-river')), findsNothing);
      for (final lens in discoverLenses) {
        expect(_row(lens.route), findsOneWidget);
      }
      expect(p.getString(StartScreenStore.key), 'former');
      // The same tap brings the health connection back within reach.
      expect(find.byType(HealthConnectCard), findsOneWidget);
      expect(p.getKeys(), {StartScreenStore.key, 'streak.enabled'});
    });

    testWidgets('the simple start leads back to the former one only', (
      t,
    ) async {
      await _pump(
        t,
        progressive: true,
        river: true,
        extra: [_choice(StartScreenChoice.simple)],
      );
      expect(find.byKey(const ValueKey('start-choice-river')), findsNothing);
      expect(find.text(_en.startShowFormer), findsOneWidget);
    });

    testWidgets('a river choice that is not saved leaves the river', (t) async {
      await _pump(
        t,
        progressive: true,
        river: true,
        extra: [startScreenChoiceProvider.overrideWith(_FailingRiver.new)],
      );
      expect(find.byKey(const ValueKey('day-river')), findsOneWidget);
      await t.tap(find.text(_en.startShowFormer));
      await t.pump();
      await t.pump(const Duration(milliseconds: 100));
      expect(find.text(_en.genericError), findsOneWidget);
      expect(find.byKey(const ValueKey('day-river')), findsOneWidget);
    });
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

class _FailingChoice extends StartScreenChoiceNotifier {
  @override
  Future<StartScreenChoice> build() async => StartScreenChoice.simple;
  @override
  Future<void> choose(StartScreenChoice choice) async =>
      throw StateError('Start screen choice was not saved');
}

Override _failingChoice() =>
    startScreenChoiceProvider.overrideWith(_FailingChoice.new);

class _Pending extends StartScreenChoiceNotifier {
  _Pending(this.gate);
  final Completer<StartScreenChoice> gate;
  @override
  Future<StartScreenChoice> build() => gate.future;
}

class _Habits implements HabitRepository {
  _Habits(this.count);
  final int count;
  @override
  Future<List<Habit>> getHabits() async => [
    for (var i = 0; i < count; i++) Habit(name: 'sample-$i'),
  ];
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Assets implements AssetsRepository {
  _Assets(this.count);
  final int count;
  @override
  Future<List<PhysicalAssetData>> getAssets() async => [
    for (var i = 0; i < count; i++)
      PhysicalAssetData(
        ownerRef: 'synthetic-owner',
        id: 'sample-asset-$i',
        name: 'Sample bike',
        kind: 'vehicle',
        currency: 'EUR',
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
      ),
  ];
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

class _Broken extends StartScreenChoiceNotifier {
  @override
  Future<StartScreenChoice> build() async => throw StateError('prefs closed');
}

class _RiverStore extends StartScreenChoiceNotifier {
  @override
  Future<StartScreenChoice> build() async =>
      StartScreenStore.read(await SharedPreferences.getInstance(), river: true);
}

Override _riverStore() =>
    startScreenChoiceProvider.overrideWith(_RiverStore.new);

class _FailingRiver extends StartScreenChoiceNotifier {
  @override
  Future<StartScreenChoice> build() async => StartScreenChoice.river;
  @override
  Future<void> choose(StartScreenChoice choice) async =>
      throw StateError('Start screen choice was not saved');
}

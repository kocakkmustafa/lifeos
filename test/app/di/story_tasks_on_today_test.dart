// L2-081 — tasks told in the chat, from the real start of the write gate and
// the record store to the card on Today: to do (an earlier day's open task
// included) apart from done today, and the kind's totals count exactly what
// the card shows. With the switches of the build Today shows no card.
// Invented values only.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/features/health/integrations/health_platform_service.dart';
import 'package:lifeos/features/health/integrations/health_sync_provider.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/today/domain/providers/ai_sleep_provider.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/domain/providers/plan_providers.dart';
import 'package:lifeos/features/today/data/models/plan_models.dart';
import 'package:lifeos/features/today/today_screen.dart';
import 'package:lifeos/features/today/widgets/story_tasks_card.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../../features/ui04/ui04_harness.dart' show MemoryEntries;
import '../../helpers/day_turn.dart';
import 'story_binding_harness.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final h = StoryBindingHarness();
  const a = storyBindingOwnerA;
  const card = Key('story_tasks_card');
  late StoryKinds kinds;

  setUp(() async {
    await h.setUp();
    kinds = StoryKinds.forTest([TaskKind()]);
    // Told on 2026-12-24: one task left open, one closed the same day, one
    // for the next day.
    final c = h.commit(kinds);
    for (final (i, text) in [
      'bugün raporu yaz',
      'bugün sunumu hazırla',
      'sunumu bitirdim',
      'yarın odayı temizle',
    ].indexed) {
      final item = await c.prepare(
        h.items(kinds, text, id: 'in-$i').single,
        h.now,
      );
      final saved = await c.choose(item, ownerRefNow: a, now: h.now);
      expect(saved.state, StripItemState.saved, reason: '$text ${saved.note}');
    }
  });
  tearDown(h.tearDown);

  /// Lets the store's real reads end, then draws.
  Future<void> settle(WidgetTester t) async {
    for (var i = 0; i < 6; i++) {
      await t.runAsync(() => Future<void>.delayed(Duration.zero));
      await t.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> showCard(WidgetTester t, DateTime day) async {
    await t.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StoryTasksCard(
            key: ValueKey(day),
            date: day,
            clock: () => day,
            kinds: kinds,
          ),
        ),
      ),
    );
    await settle(t);
  }

  /// The card's rows by their mark.
  List<String> rows(WidgetTester t, IconData mark) => [
    for (final row in t.widgetList<Row>(
      find.ancestor(of: find.byIcon(mark), matching: find.byType(Row)),
    ))
      ((row.children.last as Expanded).child as Text).data!,
  ];

  Future<num> total(WidgetTester t, KindTotal of, String day) async =>
      (await t.runAsync(
        () => of.read(TotalQuery(ownerRef: a, day: day)),
      ))!['count'] ??
      0;

  for (final (day, open, done) in [
    (DateTime(2026, 12, 24, 22), ['raporu yaz'], ['sunumu hazırla']),
    (
      DateTime(2026, 12, 25, 9),
      ['raporu yaz', 'odayı temizle'],
      const <String>[],
    ),
    (
      DateTime(2026, 12, 28, 9),
      ['raporu yaz', 'odayı temizle'],
      const <String>[],
    ),
  ]) {
    final name = '${day.year}-${day.month}-${day.day}';
    testWidgets('$name: to do with the overdue ones, apart from done; the '
        'totals count the same tasks', (t) async {
      await showCard(t, day);
      expect(find.byKey(card), findsOneWidget);
      expect(rows(t, Icons.radio_button_unchecked), open);
      expect(rows(t, Icons.check_circle), done);
      expect(find.text('To do'), findsOneWidget);
      expect(find.text('Done today'), done.isEmpty ? findsNothing : findsOne);
      // L2-237: told for the next day, it stands in the later part until then.
      final later = find.byKey(const Key('story_tasks_later'));
      expect(later, open.length == 1 ? findsOneWidget : findsNothing);
      for (final text in ['odayı temizle', 'Fri, Dec 25']) {
        expect(
          find.descendant(of: later, matching: find.text(text)),
          open.length == 1 ? findsOneWidget : findsNothing,
        );
      }
      expect(await total(t, TaskOpenTotal(), name), open.length);
      expect(await total(t, TaskDoneTotal(), name), done.length);
    });
  }

  testWidgets('Today holds the card and, with the switches of the build, '
      'shows none of the tasks', (t) async {
    t.view.physicalSize = const Size(402, 3000);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final router = GoRouter(
      routes: [GoRoute(path: '/', builder: (_, _) => const TodayScreen())],
    );
    addTearDown(router.dispose);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(h.db),
          ...DayTurn(DateTime(2026, 12, 24, 22)).overrides,
          dailyEntryRepositoryProvider.overrideWithValue(MemoryEntries()),
          workoutPlanProvider.overrideWithValue(
            const WorkoutPlanToday(programName: 'Program', exercises: []),
          ),
          hydrationGoalMlProvider.overrideWith((ref) => 2500),
          aiSleepMinutesProvider.overrideWith((ref) async => const {}),
          authUserProvider.overrideWith((ref) => Stream.value(null)),
          healthPlatformServiceProvider.overrideWithValue(
            HealthPlatformServiceStub(),
          ),
        ],
        child: MaterialApp.router(
          theme: buildAppTheme(),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await settle(t);
    expect(find.byType(StoryTasksCard), findsOneWidget);
    expect(find.byKey(card), findsNothing);
    expect(find.text('raporu yaz'), findsNothing);
  });
}

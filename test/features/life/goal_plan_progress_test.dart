// L2-084 — the goals screen shows the newest progress of a plan with its day;
// a tap opens the plan with all its steps, in the language's own number and
// day form; both follow a save or an undo made in the chat.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/services/story_writes.dart';
import 'package:lifeos/domain/models/life/goal_progress.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';
import 'package:lifeos/domain/repositories/read/life_read_repository.dart';
import 'package:lifeos/features/life/screens/goal_setting_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_format.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_yasam_ana.dart';

class _Repo implements LifeReadRepository {
  List<GoalProgress> steps = [];
  bool failSteps = false;
  bool failGoals = false;

  LongTermGoal _goal(String id, String title) => LongTermGoal(
    id: id,
    horizon: '1Y',
    title: title,
    description: '',
    targetDate: '',
    createdAt: DateTime(2026),
    updatedAt: DateTime(2026),
  );

  @override
  Future<List<LongTermGoal>> getLongTermGoals() async => [
    if (failGoals) throw StateError('no read'),
    _goal('g1', 'kitchen renovation'),
    _goal('g2', 'learn to sail'),
  ];

  @override
  Future<List<GoalProgress>> getGoalProgress() async =>
      failSteps ? throw StateError('no read') : steps;

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected call: ${invocation.memberName}');
}

GoalProgress _step(String id, int day, double percent) => GoalProgress(
  id: id,
  goalId: 'g1',
  day: DateTime(2026, 12, day),
  percent: percent,
);

void main() {
  late _Repo repo;
  setUp(() => repo = _Repo());

  Future<void> pump(WidgetTester t, String locale, {double scale = 1}) async {
    t.view.physicalSize = const Size(390 * 3, 844 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [lifeReadRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: const GoalSettingScreen(),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  testWidgets('goals that cannot be read are not called missing', (t) async {
    repo.failGoals = true;
    await pump(t, 'en');
    final s = LifeStrings.of(t.element(find.byType(GoalSettingScreen)));
    expect(find.text(s.goalsNoneSaved), findsNothing);
    expect(t.takeException(), isNull);
  });

  for (final (locale, scale) in [('en', 1.0), ('tr', 1.0), ('ar', 2.0)]) {
    testWidgets('$locale at text $scale: newest step on the row, all steps '
        'behind a tap', (t) async {
      repo.steps = [_step('b', 24, 40), _step('a', 20, 12.5)];
      await pump(t, locale, scale: scale);
      String day(int d) =>
          DateFormat.yMMMd(locale).format(DateTime(2026, 12, d));
      final newest = lifePercent(40, locale: locale);
      final older = lifePercent(12.5, locale: locale, fractionDigits: 1);

      await t.scrollUntilVisible(find.text('kitchen renovation'), 100);
      expect(find.text(newest), findsOneWidget);
      expect(find.text(day(24)), findsOneWidget);
      expect(find.text(older), findsNothing);

      await t.ensureVisible(find.text('kitchen renovation'));
      await t.pumpAndSettle();
      await t.tap(find.text('kitchen renovation'));
      await t.pumpAndSettle();
      final l10n = AppLocalizations.of(t.element(find.text(newest)))!;
      expect(find.text(l10n.stripFieldPercent), findsOneWidget);
      expect(find.text(newest), findsOneWidget);
      expect(find.text(older), findsOneWidget);
      expect(find.text(day(20)), findsOneWidget);
      expect(
        t.getTopLeft(find.text(newest)).dy,
        lessThan(t.getTopLeft(find.text(older)).dy),
      );
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('a plan without a step says so; a save and an undo in the chat '
      'show at once', (t) async {
    await pump(t, 'en');
    await t.tap(find.text('kitchen renovation'));
    await t.pumpAndSettle();
    expect(find.text('No records yet'), findsOneWidget);
    repo.steps = [_step('a', 20, 40)];
    storyWrites.value++;
    await t.pumpAndSettle();
    expect(find.text('40%'), findsOneWidget);
    repo.steps = [];
    storyWrites.value++;
    await t.pumpAndSettle();
    expect(find.text('40%'), findsNothing);
    expect(find.text('No records yet'), findsOneWidget);
  });

  testWidgets('steps that cannot be read leave the goals and claim nothing', (
    t,
  ) async {
    repo.failSteps = true;
    await pump(t, 'en');
    await t.tap(find.text('kitchen renovation'));
    await t.pumpAndSettle();
    expect(find.text('No records yet'), findsNothing);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/life/domain/models/quarterly_plan_models.dart';
import 'package:lifeos/features/life/life_dashboard_screen.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/features/life/providers/quarterly_plan_provider.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';
import 'package:lifeos/features/lifecenter/domain/services/alignment_compute_service.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';

class _FixedHabits extends HabitNotifier {
  @override
  HabitState build() => const HabitState(isLoading: false);
}

class _FixedPlan extends QuarterlyPlanNotifier {
  _FixedPlan(this.fixture);
  final QuarterlyPlanState fixture;

  @override
  QuarterlyPlanState build() => fixture;
}

QuarterlyPlan _plan(List<QuarterlyGoal> goals, {String period = 'active'}) {
  final now = DateTime.now();
  final start = switch (period) {
    'future' => now.add(const Duration(days: 7)),
    'past' => now.subtract(const Duration(days: 100)),
    _ => now.subtract(const Duration(days: 15)),
  };
  return QuarterlyPlan(
    id: 'locale-plan',
    title: 'My unchanged plan',
    startDate: start,
    endDate: start.add(const Duration(days: 84)),
    goals: goals,
  );
}

QuarterlyGoal _goal(
  String id,
  String module,
  double current,
  double target, {
  String? description,
  String unit = 'custom unit',
}) => QuarterlyGoal(
  id: id,
  title: 'My $id target',
  description: description,
  module: module,
  targetValue: target,
  currentValue: current,
  unit: unit,
);

Future<void> _pumpGoals(
  WidgetTester tester,
  String locale,
  QuarterlyPlanState state,
) async {
  tester.view.physicalSize = const Size(390, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final date = DateTime(2026, 9, 8);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        todayDateProvider.overrideWith((ref) => date),
        habitProvider.overrideWith(_FixedHabits.new),
        quarterlyPlanProvider.overrideWith(() => _FixedPlan(state)),
        alignmentScoreProvider(date).overrideWithValue(
          const AlignmentResult(
            score: null,
            educationScore: 0,
            healthScore: 0,
            financeScore: 0,
            lifeCenterScore: 0,
            sleepScore: 0,
            suggestion: '',
            countedDomains: 0,
          ),
        ),
      ],
      child: MaterialApp(
        locale: Locale(locale),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const LifeDashboardScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  final goalsPill = find.descendant(
    of: find.byType(LifeChip),
    matching: find.text(locale == 'en' ? 'Goals' : 'Hedefler'),
  );
  await tester.tap(goalsPill);
  await tester.pumpAndSettle();
}

void _expectRows(
  WidgetTester tester,
  String locale,
  List<(String, String, String, String)> expected,
) {
  // Hedef satırları değer (yüzde) taşır; bölüm satırları taşımaz.
  final rows = tester
      .widgetList<LifeRow>(find.byType(LifeRow))
      .where((r) => r.value != null)
      .toList();
  // Beklenen tuple: (yüzde/TOPLAM, başlık, ayrıntı, alan/toplam yüzde).
  // Hedef satırı: değer = yüzde, altyazı = ayrıntı · alan.
  // Özet satırı (son): değer = toplam yüzde, altyazı = özet.
  final actual = <(String, String, String)>[];
  final want = <(String, String, String)>[];
  for (var i = 0; i < rows.length; i++) {
    final last = i == rows.length - 1;
    actual.add((rows[i].title, rows[i].subtitle!, rows[i].value!));
    want.add((
      expected[i].$2,
      last ? expected[i].$3 : '${expected[i].$3} · ${expected[i].$4}',
      last ? expected[i].$4 : expected[i].$1,
    ));
  }
  expect(rows.length, expected.length);
  expect(actual, want);
  for (final row in rows) {
    final rowFinder = find.byWidget(row);
    expect(
      find.descendant(of: rowFinder, matching: find.text(row.title)),
      findsWidgets,
    );
    expect(
      find.descendant(of: rowFinder, matching: find.text(row.value!)),
      findsWidgets,
    );
  }
  expect(rows.last.divider, isFalse);
  if (locale == 'en') {
    final rendered = rows.map((r) => '${r.subtitle} ${r.value}').join(' ');
    expect(rendered, isNot(contains('hedef')));
    expect(rendered, isNot(contains('ortalama')));
    expect(rendered, isNot(contains('hafta')));
  }
  expect(tester.takeException(), isNull);
}

void main() {
  for (final locale in ['en', 'tr']) {
    final total = locale == 'en' ? 'TOTAL' : 'TOPLAM';
    final pct25 = locale == 'en' ? '25%' : '%25';
    final pct50 = locale == 'en' ? '50%' : '%50';

    testWidgets('one goal has localized percent and singular summary $locale', (
      tester,
    ) async {
      final plan = _plan([
        _goal('walk', 'health', 5, 20, description: 'Keep my note', unit: 'km'),
      ]);
      await _pumpGoals(
        tester,
        locale,
        QuarterlyPlanState(isLoading: false, activePlan: plan),
      );
      _expectRows(tester, locale, [
        (
          pct25,
          'My walk target',
          'Keep my note · 5/20 km',
          locale == 'en' ? 'Health' : 'Sağlık',
        ),
        (
          total,
          'My unchanged plan',
          locale == 'en'
              ? '1 goal · average 25% · week 3/12'
              : '1 hedef · ortalama %25 · hafta 3/12',
          pct25,
        ),
      ]);
      expect(plan.goals.single.currentValue, 5);
      expect(plan.goals.single.targetValue, 20);
      expect(plan.currentWeek, 3);
    });

    testWidgets(
      'two goals preserve numbers, ordering and localized domains $locale',
      (tester) async {
        final plan = _plan([
          _goal('study', 'education', 2.5, 10, description: 'My C++ notes'),
          _goal('save', 'finance', 30, 40, unit: 'USD'),
        ]);
        await _pumpGoals(
          tester,
          locale,
          QuarterlyPlanState(isLoading: false, activePlan: plan),
        );
        _expectRows(tester, locale, [
          (
            pct25,
            'My study target',
            'My C++ notes · 2.5/10 custom unit',
            locale == 'en' ? 'Education' : 'Eğitim',
          ),
          (
            locale == 'en' ? '75%' : '%75',
            'My save target',
            '30/40 USD',
            locale == 'en' ? 'Finance' : 'Finans',
          ),
          (
            total,
            'My unchanged plan',
            locale == 'en'
                ? '2 goals · average 50% · week 3/12'
                : '2 hedef · ortalama %50 · hafta 3/12',
            pct50,
          ),
        ]);
        expect(plan.overallProgress, 0.5);
        expect(plan.goals.first.currentValue, 2.5);
      },
    );

    testWidgets(
      'life domain localizes and unknown domain remains raw $locale',
      (tester) async {
        final plan = _plan([
          _goal('volunteer', 'life', 4, 8, unit: 'visits'),
          _goal('custom', 'custom-area', 4, 8, unit: 'visits'),
        ]);
        await _pumpGoals(
          tester,
          locale,
          QuarterlyPlanState(isLoading: false, activePlan: plan),
        );
        _expectRows(tester, locale, [
          (
            pct50,
            'My volunteer target',
            '4/8 visits',
            locale == 'en' ? 'Life' : 'Yaşam',
          ),
          (pct50, 'My custom target', '4/8 visits', 'custom-area'),
          (
            total,
            'My unchanged plan',
            locale == 'en'
                ? '2 goals · average 50% · week 3/12'
                : '2 hedef · ortalama %50 · hafta 3/12',
            pct50,
          ),
        ]);
        expect(plan.goals.last.module, 'custom-area');
      },
    );

    testWidgets(
      'progress clamps preserve raw values and future week zero $locale',
      (tester) async {
        final plan = _plan([
          _goal('over', 'health', 15, 10, unit: ''),
          _goal('below', 'life', -5, 10, unit: ''),
        ], period: 'future');
        await _pumpGoals(
          tester,
          locale,
          QuarterlyPlanState(isLoading: false, activePlan: plan),
        );
        _expectRows(tester, locale, [
          (
            locale == 'en' ? '100%' : '%100',
            'My over target',
            '15/10',
            locale == 'en' ? 'Health' : 'Sağlık',
          ),
          (
            locale == 'en' ? '0%' : '%0',
            'My below target',
            '-5/10',
            locale == 'en' ? 'Life' : 'Yaşam',
          ),
          (
            total,
            'My unchanged plan',
            locale == 'en'
                ? '2 goals · average 50% · week 0/12'
                : '2 hedef · ortalama %50 · hafta 0/12',
            pct50,
          ),
        ]);
      },
    );

    testWidgets(
      'zero target stays zero and completed plan stays at week twelve $locale',
      (tester) async {
        final plan = _plan([
          _goal('zero', 'finance', 7, 0, unit: 'USD'),
        ], period: 'past');
        await _pumpGoals(
          tester,
          locale,
          QuarterlyPlanState(isLoading: false, activePlan: plan),
        );
        final zero = locale == 'en' ? '0%' : '%0';
        _expectRows(tester, locale, [
          (
            zero,
            'My zero target',
            '7/0 USD',
            locale == 'en' ? 'Finance' : 'Finans',
          ),
          (
            total,
            'My unchanged plan',
            locale == 'en'
                ? '1 goal · average 0% · week 12/12'
                : '1 hedef · ortalama %0 · hafta 12/12',
            zero,
          ),
        ]);
      },
    );

    for (final loading in [false, true]) {
      testWidgets(
        'empty goal state keeps existing copy loading=$loading $locale',
        (tester) async {
          await _pumpGoals(
            tester,
            locale,
            QuarterlyPlanState(isLoading: loading),
          );
          final l10n = AppLocalizations.of(
            tester.element(find.byType(LifeDashboardScreen)),
          )!;
          expect(
            find.byWidgetPredicate((w) => w is LifeRow && w.value != null),
            findsNothing,
          );
          expect(
            find.text(
              loading ? l10n.lifeGoalsLoading : l10n.lifeNoActiveQuarterlyPlan,
            ),
            findsOneWidget,
          );
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
}

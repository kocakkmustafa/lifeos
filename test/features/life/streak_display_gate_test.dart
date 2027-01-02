// LIFE-130 / D5 — seri gösterimi tercihe bağlı: kapalıyken seri metni yok,
// açıkken var. Yaşam ana ve Alışkanlıklar ekranları.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/finance/domain/providers/money_days_provider.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/life/life_dashboard_screen.dart';
import 'package:lifeos/features/life/presentation/screens/habits_screen.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';
import 'package:lifeos/features/lifecenter/domain/services/alignment_compute_service.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_yasam_ana.dart';

import '../../helpers/streak_prefs_fake.dart';

class _Habits extends HabitNotifier {
  @override
  HabitState build() {
    final h = Habit(name: 'Su iç');
    return HabitState(
      isLoading: false,
      habits: [h],
      todayStatus: {h.id: true},
      stats: {h.id: HabitStats(habit: h, currentStreak: 3)},
    );
  }
}

final _date = DateTime(2026, 11, 18);

Future<void> _pump(WidgetTester t, Widget home, {required bool enabled}) async {
  t.view.physicalSize = const Size(402, 1800);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        // The entries of this test stand in the day's box.
        moneyDaysProvider.overrideWith((ref) async => (days: null)),
        streakPrefsOverride(enabled: enabled),
        todayDateProvider.overrideWith((ref) => _date),
        habitProvider.overrideWith(_Habits.new),
        alignmentScoreProvider(_date).overrideWithValue(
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
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: home,
      ),
    ),
  );
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
}

void main() {
  testWidgets('Yaşam ana: tercih kapalı → seri metni yok', (t) async {
    await _pump(t, const LifeDashboardScreen(), enabled: false);
    expect(find.textContaining('streak'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('Yaşam ana: tercih açık → seri metni var (motor softGap ile)', (
    t,
  ) async {
    await _pump(t, const LifeDashboardScreen(), enabled: true);
    final l10n = AppLocalizations.of(
      t.element(find.byType(LifeDashboardScreen)),
    )!;
    expect(find.text(l10n.lifeDashboardGoalsStreak(1, 0)), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Yaşam ana: duraklatma ayarlıyken de çizilir', (t) async {
    t.view.physicalSize = const Size(402, 1800);
    t.view.devicePixelRatio = 1.0;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          // The entries of this test stand in the day's box.
          moneyDaysProvider.overrideWith((ref) async => (days: null)),
          streakPrefsOverride(enabled: true, pausedSince: '2026-11-10'),
          todayDateProvider.overrideWith((ref) => _date),
          habitProvider.overrideWith(_Habits.new),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: LifeDashboardScreen(),
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
    expect(find.textContaining('streak'), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  testWidgets('Alışkanlıklar: tercih kapalı → seri sayısı yok', (t) async {
    await _pump(t, const HabitsScreen(), enabled: false);
    expect(find.text('Su iç'), findsOneWidget);
    final s = LifeStrings.of(t.element(find.byType(HabitsScreen)));
    expect(find.text(s.streakDays(3)), findsNothing);
  });

  testWidgets('Alışkanlıklar: tercih açık → seri sayısı var', (t) async {
    await _pump(t, const HabitsScreen(), enabled: true);
    final s = LifeStrings.of(t.element(find.byType(HabitsScreen)));
    expect(find.text(s.streakDays(3)), findsOneWidget);
  });
}

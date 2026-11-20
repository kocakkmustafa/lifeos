// LIFE-UI-04 — Yaşam ana, hedef kurma, alışkanlıklar ve çeyrek planı:
// elle giriş yok, "Sohbette ekle" satırı /chat'e gider, yazı en az 12.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/domain/models/life/long_term_goal.dart';
import 'package:lifeos/domain/repositories/read/life_read_repository.dart';
import 'package:lifeos/features/life/domain/models/habit_models.dart';
import 'package:lifeos/features/life/domain/models/quarterly_plan_models.dart';
import 'package:lifeos/features/life/life_dashboard_screen.dart';
import 'package:lifeos/features/life/presentation/screens/habits_screen.dart';
import 'package:lifeos/features/life/presentation/screens/quarterly_plan_screen.dart';
import 'package:lifeos/features/life/providers/habit_provider.dart';
import 'package:lifeos/features/life/providers/quarterly_plan_provider.dart';
import 'package:lifeos/features/life/screens/goal_setting_screen.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';
import 'package:lifeos/features/lifecenter/domain/services/alignment_compute_service.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

class _Habits extends HabitNotifier {
  @override
  HabitState build() {
    final h = Habit(name: 'Su iç');
    return HabitState(isLoading: false, habits: [h], todayStatus: {h.id: true});
  }
}

class _Plan extends QuarterlyPlanNotifier {
  @override
  QuarterlyPlanState build() {
    final now = DateTime.now();
    return QuarterlyPlanState(
      isLoading: false,
      activePlan: QuarterlyPlan(
        id: 'p',
        title: '2026 Q4',
        vision: 'Sağlam bir çeyrek',
        startDate: now.subtract(const Duration(days: 10)),
        endDate: now.add(const Duration(days: 74)),
        goals: [
          QuarterlyGoal(
            id: 'g',
            title: '10K koşusunu bitir',
            module: 'health',
            targetValue: 10,
            currentValue: 4,
            unit: 'km',
          ),
        ],
      ),
    );
  }
}

class _Goals implements LifeReadRepository {
  @override
  Future<List<LongTermGoal>> getLongTermGoals() async => [
    LongTermGoal(
      id: '1',
      horizon: '1Y',
      title: 'İspanyolca A2',
      description: '',
      targetDate: '',
      measurableTarget: '70+ puan',
      createdAt: DateTime(2026),
      updatedAt: DateTime(2026),
    ),
  ];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected call: ${invocation.memberName}');
}

final _date = DateTime(2026, 11, 18);

Future<GoRouter> _pump(
  WidgetTester t,
  Widget home, {
  Brightness b = Brightness.light,
}) async {
  t.view.physicalSize = const Size(402, 1800);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => home),
      GoRoute(
        path: '/chat',
        builder: (_, _) => const Scaffold(body: Text('sohbet sayfası')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        todayDateProvider.overrideWith((ref) => _date),
        habitProvider.overrideWith(_Habits.new),
        quarterlyPlanProvider.overrideWith(_Plan.new),
        lifeReadRepositoryProvider.overrideWithValue(_Goals()),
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
      child: MaterialApp.router(
        theme: buildAppTheme(brightness: b),
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 150));
  }
  return router;
}

/// Ekrandaki tüm yazıların boyutu en az 12 olmalı.
void _expectMinFont(WidgetTester t) {
  for (final w in t.widgetList<RichText>(find.byType(RichText))) {
    void walk(InlineSpan span, double? inherited) {
      if (span is TextSpan) {
        final size = span.style?.fontSize ?? inherited;
        if (span.text != null && span.text!.trim().isNotEmpty && size != null) {
          expect(size, greaterThanOrEqualTo(12), reason: span.text);
        }
        for (final c in span.children ?? const <InlineSpan>[]) {
          walk(c, size);
        }
      }
    }

    walk(w.text, null);
  }
}

void main() {
  final screens = <String, Widget>{
    'Yaşam ana': const LifeDashboardScreen(),
    'Hedef': const GoalSettingScreen(),
    'Alışkanlıklar': const HabitsScreen(),
    'Çeyrek planı': const QuarterlyPlanScreen(),
  };

  for (final e in screens.entries) {
    group(e.key, () {
      testWidgets('elle giriş yok, sohbet satırı var, yazı >= 12', (t) async {
        await _pump(t, e.value);
        expect(find.byType(TextField), findsNothing);
        expect(find.byType(TextFormField), findsNothing);
        expect(find.byType(FloatingActionButton), findsNothing);
        expect(find.byType(Dismissible), findsNothing);
        expect(find.byIcon(Icons.delete_outline), findsNothing);
        expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
        _expectMinFont(t);
        expect(t.takeException(), isNull);
      });

      testWidgets('sohbet satırı >= 48 dp ve /chat\'e gider', (t) async {
        final router = await _pump(t, e.value);
        final link = find.byKey(const ValueKey('life-chat-link'));
        await t.ensureVisible(link);
        expect(t.getSize(link).height, greaterThanOrEqualTo(48));
        await t.tap(link);
        await t.pumpAndSettle();
        expect(
          router.routerDelegate.currentConfiguration.last.matchedLocation,
          '/chat',
        );
      });

      testWidgets('koyu temada da çizilir', (t) async {
        await _pump(t, e.value, b: Brightness.dark);
        expect(find.byKey(const ValueKey('life-chat-link')), findsOneWidget);
        expect(t.takeException(), isNull);
      });
    });
  }

  testWidgets('Yaşam ana: günlük kutusu ve kaydet oku kalktı', (t) async {
    await _pump(t, const LifeDashboardScreen());
    final l10n = AppLocalizations.of(
      t.element(find.byType(LifeDashboardScreen)),
    )!;
    expect(find.text(l10n.lifeJournalHint), findsNothing);
    expect(find.text(l10n.lifeSaveArrow), findsNothing);
    expect(find.text(l10n.lifeTodayJournal), findsNothing);
  });

  testWidgets('Hedef: güvenlik notu ve kayıtlı hedef okunur', (t) async {
    await _pump(t, const GoalSettingScreen());
    expect(find.textContaining('112'), findsOneWidget);
    expect(find.text('İspanyolca A2'), findsOneWidget);
  });

  testWidgets('Çeyrek planı: hedef ve vizyon salt okunur görünür', (t) async {
    await _pump(t, const QuarterlyPlanScreen());
    expect(find.text('10K koşusunu bitir'), findsOneWidget);
    expect(find.text('Sağlam bir çeyrek'), findsOneWidget);
  });

  testWidgets('Alışkanlıklar: satır görünür, dokununca durum değişmez', (
    t,
  ) async {
    await _pump(t, const HabitsScreen());
    expect(find.text('Su iç'), findsOneWidget);
    await t.tap(find.text('Su iç'));
    await t.pump();
    final container = ProviderScope.containerOf(
      t.element(find.byType(HabitsScreen)),
    );
    expect(container.read(habitProvider).todayStatus.values.single, isTrue);
  });
}

// LIFE-130 / D5 — Eğitim analizi: seri yalnız tercih açıkken görünür.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/features/education/domain/services/study_log_service.dart';
import 'package:lifeos/features/education/screens/education_analytics_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../../helpers/streak_prefs_fake.dart';

const _stats = StudyRangeStats(
  totalMinutes: 600,
  activeDays: 8,
  streakDays: 3,
  byCourse: [(name: 'Flutter', minutes: 400)],
);

Future<void> _pump(WidgetTester t, {required bool enabled}) async {
  t.view.physicalSize = const Size(390, 2400);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        streakPrefsOverride(enabled: enabled),
        educationRangeStatsProvider.overrideWith((_) async => _stats),
        educationWeekdayAverageProvider.overrideWith(
          (_) async => List<double>.filled(7, 0),
        ),
      ],
      child: MaterialApp(
        theme: buildAppTheme(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const EducationAnalyticsScreen(),
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('tercih kapalı → seri yok, aktif gün var', (t) async {
    await _pump(t, enabled: false);
    expect(find.text('Streak'), findsNothing);
    expect(find.text('8 days'), findsOneWidget);
  });

  testWidgets('tercih açık → seri var', (t) async {
    await _pump(t, enabled: true);
    expect(find.text('Streak'), findsOneWidget);
    expect(find.text('3 days'), findsOneWidget);
  });
}

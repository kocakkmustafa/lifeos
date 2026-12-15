// LIFE-130 / D5 — Aylık ekran: "en iyi seri" yalnız tercih açıkken görünür.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/features/monthly/monthly_screen.dart';
import 'package:lifeos/features/monthly/monthly_summary_providers.dart';
import 'package:lifeos/features/monthly/presentation/monthly_provider.dart';
import 'package:lifeos/l10n/app_localizations.dart';

import '../../helpers/streak_prefs_fake.dart';

const _tracker = Tracker(
  id: 'c1',
  title: 'Su',
  icon: 'category',
  colorHex: '#5B8DEF',
  sortOrder: 0,
  isArchived: false,
  valueType: TrackerValueType.numeric,
  unit: '',
  createdAtEpochMs: 0,
  updatedAtEpochMs: 0,
);

Future<void> _pump(WidgetTester t, {required bool enabled}) async {
  t.view.physicalSize = const Size(402, 2000);
  t.view.devicePixelRatio = 1.0;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        streakPrefsOverride(enabled: enabled),
        monthlyProvider.overrideWithValue(
          const MonthState(
            year: 2026,
            month: 11,
            days: [],
            categories: [
              CategoryMonthlySummary(
                category: _tracker,
                count: 5,
                bestStreak: 4,
              ),
            ],
          ),
        ),
        monthlySummaryProvider.overrideWith((ref, month) async => null),
      ],
      child: const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: MonthlyScreen(),
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  testWidgets('tercih kapalı → en iyi seri yok', (t) async {
    await _pump(t, enabled: false);
    expect(find.text('Su: 5'), findsOneWidget);
    expect(find.textContaining('Best streak'), findsNothing);
  });

  testWidgets('tercih açık → en iyi seri var', (t) async {
    await _pump(t, enabled: true);
    expect(find.text('Best streak: 4'), findsOneWidget);
  });
}

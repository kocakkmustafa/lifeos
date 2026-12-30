// The logged hours of a night are not held after Health is left, and Sleep
// details shows no earlier figure while they are read again. Invented values.
import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/providers/clock_provider.dart';
import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/domain/core/clock.dart';
import 'package:lifeos/features/health/providers/health_detail_providers.dart';
import 'package:lifeos/features/today/domain/providers/ai_sleep_provider.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/presentation/screens/sleep_front_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../ui04/ui04_harness.dart';

void main() {
  final now = DateTime(2026, 11, 18, 10);
  final day = DateTime(2026, 11, 18);

  tearDown(() => ScopeService.setCurrentUserId(null));

  /// Health is opened with one logged night, then left.
  Future<(ProviderContainer, AppDatabase)> leftHealth() async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final box = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        dailyEntryRepositoryProvider.overrideWithValue(MemoryEntries()),
        clockProvider.overrideWithValue(FixedClock(now)),
      ],
    );
    addTearDown(box.dispose);
    await db
        .into(db.healthDailyLogs)
        .insert(
          HealthDailyLogsCompanion.insert(
            id: 'log-1',
            date: '2026-11-18',
            caloriesConsumed: 0,
            protein: 0,
            carbs: 0,
            fats: 0,
            waterMl: 0,
            sleepHours: 7.5,
            workoutCompleted: false,
            cardioMinutes: 0,
            stretchCompleted: false,
            createdAt: now,
            updatedAt: now,
          ),
        );
    final open = box.listen(sleepEntriesProvider, (_, _) {});
    await box.read(aiSleepMinutesProvider.future);
    expect(open.read().map((e) => e.value), [450]);
    open.close();
    await box.pump();
    return (box, db);
  }

  /// What Sleep details reads on its first frame.
  Map<DateTime, double>? firstRead(ProviderContainer box) {
    final details = box.listen(aiSleepMinutesProvider, (_, _) {});
    addTearDown(details.close);
    return details.read().value;
  }

  Future<void> clear(AppDatabase db) => db
      .update(db.healthDailyLogs)
      .write(const HealthDailyLogsCompanion(sleepHours: Value(0)));

  test('after Health is left, a change is read anew', () async {
    final (box, db) = await leftHealth();
    await clear(db);
    expect(firstRead(box), isNull);
    expect(await box.read(aiSleepMinutesProvider.future), isEmpty);
  });

  test('the same with the refresh signal', () async {
    final (box, db) = await leftHealth();
    await clear(db);
    box.read(appRefreshProvider.notifier).bump();
    expect(firstRead(box), isNull);
  });

  test('after an account switch no earlier hours are read', () async {
    ScopeService.setCurrentUserId('account-a');
    final (box, _) = await leftHealth();
    ScopeService.setCurrentUserId('account-b');
    box.read(appRefreshProvider.notifier).bump();
    expect(firstRead(box), isNull);
    expect(await box.read(aiSleepMinutesProvider.future), isEmpty);
  });

  testWidgets('Sleep details over Health: no earlier figure during a re-read', (
    t,
  ) async {
    t.view.physicalSize = const Size(402, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    var reads = 0;
    final again = Completer<Map<DateTime, double>>();
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          dailyEntryRepositoryProvider.overrideWithValue(MemoryEntries()),
          aiSleepMinutesProvider.overrideWith((ref) {
            ref.watch(appRefreshProvider);
            return reads++ == 0 ? Future.value({day: 450.0}) : again.future;
          }),
          clockProvider.overrideWithValue(FixedClock(now)),
          todayDateProvider.overrideWith((ref) => day),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAppTheme(brightness: Brightness.light),
          // Health under the details keeps its row.
          home: Consumer(
            builder: (_, ref, _) {
              ref.watch(sleepEntriesProvider);
              return const SleepFrontScreen();
            },
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    expect(find.textContaining('7 h'), findsWidgets);
    ProviderScope.containerOf(
      t.element(find.byType(SleepFrontScreen)),
    ).read(appRefreshProvider.notifier).bump();
    await t.pump();
    expect(find.textContaining('7 h'), findsNothing);
    again.complete(const {});
    await t.pump();
  });
}

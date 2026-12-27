// L2-080 — two nights saved for one day: the sleep row of Health shows the
// one Sleep details shows, the one saved last.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/health/health_screen.dart';
import 'package:lifeos/features/health/providers/health_providers_v2.dart';
import 'package:lifeos/features/today/data/models/daily_entry.dart';
import 'package:lifeos/features/today/domain/providers/ai_sleep_provider.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/today/presentation/screens/sleep_front_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../ui04/ui04_harness.dart';

void main() {
  final now = DateTime.now();
  final day = DateTime(now.year, now.month, now.day);

  DailyEntry night(double minutes, DateTime saved, {DateTime? date}) =>
      DailyEntry(
        date: date ?? day,
        trackerType: TrackerTypes.sleepTstMin,
        value: minutes,
        unit: 'min',
        createdAt: saved,
      );

  Future<void> show(
    WidgetTester t,
    Widget screen,
    List<DailyEntry> nights,
  ) async {
    t.view.physicalSize = const Size(402, 2400);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          dailyEntryRepositoryProvider.overrideWithValue(
            MemoryEntries()..records.addAll(nights),
          ),
          todayDateProvider.overrideWith((ref) => day),
          aiSleepMinutesProvider.overrideWith((ref) async => const {}),
          uhiV2Provider.overrideWith((ref) => Future.error('no data')),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildAppTheme(brightness: Brightness.light),
          home: screen,
        ),
      ),
    );
    for (var i = 0; i < 6; i++) {
      await t.pump(const Duration(milliseconds: 150));
    }
  }

  /// What the Discover card reads: the figure of the day.
  double discover(List<DailyEntry> nights) {
    final box = ProviderContainer(
      overrides: [
        dailyEntryRepositoryProvider.overrideWithValue(
          MemoryEntries()..records.addAll(nights),
        ),
      ],
    );
    addTearDown(box.dispose);
    final keep = box.listen(healthAggregatesProvider(day), (_, _) {});
    addTearDown(keep.close);
    return box.read(healthAggregatesProvider(day)).sleepTstMinutes;
  }

  final first = day.add(const Duration(minutes: 1));
  final second = day.add(const Duration(minutes: 2));
  final sets = {
    'told on one day': [night(420, first), night(360, second)],
    'the older one with a later hour in its date': [
      night(420, first, date: day.add(const Duration(hours: 9))),
      night(360, second),
    ],
  };
  for (final MapEntry(key: name, value: nights) in sets.entries) {
    testWidgets('$name: Health and Sleep details show the last saved', (
      t,
    ) async {
      final row = find.byKey(const ValueKey('health-row:/today/health/sleep'));
      for (final list in [nights, nights.reversed.toList()]) {
        await show(t, const HealthScreen(), list);
        expect(
          find.descendant(of: row, matching: find.text('6h 0m')),
          findsOneWidget,
        );
        expect(discover(list), 360);
        await show(t, const SleepFrontScreen(), list);
        // The figure of the last night, above the list with the other one.
        final figures = t
            .widgetList<Text>(find.byType(Text))
            .map((w) => w.data ?? '')
            .where((d) => RegExp(r'^[67] h').hasMatch(d));
        expect(figures.first, startsWith('6 h'));
      }
      // The last saved is gone: the other one stands.
      await show(t, const HealthScreen(), [nights.first]);
      expect(
        find.descendant(of: row, matching: find.text('7h 0m')),
        findsOneWidget,
      );
      await t.pumpWidget(const SizedBox());
    });
  }
}

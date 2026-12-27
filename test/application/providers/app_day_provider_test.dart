// "Today" moves on while the app stays open: at midnight, on the way back from
// the background, with a clock or time zone set forward or back, and on the
// days with 23 or 25 hours.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/providers/app_day_provider.dart';
import 'package:lifeos/features/education/domain/providers/education_today_providers.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';
import 'package:lifeos/features/health/domain/services/meal_tracking_service.dart';
import 'package:lifeos/features/health/providers/health_provider.dart';
import 'package:lifeos/features/lifecenter/domain/providers/lifecenter_providers.dart';
import 'package:lifeos/features/monthly/presentation/monthly_provider.dart';
import 'package:lifeos/features/nehir/nehir_providers.dart';
import 'package:lifeos/features/today/domain/providers/health_entry_providers.dart';
import 'package:lifeos/features/weekly/weekly_providers.dart';

import '../../helpers/day_turn.dart';

void main() {
  late DayTurn turn;
  late ProviderContainer c;

  void start(DateTime now) {
    turn = DayTurn(now);
    c = ProviderContainer(overrides: turn.overrides);
    addTearDown(c.dispose);
    // The app is open: some screen shows today.
    c.listen(appDayProvider, (_, _) {});
  }

  // Every provider that says which day a screen shows.
  final days = {
    'app': appDayProvider,
    'today': todayDateProvider,
    'life center': lifeCenterDateProvider,
    'finance': financeTodayDateProvider,
    'education': educationTodayDateProvider,
    'medication': selectedDateProvider,
    'meals': selectedMealDateProvider,
    'river': nehirSeciliGunProvider,
  };

  for (final MapEntry(key: name, value: day) in days.entries) {
    group('$name:', () {
      test('midnight with the app open', () {
        start(DateTime(2026, 12, 30, 22));
        expect(c.read(day), DateTime(2026, 12, 30));
        turn.midnight(DateTime(2026, 12, 31));
        expect(c.read(day), DateTime(2026, 12, 31));
        // And the night after that.
        turn.midnight(DateTime(2027, 1, 1));
        expect(c.read(day), DateTime(2027, 1, 1));
      });

      test('back from the background on another day', () {
        start(DateTime(2026, 12, 30, 22));
        expect(c.read(day), DateTime(2026, 12, 30));
        turn.comeBack(DateTime(2027, 1, 2, 7));
        expect(c.read(day), DateTime(2027, 1, 2));
      });

      test('the clock, or the time zone, set back over midnight', () {
        start(DateTime(2026, 12, 31, 1));
        expect(c.read(day), DateTime(2026, 12, 31));
        turn.comeBack(DateTime(2026, 12, 30, 17));
        expect(c.read(day), DateTime(2026, 12, 30));
      });
    });
  }

  test('one timer, also after many ways back', () {
    start(DateTime(2026, 12, 30, 22));
    c.read(appDayProvider);
    for (var h = 1; h < 5; h++) {
      turn.comeBack(DateTime(2026, 12, 30, 22, h));
    }
    expect(turn.active, hasLength(1));
    expect(turn.active.single.wait, const Duration(hours: 1, minutes: 56));
  });

  test('a timer that ends too early waits again instead of moving on', () {
    start(DateTime(2026, 12, 30, 22));
    c.read(appDayProvider);
    turn.midnight(DateTime(2026, 12, 30, 23, 59, 59, 990));
    expect(c.read(appDayProvider), DateTime(2026, 12, 30));
    expect(turn.active.single.wait, const Duration(milliseconds: 10));
  });

  test('coming back on the same day tells nobody', () {
    start(DateTime(2026, 12, 30, 9));
    var told = 0;
    c.listen(todayDateProvider, (_, _) => told++);
    turn.comeBack(DateTime(2026, 12, 30, 21));
    expect(told, 0);
  });

  for (final MapEntry(key: name, value: day) in days.entries) {
    test('$name: nobody listens: no timer waits, each look is fresh', () async {
      final turn = DayTurn(DateTime(2026, 12, 30, 22));
      final c = ProviderContainer(overrides: turn.overrides);
      addTearDown(c.dispose);
      expect(c.read(day), DateTime(2026, 12, 30));
      await pumpEventQueue();
      expect(turn.active, isEmpty);
      // No timer, no way back: only the clock went on.
      turn.now = DateTime(2026, 12, 31, 8);
      expect(c.read(day), DateTime(2026, 12, 31));
      await pumpEventQueue();
      expect(turn.active, isEmpty);
      // Somebody listens again after a pause.
      turn.now = DateTime(2027, 1, 1, 8);
      final seen = <DateTime>[];
      final sub = c.listen(day, (_, d) => seen.add(d), fireImmediately: true);
      expect(turn.active, hasLength(1));
      turn.midnight(DateTime(2027, 1, 2));
      expect(sub.read(), DateTime(2027, 1, 2));
      await pumpEventQueue();
      expect(seen, [DateTime(2027), DateTime(2027, 1, 2)]);
      sub.close();
      expect(turn.active, isEmpty);
    });
  }

  test('one listener goes and another comes: the timer waits on', () async {
    final turn = DayTurn(DateTime(2026, 12, 30, 22));
    final c = ProviderContainer(overrides: turn.overrides);
    addTearDown(c.dispose);
    c.listen(appDayProvider, (_, _) {}).close();
    c.listen(appDayProvider, (_, _) {});
    await pumpEventQueue();
    expect(turn.active, hasLength(1));
    turn.midnight(DateTime(2026, 12, 31));
    expect(c.read(appDayProvider), DateTime(2026, 12, 31));
  });

  test('after the end neither the timer nor the way back is left', () {
    start(DateTime(2026, 12, 30, 9));
    c.read(appDayProvider);
    final timer = turn.waits.single;
    c.dispose();
    expect(timer.isActive, isFalse);
    timer.fire();
    turn.comeBack(DateTime(2026, 12, 31, 9));
    expect(turn.active, isEmpty);
  });

  // Runs in the zone of the machine; with TZ=Europe/Berlin or
  // TZ=America/New_York two days of the year have 23 and 25 hours.
  test('each day of a year ends at its own midnight', () {
    for (var i = 0; i < 366; i++) {
      final noonless = DateTime(2026, 1, 1 + i, 0, 30);
      final local = DayTurn(noonless);
      final box = ProviderContainer(overrides: local.overrides);
      box.listen(appDayProvider, (_, _) {});
      expect(box.read(appDayProvider), DateTime(2026, 1, 1 + i));
      final end = noonless.add(local.active.single.wait);
      expect(end, DateTime(2026, 1, 2 + i), reason: 'day $i');
      expect(
        AppDay.dayOf(end.subtract(const Duration(milliseconds: 1))),
        DateTime(2026, 1, 1 + i),
        reason: 'day $i ends too late',
      );
      local.midnight(end);
      expect(box.read(appDayProvider), DateTime(2026, 1, 2 + i));
      box.dispose();
    }
  });

  group('somebody looks at a chosen day:', () {
    test('the river keeps an older day, and goes along from today', () {
      start(DateTime(2026, 12, 30, 22));
      final river = c.read(nehirSeciliGunProvider.notifier);
      river.sec(DateTime(2026, 12, 24));
      turn.midnight(DateTime(2026, 12, 31));
      expect(c.read(nehirSeciliGunProvider), DateTime(2026, 12, 24));
      river.sec(DateTime(2026, 12, 31, 8));
      turn.midnight(DateTime(2027, 1, 1));
      expect(c.read(nehirSeciliGunProvider), DateTime(2027, 1, 1));
    });

    test('tomorrow, chosen, becomes today and then goes along', () {
      start(DateTime(2026, 12, 30, 22));
      c.read(nehirSeciliGunProvider.notifier).sec(DateTime(2026, 12, 31));
      turn.midnight(DateTime(2026, 12, 31));
      expect(c.read(nehirSeciliGunProvider), DateTime(2026, 12, 31));
      turn.midnight(DateTime(2027, 1, 1));
      expect(c.read(nehirSeciliGunProvider), DateTime(2027, 1, 1));
    });

    test('week: this week goes along on Monday, an older one stays', () {
      start(DateTime(2027, 1, 3, 22)); // Sunday
      expect(c.read(weekCursorProvider), DateTime(2026, 12, 28));
      turn.midnight(DateTime(2027, 1, 4));
      expect(c.read(weekCursorProvider), DateTime(2027, 1, 4));
      expect(c.read(weekCursorAtCurrentProvider), isTrue);
      c.read(weekCursorProvider.notifier).prev();
      turn.midnight(DateTime(2027, 1, 11));
      expect(c.read(weekCursorProvider), DateTime(2026, 12, 28));
      expect(c.read(weekCursorAtCurrentProvider), isFalse);
      c.read(weekCursorProvider.notifier)
        ..next()
        ..next()
        ..next();
      expect(c.read(weekCursorProvider), DateTime(2027, 1, 11));
      turn.midnight(DateTime(2027, 1, 18));
      expect(c.read(weekCursorProvider), DateTime(2027, 1, 18));
    });

    test('month: this month goes along, an older one stays', () {
      start(DateTime(2026, 12, 31, 22));
      expect(c.read(monthCursorProvider), DateTime(2026, 12));
      turn.midnight(DateTime(2027));
      expect(c.read(monthCursorProvider), DateTime(2027));
      c.read(monthCursorProvider.notifier).prev();
      turn.midnight(DateTime(2027, 2));
      expect(c.read(monthCursorProvider), DateTime(2026, 12));
    });
  });
}

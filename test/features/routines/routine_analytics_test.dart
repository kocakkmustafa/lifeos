import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/routines/routine_analytics.dart';

void main() {
  final now = DateTime.parse('2026-05-30'); // fixed for a deterministic window

  group('computeRoutineAnalytics', () {
    test('empty input → empty analytics', () {
      final a = computeRoutineAnalytics(const [], now: now);
      expect(a.activeRoutines, 0);
      expect(a.totalCompletions, 0);
      expect(a.topRoutineName, isNull);
      expect(a.avgConsistency30d, 0);
    });

    test('totals, 30-day window, top routine, per-module', () {
      final a = computeRoutineAnalytics([
        const RoutineAnalyticsInput(
          name: 'Meditasyon',
          moduleType: 'life',
          // 3 within the 30-day window (>= 2026-05-01), 1 outside (March)
          completedDates: [
            '2026-05-29',
            '2026-05-28',
            '2026-05-01',
            '2026-03-01',
          ],
        ),
        const RoutineAnalyticsInput(
          name: 'Koşu',
          moduleType: 'health',
          completedDates: ['2026-05-29'],
        ),
      ], now: now);

      expect(a.activeRoutines, 2);
      expect(a.totalCompletions, 5);
      expect(a.last30Completions, 4); // 3 + 1
      expect(a.topRoutineName, 'Meditasyon');
      expect(a.topRoutineLast30, 3);
      expect(a.completionsByModule['life'], 4);
      expect(a.completionsByModule['health'], 1);
    });

    test('a routine with zero recent completions is not the top routine', () {
      final a = computeRoutineAnalytics([
        const RoutineAnalyticsInput(
          name: 'Eski',
          moduleType: 'life',
          completedDates: ['2025-01-01'], // far outside the window
        ),
      ], now: now);
      expect(a.topRoutineName, isNull);
      expect(a.last30Completions, 0);
      expect(a.totalCompletions, 1);
    });

    test('strongest weekday is detected and stable', () {
      final a = computeRoutineAnalytics([
        const RoutineAnalyticsInput(
          name: 'X',
          moduleType: 'life',
          // same weekday (7 days apart) → that weekday dominates
          completedDates: ['2026-05-25', '2026-05-18', '2026-05-11'],
        ),
      ], now: now);
      // v2 L-031(d) — hesap katmanı artık DİL BİLMEZ: etiket değil, gün
      // indeksi (1=Pzt … 7=Paz) döner. Etiketi UI `WeekdayLabels.short` ile
      // çevirir. 2026-05-25/18/11 hepsi Pazartesi.
      expect(a.strongestWeekday, isNotNull);
      expect(a.strongestWeekday, inInclusiveRange(1, 7));
      expect(a.strongestWeekday, DateTime.parse('2026-05-25').weekday);
    });

    test('avgConsistency30d is the per-routine 30-day rate average', () {
      final a = computeRoutineAnalytics([
        const RoutineAnalyticsInput(
          name: 'A',
          moduleType: 'life',
          completedDates: ['2026-05-30'], // 1 of 30 days
        ),
      ], now: now);
      expect(a.avgConsistency30d, closeTo(1 / 30, 0.0001));
    });
  });
}

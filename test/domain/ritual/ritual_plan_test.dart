// L2-102 — the ritual's windows, questions and day, without a clock: every
// time is passed in.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/ritual/ritual_plan.dart';
import 'package:lifeos/shared/design/tokens.dart' show LifeDomain;

void main() {
  group('windows', () {
    test('morning 04:00-11:59, evening 17:00-23:59, none between', () {
      final cases = <DateTime, RitualSlot?>{
        DateTime(2026, 12, 24, 3, 59): null,
        DateTime(2026, 12, 24, 4): RitualSlot.morning,
        DateTime(2026, 12, 24, 11, 59, 59): RitualSlot.morning,
        DateTime(2026, 12, 24, 12): null,
        DateTime(2026, 12, 24, 16, 59): null,
        DateTime(2026, 12, 24, 17): RitualSlot.evening,
        DateTime(2026, 12, 24, 23, 59, 59): RitualSlot.evening,
        DateTime(2026, 12, 25): null,
      };
      cases.forEach((at, slot) => expect(ritualSlotAt(at), slot, reason: '$at'));
    });

    test('next edge: 04:00, 12:00, 17:00 and midnight', () {
      expect(
        nextRitualBoundary(DateTime(2026, 12, 24, 1)),
        DateTime(2026, 12, 24, 4),
      );
      expect(
        nextRitualBoundary(DateTime(2026, 12, 24, 4)),
        DateTime(2026, 12, 24, 12),
      );
      expect(
        nextRitualBoundary(DateTime(2026, 12, 24, 12, 30)),
        DateTime(2026, 12, 24, 17),
      );
      expect(
        nextRitualBoundary(DateTime(2026, 12, 24, 23, 59)),
        DateTime(2026, 12, 25),
      );
      expect(
        nextRitualBoundary(DateTime(2026, 12, 31, 18)),
        DateTime(2027),
      );
    });

    test('names and date keys', () {
      expect(ritualSlotNamed('morning'), RitualSlot.morning);
      expect(ritualSlotNamed('evening'), RitualSlot.evening);
      expect(ritualSlotNamed('noon'), isNull);
      expect(ritualSlotNamed(null), isNull);
      expect(ritualQuestionNamed('sleep'), RitualQuestion.sleep);
      expect(ritualQuestionNamed('x'), isNull);
      expect(ritualDateKey(DateTime(2026, 1, 5, 23, 59)), '2026-01-05');
      expect(ritualDay(DateTime(2026, 1, 5, 23, 59)), DateTime(2026, 1, 5));
    });
  });

  group('plan', () {
    const all = {...LifeDomain.values};

    test('one question per area in use, in the order of the areas', () {
      expect(
        ritualPlan(
          RitualSlot.morning,
          inUse: all,
          healthAllowed: true,
          answeredToday: const {},
        ),
        [
          RitualQuestion.sleep,
          RitualQuestion.spend,
          RitualQuestion.learn,
          RitualQuestion.intention,
          RitualQuestion.vehicle,
        ],
      );
      expect(
        ritualPlan(
          RitualSlot.evening,
          inUse: all,
          healthAllowed: true,
          answeredToday: const {},
        ),
        [
          RitualQuestion.mood,
          RitualQuestion.spend,
          RitualQuestion.learn,
          RitualQuestion.done,
          RitualQuestion.vehicle,
        ],
      );
    });

    test('an area not in use is skipped; two areas = two questions', () {
      expect(
        ritualPlan(
          RitualSlot.morning,
          inUse: {LifeDomain.finance, LifeDomain.life},
          healthAllowed: true,
          answeredToday: const {},
        ),
        [RitualQuestion.spend, RitualQuestion.intention],
      );
    });

    test('health only with a yes', () {
      expect(
        ritualPlan(
          RitualSlot.morning,
          inUse: {LifeDomain.health, LifeDomain.life},
          healthAllowed: false,
          answeredToday: const {},
        ),
        [RitualQuestion.intention],
      );
      expect(
        ritualPlan(
          RitualSlot.evening,
          inUse: {LifeDomain.health},
          healthAllowed: false,
          answeredToday: const {},
        ),
        [RitualQuestion.open],
        reason: 'health was the only area: the open question, no health one',
      );
    });

    test('no area in use: one open question, once a date', () {
      expect(
        ritualPlan(
          RitualSlot.morning,
          inUse: const {},
          healthAllowed: true,
          answeredToday: const {},
        ),
        [RitualQuestion.open],
      );
      expect(
        ritualPlan(
          RitualSlot.evening,
          inUse: const {},
          healthAllowed: true,
          answeredToday: {RitualQuestion.open},
        ),
        isEmpty,
      );
    });

    test('nothing twice a date: the evening leaves out what the morning '
        'asked when its question is the same', () {
      final morning = ritualPlan(
        RitualSlot.morning,
        inUse: all,
        healthAllowed: true,
        answeredToday: const {},
      );
      final evening = ritualPlan(
        RitualSlot.evening,
        inUse: all,
        healthAllowed: true,
        answeredToday: morning.toSet(),
      );
      expect(evening, [RitualQuestion.mood, RitualQuestion.done]);
      expect(evening.toSet().intersection(morning.toSet()), isEmpty);
    });
  });

  group('the day of an answer', () {
    final opened = DateTime(2026, 12, 24, 23, 40);

    test('same date: the moment of the answer', () {
      final at = DateTime(2026, 12, 24, 23, 55);
      expect(ritualAnswerMoment(opened, at), at);
    });

    test('after midnight: the opening moment, on the ritual day', () {
      final at = ritualAnswerMoment(opened, DateTime(2026, 12, 25, 0, 20));
      expect(at, opened);
      expect(ritualDateKey(at!), '2026-12-24');
    });

    test('a time zone change back to the day before keeps the ritual day', () {
      final morning = DateTime(2026, 12, 25, 4, 30);
      // The phone's local time jumps back over midnight.
      final at = ritualAnswerMoment(morning, DateTime(2026, 12, 24, 23, 50));
      expect(ritualDateKey(at!), '2026-12-25');
    });

    test('open longer than 6 hours: nothing is taken', () {
      expect(
        ritualAnswerMoment(opened, opened.add(const Duration(hours: 6))),
        isNotNull,
      );
      expect(
        ritualAnswerMoment(
          opened,
          opened.add(const Duration(hours: 6, seconds: 1)),
        ),
        isNull,
      );
    });

    test('the question of each area in each slot', () {
      for (final slot in RitualSlot.values) {
        for (final a in LifeDomain.values) {
          expect(ritualQuestionOf(a, slot), isNot(RitualQuestion.open));
        }
      }
    });
  });
}

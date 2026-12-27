// L2-104: how often the app speaks up by itself, and the day of a "Done".
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/compute/notice_budget.dart';

void main() {
  // A Monday.
  final now = DateTime(2026, 12, 21, 12);
  DateTime? at(
    DateTime wanted, {
    List<DateTime> invited = const [],
    List<DateTime> due = const [],
    int everyDays = 1,
    DateTime? from,
  }) => invitationTime(
    wanted,
    now: from ?? now,
    invited: invited,
    due: due,
    everyDays: everyDays,
  );

  test('with room it comes when it wanted to', () {
    expect(at(DateTime(2026, 12, 23, 20)), DateTime(2026, 12, 23, 20));
  });

  test('one a day, and none on a day with a due date', () {
    final wanted = DateTime(2026, 12, 23, 20);
    final next = DateTime(2026, 12, 24, 20);
    expect(at(wanted, invited: [DateTime(2026, 12, 23, 9)]), next);
    expect(at(wanted, due: [DateTime(2026, 12, 23, 9)]), next);
  });

  test('the fourth of a week waits for Monday; a due date is not counted', () {
    final three = [
      DateTime(2026, 12, 21, 9),
      DateTime(2026, 12, 22, 9),
      DateTime(2026, 12, 23, 9),
    ];
    final wanted = DateTime(2026, 12, 24, 20);
    expect(at(wanted, invited: three), DateTime(2026, 12, 28, 20));
    expect(
      at(wanted, invited: three.take(2).toList(), due: [three[2]]),
      wanted,
    );
    // Sunday still belongs to the week, Monday no more.
    expect(
      at(DateTime(2026, 12, 27, 20), invited: three),
      DateTime(2026, 12, 28, 20),
    );
    // The week goes over the new year: 28 December to 3 January.
    final late = [
      DateTime(2026, 12, 29, 9),
      DateTime(2026, 12, 30, 9),
      DateTime(2026, 12, 31, 9),
    ];
    expect(
      at(DateTime(2027, 1, 2, 20), invited: late),
      DateTime(2027, 1, 4, 20),
    );
  });

  test('a weekly one keeps its day of the week', () {
    expect(
      at(
        DateTime(2026, 12, 27, 20),
        due: [DateTime(2026, 12, 27, 9)],
        everyDays: 7,
      ),
      DateTime(2027, 1, 3, 20),
    );
  });

  test('not at night, not in the past, and not at all without room', () {
    expect(at(DateTime(2026, 12, 23)), DateTime(2026, 12, 23, 9));
    expect(at(DateTime(2026, 12, 23, 21)), DateTime(2026, 12, 24, 9));
    expect(at(DateTime(2026, 12, 23, 20, 59)), DateTime(2026, 12, 23, 20, 59));
    expect(at(DateTime(2026, 12, 21, 12)), DateTime(2026, 12, 22, 12));
    expect(
      at(
        DateTime(2026, 12, 22, 20),
        due: [for (var i = 0; i < 40; i++) DateTime(2026, 12, 22 + i, 9)],
      ),
      isNull,
    );
  });

  test('the same hour of the clock over a change of clocks', () {
    // Clocks change on 2026-03-29 and 2026-10-25 in Europe; whatever the zone
    // of the machine, days are counted by the calendar.
    for (final d in [DateTime(2026, 3, 28, 20), DateTime(2026, 10, 24, 20)]) {
      final next = at(
        d,
        from: DateTime(d.year, d.month, d.day - 1),
        invited: [DateTime(d.year, d.month, d.day, 9)],
      )!;
      expect((next.day, next.hour), (d.day + 1, 20));
    }
  });

  test('"Done" after a journey: the clock the reminder was planned in', () {
    // Planned for 20:00 in Istanbul, it came at 12:00 in New York.
    expect(
      reminderDayOf(
        DateTime(2027, 1, 6, 12, 5),
        DateTime(2027, 1, 6, 20, 5),
        '20:00',
      ),
      DateTime(2027, 1, 6),
    );
    // The clocks went forward at home: the old offset reads 19:05.
    expect(
      reminderDayOf(
        DateTime(2027, 3, 28, 20, 5),
        DateTime(2027, 3, 28, 19, 5),
        '20:00',
      ),
      DateTime(2027, 3, 28),
    );
  });

  test('"Done" on a reminder that came before everything was planned by '
      'the new clock', () {
    // Came at 21:00 in Tokyo; planned again in London at 13:00, an hour and a
    // half later by the watch, pressed ten minutes after that.
    final pressed = DateTime(2027, 1, 6, 13, 40);
    final before = (at: DateTime(2027, 1, 6, 22, 40), minutesAgo: 10);
    expect(
      reminderDayOf(pressed, pressed, '21:00', before: before),
      DateTime(2027, 1, 6),
    );
    // One came by the new clock since: that one is meant.
    expect(
      reminderDayOf(
        DateTime(2027, 1, 7, 8),
        DateTime(2027, 1, 7, 8),
        '21:00',
        before: (at: DateTime(2027, 1, 7, 17), minutesAgo: 1110),
      ),
      DateTime(2027, 1, 6),
    );
  });

  test('"Done" belongs to the day the reminder came', () {
    expect(
      reminderDayOf(
        DateTime(2026, 12, 22, 0, 10),
        DateTime(2026, 12, 22, 0, 10),
        '23:50',
      ),
      DateTime(2026, 12, 21),
    );
    expect(
      reminderDayOf(
        DateTime(2026, 12, 21, 23, 50),
        DateTime(2026, 12, 21, 23, 50),
        '23:50',
      ),
      DateTime(2026, 12, 21),
    );
    expect(
      reminderDayOf(DateTime(2027, 1, 1, 7), DateTime(2027, 1, 1, 7), '20:15'),
      DateTime(2026, 12, 31),
    );
    expect(
      reminderDayOf(
        DateTime(2026, 12, 22, 0, 10),
        DateTime(2026, 12, 22, 0, 10),
        null,
      ),
      DateTime(2026, 12, 22),
    );
  });
}

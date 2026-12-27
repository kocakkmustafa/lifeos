/// L2-104 — how often the app speaks up by itself (pure Dart).
///
/// Two sorts of notices. What the person asked for by setting a time or a
/// date (a routine's reminder, a due date) comes when it was set for and is
/// not counted. An invitation is the app's own idea (look back, the weekly
/// money reflection, the mentor's note): at most [kInvitationsPerWeek] in a
/// week from Monday, at most one on a day, none on a day with a due date and
/// none at night. An invitation without room moves to its next possible day
/// or does not come; nothing is sent later to catch up.
library;

/// Invitations in one week, Monday to Sunday, by the phone's calendar.
const int kInvitationsPerWeek = 3;

/// An invitation comes from this hour on, and not after [kInvitationsUntil].
const int kInvitationsFrom = 9;
const int kInvitationsUntil = 21;

/// How far ahead room is looked for.
const int _maxDaysAhead = 28;

int _day(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day).millisecondsSinceEpoch ~/ 86400000;

/// 1970-01-01 was a Thursday; weeks begin on Monday.
int _week(DateTime d) => (_day(d) + 3) ~/ 7;

/// When an invitation that would like to come at [wanted] comes, or null
/// when there is no room. [everyDays]: days to its next possible day (7 = the
/// same day of the week). [invited]: the times of the other invitations, come
/// or planned. [due]: the times of notices with a date the person set.
DateTime? invitationTime(
  DateTime wanted, {
  required DateTime now,
  required Iterable<DateTime> invited,
  required Iterable<DateTime> due,
  int everyDays = 1,
  int perWeek = kInvitationsPerWeek,
}) {
  final taken = {
    for (final d in invited) _day(d),
    for (final d in due) _day(d),
  };
  final perWeekSoFar = <int, int>{};
  for (final d in invited) {
    perWeekSoFar.update(_week(d), (n) => n + 1, ifAbsent: () => 1);
  }
  var first = wanted;
  if (wanted.hour < kInvitationsFrom) {
    first = DateTime(wanted.year, wanted.month, wanted.day, kInvitationsFrom);
  } else if (wanted.hour >= kInvitationsUntil) {
    first = DateTime(
      wanted.year,
      wanted.month,
      wanted.day + 1,
      kInvitationsFrom,
    );
  }
  for (var ahead = 0; ahead <= _maxDaysAhead; ahead += everyDays) {
    final at = DateTime(
      first.year,
      first.month,
      first.day + ahead,
      first.hour,
      first.minute,
    );
    if (at.isAfter(now) &&
        !taken.contains(_day(at)) &&
        (perWeekSoFar[_week(at)] ?? 0) < perWeek) {
      return at;
    }
  }
  return null;
}

/// Offset in minutes the reminders were planned by, from this moment on.
typedef PlanClock = ({int offset, DateTime from});

/// The local day a press on "Done" belongs to: the day the reminder of
/// [reminder] (`HH:mm`, every day) last came before [pressed]. A press after
/// midnight on last evening's reminder is last evening's. [planned] is the
/// same moment by the clock the reminder was planned in; after a journey the
/// reading that lies nearer behind the reminder counts. Without a readable
/// time: the day of the press. [clocks]: what the reminders were planned by
/// lately, newest first, when that changed; then the day follows from when the
/// reminder really came.
DateTime reminderDayOf(
  DateTime pressed,
  DateTime planned,
  String? reminder, {
  List<PlanClock> clocks = const [],
}) {
  final parts = reminder?.split(':') ?? const <String>[];
  final h = parts.length == 2 ? int.tryParse(parts[0]) : null;
  final m = parts.length == 2 ? int.tryParse(parts[1]) : null;
  if (h == null || m == null) {
    return DateTime(pressed.year, pressed.month, pressed.day);
  }
  int since(DateTime d) => (d.hour * 60 + d.minute - h * 60 - m) % 1440;
  // Each clock ruled from its start to the start of the next one.
  var until = pressed.toUtc();
  for (final clock in clocks) {
    final there = until.add(Duration(minutes: clock.offset));
    final came = there.subtract(
      Duration(
        minutes: since(there),
        seconds: there.second,
        milliseconds: there.millisecond,
      ),
    );
    final at = came.subtract(Duration(minutes: clock.offset));
    if (at.isAfter(clock.from)) {
      return DateTime(came.year, came.month, came.day);
    }
    until = clock.from;
  }
  final by = since(planned) < since(pressed) ? planned : pressed;
  final early = by.hour * 60 + by.minute < h * 60 + m;
  return DateTime(by.year, by.month, by.day - (early ? 1 : 0));
}

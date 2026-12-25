/// L2-102 — the morning and evening ritual: when a slot is open, which
/// questions it asks and on which day an answer lands. Pure: no clock, no
/// store; the caller passes the local time it read.
library;

/// The app's five areas, in its own order; the feature maps them from its
/// design tokens (the domain imports no screen code).
enum RitualArea { health, finance, education, life, vehicle }

/// Stored and linked as 'morning' / 'evening'.
enum RitualSlot { morning, evening }

RitualSlot? ritualSlotNamed(String? name) {
  for (final s in RitualSlot.values) {
    if (s.name == name) return s;
  }
  return null;
}

/// Local windows: morning 04:00–11:59, evening 17:00–23:59; outside both,
/// no slot is due.
RitualSlot? ritualSlotAt(DateTime local) {
  final h = local.hour;
  if (h >= 4 && h < 12) return RitualSlot.morning;
  if (h >= 17) return RitualSlot.evening;
  return null;
}

/// The next local moment at which [ritualSlotAt] or the local date may
/// change (04:00, 12:00, 17:00 or midnight).
DateTime nextRitualBoundary(DateTime local) {
  final day = DateTime(local.year, local.month, local.day);
  for (final h in const [4, 12, 17]) {
    final at = DateTime(day.year, day.month, day.day, h);
    if (at.isAfter(local)) return at;
  }
  return DateTime(day.year, day.month, day.day + 1);
}

/// The local date of [local] (midnight), the day a ritual belongs to.
DateTime ritualDay(DateTime local) =>
    DateTime(local.year, local.month, local.day);

/// `YYYY-MM-DD` of the local date of [local].
String ritualDateKey(DateTime local) {
  String two(int v) => v.toString().padLeft(2, '0');
  return '${local.year.toString().padLeft(4, '0')}-${two(local.month)}-'
      '${two(local.day)}';
}

enum RitualQuestion {
  sleep,
  intention,
  mood,
  spend,
  learn,
  done,
  vehicle,
  open,
}

RitualQuestion? ritualQuestionNamed(String? name) {
  for (final q in RitualQuestion.values) {
    if (q.name == name) return q;
  }
  return null;
}

/// The question of [area] in [slot]. Finance, education and vehicle ask the
/// same in both slots, so one answered (or skipped) in the morning is not
/// asked again in the evening; health and life ask a question of their own.
RitualQuestion ritualQuestionOf(RitualArea area, RitualSlot slot) =>
    switch (area) {
      RitualArea.health =>
        slot == RitualSlot.morning ? RitualQuestion.sleep : RitualQuestion.mood,
      RitualArea.finance => RitualQuestion.spend,
      RitualArea.education => RitualQuestion.learn,
      RitualArea.life =>
        slot == RitualSlot.morning
            ? RitualQuestion.intention
            : RitualQuestion.done,
      RitualArea.vehicle => RitualQuestion.vehicle,
    };

/// The questions of one ritual, in the order of the app's areas: one per
/// area in [inUse]; health only when [healthAllowed]; none that was already
/// asked on this date ([answeredToday]). No area in use: one open question,
/// unless that was already asked. Empty = nothing left to ask.
List<RitualQuestion> ritualPlan(
  RitualSlot slot, {
  required Set<RitualArea> inUse,
  required bool healthAllowed,
  required Set<RitualQuestion> answeredToday,
}) {
  final areas = [
    for (final a in RitualArea.values)
      if (inUse.contains(a) && (a != RitualArea.health || healthAllowed)) a,
  ];
  if (areas.isEmpty) {
    return answeredToday.contains(RitualQuestion.open)
        ? const []
        : const [RitualQuestion.open];
  }
  return [
    for (final a in areas)
      if (!answeredToday.contains(ritualQuestionOf(a, slot)))
        ritualQuestionOf(a, slot),
  ];
}

/// How long an opened ritual takes answers.
const Duration kRitualOpenFor = Duration(hours: 6);

/// The moment an answer sent at [now] is dated on, for a ritual opened at
/// [openedAt]: [now] on the ritual's own date, else the opening moment, so
/// an answer after midnight or after a change of time zone lands on the
/// ritual's day and never on another one. Null = the ritual is over (open
/// longer than [kRitualOpenFor]); nothing is taken.
DateTime? ritualAnswerMoment(DateTime openedAt, DateTime now) {
  final open = now.difference(openedAt);
  if (open > kRitualOpenFor || open < -kRitualOpenFor) return null;
  return ritualDateKey(now) == ritualDateKey(openedAt) ? now : openedAt;
}

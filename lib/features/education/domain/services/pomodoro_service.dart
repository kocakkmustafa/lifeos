/// Pomodoro timer with configurable work/break cycles and session analytics.
class PomodoroService {
  const PomodoroService();

  static FocusPhase nextPhase(
    FocusPhase current,
    int completedWorkPhases,
    int sessionsBeforeLongBreak,
  ) {
    if (current == FocusPhase.work) {
      if ((completedWorkPhases + 1) % sessionsBeforeLongBreak == 0) {
        return FocusPhase.longBreak;
      }
      return FocusPhase.shortBreak;
    }
    return FocusPhase.work;
  }

  static int phaseDurationSeconds(FocusPhase phase, PomodoroConfig config) {
    switch (phase) {
      case FocusPhase.work:
        return config.workMinutes * 60;
      case FocusPhase.shortBreak:
        return config.shortBreakMinutes * 60;
      case FocusPhase.longBreak:
        return config.longBreakMinutes * 60;
    }
  }

  static FocusStatistics computeStats(List<FocusSessionData> sessions) {
    if (sessions.isEmpty) return FocusStatistics.empty();

    final totalMinutes =
        sessions.fold<int>(0, (sum, s) => sum + s.durationMinutes);

    // Best hour analysis
    final hourBuckets = <int, int>{};
    for (final s in sessions) {
      final hour = s.startHour;
      hourBuckets[hour] = (hourBuckets[hour] ?? 0) + s.durationMinutes;
    }
    final bestHour = hourBuckets.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;

    // Best day analysis
    final dayBuckets = <int, List<int>>{};
    for (final s in sessions) {
      dayBuckets.putIfAbsent(s.weekday, () => []).add(s.focusScore);
    }
    final bestDay = dayBuckets.entries
        .map((e) => MapEntry(
            e.key, e.value.reduce((a, b) => a + b) / e.value.length))
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;

    // Optimal session length
    final highRated =
        sessions.where((s) => s.productivityRating >= 4).toList();
    final optimalLength = highRated.isEmpty
        ? 25
        : (highRated.fold<int>(0, (sum, s) => sum + s.durationMinutes) /
                highRated.length)
            .round();

    return FocusStatistics(
      totalMinutes: totalMinutes,
      totalSessions: sessions.length,
      avgSessionMinutes: totalMinutes / sessions.length,
      bestHourOfDay: bestHour,
      bestDayOfWeek: bestDay,
      optimalSessionLengthMinutes: optimalLength,
      totalPomodoros:
          sessions.fold(0, (s, session) => s + session.pomodorosCompleted),
    );
  }
}

enum FocusPhase { work, shortBreak, longBreak }

class PomodoroConfig {
  final int workMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final int sessionsBeforeLongBreak;
  final bool autoStartBreaks;
  final bool autoStartWork;

  const PomodoroConfig({
    this.workMinutes = 25,
    this.shortBreakMinutes = 5,
    this.longBreakMinutes = 15,
    this.sessionsBeforeLongBreak = 4,
    this.autoStartBreaks = true,
    this.autoStartWork = false,
  });
}

class FocusSessionData {
  final int durationMinutes;
  final int startHour;
  final int weekday;
  final int focusScore;
  final int productivityRating;
  final int pomodorosCompleted;
  final String? tag;

  const FocusSessionData({
    required this.durationMinutes,
    required this.startHour,
    required this.weekday,
    required this.focusScore,
    this.productivityRating = 3,
    this.pomodorosCompleted = 0,
    this.tag,
  });
}

class FocusStatistics {
  final int totalMinutes;
  final int totalSessions;
  final double avgSessionMinutes;
  final int bestHourOfDay;
  final int bestDayOfWeek;
  final int optimalSessionLengthMinutes;
  final int totalPomodoros;

  const FocusStatistics({
    required this.totalMinutes,
    required this.totalSessions,
    required this.avgSessionMinutes,
    required this.bestHourOfDay,
    required this.bestDayOfWeek,
    required this.optimalSessionLengthMinutes,
    required this.totalPomodoros,
  });

  factory FocusStatistics.empty() => const FocusStatistics(
        totalMinutes: 0,
        totalSessions: 0,
        avgSessionMinutes: 0,
        bestHourOfDay: 9,
        bestDayOfWeek: 1,
        optimalSessionLengthMinutes: 25,
        totalPomodoros: 0,
      );

  String get bestTimeLabel =>
      '${bestHourOfDay.toString().padLeft(2, '0')}:00';

  static const _dayNames = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'
  ];
  String get bestDayLabel => _dayNames[bestDayOfWeek - 1];
}

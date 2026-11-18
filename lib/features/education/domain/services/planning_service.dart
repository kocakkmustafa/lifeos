// ignore_for_file: unused_import
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/app/di/education_providers.dart';
import 'package:lifeos/features/education/domain/entities/education_plan.dart';
import 'package:lifeos/features/education/presentation/providers/education_providers.dart';

class EducationPlanningService {
  final Ref ref;

  EducationPlanningService(this.ref);

  /// Generate a suggested plan for a specific date (e.g. tomorrow).
  Future<EducationPlan> generatePlanForDate({
    required DateTime date,
    required int timeBudgetMinutes,
    required PlanFocusMode focusMode,
    required bool includeRoutines,
  }) async {
    // 1. Get Context

    // 2. Get Routine if enabled
    final List<PlanItem> routineItems = [];
    if (includeRoutines) {
      final routineRepo = ref.read(routineTemplateRepositoryProvider);
      final template = routineRepo.getActiveTemplate();
      if (template != null) {
        final dayOfWeek = date.weekday; // 1..7
        final blocks = template.blocksForDay(dayOfWeek);

        for (final b in blocks) {
          // Calculate duration
          // parsing HH:mm manually or assuming 60m for now if parse fails
          // real parsing logic needed:
          final duration = _durationFromTimes(b.startTime, b.endTime);

          routineItems.add(
            PlanItem(
              id: 'routine_${date.millisecondsSinceEpoch}_${b.startTime}',
              trackerId: b.trackerId,
              title: b.title,
              plannedMinutes: duration,
              timeBlockStart: _dateTimeFromHHMM(date, b.startTime),
              timeBlockEnd: _dateTimeFromHHMM(date, b.endTime),
              status: PlanItemStatus.planned,
            ),
          );
        }
      }
    }

    // 3. Simple Fill Algorithm (Placeholder for advanced logic)
    // If budget remains, add from "Behind" trackers or "Urgent" tasks
    // ...

    final plan = EducationPlan(
      id: "plan_${date.toIso8601String().split('T').first}",
      date: date,
      timeBudgetMinutes: timeBudgetMinutes,
      focusMode: focusMode,
      items: routineItems, // + generated items
    );

    return plan;
  }

  int _durationFromTimes(String start, String end) {
    // Basic implementation: HH:mm
    try {
      final s = _parseHM(start);
      final e = _parseHM(end);
      return e.difference(s).inMinutes;
    } catch (_) {
      return 60; // fallback
    }
  }

  DateTime _dateTimeFromHHMM(DateTime date, String hhmm) {
    final parts = hhmm.split(':');
    return DateTime(
      date.year,
      date.month,
      date.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }

  DateTime _parseHM(String hhmm) {
    final now = DateTime.now();
    final parts = hhmm.split(':');
    return DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }
}

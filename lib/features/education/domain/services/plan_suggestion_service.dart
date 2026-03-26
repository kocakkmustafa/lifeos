import 'package:uuid/uuid.dart';

import 'package:lifeos/features/education/domain/entities/education_tracker.dart';
import 'package:lifeos/features/education/domain/entities/education_task_entity.dart';
import 'package:lifeos/features/education/domain/entities/education_plan.dart';
import 'package:lifeos/features/education/domain/entities/routine_template.dart';

const _uuid = Uuid();

/// Result of plan suggestion with explainability reasons.
class PlanSuggestionResult {
  final List<PlanItem> items;
  final List<String> reasons;

  const PlanSuggestionResult({required this.items, this.reasons = const []});
}

/// Rule-based suggestion of plan items for tomorrow.
class PlanSuggestionService {
  /// Suggests plan items with "Why this plan?" reasons.
  static PlanSuggestionResult suggestWithReasons({
    required List<EducationTracker> trackersWithProgress,
    required List<EducationTaskEntity> incompleteTasks,
    required int timeBudgetMinutes,
    required PlanFocusMode focusMode,
    List<RoutineBlock>? routineBlocksTomorrow,
    bool includeRoutineBlocks = true,
  }) {
    final reasons = <String>[];
    final routineBlocks =
        includeRoutineBlocks ? (routineBlocksTomorrow ?? []) : [];
    final behindTrackers = trackersWithProgress
        .where((t) => t.behindByMinutes > 0 && t.isActive)
        .toList();
    final dueSoonTasks = incompleteTasks
        .where((t) =>
            t.dueDateTime != null &&
            t.dueDateTime!.difference(DateTime.now()).inDays <= 3)
        .toList()
      ..sort((a, b) => (a.dueDateTime!).compareTo(b.dueDateTime!));

    if (dueSoonTasks.isNotEmpty) {
      reasons.add(
          '${dueSoonTasks.first.title} due in ${dueSoonTasks.first.dueDateTime!.difference(DateTime.now()).inDays} days');
    }
    for (final t in behindTrackers.take(2)) {
      reasons.add('${t.title} is ${t.behindByMinutes}m behind this week');
    }
    if (routineBlocks.isNotEmpty && includeRoutineBlocks) {
      reasons.add('Included ${routineBlocks.length} routine block(s)');
    }
    if (reasons.isEmpty) reasons.add('Balanced mix of tasks and trackers');

    final items = suggest(
      trackersWithProgress: trackersWithProgress,
      incompleteTasks: incompleteTasks,
      timeBudgetMinutes: timeBudgetMinutes,
      focusMode: focusMode,
      routineBlocksTomorrow: routineBlocksTomorrow,
      includeRoutineBlocks: includeRoutineBlocks,
    );
    return PlanSuggestionResult(items: items, reasons: reasons);
  }

  /// Suggests plan items from: urgent tasks (due soon), trackers behind target,
  /// and optionally routine blocks for tomorrow.
  static List<PlanItem> suggest({
    required List<EducationTracker> trackersWithProgress,
    required List<EducationTaskEntity> incompleteTasks,
    required int timeBudgetMinutes,
    required PlanFocusMode focusMode,
    List<RoutineBlock>? routineBlocksTomorrow,
    bool includeRoutineBlocks = true,
  }) {
    final items = <PlanItem>[];
    int remaining = timeBudgetMinutes;

    final routineBlocks =
        includeRoutineBlocks ? (routineBlocksTomorrow ?? []) : [];
    final behindTrackers = trackersWithProgress
        .where((t) => t.behindByMinutes > 0 && t.isActive)
        .toList();
    final dueSoonTasks = incompleteTasks
        .where((t) =>
            t.dueDateTime != null &&
            t.dueDateTime!.difference(DateTime.now()).inDays <= 3)
        .toList()
      ..sort((a, b) => (a.dueDateTime!).compareTo(b.dueDateTime!));

    if (focusMode == PlanFocusMode.deadlineFirst) {
      for (final t in dueSoonTasks.take(3)) {
        if (remaining <= 0) break;
        final min = (t.estimatedMinutes ?? 30).clamp(0, remaining);
        items.add(PlanItem(
          id: _uuid.v4(),
          trackerId: t.trackerId ?? '',
          taskId: t.id,
          title: t.title,
          plannedMinutes: min,
        ));
        remaining -= min;
      }
      for (final t in behindTrackers) {
        if (remaining <= 0) break;
        final suggest =
            (t.behindByMinutes / 7).ceil().clamp(15, remaining).clamp(0, 90);
        if (suggest > 0) {
          items.add(PlanItem(
            id: _uuid.v4(),
            trackerId: t.id,
            title: t.title,
            plannedMinutes: suggest,
          ));
          remaining -= suggest;
        }
      }
    } else if (focusMode == PlanFocusMode.goalFirst) {
      for (final t in behindTrackers) {
        if (remaining <= 0) break;
        final suggest =
            (t.behindByMinutes / 7).ceil().clamp(15, remaining).clamp(0, 90);
        if (suggest > 0) {
          items.add(PlanItem(
            id: _uuid.v4(),
            trackerId: t.id,
            title: t.title,
            plannedMinutes: suggest,
          ));
          remaining -= suggest;
        }
      }
      for (final t in dueSoonTasks.take(2)) {
        if (remaining <= 0) break;
        final min = (t.estimatedMinutes ?? 30).clamp(0, remaining);
        items.add(PlanItem(
          id: _uuid.v4(),
          trackerId: t.trackerId ?? '',
          taskId: t.id,
          title: t.title,
          plannedMinutes: min,
        ));
        remaining -= min;
      }
    } else {
      // Balanced: mix routine, then due tasks, then behind trackers
      for (final b in routineBlocks.take(4)) {
        if (remaining <= 0) break;
        final start = _parseTime(b.startTime);
        final end = _parseTime(b.endTime);
        final min =
            end.difference(start).inMinutes.clamp(0, remaining).clamp(15, 120);
        if (min > 0) {
          items.add(PlanItem(
            id: _uuid.v4(),
            trackerId: b.trackerId,
            title: b.title,
            plannedMinutes: min,
          ));
          remaining -= min;
        }
      }
      for (final t in dueSoonTasks.take(2)) {
        if (remaining <= 0) break;
        final min = (t.estimatedMinutes ?? 30).clamp(0, remaining);
        items.add(PlanItem(
          id: _uuid.v4(),
          trackerId: t.trackerId ?? '',
          taskId: t.id,
          title: t.title,
          plannedMinutes: min,
        ));
        remaining -= min;
      }
      for (final t in behindTrackers) {
        if (remaining <= 0) break;
        final suggest =
            (t.behindByMinutes / 7).ceil().clamp(15, remaining).clamp(0, 90);
        if (suggest > 0) {
          items.add(PlanItem(
            id: _uuid.v4(),
            trackerId: t.id,
            title: t.title,
            plannedMinutes: suggest,
          ));
          remaining -= suggest;
        }
      }
    }

    if (includeRoutineBlocks &&
        routineBlocks.isNotEmpty &&
        focusMode != PlanFocusMode.balanced) {
      for (final b in routineBlocks.take(2)) {
        if (remaining <= 0) break;
        final start = _parseTime(b.startTime);
        final end = _parseTime(b.endTime);
        final min =
            end.difference(start).inMinutes.clamp(0, remaining).clamp(15, 120);
        if (min > 0 &&
            !items
                .any((i) => i.title == b.title && i.trackerId == b.trackerId)) {
          items.add(PlanItem(
            id: _uuid.v4(),
            trackerId: b.trackerId,
            title: b.title,
            plannedMinutes: min,
          ));
          remaining -= min;
        }
      }
    }

    return items.take(8).toList();
  }

  static DateTime _parseTime(String s) {
    final parts = s.split(':');
    final h = int.tryParse(parts.isNotEmpty ? parts[0] : '0') ?? 0;
    final m = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
    return DateTime(2000, 1, 1, h, m);
  }
}

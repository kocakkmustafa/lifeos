/// L2-103: a day the person marked as a sick day. The app asks whether to
/// put today's plans off; without the answer nothing is moved, and nothing
/// the app suggests is held back.
library;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/application/story/kinds/task_kind.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/services/owner_refs.dart';
import 'package:lifeos/core/services/programs_repository.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/story_writes.dart';
import 'package:lifeos/core/services/streak_service.dart';
import 'package:lifeos/core/storage/sick_day_store.dart';
import 'package:lifeos/domain/compute/education/education_compute_service.dart';
import 'package:lifeos/domain/compute/routine_compute_service.dart';
import 'package:lifeos/domain/story/story_types.dart' show Proposal;
import 'package:lifeos/features/education/data/repositories/daily_task_progress_repository.dart';
import 'package:lifeos/features/education/data/repositories/education_task_repository.dart';
import 'package:lifeos/features/education/domain/providers/education_today_providers.dart';
import 'package:lifeos/shared/widgets/story_history_screen.dart'
    show storyHistoryNow;

/// One plan of today that can be put off.
class SickDayPlan {
  const SickDayPlan({
    required this.id,
    required this.title,
    required this.owner,
    required this.putOff,
  });

  final String id;

  /// The account the plan was read for: it is moved only while that one is
  /// signed in.
  final String owner;
  final String title;

  /// Puts this one plan off; false when it was not written.
  final Future<bool> Function() putOff;
}

/// What the card shows.
class SickDayState {
  const SickDayState({
    required this.sick,
    this.answered = false,
    this.putOff = 0,
    this.plans = const [],
  });

  final bool sick;
  final bool answered;

  /// How many plans were put off today.
  final int putOff;

  /// What the question is about; empty when there is nothing to ask.
  final List<SickDayPlan> plans;

  bool get asks => sick && !answered && plans.isNotEmpty;
}

String _key(DateTime d) =>
    DateTime.utc(d.year, d.month, d.day).toIso8601String().substring(0, 10);

class SickDayService {
  SickDayService({
    required this.routines,
    required this.programs,
    required this.studyTasks,
    required this.studyProgress,
    StoryHistory? Function(String Function() activeOwner)? history,
    String Function()? scope,
  }) : _history = history ?? ((owner) => storyHistoryNow(activeOwner: owner)),
       _scope = scope ?? ScopeService.currentScope;

  final RoutineRepository routines;
  final ProgramsRepository programs;
  final EducationTaskRepository studyTasks;
  final DailyTaskProgressRepository studyProgress;
  final StoryHistory? Function(String Function() activeOwner) _history;
  final String Function() _scope;

  Future<SickDayState> read(DateTime day) async {
    final owner = _scope();
    if (!StreakService.isSickOn(day)) return const SickDayState(sick: false);
    final answer = SickDayStore.read(_key(day), scope: owner);
    if (answer.answered) {
      return SickDayState(
        sick: true,
        answered: true,
        putOff: answer.done.length,
      );
    }
    final plans = [
      for (final p in await _plans(owner, day))
        if (!answer.done.contains(p.id)) p,
    ];
    // Another account signed in while this was read: nothing of it is shown.
    if (_scope() != owner) return const SickDayState(sick: false);
    return SickDayState(sick: true, putOff: answer.done.length, plans: plans);
  }

  /// Marks [day], or takes the mark back; false when it did not hold. Taking
  /// it back moves nothing, and a new mark asks again about what is left.
  /// Throws [HealthValueNotAllowed] when the person did not agree (told).
  Future<bool> mark(DateTime day, {required bool sick}) async {
    final owner = _scope();
    await StreakService.setSickOn(day, sick: sick, scope: owner);
    if (_scope() != owner || StreakService.isSickOn(day) != sick) return false;
    if (!sick) {
      final a = SickDayStore.read(_key(day), scope: owner);
      if (a.answered) {
        await SickDayStore.write(
          SickDayAnswer(day: a.day, done: a.done),
          scope: owner,
        );
      }
    }
    return true;
  }

  /// "Keep everything": nothing moves, and the day is not asked again.
  Future<void> keepAll(DateTime day) async {
    final owner = _scope();
    final a = SickDayStore.read(_key(day), scope: owner);
    await SickDayStore.write(
      SickDayAnswer(day: a.day, answered: true, done: a.done),
      scope: owner,
    );
  }

  /// Puts off exactly the [chosen] plans, one after the other. True when all
  /// of them moved; otherwise the question stays for what is left.
  Future<bool> putOff(DateTime day, List<SickDayPlan> chosen) async {
    final owner = _scope();
    final done = {...SickDayStore.read(_key(day), scope: owner).done};
    var all = true;
    for (final p in chosen) {
      if (done.contains(p.id)) continue;
      if (_scope() != owner || p.owner != owner) return false;
      var moved = false;
      try {
        moved = await p.putOff();
      } on Object catch (e) {
        debugPrint('sick day: a plan was not moved (${e.runtimeType})');
      }
      if (!moved) {
        all = false;
        continue;
      }
      done.add(p.id);
      await SickDayStore.write(
        SickDayAnswer(day: _key(day), done: done),
        scope: owner,
      );
    }
    if (all) {
      await SickDayStore.write(
        SickDayAnswer(day: _key(day), answered: true, done: done),
        scope: owner,
      );
    }
    return all;
  }

  /// Training first, then the other routines, programmes, study and tasks.
  Future<List<SickDayPlan>> _plans(String owner, DateTime day) async {
    final today = DateTime(day.year, day.month, day.day);
    final key = _key(today);
    return [
      ...await _part(() => _routinePlans(owner, today, key)),
      ...await _part(() => _programPlans(owner, today)),
      ...await _part(() => _studyPlans(owner, today)),
      ...await _part(() => _taskPlans(owner, today, key)),
    ];
  }

  /// A store that cannot be read leaves out its own plans only.
  static Future<List<SickDayPlan>> _part(
    Future<List<SickDayPlan>> Function() read,
  ) async {
    try {
      return await read();
    } on Object catch (e) {
      debugPrint('sick day: plans not read (${e.runtimeType})');
      return const [];
    }
  }

  Future<List<SickDayPlan>> _routinePlans(
    String owner,
    DateTime today,
    String key,
  ) async {
    Future<bool> settled(String id) async => (await routines.logsForRoutine(
      id,
      days: 2,
    )).any((l) => l.date == key && (l.completed || l.skipped));
    final training = <SickDayPlan>[], other = <SickDayPlan>[];
    for (final r in await routines.listActive()) {
      if (!const RoutineComputeService().isScheduledForDate(
        frequencyType: r.frequencyType,
        specificDaysJson: r.specificDays,
        date: today,
      )) {
        continue;
      }
      if (await settled(r.id)) continue;
      (r.moduleType == 'health' ? training : other).add(
        SickDayPlan(
          id: 'routine:${r.id}',
          owner: owner,
          title: r.name,
          putOff: () async {
            // Done in the meantime: it needs no putting off.
            if (await settled(r.id)) return true;
            await routines.markSkipped(r.id, today);
            return settled(r.id);
          },
        ),
      );
    }
    return [...training, ...other];
  }

  Future<List<SickDayPlan>> _programPlans(String owner, DateTime today) async {
    final out = <SickDayPlan>[];
    for (final run in await programs.activeEnrollments()) {
      final program = await programs.programById(run.programId);
      if (program == null) continue;
      final start = run.startDate;
      final n =
          DateTime.utc(today.year, today.month, today.day)
              .difference(DateTime.utc(start.year, start.month, start.day))
              .inDays +
          1;
      // Not begun, over, or today's part is done: nothing to put off.
      if (n < 1 || n > program.durationDays) continue;
      if (run.completedDays.contains(n)) continue;
      out.add(
        SickDayPlan(
          id: 'program:${run.id}',
          owner: owner,
          title: program.name,
          putOff: () =>
              programs.postponeOneDay(run.id, from: start, dayNumber: n),
        ),
      );
    }
    return out;
  }

  Future<List<SickDayPlan>> _studyPlans(String owner, DateTime today) async {
    await studyTasks.ensureBoxOpen();
    await studyProgress.ensureBoxOpen();
    final summary = EducationComputeService.computeEducationSummary(
      tasks: [
        for (final t in studyTasks.listTasksDueOn(today))
          if (!t.isRecurring && t.dueDate != null) t,
      ],
      progressEntries: studyProgress.listByDate(today),
    );
    return [
      for (final open in summary.activeTasks)
        SickDayPlan(
          id: 'study:${open.task.id}',
          owner: owner,
          title: open.task.title,
          putOff: () async {
            // The record as it is now: only its day changes.
            final t = studyTasks.getTask(open.task.id);
            final due = t?.dueDate;
            if (t == null || due == null) return false;
            final done = studyProgress.aggregatedProgress(t.id, today);
            if (done >= 100) return true;
            await studyTasks.updateTask(
              t.copyWith(
                dueDate: DateTime(
                  today.year,
                  today.month,
                  today.day + 1,
                  due.hour,
                  due.minute,
                ),
              ),
            );
            return true;
          },
        ),
    ];
  }

  static bool _isOpen(Proposal? p) =>
      p is TaskProposal && p.state.value == TaskState.open.option;

  Future<List<SickDayPlan>> _taskPlans(
    String owner,
    DateTime today,
    String key,
  ) async {
    String activeOwner() => FinanceOwnerRefs.forScope(_scope());
    final history = _history(activeOwner);
    if (history == null) return const [];
    final ownerRef = FinanceOwnerRefs.forScope(owner);
    final tomorrow = _key(DateTime(today.year, today.month, today.day + 1));
    final out = <SickDayPlan>[];
    for (final r in await history.list(ownerRef)) {
      final p = r.proposal;
      if (!r.canCorrect || p is! TaskProposal || !_isOpen(p)) continue;
      final due = p.day.value;
      if (due is! String || due.compareTo(key) > 0) continue;
      out.add(
        SickDayPlan(
          id: 'task:${r.recordId}',
          owner: owner,
          title: '${p.title.value}',
          putOff: () async {
            // The record as it is now: a task closed since then keeps its day.
            final fresh = (await history.list(
              ownerRef,
            )).where((e) => e.recordId == r.recordId).firstOrNull;
            if (fresh == null || !_isOpen(fresh.proposal)) return false;
            final result = await history.correct(
              fresh,
              {'day': tomorrow},
              ownerRefNow: activeOwner(),
              actionId: 'sick-day-$key',
              now: DateTime.now(),
            );
            if (result.written) storyWrites.value++;
            return result.written;
          },
        ),
      );
    }
    return out;
  }
}

final sickDayServiceProvider = Provider<SickDayService>(
  (ref) => SickDayService(
    routines: ref.watch(routineRepositoryProvider),
    programs: ref.watch(programsRepositoryProvider),
    studyTasks: ref.watch(educationTaskRepoProvider),
    studyProgress: ref.watch(dailyTaskProgressRepoProvider),
  ),
);

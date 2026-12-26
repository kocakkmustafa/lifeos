import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/services/notice_store.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/routine_repository.dart';
import 'package:lifeos/domain/compute/notice_budget.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';
import 'package:lifeos/features/brain/routine_brain_sync.dart';
import 'package:lifeos/features/today/widgets/day_summary_card.dart';

/// L2-104 — writes the presses on a reminder's "Done" as the day log of their
/// routine, like the button in the app. The day is the one the reminder came
/// on. A routine done that day already gets no second log. A press for a
/// routine of another account waits for that account, seven days at most; a
/// press that could not be written waits too.
Future<void> writeRemindersDone(ProviderContainer container) async {
  final prefs = await SharedPreferences.getInstance();
  // The button wrote it from another isolate.
  await prefs.reload();
  final presses = NoticeStore.done(prefs);
  if (presses.isEmpty) return;
  final repository = container.read(routineRepositoryProvider);
  final own = <int, Routine>{
    for (final r in await repository.listActive())
      AwesomeRoutineNotificationService.noticeIdOf(r.id): r,
  };
  for (final (entry, id, pressed) in presses) {
    final routine = own[id];
    if (routine == null) {
      if (DateTime.now().difference(pressed) > NoticeStore.doneKept) {
        await prefs.remove(entry);
      }
      continue;
    }
    final day = reminderDayOf(
      pressed,
      AwesomeRoutineNotificationService.reminderTimeOf(routine.metadataJson),
    );
    String two(int n) => '$n'.padLeft(2, '0');
    final key = '${day.year}-${two(day.month)}-${two(day.day)}';
    final logged = await repository.logsForRoutine(routine.id, days: 30);
    final done = logged.any((l) => l.completed && l.date == key);
    if (!done) {
      await repository.markCompleted(routine.id, day);
      await container
          .read(routineBrainSyncProvider)
          .ingestCompletion(routineId: routine.id, date: day);
      container.invalidate(daySummaryRoutinesProvider);
    }
    await prefs.remove(entry);
  }
}

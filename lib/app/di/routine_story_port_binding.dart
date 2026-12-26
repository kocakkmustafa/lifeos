/// L2-082 — binds the routine kind (a routine or meditation said in the
/// story) to the routines family. The writes go through the gate bound at
/// start; a new routine or a log touches no notification. A routine the
/// history changes or deletes takes its planned reminder along
/// ([RoutineReminderFollow]). Bound at start whatever the release switch says.
library;

import 'package:lifeos/app/di/routine_reminder_follow.dart';
import 'package:lifeos/application/story/kinds/routine_kind.dart';
import 'package:lifeos/application/story/kinds/routine_story_port.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/data/database/app_database.dart';

void bindRoutineStoryPort(AppDatabase db) {
  RoutineStoryPorts.current = GateRoutineStoryPort(
    db,
    follow: RoutineReminderFollow(
      db,
      AwesomeRoutineNotificationService(db),
    ).follow,
  );
}

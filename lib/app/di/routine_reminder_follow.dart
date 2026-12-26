/// L2-080 — the planned reminder of a routine the history changed or deleted
/// follows its row: a standing routine with a time is planned at that time, a
/// deleted one (or one without a time) is cancelled. From the first change on
/// the same routine is followed again whenever the routines table changes, so
/// the undo of a correction or a deletion brings its reminder back too.
/// Nothing here asks for a permission.
library;

import 'dart:async';

import 'package:drift/drift.dart';

import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/database/owned_rows.dart';
import 'package:lifeos/data/mappers/cross_module/cross_module_mappers.dart';

class RoutineReminderFollow {
  RoutineReminderFollow(this._db, this._reminders);

  final AppDatabase _db;
  final RoutineNotificationService _reminders;
  final Set<String> _ids = {};

  /// Ends with the database: a closed one closes the stream.
  StreamSubscription<Object?>? _changes;

  /// Sets the reminder of [routineId] as its row stands now.
  Future<void> follow(String routineId) async {
    _ids.add(routineId);
    _changes ??= _db
        .tableUpdates(TableUpdateQuery.onTable(_db.routines))
        .listen((_) => unawaited(_all()));
    await _one(routineId);
  }

  Future<void> _all() async {
    try {
      for (final id in [..._ids]) {
        await _one(id);
      }
    } on Object {
      // The next start of the app sets the reminders again.
    }
  }

  Future<void> _one(String id) async {
    final row = await (_db.selectOwn(
      _db.routines,
    )..where((r) => r.id.equals(id) & r.deletedAt.isNull())).getSingleOrNull();
    if (row == null) {
      await _reminders.cancel(id);
    } else {
      await _reminders.schedule(RoutineMapper.fromData(row));
    }
  }
}

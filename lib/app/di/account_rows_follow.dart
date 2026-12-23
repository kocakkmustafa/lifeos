import 'package:drift/drift.dart';

import 'package:lifeos/core/database/owned_rows.dart';
import 'package:lifeos/core/services/routine_notification_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';

/// Lets the rows and the reminders of the main database follow the account:
/// at the start of the app and after every change of account.
class AccountRowsFollow {
  AccountRowsFollow(this._db, this._reminders);

  final GeneratedDatabase _db;
  final RoutineNotificationService _reminders;
  Future<void> _last = Future<void>.value();

  /// Runs one after the other; an error does not stop the next run.
  Future<void> run() =>
      _last = _last.catchError((Object _) {}).then((_) => _run());

  Future<void> _run() async {
    // Decides who has the records without a named owner; safe to repeat.
    await HiveService.adoptLegacyProfileAndStreakForCurrentScope();
    await OwnedRows.adopt(_db);
    final scope = ScopeService.currentScope();
    final others = await _db
        .customSelect(
          'SELECT id FROM routines '
          'WHERE NOT ${OwnedRows.condition('routines', scope)}',
        )
        .get();
    for (final row in others) {
      await _reminders.cancel(row.read<String>('id'));
    }
    // The next run arms the reminders of whoever is signed in by then.
    if (scope != ScopeService.currentScope()) return;
    await _reminders.rehydrateAll();
  }
}

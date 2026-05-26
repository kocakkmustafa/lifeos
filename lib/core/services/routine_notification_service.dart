import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:logging/logging.dart';

import 'package:lifeos/core/database/database_provider.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/mappers/cross_module/cross_module_mappers.dart';
import 'package:lifeos/domain/models/cross_module/routine.dart';

/// Boundary around the platform notification scheduler.
///
/// Faz 1.1.1 ships the interface + a `NoOpRoutineNotificationService`
/// so every call site (Builder save, soft-delete, app boot) is wired.
/// Faz 1.1.2 will drop in an `AwesomeNotificationsRoutineNotificationService`
/// behind the same interface without touching callers — pod install +
/// iOS Info.plist + Android channel config land in that PR.
abstract class RoutineNotificationService {
  /// One-time init at app boot (request permissions, configure channels).
  /// Idempotent — safe to call multiple times.
  Future<void> init();

  /// Schedule (or reschedule) the daily reminder for [routine]. If the
  /// routine has no `metadata.reminderTime`, this is a no-op.
  Future<void> schedule(Routine routine);

  /// Cancel any pending notification for this routine id.
  Future<void> cancel(String routineId);

  /// On app boot (or after sign-in / restore), iterate every active
  /// routine and re-call `schedule` so the OS scheduler matches our DB
  /// state. iOS / Android both wipe scheduled notifications on
  /// reinstall + many crashes, so rehydration is essential.
  Future<void> rehydrateAll();
}

/// Default impl — logs the intent but does nothing platform-side.
///
/// Kept in core so the rest of the app can be wired today without any
/// platform-specific risk. When `awesome_notifications` is added in
/// Faz 1.1.2, the provider override flips to the real impl and every
/// existing call site picks up the change.
class NoOpRoutineNotificationService implements RoutineNotificationService {
  NoOpRoutineNotificationService(this._db);

  final AppDatabase _db;
  final _log = Logger('NoOpRoutineNotificationService');

  @override
  Future<void> init() async {
    _log.fine('init() — noop');
  }

  @override
  Future<void> schedule(Routine routine) async {
    final t = _extractReminderTime(routine.metadataJson);
    if (t == null) {
      _log.fine('schedule(${routine.id}) — no reminderTime, skipping');
      return;
    }
    _log.info(
        'schedule(${routine.id}) — would fire daily at $t (no-op until faz 1.1.2)');
  }

  @override
  Future<void> cancel(String routineId) async {
    _log.fine('cancel($routineId) — noop');
  }

  @override
  Future<void> rehydrateAll() async {
    final rows = await (_db.select(_db.routines)
          ..where((r) => r.deletedAt.isNull()))
        .get();
    int withReminder = 0;
    for (final row in rows) {
      final r = RoutineMapper.fromData(row);
      final t = _extractReminderTime(r.metadataJson);
      if (t != null) {
        withReminder++;
        await schedule(r);
      }
    }
    _log.info(
        'rehydrateAll — ${rows.length} routines scanned, $withReminder with reminders');
  }

  static String? _extractReminderTime(String metadataJson) {
    try {
      final decoded = jsonDecode(metadataJson);
      if (decoded is Map<String, dynamic>) {
        final t = decoded['reminderTime'];
        if (t is String && t.isNotEmpty) return t;
      }
    } catch (_) {}
    return null;
  }
}

/// Production override target. In Faz 1.1.2 the awesome_notifications
/// impl gets registered here; for now we use the no-op.
final routineNotificationServiceProvider =
    Provider<RoutineNotificationService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return NoOpRoutineNotificationService(db);
});

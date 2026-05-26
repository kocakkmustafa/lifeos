import 'dart:convert';
import 'dart:ui' show Color;

import 'package:awesome_notifications/awesome_notifications.dart';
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

/// Real impl backed by `awesome_notifications` (faz 1.1.2). Schedules a
/// repeating daily notification for every routine that has a
/// `metadata.reminderTime`. Handles permission, channel registration,
/// and rehydration on app boot.
class AwesomeRoutineNotificationService
    implements RoutineNotificationService {
  AwesomeRoutineNotificationService(this._db);

  final AppDatabase _db;
  final _log = Logger('AwesomeRoutineNotificationService');
  static const _channelKey = 'lifeos_routines';

  @override
  Future<void> init() async {
    try {
      await AwesomeNotifications().initialize(
        // Use the default app icon (null = resource://drawable/app_icon
        // on Android, or the bundled iOS icon).
        null,
        [
          NotificationChannel(
            channelKey: _channelKey,
            channelName: 'Rutin Hatırlatmaları',
            channelDescription:
                'Günlük rutinler için hatırlatma bildirimleri',
            defaultColor: const Color(0xFFC86B3C),
            importance: NotificationImportance.High,
            channelShowBadge: true,
          ),
        ],
        debug: false,
      );

      // Permissions are opt-in — only prompt if the user hasn't decided.
      final allowed =
          await AwesomeNotifications().isNotificationAllowed();
      if (!allowed) {
        await AwesomeNotifications()
            .requestPermissionToSendNotifications();
      }
    } catch (e) {
      _log.warning('init failed (ignoring): $e');
    }
  }

  @override
  Future<void> schedule(Routine routine) async {
    final reminder = _extractReminderTime(routine.metadataJson);
    if (reminder == null) {
      // Make sure any stale schedule is cancelled when the reminder
      // is cleared via edit.
      await cancel(routine.id);
      return;
    }
    final parts = reminder.split(':');
    if (parts.length != 2) return;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return;

    final id = _idFromRoutineId(routine.id);
    try {
      await AwesomeNotifications().cancel(id);
      await AwesomeNotifications().createNotification(
        content: NotificationContent(
          id: id,
          channelKey: _channelKey,
          title: routine.name,
          body: 'Bugünkü rutini tamamlamayı unutma',
          payload: {'routineId': routine.id},
          notificationLayout: NotificationLayout.Default,
        ),
        schedule: NotificationCalendar(
          hour: hour,
          minute: minute,
          second: 0,
          millisecond: 0,
          repeats: true,
          preciseAlarm: true,
        ),
        actionButtons: [
          NotificationActionButton(
            key: 'ROUTINE_COMPLETE',
            label: 'Tamamladım',
            actionType: ActionType.SilentBackgroundAction,
          ),
        ],
      );
      _log.info('scheduled ${routine.id} at $reminder');
    } catch (e) {
      _log.warning('schedule(${routine.id}) failed: $e');
    }
  }

  @override
  Future<void> cancel(String routineId) async {
    final id = _idFromRoutineId(routineId);
    try {
      await AwesomeNotifications().cancel(id);
    } catch (e) {
      _log.fine('cancel($routineId) noop / failed: $e');
    }
  }

  @override
  Future<void> rehydrateAll() async {
    final rows = await (_db.select(_db.routines)
          ..where((r) => r.deletedAt.isNull()))
        .get();
    int scheduled = 0;
    for (final row in rows) {
      final r = RoutineMapper.fromData(row);
      if (_extractReminderTime(r.metadataJson) != null) {
        await schedule(r);
        scheduled++;
      }
    }
    _log.info('rehydrateAll — $scheduled reminders re-armed');
  }

  /// Awesome Notifications requires a non-negative 32-bit int id; we
  /// hash the UUID string deterministically so the same routine always
  /// maps to the same notification id (idempotent reschedule + cancel).
  static int _idFromRoutineId(String routineId) {
    int hash = 0;
    for (final code in routineId.codeUnits) {
      hash = (hash * 31 + code) & 0x7FFFFFFF;
    }
    return hash;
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

/// Production override target. Returns the awesome_notifications impl;
/// tests can override to a no-op via Riverpod's `overrideWithProvider`.
final routineNotificationServiceProvider =
    Provider<RoutineNotificationService>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return AwesomeRoutineNotificationService(db);
});

import 'package:lifeos/features/today/domain/models/daily_models.dart';

abstract class DailyRepository {
  /// Fetch daily summary for a given date.
  /// Tries local first, then syncs with remote.
  Future<DailySummary> getDailySummary(DateTime date);

  /// Logs an event to the event store and updates the snapshot atomically.
  Future<void> logEvent({
    required DateTime date,
    required LifeOSModule module,
    required LifeOSEntity entity,
    required LifeOSAction action,
    required Map<String, dynamic> payload,
    required LifeOSSource source,
    DateTime? clientTs,
    String? sourceRef,
  });

  /// @deprecated: Use logEvent instead.
  /// Saves daily summary locally (and formerly synced to remote).
  Future<void> saveDailySummary(DailySummary summary);

  /// Forces a sync with remote.
  Future<void> syncDailySummary(DateTime date);
}

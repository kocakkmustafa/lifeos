/// Stub service for scheduling periodic summaries.
///
/// These methods will be connected to background services (e.g. workmanager)
/// in a later phase.
class SummaryScheduler {
  /// Schedule a daily summary generation task.
  Future<void> scheduleDailySummary() async {
    // TODO: Connect to background service (workmanager / background_fetch)
  }

  /// Schedule a weekly summary generation task.
  Future<void> scheduleWeeklySummary() async {
    // TODO: Connect to background service (workmanager / background_fetch)
  }

  /// Schedule a monthly summary generation task.
  Future<void> scheduleMonthlySummary() async {
    // TODO: Connect to background service (workmanager / background_fetch)
  }
}

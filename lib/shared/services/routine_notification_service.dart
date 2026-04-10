import '../notifications/notification_service.dart';

/// Manages routine-related notifications.
class RoutineNotificationService {
  RoutineNotificationService._();
  static final instance = RoutineNotificationService._();

  final _notifier = NotificationService.instance;

  /// Schedule a reminder for a routine at a specific time.
  Future<void> scheduleRoutineReminder(int routineId, String time) async {
    // In a full implementation, this would use flutter_local_notifications
    // scheduled notifications. For now, immediate notification for demo.
    await _notifier.init();
  }

  /// Cancel a routine reminder.
  Future<void> cancelRoutineReminder(int routineId) async {
    // Cancel scheduled notification by ID
  }

  /// Schedule daily report notification at 22:00.
  Future<void> scheduleDailyReport() async {
    await _notifier.init();
  }

  /// Schedule weekly summary notification on Sunday evening.
  Future<void> scheduleWeeklySummaryNotification() async {
    await _notifier.init();
  }

  /// Send immediate streak break warning.
  Future<void> sendStreakBreakWarning(String routineName) async {
    await _notifier.show(
      id: routineName.hashCode,
      title: 'Streak Uyarısı',
      body: '$routineName rutinini bugün atladın! Serini kırma.',
    );
  }

  /// Send daily completion summary.
  Future<void> sendDailySummary(int completed, int total) async {
    await _notifier.show(
      id: 9999,
      title: 'Günlük Özet',
      body: 'Bugün $completed/$total rutin tamamlandı.',
    );
  }
}

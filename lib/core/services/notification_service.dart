import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';

/// Manages scheduled reminders for routines, medication, hydration, and goals.
/// Uses a lightweight in-app approach (no native notification dependency).
class NotificationService {
  static Timer? _hydrationTimer;
  static Timer? _routineTimer;

  static final List<ScheduledReminder> _reminders = [];

  /// Initialize and start all active reminders based on user preferences.
  static void initialize() {
    _loadReminders();
    _startHydrationReminder();
    _startRoutineReminder();
  }

  static void dispose() {
    _hydrationTimer?.cancel();
    _routineTimer?.cancel();
  }

  static void _loadReminders() {
    final raw = PersonalMetaBox.read()['reminders'] as List<dynamic>? ?? [];
    _reminders.clear();
    for (final r in raw) {
      // Hive diskten Map<dynamic, dynamic> okur; anahtarlar dizgedir.
      if (r is Map) {
        _reminders.add(ScheduledReminder.fromMap(Map<String, dynamic>.from(r)));
      }
    }
  }

  static Future<void> saveReminders() async {
    await PersonalMetaBox.write({
      'reminders': _reminders.map((r) => r.toMap()).toList(),
    });
  }

  static Future<void> _chain = Future<void>.value();

  /// Yazmaları tek zincirde sıralar. Yazma başarısızsa (ör. veri anahtarı
  /// yok) belleği anlık kopyaya değil depodaki KALICI duruma yeniden kurar:
  /// eşzamanlı değişiklikler birbirinin geri almasını ezmez ve kullanıcıya
  /// kaydedilmemiş bir hatırlatıcı gösterilmez (yeniden açılışta kaybolurdu).
  static Future<void> _persist() => _chain = _chain.then((_) async {
    try {
      await saveReminders();
    } catch (e) {
      _loadReminders();
      debugPrint('[Notification] reminders not saved, reloaded store: $e');
    }
  });

  static List<ScheduledReminder> get reminders => List.unmodifiable(_reminders);

  static void addReminder(ScheduledReminder reminder) {
    _reminders.add(reminder);
    _persist();
  }

  static void removeReminder(String id) {
    _reminders.removeWhere((r) => r.id == id);
    _persist();
  }

  static void toggleReminder(String id, bool enabled) {
    final idx = _reminders.indexWhere((r) => r.id == id);
    if (idx >= 0) {
      _reminders[idx] = _reminders[idx].copyWith(enabled: enabled);
      _persist();
    }
  }

  /// In-app hydration reminder every N minutes.
  static void _startHydrationReminder() {
    final meta = HiveService.readAppMeta() ?? {};
    final intervalMin = meta['hydrationReminderMin'] as int? ?? 0;
    if (intervalMin <= 0) return;

    _hydrationTimer?.cancel();
    _hydrationTimer = Timer.periodic(
      Duration(minutes: intervalMin),
      (_) => _onHydrationReminder(),
    );
  }

  static void _onHydrationReminder() {
    debugPrint('[Notification] Hydration reminder triggered');
  }

  static void _startRoutineReminder() {
    _routineTimer?.cancel();
    _routineTimer = Timer.periodic(
      const Duration(hours: 1),
      (_) => _checkRoutineReminders(),
    );
  }

  static void _checkRoutineReminders() {
    final now = TimeOfDay.now();
    for (final r in _reminders) {
      if (!r.enabled) continue;
      if (r.hour == now.hour && r.minute == now.minute) {
        debugPrint('[Notification] Routine reminder: ${r.title}');
      }
    }
  }

  /// Set hydration reminder interval (0 = off).
  static Future<void> setHydrationInterval(int minutes) async {
    final meta = HiveService.readAppMeta() ?? {};
    await HiveService.writeAppMeta({...meta, 'hydrationReminderMin': minutes});
    _startHydrationReminder();
  }

  static int get hydrationInterval {
    final meta = HiveService.readAppMeta() ?? {};
    return meta['hydrationReminderMin'] as int? ?? 0;
  }
}

class ScheduledReminder {
  final String id;
  final String title;
  final String category; // 'medication', 'routine', 'hydration', 'custom'
  final int hour;
  final int minute;
  final List<int> weekdays; // 1=Mon, 7=Sun
  final bool enabled;

  const ScheduledReminder({
    required this.id,
    required this.title,
    required this.category,
    required this.hour,
    required this.minute,
    this.weekdays = const [1, 2, 3, 4, 5, 6, 7],
    this.enabled = true,
  });

  ScheduledReminder copyWith({bool? enabled}) => ScheduledReminder(
    id: id,
    title: title,
    category: category,
    hour: hour,
    minute: minute,
    weekdays: weekdays,
    enabled: enabled ?? this.enabled,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'category': category,
    'hour': hour,
    'minute': minute,
    'weekdays': weekdays,
    'enabled': enabled,
  };

  factory ScheduledReminder.fromMap(Map<String, dynamic> map) =>
      ScheduledReminder(
        id: map['id'] as String,
        title: map['title'] as String,
        category: map['category'] as String? ?? 'custom',
        hour: map['hour'] as int,
        minute: map['minute'] as int,
        weekdays: List<int>.from(map['weekdays'] ?? [1, 2, 3, 4, 5, 6, 7]),
        enabled: map['enabled'] as bool? ?? true,
      );
}

final notificationServiceProvider = Provider<NotificationService>((ref) {
  NotificationService.initialize();
  ref.onDispose(NotificationService.dispose);
  return NotificationService();
});

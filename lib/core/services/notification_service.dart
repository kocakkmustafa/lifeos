import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';

/// Manages scheduled reminders for routines, medication, hydration, and goals.
/// Uses a lightweight in-app approach (no native notification dependency).
/// L2-018: reminders belong to the current account or guest; the list and the
/// timers follow it.
class NotificationService {
  static Timer? _hydrationTimer;
  static Timer? _routineTimer;

  static final List<ScheduledReminder> _reminders = [];

  /// Whose list [_reminders] is, and after which move of records.
  static (String, int)? _loadedFor;

  static (String, int) get _now =>
      (ScopeService.currentScope(), OwnedBox.moves.value);

  static List<ScheduledReminder> get _current {
    if (_loadedFor != _now) _loadReminders();
    return _reminders;
  }

  /// Initialize and start all active reminders based on user preferences.
  static void initialize() {
    dispose();
    ScopeService.changes.addListener(_onOwnerChange);
    OwnedBox.moves.addListener(_onOwnerChange);
    _onOwnerChange();
    _startRoutineReminder();
  }

  static void _onOwnerChange() {
    _loadReminders();
    _startHydrationReminder();
  }

  static void dispose() {
    ScopeService.changes.removeListener(_onOwnerChange);
    OwnedBox.moves.removeListener(_onOwnerChange);
    _hydrationTimer?.cancel();
    _routineTimer?.cancel();
  }

  static void _loadReminders() {
    _loadedFor = _now;
    _reminders
      ..clear()
      ..addAll(_stored(ScopeService.currentScope()));
  }

  static List<ScheduledReminder> _stored(String scope) {
    final stored = PersonalMetaBox.read(scope: scope)['reminders'];
    final raw = stored is List ? stored : const <dynamic>[];
    final out = <ScheduledReminder>[];
    for (final r in raw) {
      // Hive diskten Map<dynamic, dynamic> okur; anahtarlar dizgedir. Bozuk
      // öğe açılışı bozmaz: atlanır.
      if (r is! Map) continue;
      try {
        out.add(ScheduledReminder.fromMap(Map<String, dynamic>.from(r)));
      } catch (e) {
        debugPrint('[Notification] corrupt reminder skipped: $e');
      }
    }
    return out;
  }

  /// Yalnız testte: yazıcıyı değiştirir (geçici yazma hatasını benzetmek için).
  @visibleForTesting
  static Future<void> Function(Map<String, dynamic> data)? debugWriter;

  static Future<void> _write(List<ScheduledReminder> list, String scope) {
    final data = {'reminders': list.map((r) => r.toMap()).toList()};
    return debugWriter?.call(data) ?? PersonalMetaBox.write(data, scope: scope);
  }

  static Future<void> saveReminders() =>
      _write(_current, ScopeService.currentScope());

  static Future<void> _chain = Future<void>.value();

  /// Yalnız testte: sıradaki tüm yazmaların bitmesini bekler.
  @visibleForTesting
  static Future<void> get settled => _chain;

  /// Yazmaları tek zincirde sıralar. Yazma başarısızsa (ör. veri anahtarı
  /// yok) belleği anlık kopyaya değil depodaki KALICI duruma yeniden kurar:
  /// eşzamanlı değişiklikler birbirinin geri almasını ezmez ve kullanıcıya
  /// kaydedilmemiş bir hatırlatıcı gösterilmez (yeniden açılışta kaybolurdu).
  ///
  /// Değişiklik de zincirin İÇİNDE uygulanır: güncel listeden kopya al →
  /// değiştir → yaz → başarılıysa belleğe al. Böylece sırada bekleyen bir
  /// işlem, öncekinin başarısızlığıyla silinmez. Zincir hiçbir durumda
  /// reddedilmez (catch içi de korunur).
  ///
  /// The change belongs to the scope of the call, also when the account is
  /// another one by the time it runs.
  static Future<void> _apply(void Function(List<ScheduledReminder>) change) {
    final scope = ScopeService.currentScope();
    return _chain = _chain.then((_) async {
      try {
        final before = _now;
        final next = scope == before.$1
            ? List<ScheduledReminder>.of(_current)
            : _stored(scope);
        change(next);
        await _write(next, scope);
        // Another account, or records that moved meanwhile: read again.
        if (scope != _now.$1 || before != _now) return _loadReminders();
        _reminders
          ..clear()
          ..addAll(next);
      } catch (e) {
        debugPrint('[Notification] reminders not saved, reloading store: $e');
        try {
          _loadReminders();
        } catch (e2) {
          debugPrint('[Notification] reminders reload failed: $e2');
        }
      }
    });
  }

  static List<ScheduledReminder> get reminders => List.unmodifiable(_current);

  /// Bellek değişikliği yazma başarılı olunca görünür (kayıtsız öğe gösterilmez).
  static void addReminder(ScheduledReminder reminder) {
    _apply((list) => list.add(reminder));
  }

  /// Ends when the write is over, also when it failed (the reminder stands
  /// again then).
  static Future<void> removeReminder(String id) =>
      _apply((list) => list.removeWhere((r) => r.id == id));

  static void toggleReminder(String id, bool enabled) {
    _apply((list) {
      final idx = list.indexWhere((r) => r.id == id);
      if (idx >= 0) list[idx] = list[idx].copyWith(enabled: enabled);
    });
  }

  /// In-app hydration reminder every N minutes.
  static void _startHydrationReminder() {
    _hydrationTimer?.cancel();
    _hydrationTimer = null;
    final intervalMin =
        PersonalMetaBox.read()['hydrationReminderMin'] as int? ?? 0;
    if (intervalMin <= 0) return;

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
    for (final r in _current) {
      if (!r.enabled) continue;
      if (r.hour == now.hour && r.minute == now.minute) {
        debugPrint('[Notification] Routine reminder: ${r.title}');
      }
    }
  }

  /// Set hydration reminder interval (0 = off).
  static Future<void> setHydrationInterval(int minutes) async {
    await PersonalMetaBox.write({'hydrationReminderMin': minutes});
    _startHydrationReminder();
  }

  /// Is a timer for the hydration reminder running?
  @visibleForTesting
  static bool get hydrationTimerActive => _hydrationTimer?.isActive ?? false;

  static int get hydrationInterval {
    return PersonalMetaBox.read()['hydrationReminderMin'] as int? ?? 0;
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

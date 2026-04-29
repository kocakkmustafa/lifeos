import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/notification_service.dart';

void main() {
  group('ScheduledReminder', () {
    test('serializes to and from map', () {
      const reminder = ScheduledReminder(
        id: 'test-1',
        title: 'Take vitamins',
        category: 'medication',
        hour: 8,
        minute: 30,
        weekdays: [1, 2, 3, 4, 5],
      );

      final map = reminder.toMap();
      expect(map['id'], 'test-1');
      expect(map['title'], 'Take vitamins');
      expect(map['category'], 'medication');
      expect(map['hour'], 8);
      expect(map['minute'], 30);
      expect(map['weekdays'], [1, 2, 3, 4, 5]);
      expect(map['enabled'], true);

      final restored = ScheduledReminder.fromMap(map);
      expect(restored.id, reminder.id);
      expect(restored.title, reminder.title);
      expect(restored.category, reminder.category);
      expect(restored.hour, reminder.hour);
      expect(restored.minute, reminder.minute);
      expect(restored.weekdays, reminder.weekdays);
      expect(restored.enabled, true);
    });

    test('copyWith toggles enabled', () {
      const reminder = ScheduledReminder(
        id: 'test-2',
        title: 'Workout',
        category: 'routine',
        hour: 18,
        minute: 0,
      );

      final disabled = reminder.copyWith(enabled: false);
      expect(disabled.enabled, false);
      expect(disabled.id, 'test-2');
      expect(disabled.title, 'Workout');
    });

    test('default weekdays covers full week', () {
      const reminder = ScheduledReminder(
        id: 'test-3',
        title: 'Hydrate',
        category: 'hydration',
        hour: 12,
        minute: 0,
      );

      expect(reminder.weekdays.length, 7);
    });
  });
}

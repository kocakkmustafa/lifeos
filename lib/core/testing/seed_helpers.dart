import 'dart:math';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/services/category_providers.dart';

class SeedHelpers {
  SeedHelpers._();

  static Future<String> createTracker({
    required String title,
    TrackerValueType valueType = TrackerValueType.numeric,
    String unit = '',
    String colorHex = '#5B8DEF',
    String icon = 'category',
  }) async {
    return TrackerWriter.createTracker(
      title: title,
      valueType: valueType,
      unit: unit,
      colorHex: colorHex,
      icon: icon,
      sortOrder: 0,
    );
  }

  static Future<void> addEntry({
    required String trackerId,
    required DateTime occurredAt,
    double? valueNum,
    bool? valueBool,
    String? valueText,
    String? note,
  }) async {
    await TrackerEntryWriter.addEntry(
      trackerId: trackerId,
      occurredAt: occurredAt,
      valueNum: valueNum,
      valueBool: valueBool,
      valueText: valueText,
      note: note,
      meta: const {'source': 'seed'},
    );
  }

  static Future<void> addManyEntries({
    required String trackerId,
    required DateTime day,
    required int count,
    double startValue = 1,
  }) async {
    for (int i = 0; i < count; i++) {
      await addEntry(
        trackerId: trackerId,
        occurredAt: day.add(Duration(hours: i)),
        valueNum: startValue + i,
        note: 'Seed $i',
      );
    }
  }

  static Future<void> seed90Days({
    required String trackerId,
    TrackerValueType type = TrackerValueType.numeric,
  }) async {
    final now = DateTime.now();
    final rand = Random(2);
    for (int i = 0; i < 90; i++) {
      final day = now.subtract(Duration(days: i));
      if (type == TrackerValueType.boolean) {
        await addEntry(
          trackerId: trackerId,
          occurredAt: day,
          valueBool: rand.nextBool(),
        );
      } else if (type == TrackerValueType.text) {
        await addEntry(
          trackerId: trackerId,
          occurredAt: day,
          valueText: 'note $i',
        );
      } else {
        await addEntry(
          trackerId: trackerId,
          occurredAt: day,
          valueNum: rand.nextInt(100).toDouble(),
        );
      }
    }
  }
}

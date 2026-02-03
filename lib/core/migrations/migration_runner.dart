import 'package:flutter/foundation.dart';

import '../domain/category_models.dart';
import '../storage/hive_service.dart';

class MigrationRunner {
  static const int CURRENT_SCHEMA_VERSION = 2;

  static Future<void> run() async {
    final currentVersion = HiveService.readSchemaVersion();
    if (currentVersion >= CURRENT_SCHEMA_VERSION) return;

    for (var next = currentVersion + 1; next <= CURRENT_SCHEMA_VERSION; next++) {
      try {
        await _runMigration(next);
        await HiveService.writeSchemaVersion(next);
      } catch (error, stackTrace) {
        logError(
          tag: 'migration',
          message: 'migration failed',
          error: error,
          stackTrace: stackTrace,
          data: {
            'from': next - 1,
            'to': next,
          },
        );
        return;
      }
    }
  }

  static Future<void> _runMigration(int version) async {
    if (version == 2) {
      await _migrationV2();
    }
  }

  static Future<void> _migrationV2() async {
    final trackers = HiveService.readTrackers();
    final entries = HiveService.readTrackerEntries();
    final now = DateTime.now().millisecondsSinceEpoch;

    for (final raw in trackers) {
      if (_isTrackerAlreadyMigrated(raw)) continue;
      final id = raw['id']?.toString();
      if (id == null) continue;
      final tracker = Tracker(
        id: id,
        title: raw['title']?.toString() ?? '',
        icon: raw['icon']?.toString() ?? 'category',
        colorHex: raw['colorHex']?.toString() ?? '#5B8DEF',
        sortOrder: raw['orderIndex'] as int? ?? 0,
        isArchived: (raw['isDeleted'] as bool? ?? false) || !(raw['isActive'] as bool? ?? true),
        valueType: _mapValueType(raw['valueType']?.toString()),
        unit: raw['unit']?.toString() ?? '',
        scaleMin: null,
        scaleMax: null,
        deviceId: raw['deviceId']?.toString(),
        createdAtEpochMs: raw['createdAtEpochMs'] as int? ?? now,
        updatedAtEpochMs: raw['updatedAtEpochMs'] as int? ?? now,
      );
      await HiveService.writeTracker(id, tracker.toMap());
    }

    for (final raw in entries) {
      if (_isEntryAlreadyMigrated(raw)) continue;
      final id = raw['id']?.toString();
      if (id == null) continue;
      final dateEpochMs = raw['dateEpochMs'] as int? ?? 0;
      final occurredAt = DateTime.fromMillisecondsSinceEpoch(dateEpochMs);
      final entryDate = DateTime(occurredAt.year, occurredAt.month, occurredAt.day);
      final entry = TrackerEntry(
        id: id,
        trackerId: raw['categoryId']?.toString() ?? '',
        occurredAt: occurredAt,
        entryDate: entryDate,
        valueNum: (raw['value'] as num?)?.toDouble(),
        valueBool: null,
        valueText: null,
        note: raw['note'] as String?,
        meta: raw['source'] != null ? {'source': raw['source']} : null,
        createdAtEpochMs: raw['createdAtEpochMs'] as int? ?? now,
        updatedAtEpochMs: raw['updatedAtEpochMs'] as int? ?? now,
        deviceId: raw['deviceId']?.toString(),
        isDeleted: raw['isDeleted'] as bool? ?? false,
      );
      await HiveService.writeTrackerEntry(id, entry.toMap());
    }
  }

  static bool _isTrackerAlreadyMigrated(Map<String, dynamic> raw) {
    return raw.containsKey('sortOrder') ||
        raw.containsKey('isArchived') ||
        raw.containsKey('scaleMin') ||
        raw.containsKey('scaleMax');
  }

  static bool _isEntryAlreadyMigrated(Map<String, dynamic> raw) {
    return raw.containsKey('trackerId') ||
        raw.containsKey('occurredAtEpochMs') ||
        raw.containsKey('entryDateEpochMs') ||
        raw.containsKey('valueNum') ||
        raw.containsKey('valueBool') ||
        raw.containsKey('valueText');
  }

  static TrackerValueType _mapValueType(String? raw) {
    switch (raw) {
      case 'boolean':
        return TrackerValueType.boolean;
      case 'text':
        return TrackerValueType.text;
      case 'scale':
        return TrackerValueType.scale;
      default:
        return TrackerValueType.numeric;
    }
  }
}

void logError({
  required String tag,
  required String message,
  Object? error,
  StackTrace? stackTrace,
  Map<String, dynamic>? data,
}) {
  final buffer = StringBuffer('[$tag] $message');
  if (error != null) buffer.write(' error=$error');
  if (data != null && data.isNotEmpty) buffer.write(' data=$data');
  if (stackTrace != null) buffer.write('\n$stackTrace');
  debugPrint(buffer.toString());
}

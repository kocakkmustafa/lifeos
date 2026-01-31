import '../domain/category_models.dart';
import '../storage/hive_service.dart';

class MigrationRunner {
  static const int currentVersion = 2;

  static Future<void> run() async {
    final meta = HiveService.readAppMeta() ?? {};
    final version = meta['migrationVersion'] as int? ?? 0;

    if (version >= currentVersion) return;

    if (version < 2) {
      await _migrationV2(meta);
    }
  }

  static Future<void> _migrationV2(Map<String, dynamic> meta) async {
    final trackers = HiveService.readTrackers();
    final entries = HiveService.readTrackerEntries();
    final now = DateTime.now().millisecondsSinceEpoch;

    for (final raw in trackers) {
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

    await HiveService.writeAppMeta({
      ...meta,
      'migrationVersion': 2,
    });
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

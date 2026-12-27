import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/services/sync_service.dart';
import 'package:lifeos/core/sync/bare_deletion.dart';
import 'package:lifeos/core/utils/date_keys.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/tracker_mutations.dart';
import 'package:lifeos/data/repositories/tracker_entry_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_gate_writer.dart';
import 'package:lifeos/data/repositories/tracker_plan_gate_writer.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

export 'package:lifeos/core/sync/bare_deletion.dart'
    show trackerEntryRestoreSourceKey;

final trackersProvider = Provider<List<Tracker>>((ref) {
  ref.watch(appRefreshProvider);
  try {
    final raw = HiveService.readTrackers();
    final items = raw.map(Tracker.fromMap).where((t) => !t.isArchived).toList();
    items.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return items;
  } catch (_) {
    return [];
  }
});

final allTrackersProvider = Provider<List<Tracker>>((ref) {
  ref.watch(appRefreshProvider);
  try {
    final raw = HiveService.readTrackers();
    final items = raw.map(Tracker.fromMap).toList();
    items.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return items;
  } catch (_) {
    return [];
  }
});

final trackerByIdProvider = Provider.family<Tracker?, String>((ref, id) {
  ref.watch(appRefreshProvider);
  try {
    final raw = HiveService.readTracker(id);
    return raw == null ? null : Tracker.fromMap(raw);
  } catch (_) {
    return null;
  }
});

final builtInCategoryMapProvider = Provider<Map<String, String>>((ref) {
  ref.watch(appRefreshProvider);
  return {};
});

final trackerEntriesProvider = Provider<List<TrackerEntry>>((ref) {
  ref.watch(appRefreshProvider);
  try {
    final raw = HiveService.readTrackerEntries();
    return raw.map(TrackerEntry.fromMap).where((e) => !e.isDeleted).toList();
  } catch (_) {
    return [];
  }
});

// Restore adds a fresh live copy; the original deletion remains authoritative.
final deletedTrackerEntriesProvider =
    Provider.family<AsyncValue<List<TrackerEntry>>, String>((ref, trackerId) {
      ref.watch(appRefreshProvider);
      final invalidate = ref.invalidateSelf;
      BackupLifecycle.changes.addListener(invalidate);
      ref.onDispose(() => BackupLifecycle.changes.removeListener(invalidate));
      try {
        final rows = {
          for (final raw in HiveService.readTrackerEntries()) raw['id']: raw,
        };
        final entries = rows.values
            .map(TrackerEntry.fromMap)
            .where((entry) => entry.trackerId == trackerId)
            .toList();
        final restored = {
          for (final copy in entries)
            if (!copy.isDeleted)
              if (copy.meta?[trackerEntryRestoreSourceKey] case final String id)
                if (rows[id] case final raw?
                    when BareDeletion.isCoveredBy(copy, raw))
                  id,
        };
        final deleted =
            entries
                .where(
                  (entry) =>
                      entry.isDeleted &&
                      // Its content never came to this device (L2-130): an
                      // undo here would bring back an empty entry.
                      !BareDeletion.isBare(entry.toMap()) &&
                      !restored.contains(entry.id) &&
                      !HiveService.isPermanentlyErased(
                        entry.id,
                        trackerId: trackerId,
                      ),
                )
                .toList()
              ..sort(
                (a, b) => b.updatedAtEpochMs.compareTo(a.updatedAtEpochMs),
              );
        return AsyncData(deleted);
      } catch (error, stack) {
        return AsyncError(error, stack);
      }
    });

final trackerPlansProvider = Provider<List<TrackerPlan>>((ref) {
  ref.watch(appRefreshProvider);
  try {
    final raw = HiveService.readTrackerPlans();
    return raw.map(TrackerPlan.fromMap).toList();
  } catch (_) {
    return [];
  }
});

final trackerEntriesByDateProvider =
    Provider.family<List<TrackerEntry>, DateTime>((ref, date) {
      final all = ref.watch(trackerEntriesProvider);
      final key = DateTime(date.year, date.month, date.day);
      return all.where((e) => e.entryDate == key).toList();
    });

final trackerEntriesByDateAndTrackerProvider =
    Provider.family<List<TrackerEntry>, ({DateTime date, String trackerId})>((
      ref,
      key,
    ) {
      final entries = ref.watch(trackerEntriesByDateProvider(key.date));
      return entries.where((e) => e.trackerId == key.trackerId).toList();
    });

final categoriesProvider = trackersProvider;
final allCategoriesProvider = allTrackersProvider;
final categoryByIdProvider = trackerByIdProvider;
final categoryEntriesProvider = trackerEntriesProvider;
final categoryPlansProvider = trackerPlansProvider;

final categoryEntriesByDateProvider =
    Provider.family<List<TrackerEntry>, String>((ref, dateKey) {
      final all = ref.watch(trackerEntriesProvider);
      final date = dateFromKey(dateKey);
      final key = DateTime(date.year, date.month, date.day);
      return all.where((e) => e.entryDate == key).toList();
    });

final categoryEntriesByDateAndCategoryProvider =
    Provider.family<List<TrackerEntry>, ({String dateKey, String categoryId})>((
      ref,
      key,
    ) {
      final entries = ref.watch(categoryEntriesByDateProvider(key.dateKey));
      return entries.where((e) => e.trackerId == key.categoryId).toList();
    });

class TrackerEntryWriter {
  static const _uuid = Uuid();

  static Future<void> addEntry({
    required String trackerId,
    required DateTime occurredAt,
    double? valueNum,
    bool? valueBool,
    String? valueText,
    String? note,
    Map<String, dynamic>? meta,
  }) async {
    await addEntryWithId(
      trackerId: trackerId,
      occurredAt: occurredAt,
      valueNum: valueNum,
      valueBool: valueBool,
      valueText: valueText,
      note: note,
      meta: meta,
    );
  }

  static Future<String> addEntryWithId({
    required String trackerId,
    required DateTime occurredAt,
    double? valueNum,
    bool? valueBool,
    String? valueText,
    String? note,
    Map<String, dynamic>? meta,
  }) async {
    final deviceId = await HiveService.getOrCreateDeviceId();
    final entryDate = DateTime(
      occurredAt.year,
      occurredAt.month,
      occurredAt.day,
    );
    final now = DateTime.now().millisecondsSinceEpoch;
    final entry = TrackerEntry(
      id: _uuid.v4(),
      trackerId: trackerId,
      occurredAt: occurredAt,
      entryDate: entryDate,
      valueNum: valueNum,
      valueBool: valueBool,
      valueText: valueText,
      note: note,
      meta: meta,
      createdAtEpochMs: now,
      updatedAtEpochMs: now,
      deviceId: deviceId,
      isDeleted: false,
    );
    // LIFE-099c2b4: tek yazma kapısından (kapı yoksa eski doğrudan yol).
    await TrackerEntryGateWriter.write(
      entry.id,
      entry.toMap(),
      op: WriteOp.create,
      pendingSync: true,
      locallyCreated: true,
    );
    await SyncService.scheduleSync();
    return entry.id;
  }

  static Future<void> updateEntry({
    required String id,
    required String trackerId,
    required DateTime occurredAt,
    double? valueNum,
    bool? valueBool,
    String? valueText,
    String? note,
    Map<String, dynamic>? meta,
    int? createdAtEpochMs,
  }) async {
    final deviceId = await HiveService.getOrCreateDeviceId();
    final entryDate = DateTime(
      occurredAt.year,
      occurredAt.month,
      occurredAt.day,
    );
    final updated = TrackerEntry(
      id: id,
      trackerId: trackerId,
      occurredAt: occurredAt,
      entryDate: entryDate,
      valueNum: valueNum,
      valueBool: valueBool,
      valueText: valueText,
      note: note,
      meta: meta,
      createdAtEpochMs:
          createdAtEpochMs ?? DateTime.now().millisecondsSinceEpoch,
      updatedAtEpochMs: DateTime.now().millisecondsSinceEpoch,
      deviceId: deviceId,
      isDeleted: false,
    );
    await TrackerEntryGateWriter.write(
      id,
      updated.toMap(),
      op: WriteOp.update,
      pendingSync: true,
    );
    await SyncService.scheduleSync();
  }

  /// Restores content under a new ID so that a later copy of the synchronized
  /// deletion cannot delete the recovered record again. The source row is never
  /// changed; an edit made later on another device can bring it back beside it.
  static Future<String> restoreEntry({
    required String id,
    required String trackerId,
  }) async {
    final restoredId = await TrackerMutations.run((lease) async {
      TrackerEntry readSource() {
        final raw = HiveService.readEntry(id);
        final tracker = HiveService.readTracker(trackerId);
        if (raw == null ||
            tracker == null ||
            Tracker.fromMap(tracker).isArchived ||
            HiveService.isPermanentlyErased(id, trackerId: trackerId)) {
          throw StateError('Deleted record is unavailable');
        }
        final source = TrackerEntry.fromMap(raw);
        if (source.trackerId != trackerId || !source.isDeleted) {
          throw StateError('Deleted record is unavailable');
        }
        return source;
      }

      String? existingCopy() {
        final stored = HiveService.readEntry(id);
        for (final raw in HiveService.readTrackerEntries()) {
          final entry = TrackerEntry.fromMap(raw);
          if (!entry.isDeleted &&
              entry.trackerId == trackerId &&
              entry.meta?[trackerEntryRestoreSourceKey] == id &&
              (stored == null || BareDeletion.isCoveredBy(entry, stored)) &&
              !HiveService.isPermanentlyErased(
                entry.id,
                trackerId: trackerId,
              )) {
            return entry.id;
          }
        }
        return null;
      }

      readSource();
      final existing = existingCopy();
      if (existing != null) return existing;
      final deviceId = await HiveService.getOrCreateDeviceId();
      lease.checkCurrent();
      final source = readSource();
      final currentCopy = existingCopy();
      if (currentCopy != null) return currentCopy;
      final cursor =
          HiveService.readScopedMeta()['lastSyncAtEpochMs'] as int? ?? 0;
      final wallClock = DateTime.now().millisecondsSinceEpoch;
      final now = wallClock > cursor ? wallClock : cursor + 1;
      final restored = TrackerEntry(
        id: _uuid.v4(),
        trackerId: source.trackerId,
        occurredAt: source.occurredAt,
        entryDate: source.entryDate,
        valueNum: source.valueNum,
        valueBool: source.valueBool,
        valueText: source.valueText,
        note: source.note,
        meta: {...?source.meta, trackerEntryRestoreSourceKey: source.id},
        createdAtEpochMs: now,
        updatedAtEpochMs: now,
        deviceId: deviceId,
        isDeleted: false,
      );
      // LIFE-099c2b7: yeni kimlikli kopya tek yazma kapısından (create).
      await TrackerEntryGateWriter.write(
        restored.id,
        restored.toMap(),
        op: WriteOp.create,
        pendingSync: true,
        locallyCreated: true,
      );
      lease.checkCurrent();
      return restored.id;
    });
    await SyncService.scheduleSync();
    return restoredId;
  }

  static Future<void> deleteEntry(String id) async {
    final deviceId = await HiveService.getOrCreateDeviceId();
    final raw = HiveService.readEntry(id);
    if (raw == null) return;
    final entry = TrackerEntry.fromMap(raw);
    final updated = TrackerEntry(
      id: entry.id,
      trackerId: entry.trackerId,
      occurredAt: entry.occurredAt,
      entryDate: entry.entryDate,
      valueNum: entry.valueNum,
      valueBool: entry.valueBool,
      valueText: entry.valueText,
      note: entry.note,
      meta: entry.meta,
      createdAtEpochMs: entry.createdAtEpochMs,
      updatedAtEpochMs: DateTime.now().millisecondsSinceEpoch,
      deviceId: deviceId,
      isDeleted: true,
    );
    // LIFE-099c2b7: yumuşak silme bir güncellemedir; tek yazma kapısından.
    await TrackerEntryGateWriter.write(
      entry.id,
      updated.toMap(),
      op: WriteOp.update,
      pendingSync: true,
    );
    await SyncService.scheduleSync();
  }
}

final class TrackerLimitReached implements Exception {
  const TrackerLimitReached();

  @override
  String toString() => 'Active tracker limit reached';
}

class TrackerWriter {
  static const _uuid = Uuid();
  static const freeActiveLimit = 5;

  // Capacity is checked against storage inside the same local mutation queue.
  // Network work must not hold either the queue or the wipe drain lease.
  static Future<void> _commitTrackers(
    Future<List<Tracker>> Function(BackupOperation lease) prepare,
  ) async {
    final revision = BackupLifecycle.revision;
    void checkCurrent() {
      if (BackupLifecycle.isWiping || BackupLifecycle.revision != revision) {
        throw const BackupOperationCancelled();
      }
    }

    checkCurrent();
    final mutation = TrackerMutations.run((lease) async {
      final updated = await prepare(lease);
      lease.checkCurrent();
      final current = {
        for (final raw in HiveService.readTrackers())
          raw['id'] as String: Tracker.fromMap(raw),
      };
      final added = updated
          .where((t) => !t.isArchived && (current[t.id]?.isArchived ?? true))
          .length;
      if (added > 0 &&
          !const PremiumService().hasAccess(PremiumFeature.unlimitedTrackers) &&
          current.values.where((t) => !t.isArchived).length + added >
              freeActiveLimit) {
        throw const TrackerLimitReached();
      }
      // LIFE-099c2b8: izci kaydı yazımı tek yazma kapısından (kapı yoksa eski
      // toplu yol).
      await TrackerGateWriter.writeAll(
        {for (final tracker in updated) tracker.id: tracker.toMap()},
        existingIds: current.keys.toSet(),
        beforeEach: lease.checkCurrent,
      );
      lease.checkCurrent();
      return updated;
    });
    await mutation;
    checkCurrent();
    // Manual writes complete when durable locally. The normal sync worker owns
    // transport failures, account lifetime checks and encrypted/plaintext routing.
    await SyncService.scheduleSync();
  }

  static Future<String> createTracker({
    required String title,
    String icon = 'category',
    String colorHex = '#5B8DEF',
    TrackerValueType valueType = TrackerValueType.numeric,
    String unit = '',
    double? scaleMin,
    double? scaleMax,
    int sortOrder = 0,
    int? pinnedRank,
    double? targetValue,
    String targetDirection = 'atLeast',
    String aggregation = 'sum',
  }) async {
    final id = _uuid.v4();
    await _commitTrackers((lease) async {
      final deviceId = await HiveService.getOrCreateDeviceId();
      lease.checkCurrent();
      final now = DateTime.now().millisecondsSinceEpoch;
      final tracker = Tracker(
        id: id,
        title: title.trim(),
        icon: icon,
        colorHex: colorHex,
        sortOrder: sortOrder,
        isArchived: false,
        pinnedRank: pinnedRank,
        targetValue: targetValue,
        targetDirection: targetDirection,
        aggregation: aggregation,
        valueType: valueType,
        unit: unit.trim(),
        scaleMin: scaleMin,
        scaleMax: scaleMax,
        deviceId: deviceId,
        createdAtEpochMs: now,
        updatedAtEpochMs: now,
      );
      return [tracker];
    });
    return id;
  }

  static Future<void> updateTracker({
    required String id,
    required String title,
    String? icon,
    String? colorHex,
    TrackerValueType? valueType,
    String? unit,
    double? scaleMin,
    double? scaleMax,
    bool? isArchived,
    int? sortOrder,
    int? pinnedRank,
    bool setPinnedRank = false,
    double? targetValue,
    String? targetDirection,
    String? aggregation,
    bool setTarget = false,
  }) async {
    await _commitTrackers((lease) async {
      final deviceId = await HiveService.getOrCreateDeviceId();
      lease.checkCurrent();
      final existingRaw = HiveService.readTracker(id);
      if (existingRaw == null) return [];
      final existing = Tracker.fromMap(existingRaw);
      final updated = Tracker(
        id: existing.id,
        title: title.trim(),
        icon: icon ?? existing.icon,
        colorHex: colorHex ?? existing.colorHex,
        sortOrder: sortOrder ?? existing.sortOrder,
        isArchived: isArchived ?? existing.isArchived,
        pinnedRank: setPinnedRank ? pinnedRank : existing.pinnedRank,
        targetValue: setTarget ? targetValue : existing.targetValue,
        targetDirection: setTarget
            ? (targetDirection ?? existing.targetDirection)
            : existing.targetDirection,
        aggregation: setTarget
            ? (aggregation ?? existing.aggregation)
            : existing.aggregation,
        valueType: valueType ?? existing.valueType,
        unit: unit?.trim() ?? existing.unit,
        scaleMin: scaleMin ?? existing.scaleMin,
        scaleMax: scaleMax ?? existing.scaleMax,
        deviceId: deviceId,
        createdAtEpochMs: existing.createdAtEpochMs,
        updatedAtEpochMs: DateTime.now().millisecondsSinceEpoch,
      );
      return [updated];
    });
  }

  static Future<void> archiveTracker(String id) async {
    final deviceId = await HiveService.getOrCreateDeviceId();
    final existingRaw = HiveService.readTracker(id);
    if (existingRaw == null) return;
    final existing = Tracker.fromMap(existingRaw);
    final entries = HiveService.readTrackerEntries()
        .map(TrackerEntry.fromMap)
        .where((e) => e.trackerId == id && !e.isDeleted)
        .toList();
    for (final entry in entries) {
      // LIFE-099c2b8: yumuşak silme zaten deleteEntry ile kapıdan yazılır.
      await TrackerEntryWriter.deleteEntry(entry.id);
    }
    final updated = Tracker(
      id: existing.id,
      title: existing.title,
      icon: existing.icon,
      colorHex: existing.colorHex,
      sortOrder: existing.sortOrder,
      isArchived: true,
      valueType: existing.valueType,
      unit: existing.unit,
      scaleMin: existing.scaleMin,
      scaleMax: existing.scaleMax,
      deviceId: deviceId,
      createdAtEpochMs: existing.createdAtEpochMs,
      updatedAtEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    await TrackerGateWriter.write(id, updated.toMap(), op: WriteOp.update);
    await SyncService.scheduleSync();
  }

  static Future<void> setTrackerArchived(String id, bool archived) async {
    await _commitTrackers((lease) async {
      final deviceId = await HiveService.getOrCreateDeviceId();
      lease.checkCurrent();
      final existingRaw = HiveService.readTracker(id);
      if (existingRaw == null) return [];
      final existing = Tracker.fromMap(existingRaw);
      final updated = Tracker(
        id: existing.id,
        title: existing.title,
        icon: existing.icon,
        colorHex: existing.colorHex,
        sortOrder: existing.sortOrder,
        isArchived: archived,
        pinnedRank: existing.pinnedRank,
        targetValue: existing.targetValue,
        targetDirection: existing.targetDirection,
        aggregation: existing.aggregation,
        valueType: existing.valueType,
        unit: existing.unit,
        scaleMin: existing.scaleMin,
        scaleMax: existing.scaleMax,
        deviceId: deviceId,
        createdAtEpochMs: existing.createdAtEpochMs,
        updatedAtEpochMs: DateTime.now().millisecondsSinceEpoch,
      );
      return [updated];
    });
  }

  /// Restore the actual stored records, not stale objects held by a screen.
  /// Capacity is preflighted for the whole group before any local write.
  static Future<void> unarchiveTrackers(Iterable<String> ids) async {
    final selected = ids.toSet();
    await _commitTrackers((lease) async {
      final deviceId = await HiveService.getOrCreateDeviceId();
      lease.checkCurrent();
      final updated = <Tracker>[];
      for (final id in selected) {
        final raw = HiveService.readTracker(id);
        if (raw == null || !Tracker.fromMap(raw).isArchived) continue;
        updated.add(
          Tracker.fromMap({
            ...raw,
            'isArchived': false,
            'pinnedRank': null,
            'deviceId': deviceId,
            'updatedAtEpochMs': DateTime.now().millisecondsSinceEpoch,
          }),
        );
      }
      return updated;
    });
  }
}

class TrackerPlanWriter {
  static const _uuid = Uuid();

  static Future<void> upsertPlan({
    String? id,
    required String trackerId,
    required PlanCadence cadence,
    required String title,
    String? body,
  }) async {
    final deviceId = await HiveService.getOrCreateDeviceId();
    final now = DateTime.now().millisecondsSinceEpoch;
    if (id != null) {
      final existingRaw = HiveService.readTrackerPlans()
          .map(TrackerPlan.fromMap)
          .where((p) => p.id == id)
          .toList();
      final createdAt = existingRaw.isEmpty
          ? now
          : existingRaw.first.createdAtEpochMs;
      final updated = TrackerPlan(
        id: id,
        trackerId: trackerId,
        cadence: cadence,
        title: title.trim(),
        body: body?.trim().isEmpty ?? true ? null : body?.trim(),
        deviceId: deviceId,
        createdAtEpochMs: createdAt,
        updatedAtEpochMs: now,
      );
      await TrackerPlanGateWriter.write(
        id,
        updated.toMap(),
        op: WriteOp.update,
      );
      SyncService.scheduleSync();
      return;
    }

    final newId = _uuid.v4();
    final plan = TrackerPlan(
      id: newId,
      trackerId: trackerId,
      cadence: cadence,
      title: title.trim(),
      body: body?.trim().isEmpty ?? true ? null : body?.trim(),
      deviceId: deviceId,
      createdAtEpochMs: now,
      updatedAtEpochMs: now,
    );
    await TrackerPlanGateWriter.write(newId, plan.toMap(), op: WriteOp.create);
    SyncService.scheduleSync();
  }

  static Future<void> deletePlan(String id) =>
      TrackerPlanGateWriter.markDeleting(
        HiveService.currentScope(),
        id,
        () => _deletePlan(id),
      );

  static Future<void> _deletePlan(String id) async {
    // Kapsam BAŞTA bir kez okunur: mezar taşı ve kapı silmesi aynı hesaba gider.
    final scope = HiveService.currentScope();
    final deviceId = await HiveService.getOrCreateDeviceId();
    if (HiveService.currentScope() != scope) {
      // Henüz hiçbir şey yazılmadı; mezar taşı API'si oturum kapsamına yazar.
      throw StateError('Account changed while deleting plan $id');
    }
    final priorTombstone = HiveService.readTombstoneInScope(scope, id);
    final livePlan = HiveService.readTrackerPlan(id);
    final liveUpdatedAt = livePlan?['updatedAtEpochMs'];
    if (livePlan != null && liveUpdatedAt is! int) {
      throw StateError('Plan timestamp is invalid for $id');
    }
    final nowEpochMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    final logicalSuccessor = liveUpdatedAt == null ? null : liveUpdatedAt + 1;
    final deletedAtEpochMs =
        logicalSuccessor != null && logicalSuccessor > nowEpochMs
        ? logicalSuccessor
        : nowEpochMs;
    final tombstonePersisted = await HiveService.writeTombstoneRaw({
      'id': id,
      'entityType': 'tracker_plan',
      'deletedAtEpochMs': deletedAtEpochMs,
      'deviceId': deviceId,
    });
    if (!tombstonePersisted) {
      throw StateError('Plan tombstone was rejected for $id');
    }
    try {
      await TrackerPlanGateWriter.delete(id, scope: scope);
    } on Object catch (e, st) {
      // Silme başarısız: plan HÂLÂ canlıysa ve mezar taşı hâlâ bizim
      // yazdığımızsa (deletedAt + deviceId) çağrıdan önceki hâline döner (canlı
      // plan mezar taşıyla kalmasın). Plan silinmişse (sonuç belirsiz/uygulandı)
      // ya da başkası (sync/başka cihaz) mezar taşını değiştirmişse DOKUNULMAZ.
      // Bu API'ler oturum kapsamına yazar: hesap değiştiyse geri alma atlanır
      // (bilinen sınır). Koşullar ve yazım aynı senkron dilimde (await yok).
      if (HiveService.currentScope() == scope) {
        final live = HiveService.readTrackerRecordInScope(
          'tracker_plans',
          scope,
          id,
        );
        final cur = HiveService.readTombstoneInScope(scope, id);
        final ours =
            cur != null &&
            cur['deletedAtEpochMs'] == deletedAtEpochMs &&
            cur['deviceId'] == deviceId;
        if (live != null && ours) {
          try {
            if (priorTombstone == null) {
              await HiveService.deleteTombstone(id);
            } else {
              await HiveService.writeTombstoneRaw(priorTombstone);
            }
          } on Object {
            // Geri alma başarısızsa asıl hata görünür kalır.
          }
        }
      }
      Error.throwWithStackTrace(e, st);
    }
    SyncService.scheduleSync();
  }
}

class CategoryEntryWriter {
  static Future<void> addEntry({
    required String categoryId,
    required DateTime date,
    required double value,
    String? note,
    String? source,
  }) async {
    await TrackerEntryWriter.addEntry(
      trackerId: categoryId,
      occurredAt: date,
      valueNum: value,
      valueBool: null,
      valueText: null,
      note: note,
      meta: source == null ? null : {'source': source},
    );
  }

  static Future<String> addEntryWithId({
    required String categoryId,
    required DateTime date,
    required double value,
    String? note,
    String? source,
  }) async {
    return TrackerEntryWriter.addEntryWithId(
      trackerId: categoryId,
      occurredAt: date,
      valueNum: value,
      valueBool: null,
      valueText: null,
      note: note,
      meta: source == null ? null : {'source': source},
    );
  }

  static Future<void> updateEntry({
    required String id,
    required String categoryId,
    required DateTime date,
    required double value,
    String? note,
    String? source,
    int? createdAtEpochMs,
  }) async {
    await TrackerEntryWriter.updateEntry(
      id: id,
      trackerId: categoryId,
      occurredAt: date,
      valueNum: value,
      valueBool: null,
      valueText: null,
      note: note,
      meta: source == null ? null : {'source': source},
      createdAtEpochMs: createdAtEpochMs,
    );
  }

  static Future<void> deleteEntry({
    required String categoryId,
    required String dateKey,
  }) async {
    final entries = HiveService.readTrackerEntries()
        .map(TrackerEntry.fromMap)
        .where(
          (e) =>
              e.trackerId == categoryId && e.dateKey == dateKey && !e.isDeleted,
        )
        .toList();
    for (final entry in entries) {
      await TrackerEntryWriter.deleteEntry(entry.id);
    }
  }
}

class CategoryWriter {
  static Future<String> createCategory({
    required String title,
    required String unit,
    String colorHex = '#5B8DEF',
    int iconCodePoint = 0xe3af,
    String iconFontFamily = 'MaterialIcons',
    CategoryValueType valueType = CategoryValueType.boolean,
    int orderIndex = 0,
    double? scaleMin,
    double? scaleMax,
  }) async {
    return TrackerWriter.createTracker(
      title: title,
      unit: unit,
      icon: iconCodePoint.toString(),
      colorHex: colorHex,
      valueType: valueType,
      sortOrder: orderIndex,
      scaleMin: scaleMin,
      scaleMax: scaleMax,
    );
  }

  static Future<void> updateCategory({
    required String id,
    required String title,
    required String unit,
    String? colorHex,
    int? iconCodePoint,
    String? iconFontFamily,
    CategoryValueType? valueType,
    bool? isActive,
    bool? isDeleted,
    int? orderIndex,
  }) async {
    await TrackerWriter.updateTracker(
      id: id,
      title: title,
      unit: unit,
      icon: iconCodePoint?.toString(),
      colorHex: colorHex,
      valueType: valueType,
      isArchived: isDeleted == true
          ? true
          : (isActive == null ? null : !isActive),
      sortOrder: orderIndex,
    );
  }

  static Future<void> deleteCategory(String id) async {
    await TrackerWriter.archiveTracker(id);
  }

  static Future<void> setCategoryActive(String id, bool active) async {
    await TrackerWriter.setTrackerArchived(id, !active);
  }
}

class CategoryPlanWriter {
  static Future<void> upsertPlan({
    String? id,
    required String categoryId,
    required PlanCadence cadence,
    required String title,
    String? body,
  }) async {
    await TrackerPlanWriter.upsertPlan(
      id: id,
      trackerId: categoryId,
      cadence: cadence,
      title: title,
      body: body,
    );
  }

  static Future<void> deletePlan(String id) async {
    await TrackerPlanWriter.deletePlan(id);
  }
}

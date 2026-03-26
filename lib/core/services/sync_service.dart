import 'dart:async';

import 'package:flutter/foundation.dart' as foundation;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:lifeos/core/domain/category_models.dart' as models;
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/services/device_id_service.dart';
import 'package:lifeos/core/sync/conflict_resolver.dart';
import 'package:lifeos/core/services/supabase_dtos.dart';
import 'package:lifeos/core/services/supabase_service.dart';
import 'package:lifeos/core/config/runtime_flags.dart';

class SyncService {
  static bool _started = false;
  static bool _syncing = false;
  static Timer? _timer;
  static Timer? _debounce;
  static foundation.VoidCallback? _onDataChanged;
  static Duration _interval = const Duration(minutes: 1);
  static StreamSubscription<AuthState>? _authSub;

  static void setOnDataChanged(foundation.VoidCallback callback) {
    _onDataChanged ??= callback;
  }

  static bool get isEnabled {
    if (!HiveService.isInitialized) return false;
    final meta = HiveService.readScopedMeta();
    return (meta['syncEnabled'] as bool? ?? false) &&
        !kE2E &&
        SupabaseService.isConfigured &&
        isAuthenticated;
  }

  static Future<void> setEnabled(bool enabled) async {
    await HiveService.updateScopedMeta({
      'syncEnabled': enabled,
    });
  }

  static bool get isAuthenticated =>
      SupabaseService.isConfigured &&
      SupabaseService.client.auth.currentUser != null;

  static String? get _userId => SupabaseService.client.auth.currentUser?.id;

  static Future<void> startBackground() async {
    if (_started || !SupabaseService.isConfigured || kE2E) return;
    _started = true;
    await SupabaseService.initialize();
    _authSub ??= SupabaseService.client.auth.onAuthStateChange.listen((data) {
      if (data.session != null && isEnabled) {
        _timer ??= Timer.periodic(_interval, (_) => syncNow());
        syncNow();
      } else if (data.session == null) {
        _timer?.cancel();
        _timer = null;
      }
    });
    if (!isEnabled) return;
    syncNow();
    _timer = Timer.periodic(_interval, (_) => syncNow());
  }

  static void stopBackground() {
    _timer?.cancel();
    _timer = null;
    _started = false;
  }

  static void setInterval(Duration interval) {
    _interval = interval;
    if (_timer != null) {
      _timer?.cancel();
      _timer = Timer.periodic(_interval, (_) => syncNow());
    }
  }

  static Future<void> scheduleSync(
      {Duration delay = const Duration(seconds: 4)}) async {
    if (!isEnabled) return;
    _debounce?.cancel();
    _debounce = Timer(delay, () => syncNow());
  }

  static Future<void> syncNow() async {
    if (_syncing || !isEnabled) return;
    _syncing = true;
    await _setStatus('syncing', null);
    try {
      final result = await _syncOnce();
      final maxSeen = result.maxSeen;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final userId = _userId!;
      final nextSyncAt = maxSeen > nowMs ? maxSeen : nowMs;
      await _setLastSyncForUser(userId, nextSyncAt);
      await _setStatus('success', null);
      await HiveService.appendSyncLog({
        'at': DateTime.now().millisecondsSinceEpoch,
        'status': 'ok',
      });
      await _logConflictStats(result.stats);
      _onDataChanged?.call();
    } catch (e) {
      final ok = await _retryOnce();
      if (!ok) {
        await _setStatus('error', e.toString());
        await HiveService.appendSyncLog({
          'at': DateTime.now().millisecondsSinceEpoch,
          'status': 'error',
          'message': e.toString(),
        });
      }
    } finally {
      _syncing = false;
    }
  }

  static Future<void> markSyncedNow() async {
    final userId = _userId;
    if (userId == null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    await _setLastSyncForUser(userId, now);
    await _setStatus('success', null);
    _onDataChanged?.call();
  }

  static Future<_SyncResult> _syncOnce() async {
    final deviceId = await DeviceIdService.getOrCreateDeviceId();
    final userId = _userId!;
    final lastSync = _getLastSyncForUser(userId);

    final stats = SyncConflictStats();
    final pullMax = await _pullRemote(userId, deviceId, lastSync, stats);
    final pushMax = await _pushLocal(userId, deviceId, lastSync, stats);
    await _pruneLocalEntries(days: 30);
    final maxSeen = pullMax > pushMax ? pullMax : pushMax;
    return _SyncResult(maxSeen, stats);
  }

  static Future<bool> _retryOnce() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    try {
      final result = await _syncOnce();
      await _setStatus('success', null);
      await _logConflictStats(result.stats);
      return true;
    } catch (_) {
      return false;
    }
  }

  static int _getLastSyncForUser(String userId) {
    final meta = HiveService.readScopedMeta();
    return (meta['lastSyncAtEpochMs'] as int?) ?? 0;
  }

  static Future<void> _setLastSyncForUser(String userId, int value) async {
    await HiveService.updateScopedMeta({
      'lastSyncAtEpochMs': value,
    });
  }

  static Future<void> _setStatus(String status, String? error) async {
    await HiveService.updateScopedMeta({
      'syncStatus': status,
      'lastSyncError': error,
    });
  }

  static Future<int> _pullRemote(
    String userId,
    String deviceId,
    int lastSync,
    SyncConflictStats stats,
  ) async {
    final client = SupabaseService.client;
    final lastSyncIso =
        DateTime.fromMillisecondsSinceEpoch(lastSync).toIso8601String();
    int maxSeen = lastSync;
    final trackers = await client
        .from('trackers')
        .select()
        .eq('user_id', userId)
        .gt('updated_at', lastSyncIso);
    for (final row in trackers) {
      final dto = TrackerDto.fromRow(row);
      maxSeen = _maxIso(maxSeen, dto.updatedAtIso);
      _applyRemoteTracker(dto, deviceId);
    }

    final entries = await client
        .from('tracker_entries')
        .select()
        .eq('user_id', userId)
        .gt('updated_at', lastSyncIso);
    for (final row in entries) {
      final dto = TrackerEntryDto.fromRow(row);
      maxSeen = _maxIso(maxSeen, dto.updatedAtIso);
      await _applyRemoteEntry(dto, deviceId, lastSync, stats);
    }
    return maxSeen;
  }

  static Future<int> _pushLocal(
    String userId,
    String deviceId,
    int lastSync,
    SyncConflictStats stats,
  ) async {
    final client = SupabaseService.client;
    final trackers =
        HiveService.readTrackers().map(models.Tracker.fromMap).toList();
    final trackerRows = trackers
        .where((t) => t.updatedAtEpochMs > lastSync)
        .map((t) => TrackerDto.toRow(
              userId: userId,
              deviceId: deviceId,
              local: t,
            ))
        .toList();
    if (trackerRows.isNotEmpty) {
      await client.from('trackers').upsert(trackerRows, onConflict: 'id');
    }

    final localEntries = HiveService.readTrackerEntries()
        .map(models.TrackerEntry.fromMap)
        .toList();
    for (final entry
        in localEntries.where((e) => e.updatedAtEpochMs > lastSync)) {
      final remoteRows = await client
          .from('tracker_entries')
          .select()
          .eq('id', entry.id)
          .limit(1);
      final remoteRow =
          remoteRows.isNotEmpty ? remoteRows.first : null;
      if (remoteRow == null) {
        if (lastSync == 0 && !entry.isDeleted) {
          await client.from('tracker_entries').upsert(
            [
              TrackerEntryDto.toRow(
                  userId: userId, deviceId: deviceId, local: entry)
            ],
            onConflict: 'id',
          );
          continue;
        }
        if (entry.isDeleted) {
          continue;
        }
        final remoteDeleted = _buildDeletedRemote(entry, lastSync);
        final result = ConflictResolver().resolveEntry(
          local: entry,
          remote: remoteDeleted,
          lastSyncedAtEpochMs: lastSync,
          localDeviceId: deviceId,
          remoteDeleted: true,
        );
        await _applyResolution(result, stats);
        continue;
      }
      final remoteDto = TrackerEntryDto.fromRow(
        Map<String, dynamic>.from(remoteRow as Map),
      );
      final remote = remoteDto.toLocal();
      if (!_shouldResolve(entry, remote, lastSync)) {
        if (entry.isDeleted) {
          await client.from('tracker_entries').delete().eq('id', entry.id);
        } else {
          await client.from('tracker_entries').upsert(
            [
              TrackerEntryDto.toRow(
                  userId: userId, deviceId: deviceId, local: entry)
            ],
            onConflict: 'id',
          );
        }
        continue;
      }
      final result = ConflictResolver().resolveEntry(
        local: entry,
        remote: remote,
        lastSyncedAtEpochMs: lastSync,
        localDeviceId: deviceId,
        remoteDeleted: false,
      );
      await _applyResolution(result, stats);
      if (result.merged.isDeleted) {
        await client.from('tracker_entries').delete().eq('id', entry.id);
      } else {
        await client.from('tracker_entries').upsert(
          [
            TrackerEntryDto.toRow(
                userId: userId, deviceId: deviceId, local: result.merged)
          ],
          onConflict: 'id',
        );
      }
    }
    final maxTracker = trackers.fold(
      lastSync,
      (m, t) => t.updatedAtEpochMs > m ? t.updatedAtEpochMs : m,
    );
    final maxEntry = localEntries.fold(
      lastSync,
      (m, e) => e.updatedAtEpochMs > m ? e.updatedAtEpochMs : m,
    );
    return maxTracker > maxEntry ? maxTracker : maxEntry;
  }

  static void _applyRemoteTracker(TrackerDto dto, String localDeviceId) {
    if (dto.id.isEmpty) return;
    final updatedAt = _parseUpdatedAt(dto.updatedAtIso);
    final local = HiveService.readTracker(dto.id);
    final localModel = local == null ? null : models.Tracker.fromMap(local);
    if (local != null) {
      final localUpdated = local['updatedAtEpochMs'] as int? ?? 0;
      if (!_isRemoteNewer(
          updatedAt, localUpdated, dto.deviceId, localDeviceId)) {
        return;
      }
    }
    final merged = dto.toLocal().toMap();
    if (localModel?.pinnedRank != null) {
      merged['pinnedRank'] = localModel!.pinnedRank;
    }
    if (localModel?.targetValue != null) {
      merged['targetValue'] = localModel!.targetValue;
    }
    if (localModel != null) {
      merged['targetDirection'] = localModel.targetDirection;
      merged['aggregation'] = localModel.aggregation;
    }
    HiveService.writeTracker(dto.id, merged);
  }

  static Future<void> _applyRemoteEntry(
    TrackerEntryDto dto,
    String localDeviceId,
    int lastSync,
    SyncConflictStats stats,
  ) async {
    if (dto.id.isEmpty) return;
    final remote = dto.toLocal();
    final localMap = HiveService.readEntry(dto.id);
    if (localMap == null) {
      HiveService.writeTrackerEntry(dto.id, remote.toMap());
      return;
    }
    final local = models.TrackerEntry.fromMap(localMap);
    if (!_shouldResolve(local, remote, lastSync)) {
      final updatedAt = _parseUpdatedAt(dto.updatedAtIso);
      final localUpdated = local.updatedAtEpochMs;
      if (!_isRemoteNewer(
          updatedAt, localUpdated, dto.deviceId, localDeviceId)) {
        return;
      }
      HiveService.writeTrackerEntry(dto.id, remote.toMap());
      return;
    }
    final result = ConflictResolver().resolveEntry(
      local: local,
      remote: remote,
      lastSyncedAtEpochMs: lastSync,
      localDeviceId: localDeviceId,
      remoteDeleted: false,
    );
    await _applyResolution(result, stats);
  }

  static int _parseUpdatedAt(String? value, {int fallback = 0}) {
    if (value == null) return fallback;
    final dt = DateTime.tryParse(value);
    if (dt != null) return dt.millisecondsSinceEpoch;
    return fallback;
  }

  static int _maxIso(int current, String? iso) {
    final next = _parseUpdatedAt(iso, fallback: current);
    return next > current ? next : current;
  }

  static Future<void> _pruneLocalEntries({required int days}) async {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    final cutoffDate = DateTime(cutoff.year, cutoff.month, cutoff.day);
    final entries = HiveService.readTrackerEntries()
        .map(models.TrackerEntry.fromMap)
        .toList();
    for (final entry in entries) {
      if (entry.entryDate.isBefore(cutoffDate)) {
        await HiveService.deleteTrackerEntry(entry.id);
      }
    }
  }

  static bool _isRemoteNewer(
    int remoteUpdated,
    int localUpdated,
    String? remoteDeviceId,
    String localDeviceId,
  ) {
    if (remoteUpdated > localUpdated) return true;
    if (remoteUpdated < localUpdated) return false;
    if (remoteDeviceId == null) return false;
    return remoteDeviceId.compareTo(localDeviceId) > 0;
  }

  static bool _shouldResolve(
    models.TrackerEntry local,
    models.TrackerEntry remote,
    int lastSync,
  ) {
    if (local.updatedAtEpochMs != remote.updatedAtEpochMs) return true;
    if (local.updatedAtEpochMs > lastSync) return true;
    return false;
  }

  static models.TrackerEntry _buildDeletedRemote(
    models.TrackerEntry local,
    int lastSync,
  ) {
    return models.TrackerEntry(
      id: local.id,
      trackerId: local.trackerId,
      occurredAt: local.occurredAt,
      entryDate: local.entryDate,
      valueNum: local.valueNum,
      valueBool: local.valueBool,
      valueText: local.valueText,
      note: local.note,
      meta: local.meta,
      createdAtEpochMs: local.createdAtEpochMs,
      updatedAtEpochMs: lastSync,
      deviceId: local.deviceId,
      isDeleted: true,
    );
  }

  static Future<void> _applyResolution(
    ResolutionResult result,
    SyncConflictStats stats,
  ) async {
    final mergedMap = result.merged.toMap();
    mergedMap['lastSyncedAtEpochMs'] = DateTime.now().millisecondsSinceEpoch;
    await HiveService.writeTrackerEntry(result.merged.id, mergedMap);
    if (result.audit != null) {
      await HiveService.appendConflictAudit(result.audit!.toMap());
      await HiveService.appendLog({
        'level': 'warn',
        'tag': 'sync',
        'message': 'Entry conflict detected',
        'timestamp': DateTime.now().toIso8601String(),
        'data': {
          'entryId': result.audit!.entityId,
          'strategy': result.audit!.strategyUsed,
          'needsReview': result.audit!.needsReview,
        },
      });
    }
    if (result.audit != null) {
      stats.total++;
      if (result.strategy == 'auto-merge') stats.autoMerged++;
      if (result.strategy == 'delete-wins') stats.deleteWins++;
      if (result.needsReview) stats.manualNeeded++;
    }
  }

  static Future<void> _logConflictStats(SyncConflictStats stats) async {
    if (stats.total == 0) return;
    await HiveService.appendLog({
      'level': 'info',
      'tag': 'sync',
      'message': 'Sync conflicts summary',
      'timestamp': DateTime.now().toIso8601String(),
      'data': {
        'total': stats.total,
        'autoMerged': stats.autoMerged,
        'deleteWins': stats.deleteWins,
        'manualNeeded': stats.manualNeeded,
      },
    });
  }
}

class SyncConflictStats {
  int total = 0;
  int autoMerged = 0;
  int deleteWins = 0;
  int manualNeeded = 0;
}

class _SyncResult {
  final int maxSeen;
  final SyncConflictStats stats;

  const _SyncResult(this.maxSeen, this.stats);
}

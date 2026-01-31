import 'dart:async';

import 'package:flutter/foundation.dart' as foundation;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/category_models.dart' as models;
import '../storage/hive_service.dart';
import 'device_id_service.dart';
import 'supabase_dtos.dart';
import 'supabase_service.dart';
import '../config/runtime_flags.dart';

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
        if (_timer == null) {
          _timer = Timer.periodic(_interval, (_) => syncNow());
        }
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

  static Future<void> scheduleSync({Duration delay = const Duration(seconds: 4)}) async {
    if (!isEnabled) return;
    _debounce?.cancel();
    _debounce = Timer(delay, () => syncNow());
  }

  static Future<void> syncNow() async {
    if (_syncing || !isEnabled) return;
    _syncing = true;
    await _setStatus('syncing', null);
    try {
      final maxSeen = await _syncOnce();
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final userId = _userId!;
      final nextSyncAt = maxSeen > nowMs ? maxSeen : nowMs;
      await _setLastSyncForUser(userId, nextSyncAt);
      await _setStatus('success', null);
      await HiveService.appendSyncLog({
        'at': DateTime.now().millisecondsSinceEpoch,
        'status': 'ok',
      });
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

  static Future<int> _syncOnce() async {
    final deviceId = await DeviceIdService.getOrCreateDeviceId();
    final userId = _userId!;
    final lastSync = _getLastSyncForUser(userId);

    final pullMax = await _pullRemote(userId, deviceId, lastSync);
    final pushMax = await _pushLocal(userId, deviceId, lastSync);
    await _pruneLocalEntries(days: 30);
    return pullMax > pushMax ? pullMax : pushMax;
  }

  static Future<bool> _retryOnce() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    try {
      await _syncOnce();
      await _setStatus('success', null);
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
      _applyRemoteEntry(dto, deviceId);
    }
    return maxSeen;
  }

  static Future<int> _pushLocal(
    String userId,
    String deviceId,
    int lastSync,
  ) async {
    final client = SupabaseService.client;
    final trackers = HiveService.readTrackers()
        .map(models.Tracker.fromMap)
        .toList();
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
    final toUpsert = localEntries
        .where((e) => e.updatedAtEpochMs > lastSync && !e.isDeleted)
        .map((e) => TrackerEntryDto.toRow(
              userId: userId,
              deviceId: deviceId,
              local: e,
            ))
        .toList();
    if (toUpsert.isNotEmpty) {
      await client.from('tracker_entries').upsert(toUpsert, onConflict: 'id');
    }
    final toDelete = localEntries
        .where((e) => e.updatedAtEpochMs > lastSync && e.isDeleted)
        .map((e) => e.id)
        .toList();
    if (toDelete.isNotEmpty) {
      await client.from('tracker_entries').delete().inFilter('id', toDelete);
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
      if (!_isRemoteNewer(updatedAt, localUpdated, dto.deviceId, localDeviceId)) {
        return;
      }
    }
    HiveService.writeTracker(dto.id, dto.toLocal().toMap());
  }

  static void _applyRemoteEntry(TrackerEntryDto dto, String localDeviceId) {
    if (dto.id.isEmpty) return;
    final updatedAt = _parseUpdatedAt(dto.updatedAtIso);
    final local = HiveService.readEntry(dto.id);
    if (local != null) {
      final localUpdated = local['updatedAtEpochMs'] as int? ?? 0;
      if (!_isRemoteNewer(updatedAt, localUpdated, dto.deviceId, localDeviceId)) {
        return;
      }
    }
    HiveService.writeTrackerEntry(dto.id, dto.toLocal().toMap());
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
}

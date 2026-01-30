import 'dart:async';

import 'package:flutter/foundation.dart' as foundation;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/category_models.dart' as models;
import '../storage/hive_service.dart';
import 'supabase_service.dart';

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
    final meta = HiveService.readAppMeta() ?? {};
    return (meta['syncEnabled'] as bool? ?? false) &&
        SupabaseService.isConfigured;
  }

  static Future<void> setEnabled(bool enabled) async {
    final meta = HiveService.readAppMeta() ?? {};
    await HiveService.writeAppMeta({
      ...meta,
      'syncEnabled': enabled,
    });
  }

  static bool get isAuthenticated =>
      SupabaseService.isConfigured &&
      SupabaseService.client.auth.currentUser != null;

  static String? get _userId => SupabaseService.client.auth.currentUser?.id;

  static Future<void> startBackground() async {
    if (_started || !SupabaseService.isConfigured) return;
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
    if (!isEnabled || !isAuthenticated) return;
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
    if (!isEnabled || !isAuthenticated) return;
    _debounce?.cancel();
    _debounce = Timer(delay, () => syncNow());
  }

  static Future<void> syncNow() async {
    if (_syncing || !isEnabled || !isAuthenticated) return;
    _syncing = true;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    await _setStatus('syncing', null);
    try {
      final deviceId = await HiveService.getOrCreateDeviceId();
      final userId = _userId!;
      final lastSync = _getLastSyncForUser(userId);

      await _pullRemote(userId, deviceId, lastSync);
      await _pushLocal(userId, deviceId, lastSync);

      await _setLastSyncForUser(userId, nowMs);
      await _setStatus('success', null);
      await HiveService.appendSyncLog({
        'at': nowMs,
        'status': 'ok',
      });
      _onDataChanged?.call();
    } catch (e) {
      await _setStatus('error', e.toString());
      await HiveService.appendSyncLog({
        'at': DateTime.now().millisecondsSinceEpoch,
        'status': 'error',
        'message': e.toString(),
      });
    } finally {
      _syncing = false;
    }
  }

  static int _getLastSyncForUser(String userId) {
    final meta = HiveService.readAppMeta() ?? {};
    final map = (meta['syncByUser'] as Map?) ?? {};
    return (map[userId] as int?) ?? 0;
  }

  static Future<void> _setLastSyncForUser(String userId, int value) async {
    final meta = HiveService.readAppMeta() ?? {};
    final map = Map<String, dynamic>.from((meta['syncByUser'] as Map?) ?? {});
    map[userId] = value;
    await HiveService.writeAppMeta({
      ...meta,
      'syncByUser': map,
      'lastSyncAtEpochMs': value,
    });
  }

  static Future<void> _setStatus(String status, String? error) async {
    final meta = HiveService.readAppMeta() ?? {};
    await HiveService.writeAppMeta({
      ...meta,
      'syncStatus': status,
      'lastSyncError': error,
    });
  }

  static Future<void> _pullRemote(
    String userId,
    String deviceId,
    int lastSync,
  ) async {
    final client = SupabaseService.client;
    final lastSyncIso =
        DateTime.fromMillisecondsSinceEpoch(lastSync).toIso8601String();
    final categories = await client
        .from('user_categories')
        .select()
        .eq('user_id', userId)
        .gt('updated_at', lastSyncIso);
    for (final row in categories) {
      _applyRemoteCategory(row, deviceId);
    }

    final entries = await client
        .from('user_entries')
        .select()
        .eq('user_id', userId)
        .gt('updated_at', lastSyncIso);
    for (final row in entries) {
      _applyRemoteEntry(row, deviceId);
    }
  }

  static Future<void> _pushLocal(
    String userId,
    String deviceId,
    int lastSync,
  ) async {
    final client = SupabaseService.client;
    final categories = HiveService.readCategories()
        .map(models.Category.fromMap)
        .toList();
    final categoryMap = {for (final c in categories) c.id: c};
    final categoryRows = categories
        .where((c) => c.updatedAtEpochMs > lastSync)
        .map((c) => _categoryRow(c, userId, deviceId))
        .toList();
    if (categoryRows.isNotEmpty) {
      await client.from('user_categories').upsert(categoryRows, onConflict: 'id');
    }

    final entries = HiveService.readCategoryEntries()
        .map(models.CategoryEntry.fromMap)
        .where((e) => e.updatedAtEpochMs > lastSync)
        .map((e) => _entryRow(e, userId, deviceId, categoryMap[e.categoryId]))
        .toList();
    if (entries.isNotEmpty) {
      await client.from('user_entries').upsert(entries, onConflict: 'id');
    }
  }

  static Map<String, dynamic> _categoryRow(
    models.Category c,
    String userId,
    String deviceId,
  ) =>
      {
        'id': c.id,
        'user_id': userId,
        'name': c.title,
        'type': c.valueType.name,
        'unit': c.unit,
        'order_index': c.orderIndex,
        'created_at': DateTime.fromMillisecondsSinceEpoch(c.createdAtEpochMs)
            .toIso8601String(),
        'updated_at': DateTime.fromMillisecondsSinceEpoch(c.updatedAtEpochMs)
            .toIso8601String(),
        'device_id': c.deviceId ?? deviceId,
        'is_deleted': c.isDeleted,
      };

  static Map<String, dynamic> _entryRow(
    models.CategoryEntry e,
    String userId,
    String deviceId,
    models.Category? category,
  ) {
    final isBoolean = category?.valueType == models.CategoryValueType.boolean;
    return {
        'id': e.id,
        'user_id': userId,
        'category_id': e.categoryId,
        'entry_date': e.dateKey,
        'value_number': isBoolean ? null : e.value,
        'value_bool': isBoolean ? (e.value > 0) : null,
      'created_at': DateTime.fromMillisecondsSinceEpoch(e.createdAtEpochMs)
          .toIso8601String(),
      'updated_at': DateTime.fromMillisecondsSinceEpoch(e.updatedAtEpochMs)
          .toIso8601String(),
        'device_id': e.deviceId ?? deviceId,
        'is_deleted': e.isDeleted,
      };
  }

  static void _applyRemoteCategory(Map<String, dynamic> row, String localDeviceId) {
    final id = row['id']?.toString();
    if (id == null) return;
    final updatedAt = _parseUpdatedAt(row['updated_at']);
    final deviceId = row['device_id']?.toString();
    final local = HiveService.readCategory(id);
    final localModel = local == null ? null : models.Category.fromMap(local);
    if (local != null) {
      final localUpdated = local['updatedAtEpochMs'] as int? ?? 0;
      if (!_isRemoteNewer(updatedAt, localUpdated, deviceId, localDeviceId)) return;
    }
    final isDeleted = row['is_deleted'] ?? false;
    HiveService.writeCategory(id, {
      'id': id,
      'title': row['name'] ?? '',
      'unit': row['unit'] ?? '',
      'colorHex': localModel?.colorHex ?? '#5B8DEF',
      'iconCodePoint': localModel?.iconCodePoint ?? 0xe3af,
      'iconFontFamily': localModel?.iconFontFamily ?? 'MaterialIcons',
      'valueType': row['type'] ?? 'boolean',
      'isActive': isDeleted ? false : (localModel?.isActive ?? true),
      'isDeleted': isDeleted,
      'orderIndex': row['order_index'] ?? 0,
      'deviceId': deviceId,
      'createdAtEpochMs': _parseUpdatedAt(row['created_at'], fallback: updatedAt),
      'updatedAtEpochMs': updatedAt,
    });
  }

  static void _applyRemoteEntry(Map<String, dynamic> row, String localDeviceId) {
    final id = row['id']?.toString();
    if (id == null) return;
    final updatedAt = _parseUpdatedAt(row['updated_at']);
    final deviceId = row['device_id']?.toString();
    final local = HiveService.readEntry(id);
    if (local != null) {
      final localUpdated = local['updatedAtEpochMs'] as int? ?? 0;
      if (!_isRemoteNewer(updatedAt, localUpdated, deviceId, localDeviceId)) return;
    }
    final valueNumber = (row['value_number'] as num?)?.toDouble();
    final valueBool = row['value_bool'] as bool?;
    final value = valueNumber ?? (valueBool == true ? 1.0 : 0.0);
    final dateKey = row['entry_date']?.toString() ?? '';
    final parts = dateKey.split('-');
    int toInt(String s) => int.tryParse(s) ?? 0;
    final dateEpochMs = parts.length == 3
        ? DateTime(toInt(parts[0]), toInt(parts[1]), toInt(parts[2]))
            .millisecondsSinceEpoch
        : 0;
    HiveService.writeCategoryEntry(id, {
      'id': id,
      'categoryId': row['category_id'],
      'dateKey': dateKey,
      'dateEpochMs': dateEpochMs,
      'value': value,
      'note': null,
      'source': null,
      'createdAtEpochMs': _parseUpdatedAt(row['created_at'], fallback: updatedAt),
      'updatedAtEpochMs': updatedAt,
      'deviceId': deviceId,
      'isDeleted': row['is_deleted'] ?? false,
    });
  }

  static int _parseUpdatedAt(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      final dt = DateTime.tryParse(value);
      if (dt != null) return dt.millisecondsSinceEpoch;
    }
    return fallback;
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

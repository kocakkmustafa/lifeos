import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/storage/hive_service.dart';

class DeviceIdService {
  DeviceIdService._();

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
  );
  static const _key = 'lifeos_device_id';
  static const _uuid = Uuid();
  static String? _cachedId;

  /// Test seam: a hook awaited in place of the secure-storage write, so a
  /// suite can land a concurrent write inside that suspension deterministically.
  /// Without it the read-await-write hazard below is only reachable by luck,
  /// which is how it survived four reviews.
  @visibleForTesting
  static Future<void> Function()? debugBeforeHivePersist;

  @visibleForTesting
  static void debugResetCacheForTesting() => _cachedId = null;

  static Future<String> getOrCreateDeviceId() async {
    // Return cached value if available
    if (_cachedId != null && _cachedId!.isNotEmpty) return _cachedId!;

    // Try FlutterSecureStorage first
    try {
      final existing = await _storage.read(key: _key);
      if (existing != null && existing.isNotEmpty) {
        _cachedId = existing;
        return existing;
      }
    } catch (e) {
      debugPrint('SecureStorage read failed, falling back to Hive: $e');
    }

    // Fallback: read from Hive meta
    final meta = HiveService.readAppMeta() ?? {};
    final hiveId = meta['deviceId']?.toString();
    if (hiveId != null && hiveId.isNotEmpty) {
      _cachedId = hiveId;
      return hiveId;
    }

    // Generate new ID
    final id = _uuid.v4();
    _cachedId = id;

    // Try to persist to secure storage
    try {
      await _storage.write(key: _key, value: id);
    } catch (e) {
      debugPrint('SecureStorage write failed, persisting to Hive: $e');
    }

    if (debugBeforeHivePersist != null) await debugBeforeHivePersist!();

    // Always persist to Hive as backup.
    //
    // RE-READ, do not reuse `meta` from above. It was captured before the
    // secure-storage round-trip, and spreading that snapshot back puts the
    // pre-suspension map — including app_meta['scopes'], where every account's
    // entitlement now lives — over whatever was written while we waited.
    // Reached on first launch after install, the same launch BootScreen runs
    // the legacy-entitlement adoption on, via SyncService.startBackground
    // inside main()'s unawaited Supabase init. Fourth instance of this class in
    // LIFEOS-P0-05 and the only live-reachable one; found by the R2 reviewer
    // scanning lib/ for read→write pairs with an await between them.
    await HiveService.writeAppMeta({
      ...?HiveService.readAppMeta(),
      'deviceId': id,
    });

    return id;
  }
}

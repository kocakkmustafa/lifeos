import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

import 'package:lifeos/core/storage/hive_service.dart';

class DeviceIdService {
  DeviceIdService._();

  static const _storage = FlutterSecureStorage();
  static const _key = 'lifeos_device_id';
  static const _uuid = Uuid();
  static String? _cachedId;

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

    // Always persist to Hive as backup
    await HiveService.writeAppMeta({
      ...meta,
      'deviceId': id,
    });

    return id;
  }
}

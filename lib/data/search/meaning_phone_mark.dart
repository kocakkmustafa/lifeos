/// L2-190 — a random mark of this phone. The meaning consent names the phone
/// it was given on, so a record that came from another phone (a transfer, a
/// restored backup, a server) is asked for again.
///
/// Kept in the secure store of this device only (first unlock, this device:
/// not in a keychain backup). `DeviceIdService` is not used for this: its id
/// also lies in `app_meta`, which moves with a transfer.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:uuid/uuid.dart';

abstract final class MeaningPhoneMark {
  static const String storageKey = 'meaning_phone_mark';

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  static final ValueNotifier<String?> _mark = ValueNotifier(null);
  static bool _loaded = false;
  static Future<void>? _loading;

  /// Told when the mark is known, or made.
  static Listenable get changes => _mark;

  /// The mark, or null: this phone has none, or it is not read yet. The first
  /// call starts the reading; one that failed is tried again by the next.
  static String? current() {
    if (!_loaded) unawaited(load());
    return _mark.value;
  }

  /// Reads the mark, once; makes none. Never throws.
  static Future<void> load() => _loaded
      ? Future.value()
      : _loading ??= _load().whenComplete(() => _loading = null);

  static Future<void> _load() async {
    try {
      final stored = await _read();
      // [ensure] was faster.
      if (_loaded) return;
      _loaded = true;
      _mark.value = stored;
    } catch (e) {
      debugPrint('MeaningPhoneMark: not read: ${e.runtimeType}');
    }
  }

  /// The mark, made now when this phone has none. Throws when the secure
  /// store does not hold it.
  static Future<String> ensure() async {
    var mark = await _read();
    if (mark == null) {
      await _storage.write(key: storageKey, value: const Uuid().v4());
      mark = await _read();
      if (mark == null) throw StateError('phone mark not stored');
    }
    _loaded = true;
    return _mark.value = mark;
  }

  static Future<String?> _read() async {
    final v = await _storage.read(key: storageKey);
    return v == null || v.isEmpty ? null : v;
  }

  /// A new process in a test.
  @visibleForTesting
  static void debugReset() {
    _loaded = false;
    _loading = null;
    _mark.value = null;
  }
}

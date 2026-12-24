/// L2-151 — one random key per owner for the ids of file rows
/// (requests/L2-151.md section 11). Kept in the secure store of this device
/// only (first unlock, this device: not in a keychain backup), erased with the
/// account by the wipe of the secure store. The key never goes into a log, a
/// backup or an export.
library;

import 'dart:convert';
import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'package:lifeos/domain/sources/source_types.dart';

/// Name of the owner's key in the secure store.
String sourceRowKeyName(String ownerRef) =>
    'lifeos_source_row_key.${base64Url.encode(utf8.encode(ownerRef))}';

/// The two calls of the secure store this file needs (a fake in tests).
abstract interface class SourceKeyStore {
  Future<String?> read(String name);
  Future<void> write(String name, String value);
}

class _PlatformKeyStore implements SourceKeyStore {
  const _PlatformKeyStore();

  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  @override
  Future<String?> read(String name) => _storage.read(key: name);

  @override
  Future<void> write(String name, String value) =>
      _storage.write(key: name, value: value);
}

class SecureSourceRowKeys implements SourceRowKeys {
  SecureSourceRowKeys({SourceKeyStore? store, Random? random})
    : _store = store ?? const _PlatformKeyStore(),
      _random = random ?? Random.secure();

  final SourceKeyStore _store;
  final Random _random;
  final _pending = <String, Future<List<int>>>{};

  @override
  Future<List<int>> keyFor(String ownerRef) {
    if (ownerRef.isEmpty) {
      return Future.error(ArgumentError('a file row key needs an owner'));
    }
    // Two reads at once for one owner make one key, not two.
    return _pending[ownerRef] ??= _load(ownerRef).whenComplete(() {
      _pending.remove(ownerRef);
    });
  }

  Future<List<int>> _load(String ownerRef) async {
    final name = sourceRowKeyName(ownerRef);
    final stored = await _store.read(name);
    if (stored != null) {
      final bytes = _decode(stored);
      if (bytes != null) return bytes;
      // A damaged key counts as lost (section 11): a new key, old file rows
      // are no longer known, the doubles rule "likely" decides.
    }
    final key = [for (var i = 0; i < 32; i++) _random.nextInt(256)];
    await _store.write(name, base64.encode(key));
    // Read back: the key is used only when the store really holds it.
    final back = await _store.read(name);
    if (back == null || _decode(back) == null) {
      throw StateError('file row key not stored');
    }
    return _decode(back)!;
  }

  static List<int>? _decode(String s) {
    try {
      final b = base64.decode(s);
      return b.length == 32 ? b : null;
    } on FormatException {
      return null;
    }
  }
}

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// LIFE-142: pakete giren iki ham anahtar ailesi.
///
/// Adlar güvenli depodaki adlarla BİREBİR aynıdır (`encryption_key_manager`
/// ve `hive_encryption_service`), böylece yeni telefona aynı adlarla yazılır.
/// Android'de `read()` Keystore'dan çözülmüş ham metni verir; yeni cihazda
/// `write()` yeni Keystore anahtarıyla yeniden sarar.
class TransferKeysException implements Exception {
  const TransferKeysException(this.reason);
  final String reason;

  @override
  String toString() => 'TransferKeysException($reason)';
}

/// Güvenli depoya erişim: yalnız taşıma ailesi adları.
abstract interface class TransferKeyStore {
  /// Yalnız taşıma ailesine ait kayıtlar (başka anahtar dönmez).
  Future<Map<String, String>> readTransferKeys();
  Future<String?> read(String name);
  Future<void> write(String name, String value);
  Future<void> delete(String name);
}

class SecureTransferKeyStore implements TransferKeyStore {
  const SecureTransferKeyStore([
    this._storage = const FlutterSecureStorage(
      aOptions: AndroidOptions(resetOnError: false),
    ),
  ]);
  final FlutterSecureStorage _storage;

  @override
  Future<Map<String, String>> readTransferKeys() async {
    final all = await _storage.readAll();
    return {
      for (final e in all.entries)
        if (TransferKeys.isTransferKeyName(e.key)) e.key: e.value,
    };
  }

  @override
  Future<String?> read(String name) => _storage.read(key: name);

  @override
  Future<void> write(String name, String value) =>
      _storage.write(key: name, value: value);

  @override
  Future<void> delete(String name) => _storage.delete(key: name);
}

final class TransferKeys {
  TransferKeys._(Map<String, String> values)
    : values = Map.unmodifiable(values);

  static const String activeIdName = 'lifeos_db_active_key_id';
  static const String dbKeyPrefix = 'lifeos_db_key_';
  static const String hiveKeyName = 'lifeos_hive_encryption_key';
  static const String entryName = 'keys.json';

  static final RegExp _id = RegExp(r'^[A-Za-z0-9]{1,32}$');
  static final RegExp _dbKeyValue = RegExp(r'^[A-Za-z0-9_\-=]{16,128}$');

  final Map<String, String> values;

  static bool isTransferKeyName(String name) =>
      name == activeIdName ||
      name == hiveKeyName ||
      (name.startsWith(dbKeyPrefix) &&
          _id.hasMatch(name.substring(dbKeyPrefix.length)));

  String get activeId => values[activeIdName]!;
  String get activeDbKey => values['$dbKeyPrefix$activeId']!;
  Uint8List get hiveKeyBytes =>
      Uint8List.fromList(base64Url.decode(values[hiveKeyName]!));

  /// Güvenli depodan okunmuş kayıtlardan eksiksiz bir küme kurar; eksik ya da
  /// bozuksa [TransferKeysException] (anahtarsız veri taşınmaz).
  static TransferKeys fromStore(Map<String, String> stored) => _validated({
    for (final e in stored.entries)
      if (isTransferKeyName(e.key)) e.key: e.value,
  });

  static TransferKeys _validated(Map<String, String> v) {
    final activeId = v[activeIdName];
    if (activeId == null || !_id.hasMatch(activeId)) {
      throw const TransferKeysException('active id');
    }
    for (final e in v.entries) {
      if (e.key == activeIdName) continue;
      if (e.key == hiveKeyName) {
        final Uint8List decoded;
        try {
          decoded = base64Url.decode(e.value);
        } on FormatException {
          throw const TransferKeysException('hive key');
        }
        if (decoded.length != 32) throw const TransferKeysException('hive key');
      } else if (!_dbKeyValue.hasMatch(e.value)) {
        throw const TransferKeysException('db key');
      }
    }
    if (!v.containsKey('$dbKeyPrefix$activeId')) {
      throw const TransferKeysException('active db key');
    }
    if (!v.containsKey(hiveKeyName)) {
      throw const TransferKeysException('hive key');
    }
    return TransferKeys._(v);
  }

  /// `keys.json` (düz; yalnız paketin ŞİFRELİ gövdesinde taşınır).
  Uint8List toBytes() {
    final sorted = Map.fromEntries(
      values.entries.toList()..sort((a, b) => a.key.compareTo(b.key)),
    );
    return Uint8List.fromList(utf8.encode(jsonEncode(sorted)));
  }

  static TransferKeys parse(Uint8List bytes) {
    final Object? decoded;
    try {
      decoded = jsonDecode(utf8.decode(bytes));
    } on FormatException {
      throw const TransferKeysException('json');
    }
    if (decoded is! Map<String, dynamic>) {
      throw const TransferKeysException('shape');
    }
    final map = <String, String>{};
    for (final e in decoded.entries) {
      final value = e.value;
      if (value is! String || !isTransferKeyName(e.key)) {
        throw const TransferKeysException('entry');
      }
      map[e.key] = value;
    }
    return _validated(map);
  }

  @override
  String toString() => 'TransferKeys(<redacted>)';
}

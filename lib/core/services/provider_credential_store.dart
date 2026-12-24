import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class ProviderSecureStorageDriver {
  Future<String?> readRaw(String key);
  Future<void> writeRaw(String key, String value);
  Future<void> deleteRaw(String key);
  Future<Map<String, String>> readAllRaw();
}

abstract interface class ProviderSecureStorage {
  Future<String?> read(String suffix);
  Future<void> write(String suffix, String value);
  Future<void> delete(String suffix);
  Future<Map<String, String>> readAll();
}

enum ProviderId { huggingFace, coinGecko, finnhub }

final class ProviderSecret {
  ProviderSecret._(this._value);

  final String _value;

  static ProviderSecret parse(ProviderId provider, String raw) {
    final value = raw.trim();
    if (value.length < 12 || value.contains(RegExp(r'\s'))) {
      throw const FormatException('invalid provider credential');
    }
    return ProviderSecret._(value);
  }

  T use<T>(T Function(String value) action) => action(_value);

  @override
  String toString() => 'ProviderSecret(<redacted>)';
}

final class ProviderCredentialUnavailable implements Exception {
  const ProviderCredentialUnavailable(this.reason);

  final String reason;

  @override
  String toString() => 'ProviderCredentialUnavailable($reason)';
}

final class ProviderSecureStorageUnavailable implements Exception {
  const ProviderSecureStorageUnavailable(this.operation);

  final String operation;

  @override
  String toString() => 'ProviderSecureStorageUnavailable($operation)';
}

final class FlutterSecureStorageDriver implements ProviderSecureStorageDriver {
  FlutterSecureStorageDriver(this._delegate);

  final FlutterSecureStorage _delegate;

  static const androidOptions = AndroidOptions(
    resetOnError: false,
    storageNamespace: 'lifeos.provider_credential.v1',
  );
  static const iosOptions = IOSOptions(
    accessibility: KeychainAccessibility.first_unlock_this_device,
  );

  factory FlutterSecureStorageDriver.platform() => FlutterSecureStorageDriver(
    const FlutterSecureStorage(aOptions: androidOptions, iOptions: iosOptions),
  );

  @override
  Future<String?> readRaw(String key) => _delegate.read(key: key);

  @override
  Future<void> writeRaw(String key, String value) =>
      _delegate.write(key: key, value: value);

  @override
  Future<void> deleteRaw(String key) => _delegate.delete(key: key);

  @override
  Future<Map<String, String>> readAllRaw() => _delegate.readAll();
}

final class NamespacedProviderSecureStorage implements ProviderSecureStorage {
  NamespacedProviderSecureStorage(this._driver);

  static const namespace = 'lifeos.provider_credential.v1.';
  final ProviderSecureStorageDriver _driver;

  String _key(String suffix) => '$namespace$suffix';

  Future<T> _typed<T>(String operation, Future<T> Function() body) async {
    try {
      return await body();
    } on ProviderSecureStorageUnavailable {
      rethrow;
    } catch (_) {
      throw ProviderSecureStorageUnavailable(operation);
    }
  }

  @override
  Future<String?> read(String suffix) =>
      _typed('read', () => _driver.readRaw(_key(suffix)));

  @override
  Future<void> write(String suffix, String value) =>
      _typed('write', () => _driver.writeRaw(_key(suffix), value));

  @override
  Future<void> delete(String suffix) =>
      _typed('delete', () => _driver.deleteRaw(_key(suffix)));

  @override
  Future<Map<String, String>> readAll() => _typed('readAll', () async {
    final all = await _driver.readAllRaw();
    return Map.unmodifiable({
      for (final entry in all.entries)
        if (entry.key.startsWith(namespace))
          entry.key.substring(namespace.length): entry.value,
    });
  });
}

final class SecureProviderCredentialStore {
  SecureProviderCredentialStore({required this._storage});

  final ProviderSecureStorage _storage;

  String _prefix(ProviderId provider) => '${provider.name}.';
  String _generation(ProviderId provider, int generation) =>
      '${_prefix(provider)}generation.$generation';
  String _active(ProviderId provider) =>
      '${_prefix(provider)}active_generation';
  String _revoked(ProviderId provider) => '${_prefix(provider)}runtime_revoked';
  String _verifiedAt(ProviderId provider) =>
      '${_prefix(provider)}last_verified_at';
  String _binding(ProviderId provider) => '${_prefix(provider)}account_binding';
  String _stagedBinding(ProviderId provider, int generation) =>
      '${_prefix(provider)}staged_binding.$generation';

  Future<void> _writeReadback(String key, String value) async {
    await _storage.write(key, value);
    if (await _storage.read(key) != value) {
      throw const ProviderSecureStorageUnavailable('writeReadback');
    }
  }

  Future<int> nextGeneration(ProviderId provider) async {
    final prefix = '${_prefix(provider)}generation.';
    final generations = (await _storage.readAll()).keys
        .where((key) => key.startsWith(prefix))
        .map((key) => int.tryParse(key.substring(prefix.length)))
        .whereType<int>();
    return generations.isEmpty ? 1 : generations.reduce(max) + 1;
  }

  Future<void> stage(
    ProviderId provider,
    int generation,
    ProviderSecret secret,
    String accountBinding,
  ) async {
    if (generation < 1) {
      throw const ProviderCredentialUnavailable('invalidGeneration');
    }
    if (accountBinding.isEmpty) {
      throw const ProviderCredentialUnavailable('bindingMissing');
    }
    await secret.use(
      (value) => _writeReadback(_generation(provider, generation), value),
    );
    try {
      await _writeReadback(
        _stagedBinding(provider, generation),
        accountBinding,
      );
    } catch (_) {
      await deleteGeneration(provider, generation);
      rethrow;
    }
  }

  Future<void> deleteGeneration(ProviderId provider, int generation) async {
    for (final key in [
      _generation(provider, generation),
      _stagedBinding(provider, generation),
    ]) {
      await _storage.delete(key);
      if (await _storage.read(key) != null) {
        throw const ProviderSecureStorageUnavailable('deleteReadback');
      }
    }
  }

  Future<(int, ProviderSecret)?> readStagedForBinding(
    ProviderId provider,
    String accountBinding,
  ) async {
    final prefix = '${_prefix(provider)}staged_binding.';
    final all = await _storage.readAll();
    final matches = all.entries
        .where(
          (entry) =>
              entry.key.startsWith(prefix) && entry.value == accountBinding,
        )
        .toList();
    if (matches.length > 1) {
      throw const ProviderCredentialUnavailable('multipleStagedGenerations');
    }
    if (matches.isEmpty) return null;
    final generation = int.tryParse(
      matches.single.key.substring(prefix.length),
    );
    if (generation == null || generation < 1) {
      throw const ProviderCredentialUnavailable('corruptStagedGeneration');
    }
    final raw = all[_generation(provider, generation)];
    if (raw == null) {
      throw const ProviderCredentialUnavailable('stagedSecretMissing');
    }
    try {
      return (generation, ProviderSecret.parse(provider, raw));
    } on FormatException {
      throw const ProviderCredentialUnavailable('corruptStagedSecret');
    }
  }

  Future<void> discardStagedForBinding(
    ProviderId provider,
    String accountBinding,
  ) async {
    final staged = await readStagedForBinding(provider, accountBinding);
    if (staged != null) await deleteGeneration(provider, staged.$1);
  }

  Future<void> deleteOtherGenerations(ProviderId provider, int keep) async {
    final prefix = '${_prefix(provider)}generation.';
    final obsolete = (await _storage.readAll()).keys
        .where((key) {
          if (!key.startsWith(prefix)) return false;
          return int.tryParse(key.substring(prefix.length)) != keep;
        })
        .map((key) => int.parse(key.substring(prefix.length)))
        .toList(growable: false);
    for (final generation in obsolete) {
      await deleteGeneration(provider, generation);
    }
    final stagedPrefix = '${_prefix(provider)}staged_binding.';
    final remaining = (await _storage.readAll()).keys.where((key) {
      if (key.startsWith(prefix)) {
        return int.tryParse(key.substring(prefix.length)) != keep;
      }
      if (key.startsWith(stagedPrefix)) {
        return int.tryParse(key.substring(stagedPrefix.length)) != keep;
      }
      return false;
    });
    if (remaining.isNotEmpty) {
      throw const ProviderSecureStorageUnavailable('obsoleteDeleteReadback');
    }
  }

  Future<void> activate(
    ProviderId provider,
    int generation,
    DateTime verifiedAt,
    String accountBinding,
  ) async {
    if (await _storage.read(_generation(provider, generation)) == null) {
      throw const ProviderCredentialUnavailable('stageMissing');
    }
    if (await _storage.read(_stagedBinding(provider, generation)) !=
        accountBinding) {
      throw const ProviderCredentialUnavailable('stagedBindingMismatch');
    }
    final before = await _storage.read(_binding(provider));
    if (before != null && before != accountBinding) {
      // L2-121: the marker still names the other owner's key. It goes first,
      // so that a stop in between never puts that key under this binding.
      await _storage.delete(_active(provider));
      if (await _storage.read(_active(provider)) != null) {
        throw const ProviderSecureStorageUnavailable('activeDeleteReadback');
      }
    }
    await _writeReadback(_binding(provider), accountBinding);
    await _writeReadback(
      _verifiedAt(provider),
      verifiedAt.toUtc().toIso8601String(),
    );
    await _storage.delete(_stagedBinding(provider, generation));
    if (await _storage.read(_stagedBinding(provider, generation)) != null) {
      throw const ProviderSecureStorageUnavailable(
        'stagedBindingDeleteReadback',
      );
    }
    await _writeReadback(_active(provider), '$generation');
  }

  Future<void> setRuntimeRevoked(ProviderId provider) =>
      _writeReadback(_revoked(provider), 'true');

  Future<bool> isRuntimeRevoked(ProviderId provider) async {
    final value = await _storage.read(_revoked(provider));
    if (value == null) return false;
    if (value == 'true') return true;
    throw const ProviderCredentialUnavailable('corruptRevocation');
  }

  Future<void> clearRuntimeRevoked(ProviderId provider) async {
    await _storage.delete(_revoked(provider));
    if (await _storage.read(_revoked(provider)) != null) {
      throw const ProviderSecureStorageUnavailable('revokeClearReadback');
    }
  }

  Future<String?> readAccountBinding(ProviderId provider) =>
      _storage.read(_binding(provider));

  Future<bool> hasAnyGeneration(ProviderId provider) async =>
      (await _storage.readAll()).keys.any(
        (key) => key.startsWith('${_prefix(provider)}generation.'),
      );

  Future<DateTime?> readLastVerifiedAt(ProviderId provider) async {
    final raw = await _storage.read(_verifiedAt(provider));
    return raw == null ? null : DateTime.tryParse(raw)?.toUtc();
  }

  Future<ProviderSecret> resolveActive(ProviderId provider) async {
    final marker = await _storage.read(_active(provider));
    final generation = marker == null ? null : int.tryParse(marker);
    if (generation == null || generation < 1) {
      throw const ProviderCredentialUnavailable('activeMissing');
    }
    final value = await _storage.read(_generation(provider, generation));
    if (value == null) {
      throw const ProviderCredentialUnavailable('generationMissing');
    }
    return ProviderSecret.parse(provider, value);
  }

  Future<void> deleteGenerationsAndMarkers(ProviderId provider) async {
    final prefix = _prefix(provider);
    final deletable = (await _storage.readAll()).keys.where(
      (key) =>
          key.startsWith('${prefix}generation.') ||
          key.startsWith('${prefix}staged_binding.') ||
          key == _active(provider) ||
          key == _verifiedAt(provider),
    );
    for (final key in deletable.toList(growable: false)) {
      await _storage.delete(key);
    }
    final remaining = (await _storage.readAll()).keys.where(
      (key) =>
          key.startsWith('${prefix}generation.') ||
          key.startsWith('${prefix}staged_binding.') ||
          key == _active(provider) ||
          key == _verifiedAt(provider),
    );
    if (remaining.isNotEmpty) {
      throw const ProviderSecureStorageUnavailable('providerDeleteReadback');
    }
  }

  Future<void> deleteAccountBinding(ProviderId provider) async {
    await _storage.delete(_binding(provider));
    if (await _storage.read(_binding(provider)) != null) {
      throw const ProviderSecureStorageUnavailable('bindingDeleteReadback');
    }
  }
}

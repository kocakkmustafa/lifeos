import 'dart:async';

import 'package:uuid/uuid.dart';

import 'package:lifeos/core/services/provider_credential_store.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';

enum ProviderCredentialStateKind {
  notConfigured,
  storedUnverified,
  activeVerified,
  revokedLocally,
  storageUnavailable,
}

class ProviderCredentialState {
  const ProviderCredentialState(
    this.provider,
    this.kind, {
    this.lastVerifiedAt,
  });

  final ProviderId provider;
  final ProviderCredentialStateKind kind;
  final DateTime? lastVerifiedAt;
}

abstract interface class ProviderCredentialVerifier {
  Future<void> verify(ProviderId provider, ProviderSecret secret);
}

final class ProviderVerificationRejected implements Exception {
  const ProviderVerificationRejected(this.reason);
  final String reason;
  @override
  String toString() => 'ProviderVerificationRejected($reason)';
}

enum ProviderVerificationFailureKind {
  invalidCredential,
  rateLimited,
  transportUnavailable,
  serverUnavailable,
}

final class ProviderVerificationFailure implements Exception {
  const ProviderVerificationFailure(this.kind);
  final ProviderVerificationFailureKind kind;
  @override
  String toString() => 'ProviderVerificationFailure(${kind.name})';
}

final class ProviderHttpRequest {
  const ProviderHttpRequest(this.uri, this.headers);
  final Uri uri;
  final Map<String, String> headers;
}

final class ProviderHttpResponse {
  const ProviderHttpResponse(this.statusCode);
  final int statusCode;
}

typedef ProviderHttpSend =
    Future<ProviderHttpResponse> Function(ProviderHttpRequest request);

enum ProviderDeletionPhase {
  localDeny,
  runtimeRevoke,
  secureRemoval,
  bindingRemoval,
  complete,
}

class ProviderDeletionReceipt {
  const ProviderDeletionReceipt({
    required this.provider,
    required this.localDenyDurable,
    required this.runtimeDenied,
    required this.secureBytesRemoved,
    required this.bindingRemoved,
    required this.retryFrom,
  });

  final ProviderId provider;
  final bool localDenyDurable;
  final bool runtimeDenied;
  final bool secureBytesRemoved;
  final bool bindingRemoved;
  final ProviderDeletionPhase retryFrom;

  bool get complete =>
      localDenyDurable &&
      runtimeDenied &&
      secureBytesRemoved &&
      bindingRemoved &&
      retryFrom == ProviderDeletionPhase.complete;
}

abstract interface class ProviderBindingLedger {
  Future<String?> readCurrentBinding();
  Future<void> writeCurrentBinding(String? value);
  Future<bool> readDenied(ProviderId provider);
  Future<void> writeDenied(ProviderId provider, bool denied);
}

final class HiveProviderBindingLedger implements ProviderBindingLedger {
  const HiveProviderBindingLedger();

  // YENİ-10g: iki anahtar da şifreli `app_meta_personal` kutusunda.
  static const _bindingKey = 'providerCredentialAccountBinding';
  static const _deniedKey = 'providerCredentialDenied';

  /// L2-121: a key belongs to the account that entered it. The server can end
  /// a session without the app's own sign-out, which would delete the keys; the
  /// next account on this phone must not use them, and the first one finds its
  /// keys again. One binding per account; [_unowned] holds a binding from
  /// before this rule or from a signed-out person (then stored as plain text).
  static const _unowned = '';

  static Map<String, String> _bindings() {
    final value = PersonalMetaBox.read()[_bindingKey];
    return {
      if (value is String && value.isNotEmpty) _unowned: value,
      if (value is Map)
        for (final MapEntry(:key, :value) in value.entries)
          if (key is String && value is String && value.isNotEmpty) key: value,
    };
  }

  static Future<void> _write(Map<String, String> bindings) => bindings.isEmpty
      ? PersonalMetaBox.remove(_bindingKey)
      : PersonalMetaBox.write({
          _bindingKey: bindings.length == 1 && bindings.containsKey(_unowned)
              ? bindings[_unowned]
              : bindings,
        });

  /// The binding of the signed-in account. The first account to look takes an
  /// unowned one over.
  @override
  Future<String?> readCurrentBinding() async {
    try {
      final account = ScopeService.currentUserId();
      final bindings = _bindings();
      final own = bindings[account ?? _unowned];
      if (own != null || account == null) return own;
      final unowned = bindings.remove(_unowned);
      if (unowned == null) return null;
      await _write({...bindings, account: unowned});
      return unowned;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeCurrentBinding(String? value) async {
    final bindings = _bindings();
    final account = ScopeService.currentUserId() ?? _unowned;
    if (value == null) {
      bindings.remove(account);
    } else {
      bindings[account] = value;
    }
    await _write(bindings);
  }

  @override
  Future<bool> readDenied(ProviderId provider) async {
    try {
      final denied = PersonalMetaBox.read()[_deniedKey];
      return denied is Map && denied[provider.name] == true;
    } catch (_) {
      return true;
    }
  }

  @override
  Future<void> writeDenied(ProviderId provider, bool denied) {
    final current = Map<String, dynamic>.from(
      (PersonalMetaBox.read()[_deniedKey] as Map?) ?? const {},
    );
    current[provider.name] = denied;
    return PersonalMetaBox.write({_deniedKey: current});
  }
}

final class ProviderBindingUnavailable implements Exception {
  const ProviderBindingUnavailable(this.operation);
  final String operation;
  @override
  String toString() => 'ProviderBindingUnavailable($operation)';
}

final class ProviderCredentialService {
  ProviderCredentialService({
    required this._store,
    required this._ledger,
    required this._verifier,
    DateTime Function()? clock,
    String Function()? bindingFactory,
  }) : _clock = clock ?? DateTime.now,
       _bindingFactory = bindingFactory ?? const Uuid().v4;

  final SecureProviderCredentialStore _store;
  final ProviderBindingLedger _ledger;
  final ProviderCredentialVerifier _verifier;
  final DateTime Function() _clock;
  final String Function() _bindingFactory;
  Future<void> _tail = Future<void>.value();

  Future<T> _serialized<T>(Future<T> Function() action) {
    final result = Completer<T>();
    _tail = _tail.catchError((Object _) {}).then((_) async {
      try {
        result.complete(await action());
      } catch (error, stack) {
        result.completeError(error, stack);
      }
    });
    return result.future;
  }

  Future<String> _currentOrNewBinding() async {
    final current = await _ledger.readCurrentBinding();
    if (current != null && current.isNotEmpty) return current;
    final created = _bindingFactory();
    await _ledger.writeCurrentBinding(created);
    if (await _ledger.readCurrentBinding() != created) {
      throw const ProviderBindingUnavailable('bindingWriteReadback');
    }
    return created;
  }

  Future<ProviderCredentialState> importUnverified(
    ProviderId provider,
    String raw,
  ) => _serialized(() async {
    final binding = await _currentOrNewBinding();
    final previous = await _store.readStagedForBinding(provider, binding);
    if (previous != null) {
      // Retire the previous staged value before writing its replacement. A
      // deletion failure therefore leaves the prior durable value intact and
      // prevents a second staged generation from being created.
      await _store.deleteGeneration(provider, previous.$1);
    }
    final generation = await _store.nextGeneration(provider);
    await _store.stage(
      provider,
      generation,
      ProviderSecret.parse(provider, raw),
      binding,
    );
    return ProviderCredentialState(
      provider,
      ProviderCredentialStateKind.storedUnverified,
    );
  });

  Future<void> replaceAndVerify(ProviderId provider, String raw) =>
      _serialized(() async {
        final binding = await _currentOrNewBinding();
        final generation = await _store.nextGeneration(provider);
        final secret = ProviderSecret.parse(provider, raw);
        await _store.stage(provider, generation, secret, binding);
        try {
          await _verifier.verify(provider, secret);
        } on ProviderVerificationRejected {
          await _store.deleteGeneration(provider, generation);
          rethrow;
        } on ProviderVerificationFailure catch (error) {
          if (error.kind == ProviderVerificationFailureKind.invalidCredential) {
            await _store.deleteGeneration(provider, generation);
          }
          rethrow;
        }
        await _store.activate(provider, generation, _clock().toUtc(), binding);
        await _store.clearRuntimeRevoked(provider);
        await _ledger.writeDenied(provider, false);
        if (await _ledger.readDenied(provider)) {
          throw const ProviderBindingUnavailable('denyClearReadback');
        }
        await _store.deleteOtherGenerations(provider, generation);
      });

  Future<void> verifyStaged(ProviderId provider) => _serialized(() async {
    final binding = await _ledger.readCurrentBinding();
    if (binding == null || binding.isEmpty) {
      throw const ProviderCredentialUnavailable('bindingMissing');
    }
    final staged = await _store.readStagedForBinding(provider, binding);
    if (staged == null) {
      throw const ProviderCredentialUnavailable('stagedMissing');
    }
    try {
      await _verifier.verify(provider, staged.$2);
    } on ProviderVerificationRejected {
      await _store.deleteGeneration(provider, staged.$1);
      rethrow;
    } on ProviderVerificationFailure catch (error) {
      if (error.kind == ProviderVerificationFailureKind.invalidCredential) {
        await _store.deleteGeneration(provider, staged.$1);
      }
      rethrow;
    }
    await _store.activate(provider, staged.$1, _clock().toUtc(), binding);
    await _store.clearRuntimeRevoked(provider);
    await _ledger.writeDenied(provider, false);
    if (await _ledger.readDenied(provider)) {
      throw const ProviderBindingUnavailable('denyClearReadback');
    }
    await _store.deleteOtherGenerations(provider, staged.$1);
  });

  Future<void> discardUnverified(ProviderId provider) => _serialized(() async {
    final binding = await _ledger.readCurrentBinding();
    if (binding == null || binding.isEmpty) {
      throw const ProviderCredentialUnavailable('bindingMissing');
    }
    await _store.discardStagedForBinding(provider, binding);
  });

  Future<ProviderSecret> resolve(ProviderId provider) => _serialized(() async {
    bool denied;
    try {
      denied = await _ledger.readDenied(provider);
    } catch (_) {
      throw const ProviderCredentialUnavailable('denyLedgerUnavailable');
    }
    if (denied) {
      throw const ProviderCredentialUnavailable('revokedLocally');
    }
    if (await _store.isRuntimeRevoked(provider)) {
      throw const ProviderCredentialUnavailable('runtimeRevoked');
    }
    final localBinding = await _ledger.readCurrentBinding();
    final secureBinding = await _store.readAccountBinding(provider);
    if (localBinding == null ||
        secureBinding == null ||
        localBinding != secureBinding) {
      throw const ProviderCredentialUnavailable('quarantined');
    }
    return _store.resolveActive(provider);
  });

  Future<ProviderCredentialState> readState(ProviderId provider) => _serialized(
    () async {
      try {
        if (await _ledger.readDenied(provider) ||
            await _store.isRuntimeRevoked(provider)) {
          return ProviderCredentialState(
            provider,
            ProviderCredentialStateKind.revokedLocally,
          );
        }
        final localBinding = await _ledger.readCurrentBinding();
        final secureBinding = await _store.readAccountBinding(provider);
        if (localBinding == null || localBinding.isEmpty) {
          return ProviderCredentialState(
            provider,
            await _store.hasAnyGeneration(provider)
                ? ProviderCredentialStateKind.revokedLocally
                : ProviderCredentialStateKind.notConfigured,
          );
        }
        if (secureBinding == localBinding) {
          try {
            await _store.resolveActive(provider);
            return ProviderCredentialState(
              provider,
              ProviderCredentialStateKind.activeVerified,
              lastVerifiedAt: await _store.readLastVerifiedAt(provider),
            );
          } on ProviderCredentialUnavailable {
            // A same-binding staged generation may still be verified.
          }
        }
        if (await _store.readStagedForBinding(provider, localBinding) != null) {
          return ProviderCredentialState(
            provider,
            ProviderCredentialStateKind.storedUnverified,
          );
        }
        return ProviderCredentialState(
          provider,
          await _store.hasAnyGeneration(provider)
              ? ProviderCredentialStateKind.revokedLocally
              : ProviderCredentialStateKind.notConfigured,
        );
      } on ProviderSecureStorageUnavailable {
        return ProviderCredentialState(
          provider,
          ProviderCredentialStateKind.storageUnavailable,
        );
      } on ProviderCredentialUnavailable {
        return ProviderCredentialState(
          provider,
          await _store.hasAnyGeneration(provider)
              ? ProviderCredentialStateKind.revokedLocally
              : ProviderCredentialStateKind.notConfigured,
        );
      }
    },
  );

  ProviderDeletionReceipt _receipt(
    ProviderId provider, {
    required bool local,
    required bool runtime,
    required bool secure,
    required bool binding,
    required ProviderDeletionPhase retryFrom,
  }) => ProviderDeletionReceipt(
    provider: provider,
    localDenyDurable: local,
    runtimeDenied: runtime,
    secureBytesRemoved: secure,
    bindingRemoved: binding,
    retryFrom: retryFrom,
  );

  Future<ProviderDeletionReceipt> delete(ProviderId provider) =>
      _serialized(() async {
        try {
          await _ledger.writeDenied(provider, true);
          if (!await _ledger.readDenied(provider)) {
            return _receipt(
              provider,
              local: false,
              runtime: false,
              secure: false,
              binding: false,
              retryFrom: ProviderDeletionPhase.localDeny,
            );
          }
        } catch (_) {
          return _receipt(
            provider,
            local: false,
            runtime: false,
            secure: false,
            binding: false,
            retryFrom: ProviderDeletionPhase.localDeny,
          );
        }
        try {
          await _store.setRuntimeRevoked(provider);
          if (!await _store.isRuntimeRevoked(provider)) {
            return _receipt(
              provider,
              local: true,
              runtime: false,
              secure: false,
              binding: false,
              retryFrom: ProviderDeletionPhase.runtimeRevoke,
            );
          }
        } catch (_) {
          return _receipt(
            provider,
            local: true,
            runtime: false,
            secure: false,
            binding: false,
            retryFrom: ProviderDeletionPhase.runtimeRevoke,
          );
        }
        try {
          await _store.deleteGenerationsAndMarkers(provider);
        } catch (_) {
          return _receipt(
            provider,
            local: true,
            runtime: true,
            secure: false,
            binding: false,
            retryFrom: ProviderDeletionPhase.secureRemoval,
          );
        }
        try {
          await _store.deleteAccountBinding(provider);
        } catch (_) {
          return _receipt(
            provider,
            local: true,
            runtime: true,
            secure: true,
            binding: false,
            retryFrom: ProviderDeletionPhase.bindingRemoval,
          );
        }
        return _receipt(
          provider,
          local: true,
          runtime: true,
          secure: true,
          binding: true,
          retryFrom: ProviderDeletionPhase.complete,
        );
      });
}

final class HttpProviderCredentialVerifier
    implements ProviderCredentialVerifier {
  HttpProviderCredentialVerifier({
    required this._send,
    this._timeout = const Duration(seconds: 8),
  });

  final ProviderHttpSend _send;
  final Duration _timeout;

  Never _reject(ProviderVerificationFailureKind kind) =>
      throw ProviderVerificationFailure(kind);

  @override
  Future<void> verify(ProviderId provider, ProviderSecret secret) async {
    if (provider == ProviderId.finnhub) {
      throw const ProviderVerificationRejected(
        'safe header authentication not verified',
      );
    }
    final request = secret.use(
      (value) => switch (provider) {
        ProviderId.huggingFace => ProviderHttpRequest(
          Uri.https('huggingface.co', '/api/whoami-v2'),
          {'authorization': 'Bearer $value'},
        ),
        ProviderId.coinGecko => ProviderHttpRequest(
          Uri.https('api.coingecko.com', '/api/v3/simple/price', {
            'ids': 'bitcoin',
            'vs_currencies': 'usd',
          }),
          {'x-cg-demo-api-key': value},
        ),
        ProviderId.finnhub => throw StateError('guarded above'),
      },
    );
    ProviderHttpResponse response;
    try {
      response = await _send(request).timeout(_timeout);
    } on TimeoutException {
      _reject(ProviderVerificationFailureKind.transportUnavailable);
    } catch (_) {
      _reject(ProviderVerificationFailureKind.transportUnavailable);
    }
    final status = response.statusCode;
    if (status >= 200 && status < 300) return;
    if (status == 401 || status == 403) {
      _reject(ProviderVerificationFailureKind.invalidCredential);
    }
    if (status == 429) {
      _reject(ProviderVerificationFailureKind.rateLimited);
    }
    if (status >= 500) {
      _reject(ProviderVerificationFailureKind.serverUnavailable);
    }
    _reject(ProviderVerificationFailureKind.invalidCredential);
  }
}

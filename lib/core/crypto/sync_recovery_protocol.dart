import 'dart:convert';

import 'package:cryptography/cryptography.dart';

import 'package:lifeos/core/crypto/sync_recovery_kit.dart';

enum SyncRecoveryProofKind { pairedDevice, offlineKit, authenticatedSession }

final class SyncRecoveryRejected implements Exception {
  const SyncRecoveryRejected();

  @override
  String toString() => 'SyncRecoveryRejected';
}

final class SyncRecoveryProof {
  const SyncRecoveryProof._(this.kind, this._sharedSecret, this._kit);

  factory SyncRecoveryProof.pairedDevice(SecretKey sharedSecret) =>
      SyncRecoveryProof._(
        SyncRecoveryProofKind.pairedDevice,
        sharedSecret,
        null,
      );

  factory SyncRecoveryProof.offlineKit(SyncRecoveryKit kit) =>
      SyncRecoveryProof._(SyncRecoveryProofKind.offlineKit, null, kit);

  factory SyncRecoveryProof.authenticatedSession() => const SyncRecoveryProof._(
    SyncRecoveryProofKind.authenticatedSession,
    null,
    null,
  );

  final SyncRecoveryProofKind kind;
  final SecretKey? _sharedSecret;
  final SyncRecoveryKit? _kit;

  @override
  String toString() => 'SyncRecoveryProof(${kind.name}, <redacted>)';
}

final class SyncRecoveryContext {
  const SyncRecoveryContext({
    required this.accountBinding,
    required this.sourceDeviceId,
    required this.recipientDeviceId,
    required this.generation,
    required this.keyVersion,
    required this.sessionId,
    required this.recipientPublicKeyDigest,
    required this.expiresAt,
  });

  final String accountBinding;
  final String sourceDeviceId;
  final String recipientDeviceId;
  final int generation;
  final int keyVersion;
  final String sessionId;
  final String recipientPublicKeyDigest;
  final DateTime expiresAt;

  List<int> aad(SyncRecoveryProofKind kind) => utf8.encode(
    jsonEncode({
      'protocol': 'lifeos.option-c.local.v1',
      'accountBinding': accountBinding,
      'sourceDeviceId': sourceDeviceId,
      'recipientDeviceId': recipientDeviceId,
      'generation': generation,
      'keyVersion': keyVersion,
      'sessionId': sessionId,
      'recipientPublicKeyDigest': recipientPublicKeyDigest,
      'expiresAt': expiresAt.toUtc().toIso8601String(),
      'proofKind': kind.name,
    }),
  );

  SyncRecoveryContext copyWith({
    String? accountBinding,
    String? sourceDeviceId,
    String? recipientDeviceId,
    int? generation,
    int? keyVersion,
    String? sessionId,
    String? recipientPublicKeyDigest,
    DateTime? expiresAt,
  }) => SyncRecoveryContext(
    accountBinding: accountBinding ?? this.accountBinding,
    sourceDeviceId: sourceDeviceId ?? this.sourceDeviceId,
    recipientDeviceId: recipientDeviceId ?? this.recipientDeviceId,
    generation: generation ?? this.generation,
    keyVersion: keyVersion ?? this.keyVersion,
    sessionId: sessionId ?? this.sessionId,
    recipientPublicKeyDigest:
        recipientPublicKeyDigest ?? this.recipientPublicKeyDigest,
    expiresAt: expiresAt ?? this.expiresAt,
  );
}

final class SyncRecoveryWrapper {
  const SyncRecoveryWrapper({
    required this.context,
    required this.proofKind,
    required this.nonce,
    required this.cipherText,
    required this.mac,
  });

  final SyncRecoveryContext context;
  final SyncRecoveryProofKind proofKind;
  final List<int> nonce;
  final List<int> cipherText;
  final List<int> mac;

  SyncRecoveryWrapper copyWith({List<int>? cipherText}) => SyncRecoveryWrapper(
    context: context,
    proofKind: proofKind,
    nonce: nonce,
    cipherText: cipherText ?? this.cipherText,
    mac: mac,
  );
}

/// Local wrapping protocol. X25519 agreement is delegated to
/// [SyncDeviceKeyService]; this class uses only vetted HKDF and AES-GCM
/// primitives and does not claim a custom HPKE construction.
final class SyncRecoveryProtocol {
  final AesGcm _cipher = AesGcm.with256bits();
  final Hkdf _hkdf = Hkdf(hmac: Hmac.sha256(), outputLength: 32);

  Future<SyncRecoveryWrapper> wrapRootKey({
    required SecretKey rootKey,
    required SyncRecoveryProof proof,
    required SyncRecoveryContext context,
    required DateTime now,
  }) async {
    _validateBoundary(proof, context, now);
    try {
      final key = await _deriveWrappingKey(proof, context);
      final box = await _cipher.encrypt(
        await rootKey.extractBytes(),
        secretKey: key,
        aad: context.aad(proof.kind),
      );
      return SyncRecoveryWrapper(
        context: context,
        proofKind: proof.kind,
        nonce: List<int>.unmodifiable(box.nonce),
        cipherText: List<int>.unmodifiable(box.cipherText),
        mac: List<int>.unmodifiable(box.mac.bytes),
      );
    } catch (_) {
      throw const SyncRecoveryRejected();
    }
  }

  Future<SecretKey> unwrapRootKey({
    required SyncRecoveryWrapper wrapper,
    required SyncRecoveryProof proof,
    required SyncRecoveryContext expectedContext,
    required DateTime now,
  }) async {
    _validateBoundary(proof, expectedContext, now);
    try {
      if (wrapper.proofKind != proof.kind ||
          !_sameContext(wrapper.context, expectedContext)) {
        throw const SyncRecoveryRejected();
      }
      final key = await _deriveWrappingKey(proof, expectedContext);
      final clear = await _cipher.decrypt(
        SecretBox(
          wrapper.cipherText,
          nonce: wrapper.nonce,
          mac: Mac(wrapper.mac),
        ),
        secretKey: key,
        aad: expectedContext.aad(proof.kind),
      );
      if (clear.length != 32) throw const SyncRecoveryRejected();
      return SecretKey(clear);
    } catch (_) {
      throw const SyncRecoveryRejected();
    }
  }

  void _validateBoundary(
    SyncRecoveryProof proof,
    SyncRecoveryContext context,
    DateTime now,
  ) {
    if (proof.kind == SyncRecoveryProofKind.authenticatedSession ||
        !now.isBefore(context.expiresAt) ||
        context.generation < 1 ||
        context.keyVersion < 1 ||
        // A zero byte separates the parts of salt and info.
        [
          context.accountBinding,
          context.sourceDeviceId,
          context.recipientDeviceId,
          context.sessionId,
          context.recipientPublicKeyDigest,
        ].any((part) => part.contains('\u0000'))) {
      throw const SyncRecoveryRejected();
    }
  }

  Future<SecretKey> _deriveWrappingKey(
    SyncRecoveryProof proof,
    SyncRecoveryContext context,
  ) async {
    final SecretKey input;
    switch (proof.kind) {
      case SyncRecoveryProofKind.pairedDevice:
        input = proof._sharedSecret!;
      case SyncRecoveryProofKind.offlineKit:
        input = (await proof._kit!.derive(
          accountBinding: context.accountBinding,
          generation: context.generation,
        )).wrappingKey;
      case SyncRecoveryProofKind.authenticatedSession:
        throw const SyncRecoveryRejected();
    }
    return _hkdf.deriveKey(
      secretKey: input,
      nonce: utf8.encode(
        'lifeos.option-c.protocol.v1\u0000${context.accountBinding}\u0000${context.generation}',
      ),
      info: utf8.encode(
        'root-wrap\u0000${context.sessionId}\u0000${context.recipientPublicKeyDigest}',
      ),
    );
  }

  bool _sameContext(SyncRecoveryContext a, SyncRecoveryContext b) =>
      a.accountBinding == b.accountBinding &&
      a.sourceDeviceId == b.sourceDeviceId &&
      a.recipientDeviceId == b.recipientDeviceId &&
      a.generation == b.generation &&
      a.keyVersion == b.keyVersion &&
      a.sessionId == b.sessionId &&
      a.recipientPublicKeyDigest == b.recipientPublicKeyDigest &&
      a.expiresAt.toUtc() == b.expiresAt.toUtc();
}

import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/crypto/sync_envelope.dart';

/// HMAC(HMAC(00..1f, 'lifeos/sync/content-hash/v1'), 'entry|entry-1|{"a":1}'),
/// computed outside this app.
const _known =
    '8b9818d1fabcedf6256cbafadfc616e66b98f9399f7b8bd7c1903e4d08e2108b';

void main() {
  final algorithm = AesGcm.with256bits();
  Future<SecretKey> newKey() => algorithm.newSecretKey();

  SyncRecordContext ctx({
    String userId = 'user-1',
    String recordType = 'entry',
    String id = 'entry-1',
    int schemaVersion = 1,
    int keyVersion = 1,
    DateTime? updatedAt,
  }) {
    return SyncRecordContext(
      userId: userId,
      recordType: recordType,
      id: id,
      schemaVersion: schemaVersion,
      keyVersion: keyVersion,
      updatedAt: updatedAt ?? DateTime.utc(2026, 8, 19, 12, 0, 0),
    );
  }

  const payload = <String, dynamic>{
    'valueNum': 42.5,
    'note': 'kahve',
    'occurredAt': '2026-08-19T09:00:00.000Z',
  };

  group('SyncEnvelope round-trip', () {
    test('decrypt(encrypt(payload)) returns the original payload', () async {
      final key = await newKey();
      final context = ctx();
      final envelope = await SyncEnvelope.encrypt(
        payload: payload,
        key: key,
        context: context,
      );
      final decrypted = await envelope.decrypt(key: key, context: context);
      expect(decrypted, equals(payload));
    });

    test('round-trips empty and nested payloads', () async {
      final key = await newKey();
      final context = ctx();
      final nested = <String, dynamic>{
        'meta': {
          'source': 'quick_add',
          'tags': <String>['a', 'b'],
        },
        'value': null,
      };
      final envelope = await SyncEnvelope.encrypt(
        payload: nested,
        key: key,
        context: context,
      );
      final decrypted = await envelope.decrypt(key: key, context: context);
      expect(decrypted, equals(nested));
    });
  });

  group('SyncEnvelope nonce uniqueness', () {
    test(
      'two encryptions of the same payload use different nonces and ciphertexts',
      () async {
        final key = await newKey();
        final context = ctx();
        final a = await SyncEnvelope.encrypt(
          payload: payload,
          key: key,
          context: context,
        );
        final b = await SyncEnvelope.encrypt(
          payload: payload,
          key: key,
          context: context,
        );
        expect(a.nonceB64, isNot(equals(b.nonceB64)));
        expect(a.ciphertextB64, isNot(equals(b.ciphertextB64)));
        // but both still decrypt to the same original payload
        expect(await a.decrypt(key: key, context: context), equals(payload));
        expect(await b.decrypt(key: key, context: context), equals(payload));
      },
    );
  });

  group('SyncEnvelope AAD tamper', () {
    test('decrypting with a different record id fails', () async {
      final key = await newKey();
      final sealed = ctx(id: 'entry-1');
      final envelope = await SyncEnvelope.encrypt(
        payload: payload,
        key: key,
        context: sealed,
      );
      final tampered = ctx(id: 'entry-2');
      expect(
        () => envelope.decrypt(key: key, context: tampered),
        throwsA(isA<SyncEnvelopeException>()),
      );
    });

    test('decrypting with a different updatedAt fails', () async {
      final key = await newKey();
      final sealed = ctx(updatedAt: DateTime.utc(2026, 8, 19, 12, 0, 0));
      final envelope = await SyncEnvelope.encrypt(
        payload: payload,
        key: key,
        context: sealed,
      );
      final tampered = ctx(updatedAt: DateTime.utc(2026, 8, 19, 12, 0, 1));
      expect(
        () => envelope.decrypt(key: key, context: tampered),
        throwsA(isA<SyncEnvelopeException>()),
      );
    });

    test('decrypting with a different userId fails', () async {
      final key = await newKey();
      final sealed = ctx(userId: 'user-1');
      final envelope = await SyncEnvelope.encrypt(
        payload: payload,
        key: key,
        context: sealed,
      );
      final tampered = ctx(userId: 'user-2');
      expect(
        () => envelope.decrypt(key: key, context: tampered),
        throwsA(isA<SyncEnvelopeException>()),
      );
    });

    test('decrypting with a different recordType fails', () async {
      final key = await newKey();
      final sealed = ctx(recordType: 'entry');
      final envelope = await SyncEnvelope.encrypt(
        payload: payload,
        key: key,
        context: sealed,
      );
      final tampered = ctx(recordType: 'tombstone');
      expect(
        () => envelope.decrypt(key: key, context: tampered),
        throwsA(isA<SyncEnvelopeException>()),
      );
    });
  });

  group('SyncEnvelope wrong key', () {
    test('decrypting with a different key fails', () async {
      final key = await newKey();
      final wrongKey = await newKey();
      final context = ctx();
      final envelope = await SyncEnvelope.encrypt(
        payload: payload,
        key: key,
        context: context,
      );
      expect(
        () => envelope.decrypt(key: wrongKey, context: context),
        throwsA(isA<SyncEnvelopeException>()),
      );
    });
  });

  group('SyncEnvelope schema version', () {
    test('decrypting with a mismatched schemaVersion fails', () async {
      final key = await newKey();
      final sealed = ctx(schemaVersion: 1);
      final envelope = await SyncEnvelope.encrypt(
        payload: payload,
        key: key,
        context: sealed,
      );
      final mismatched = ctx(schemaVersion: 2);
      expect(
        () => envelope.decrypt(key: key, context: mismatched),
        throwsA(isA<SyncEnvelopeException>()),
      );
    });

    test('decrypting with a mismatched keyVersion fails', () async {
      final key = await newKey();
      final sealed = ctx(keyVersion: 1);
      final envelope = await SyncEnvelope.encrypt(
        payload: payload,
        key: key,
        context: sealed,
      );
      final mismatched = ctx(keyVersion: 2);
      expect(
        () => envelope.decrypt(key: key, context: mismatched),
        throwsA(isA<SyncEnvelopeException>()),
      );
    });
  });

  group('SyncEnvelope corrupted ciphertext', () {
    test(
      'a flipped byte near the auth tag fails instead of returning garbage',
      () async {
        final key = await newKey();
        final context = ctx();
        final envelope = await SyncEnvelope.encrypt(
          payload: payload,
          key: key,
          context: context,
        );
        final corrupted = SyncEnvelope(
          nonceB64: envelope.nonceB64,
          ciphertextB64: _flipOneChar(envelope.ciphertextB64),
          contentHash: envelope.contentHash,
        );
        expect(
          () => corrupted.decrypt(key: key, context: context),
          throwsA(isA<SyncEnvelopeException>()),
        );
      },
    );

    test(
      'a truncated ciphertext fails cleanly (no crash, no garbage payload)',
      () async {
        final key = await newKey();
        final context = ctx();
        final envelope = await SyncEnvelope.encrypt(
          payload: payload,
          key: key,
          context: context,
        );
        final corrupted = SyncEnvelope(
          nonceB64: envelope.nonceB64,
          ciphertextB64: envelope.ciphertextB64.substring(0, 4),
          contentHash: envelope.contentHash,
        );
        expect(
          () => corrupted.decrypt(key: key, context: context),
          throwsA(isA<SyncEnvelopeException>()),
        );
      },
    );

    test('a malformed (non-base64) ciphertext fails cleanly', () async {
      final key = await newKey();
      final context = ctx();
      final envelope = await SyncEnvelope.encrypt(
        payload: payload,
        key: key,
        context: context,
      );
      final corrupted = SyncEnvelope(
        nonceB64: envelope.nonceB64,
        ciphertextB64: 'not-valid-base64!!!',
        contentHash: envelope.contentHash,
      );
      expect(
        () => corrupted.decrypt(key: key, context: context),
        throwsA(isA<SyncEnvelopeException>()),
      );
    });

    test('a corrupted nonce fails cleanly', () async {
      final key = await newKey();
      final context = ctx();
      final envelope = await SyncEnvelope.encrypt(
        payload: payload,
        key: key,
        context: context,
      );
      final corrupted = SyncEnvelope(
        nonceB64: _flipOneChar(envelope.nonceB64),
        ciphertextB64: envelope.ciphertextB64,
        contentHash: envelope.contentHash,
      );
      expect(
        () => corrupted.decrypt(key: key, context: context),
        throwsA(isA<SyncEnvelopeException>()),
      );
    });
  });

  group('SyncEnvelope.hashPayload (versions compared on the phone)', () {
    test('is deterministic regardless of map insertion order', () {
      final a = {'b': 2, 'a': 1};
      final b = {'a': 1, 'b': 2};
      expect(SyncEnvelope.hashPayload(a), equals(SyncEnvelope.hashPayload(b)));
    });

    test('differs when payload content differs', () {
      expect(
        SyncEnvelope.hashPayload({'a': 1}),
        isNot(equals(SyncEnvelope.hashPayload({'a': 2}))),
      );
    });
  });

  group('content_hash of a row', () {
    Future<String> sent(
      SecretKey key, {
      Map<String, dynamic> content = payload,
      SyncRecordContext? context,
    }) async => (await SyncEnvelope.encrypt(
      payload: content,
      key: key,
      context: context ?? ctx(),
    )).contentHash;

    test('two accounts give different values for the same content, and none '
        'is a hash of the content alone', () async {
      final a = await newKey(), b = await newKey();
      final values = {await sent(a), await sent(b)};
      expect(values, hasLength(2));
      expect(values, isNot(contains(SyncEnvelope.hashPayload(payload))));
    });

    test('two devices of an account give the same value, whatever the time, '
        'the author or the order of the fields', () async {
      final key = await newKey();
      final copy = SecretKey(await key.extractBytes());
      final other = Map.fromEntries(payload.entries.toList().reversed);
      expect(
        await sent(key),
        await sent(
          copy,
          content: other,
          context: ctx(updatedAt: DateTime.utc(2027)),
        ),
      );
    });

    test('the same content of another record, another kind or a changed one '
        'gives another value', () async {
      final key = await newKey();
      final values = [
        await sent(key),
        await sent(key, context: ctx(id: 'entry-2')),
        await sent(key, context: ctx(recordType: 'tracker')),
        await sent(key, content: {...payload, 'note': 'su'}),
      ];
      expect(values.toSet(), hasLength(values.length));
    });

    test('is this value for a known key: another app has to give it too', () {
      final key = SecretKey(List.generate(32, (i) => i));
      expect(sent(key, content: const {'a': 1}), completion(_known));
    });

    test('is not the encryption key at work: the key of the value is derived '
        'with a label of its own', () async {
      final bytes = List.generate(32, (i) => i);
      final direct = Hmac.sha256().calculateMac(
        utf8.encode('entry|entry-1|{"a":1}'),
        secretKey: SecretKey(bytes),
      );
      final hex = [
        for (final b in (await direct).bytes)
          b.toRadixString(16).padLeft(2, '0'),
      ].join();
      expect(await sent(SecretKey(bytes), content: const {'a': 1}), isNot(hex));
    });
  });
}

/// Flips one non-padding base64 character so the decoded bytes differ from
/// the original while the string stays valid, decodable base64.
String _flipOneChar(String base64Str) {
  final chars = base64Str.split('');
  for (var i = chars.length - 1; i >= 0; i--) {
    if (chars[i] != '=') {
      chars[i] = chars[i] == 'A' ? 'B' : 'A';
      return chars.join();
    }
  }
  throw StateError('no non-padding character found to flip');
}

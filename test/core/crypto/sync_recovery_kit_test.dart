import 'dart:convert';

import 'package:crypto/crypto.dart' as digest;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/crypto/sync_recovery_kit.dart';

String _base64UrlNoPadding(List<int> bytes) =>
    base64UrlEncode(bytes).replaceAll('=', '');

String _envelopeFor(List<int> secret) {
  final checksum = digest.sha256.convert([
    ...utf8.encode('lifeos.option-c.recovery-kit.v1\u0000'),
    ...secret,
  ]).bytes;
  return 'lifeos-rk.v1.${_base64UrlNoPadding(secret)}.'
      '${_base64UrlNoPadding(checksum)}';
}

void main() {
  test(
    'KR-SUP-P1-01 generated kit has at least 128 bits of random entropy',
    () async {
      final first = SyncRecoveryKit.generate();
      final second = SyncRecoveryKit.generate();
      expect(first.byteLength, greaterThanOrEqualTo(16));
      expect(first.encoded, isNot(second.encoded));
      expect(SyncRecoveryKit.parse(first.encoded).encoded, first.encoded);
    },
  );

  test(
    'human passwords, malformed and short kits are rejected generically',
    () {
      for (final value in ['correct horse battery staple', 'abc', 'YWJj']) {
        expect(
          () => SyncRecoveryKit.parse(value),
          throwsA(isA<SyncRecoveryKitInvalid>()),
        );
      }
      expect(
        () => SyncRecoveryKit.parse('correct horse battery staple'),
        throwsA(
          isA<SyncRecoveryKitInvalid>().having(
            (error) => error.toString(),
            'no oracle',
            equals('SyncRecoveryKitInvalid'),
          ),
        ),
      );
    },
  );

  test('F1 strict envelope validates integrity and canonical round trip', () {
    final kit = SyncRecoveryKit.generate();
    final encoded = kit.encoded;
    final parts = encoded.split('.');

    expect(parts, hasLength(4));
    expect(parts.take(2), ['lifeos-rk', 'v1']);
    expect(encoded, isNot(contains('=')));
    expect(SyncRecoveryKit.parse(encoded).encoded, encoded);

    final corruptedChecksum = [
      ...parts.take(3),
      '${parts[3].substring(0, parts[3].length - 1)}'
          '${parts[3].endsWith('A') ? 'B' : 'A'}',
    ].join('.');
    expect(
      () => SyncRecoveryKit.parse(corruptedChecksum),
      throwsA(isA<SyncRecoveryKitInvalid>()),
    );
  });

  test('F1 rejects legacy, non-canonical, weak and malformed material', () {
    final valid = SyncRecoveryKit.generate().encoded;
    final secret = valid.split('.')[2];
    final rejected = <String>[
      secret,
      '$valid=',
      ' $valid',
      valid.toUpperCase(),
      _envelopeFor(List<int>.filled(32, 0)),
      _envelopeFor(List<int>.filled(32, 0x41)),
      _envelopeFor(utf8.encode('passwordpasswordpasswordpassword')),
      _envelopeFor(List<int>.generate(31, (index) => index + 1)),
      'lifeos-rk.v1.not_base64.not_a_checksum',
      'lifeos-rk.v2.$secret.${valid.split('.')[3]}',
    ];

    for (final value in rejected) {
      expect(
        () => SyncRecoveryKit.parse(value),
        throwsA(
          isA<SyncRecoveryKitInvalid>().having(
            (error) => error.toString(),
            'generic no-oracle error',
            'SyncRecoveryKitInvalid',
          ),
        ),
        reason: 'must reject without classifying the invalid input',
      );
    }
  });

  test(
    'KR-SUP-P1-02 HKDF separates wrapping locator and confirmation contexts',
    () async {
      final material = await SyncRecoveryKit.generate().derive(
        accountBinding: 'account-a',
        generation: 4,
      );
      final wrapping = await material.wrappingKey.extractBytes();
      expect(wrapping, isNot(material.locator));
      expect(wrapping, isNot(material.confirmation));
      expect(material.locator, isNot(material.confirmation));
      expect(material.toString(), isNot(contains(material.locator.join())));
    },
  );
}

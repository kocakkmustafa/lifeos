import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/crypto/human_code.dart';
import 'package:lifeos/core/transfer/transfer_code.dart';

// LIFE-186: İnsan Kodu v1 ortak vektörleri. Rust eşi aynı dosyayı okur
// (rust/crate/src/human_code/tests.rs).
HumanCodeKind _kind(String name) =>
    HumanCodeKind.values.firstWhere((k) => k.domainKind == name);

Uint8List _hex(String hex) => Uint8List.fromList([
  for (var i = 0; i < hex.length; i += 2)
    int.parse(hex.substring(i, i + 2), radix: 16),
]);

void main() {
  final vectors =
      jsonDecode(
            File('test/fixtures/human_code/vectors.json').readAsStringSync(),
          )
          as Map<String, dynamic>;
  final valid = (vectors['valid'] as List).cast<Map<String, dynamic>>();
  final invalid = (vectors['invalid'] as List).cast<Map<String, dynamic>>();

  test('vector file has the expected counts', () {
    expect(valid, hasLength(6));
    expect(invalid, hasLength(16));
  });

  test('valid vectors encode exactly and parse back (and tolerant inputs)', () {
    for (final v in valid) {
      final kind = _kind(v['kind'] as String);
      final bytes = _hex(v['bytesHex'] as String);
      final code = v['code'] as String;
      expect(HumanCode.encode(kind, bytes), code);
      expect(HumanCode.parse(kind, code), bytes);
      for (final variant in (v['accepts'] as List).cast<String>()) {
        expect(HumanCode.parse(kind, variant), bytes, reason: variant);
      }
    }
  });

  test(
    'invalid vectors are rejected (bad checksum, prefix, length, symbol)',
    () {
      for (final v in invalid) {
        final kind = _kind(v['kind'] as String);
        expect(
          HumanCode.parse(kind, v['input'] as String),
          isNull,
          reason: v['why'] as String,
        );
      }
    },
  );

  test('TC1 output is identical to the existing TransferCode', () {
    for (final v in valid.where((v) => v['kind'] == 'transfer')) {
      final bytes = _hex(v['bytesHex'] as String);
      expect(
        HumanCode.encode(HumanCodeKind.transfer, bytes),
        TransferCode.encode(bytes),
      );
    }
  });

  test('TransferCode.parse agrees with the shared vectors (TC1)', () {
    for (final v in valid.where((v) => v['kind'] == 'transfer')) {
      final bytes = _hex(v['bytesHex'] as String);
      expect(TransferCode.parse(v['code'] as String), bytes);
      for (final variant in (v['accepts'] as List).cast<String>()) {
        expect(TransferCode.parse(variant), bytes, reason: variant);
      }
    }
    for (final v in invalid.where((v) => v['kind'] == 'transfer')) {
      expect(
        TransferCode.parse(v['input'] as String),
        isNull,
        reason: v['why'] as String,
      );
    }
  });

  test('RecoveryCode wraps RK1 and rejects wrong length on encode', () {
    final bytes = _hex('000102030405060708090a0b0c0d0e0f');
    expect(RecoveryCode.encode(bytes), startsWith('RK1-'));
    expect(RecoveryCode.parse(RecoveryCode.encode(bytes)), bytes);
    expect(() => RecoveryCode.encode(Uint8List(15)), throwsArgumentError);
  });

  test('1000 wrong attempts do not lock out the right code', () {
    final bytes = _hex('000102030405060708090a0b0c0d0e0f');
    final good = RecoveryCode.encode(bytes);
    for (var i = 0; i < 1000; i++) {
      expect(
        RecoveryCode.parse('RK1-0000-0000-0000-0000-0000-0000-0000-0000'),
        isNull,
      );
    }
    expect(RecoveryCode.parse(good), bytes);
  });
}

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as digest;
import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/crypto/human_code.dart';
import 'package:lifeos/core/crypto/sync_recovery_kit.dart';
import 'package:lifeos/core/crypto/sync_recovery_protocol.dart';
import 'package:lifeos/core/transfer/transfer_code.dart';
import 'package:lifeos/core/transfer/transfer_format.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';
import 'package:lifeos/features/transfer/transfer_actions.dart';

// L2-122: fixed examples of docs/crypto/rk1-tc1-formats.md. The files are never
// written anew to make a test pass: a red test here means that a code or a file
// people already hold would no longer open.
Map<String, dynamic> _load(String name) =>
    jsonDecode(
          File('test/fixtures/crypto_formats/$name.json').readAsStringSync(),
        )
        as Map<String, dynamic>;

Uint8List _hex(Object? hex) {
  final text = hex! as String;
  return Uint8List.fromList([
    for (var i = 0; i < text.length; i += 2)
      int.parse(text.substring(i, i + 2), radix: 16),
  ]);
}

List<Map<String, dynamic>> _list(Object? value) =>
    (value! as List).cast<Map<String, dynamic>>();

SyncRecoveryContext _context(String account, Map<String, dynamic> w) =>
    SyncRecoveryContext(
      accountBinding: account,
      sourceDeviceId: w['sourceDeviceId'] as String,
      recipientDeviceId: w['recipientDeviceId'] as String,
      generation: w['generation'] as int,
      keyVersion: w['keyVersion'] as int,
      sessionId: w['sessionId'] as String,
      recipientPublicKeyDigest: w['recipientPublicKeyDigest'] as String,
      expiresAt: DateTime.parse(w['expiresAt'] as String),
    );

Future<List<int>> _unwrap(
  SyncRecoveryKit kit,
  String account,
  Map<String, dynamic> w, {
  Uint8List? nonce,
  Uint8List? cipherText,
  Uint8List? mac,
  SyncRecoveryContext? expected,
}) async {
  final context = _context(account, w);
  final root = await SyncRecoveryProtocol().unwrapRootKey(
    wrapper: SyncRecoveryWrapper(
      context: expected ?? context,
      proofKind: SyncRecoveryProofKind.offlineKit,
      nonce: nonce ?? _hex(w['nonceHex']),
      cipherText: cipherText ?? _hex(w['cipherTextHex']),
      mac: mac ?? _hex(w['macHex']),
    ),
    proof: SyncRecoveryProof.offlineKit(kit),
    expectedContext: expected ?? context,
    now: DateTime.utc(2026, 12, 23),
  );
  return root.extractBytes();
}

Uint8List _flip(Uint8List bytes, int at) =>
    Uint8List.fromList(bytes)..[at] ^= 1;

void main() {
  group('published standards', () {
    final standards = _load('standards');

    test('HKDF-SHA256 gives the results of RFC 5869', () async {
      for (final v in _list(standards['hkdfSha256'])) {
        final key =
            await Hkdf(
              hmac: Hmac.sha256(),
              outputLength: v['length'] as int,
            ).deriveKey(
              secretKey: SecretKey(_hex(v['ikm'])),
              nonce: _hex(v['salt']),
              info: _hex(v['info']),
            );
        expect(await key.extractBytes(), _hex(v['okm']), reason: '$v');
      }
    });

    test('AES-256-GCM gives the result of the published case', () async {
      for (final v in _list(standards['aes256Gcm'])) {
        final box = await AesGcm.with256bits().encrypt(
          _hex(v['P']),
          secretKey: SecretKey(_hex(v['K'])),
          nonce: _hex(v['IV']),
          aad: _hex(v['A']),
        );
        expect(box.cipherText, _hex(v['C']));
        expect(box.mac.bytes, _hex(v['T']));
      }
    });
  });

  test('refused codes open nothing, and only a later version says so', () {
    final refused = _list(_load('refused_codes_v1')['refused']);
    expect(refused, hasLength(58));
    for (final v in refused) {
      final kind = HumanCodeKind.values.byName(v['kind'] as String);
      final input = v['input'] as String;
      final why = '${v['kind']}: ${v['why']}';
      expect(HumanCode.parse(kind, input), isNull, reason: why);
      expect(HumanCode.looksNewer(kind, input), v['newer'], reason: why);
      if (kind == HumanCodeKind.transfer) {
        expect(TransferCode.parse(input), isNull, reason: why);
      } else {
        expect(
          () => SyncRecoveryKit.parseCode(input),
          throwsA(isA<SyncRecoveryKitInvalid>()),
          reason: why,
        );
      }
    }
  });

  test('a right code of this version is never called newer', () {
    final valid = _list(
      (jsonDecode(
            File('test/fixtures/human_code/vectors.json').readAsStringSync(),
          )
          as Map<String, dynamic>)['valid'],
    );
    for (final v in valid) {
      final kind = HumanCodeKind.values.byName(v['kind'] as String);
      expect(HumanCode.looksNewer(kind, v['code'] as String), isFalse);
    }
  });

  for (final (name, read) in [
    (
      'kit_written_by_1_6_1',
      (Map<String, dynamic> f) => SyncRecoveryKit.parse(f['kit'] as String),
    ),
    (
      'rk1_v1',
      (Map<String, dynamic> f) =>
          SyncRecoveryKit.parseCode(f['code'] as String),
    ),
  ]) {
    group(name, () {
      final file = _load(name);
      final account = file['accountBinding'] as String;
      final w = file['wrapper'] as Map<String, dynamic>;

      test('is read, spelled the same and derives the same keys', () async {
        final kit = read(file);
        expect(kit.encoded, file['kit'] ?? file['code']);
        for (final v in _list(file['derived'])) {
          final material = await kit.derive(
            accountBinding: account,
            generation: v['generation'] as int,
          );
          expect(
            digest.sha256
                .convert(await material.wrappingKey.extractBytes())
                .toString(),
            v['wrappingSha256'],
          );
          expect(material.locator, _hex(v['locatorHex']));
          expect(material.confirmation, _hex(v['confirmationHex']));
        }
      });

      test('opens the root key it closed', () async {
        expect(await _unwrap(read(file), account, w), _hex(w['rootKeyHex']));
      });

      test('refuses every changed byte, a cut and an empty content', () async {
        final kit = read(file);
        final refused = throwsA(isA<SyncRecoveryRejected>());
        final nonce = _hex(w['nonceHex']);
        final cipherText = _hex(w['cipherTextHex']);
        final mac = _hex(w['macHex']);
        for (var i = 0; i < nonce.length; i++) {
          await expectLater(
            _unwrap(kit, account, w, nonce: _flip(nonce, i)),
            refused,
          );
        }
        for (var i = 0; i < cipherText.length; i++) {
          await expectLater(
            _unwrap(kit, account, w, cipherText: _flip(cipherText, i)),
            refused,
          );
        }
        for (var i = 0; i < mac.length; i++) {
          await expectLater(
            _unwrap(kit, account, w, mac: _flip(mac, i)),
            refused,
          );
        }
        for (final length in [0, 1, 31]) {
          await expectLater(
            _unwrap(
              kit,
              account,
              w,
              cipherText: Uint8List.sublistView(cipherText, 0, length),
            ),
            refused,
          );
        }
        for (final length in [0, 4, 15]) {
          await expectLater(
            _unwrap(
              kit,
              account,
              w,
              mac: Uint8List.sublistView(mac, 0, length),
            ),
            refused,
          );
        }
      });

      test('refuses another code, account, generation and version', () async {
        final kit = read(file);
        final refused = throwsA(isA<SyncRecoveryRejected>());
        final context = _context(account, w);
        await expectLater(
          _unwrap(SyncRecoveryKit.generateCode(), account, w),
          refused,
        );
        await expectLater(
          _unwrap(SyncRecoveryKit.generate(), account, w),
          refused,
        );
        for (final other in [
          context.copyWith(accountBinding: 'someone-else'),
          context.copyWith(generation: 2),
          context.copyWith(keyVersion: 2),
          context.copyWith(recipientDeviceId: 'another-device'),
        ]) {
          await expectLater(_unwrap(kit, account, w, expected: other), refused);
        }
      });
    });
  }

  test('another kit of 1.6.1 does not open the wrapper', () async {
    final file = _load('kit_written_by_1_6_1');
    await expectLater(
      _unwrap(
        SyncRecoveryKit.parse(file['otherKit'] as String),
        file['accountBinding'] as String,
        file['wrapper'] as Map<String, dynamic>,
      ),
      throwsA(isA<SyncRecoveryRejected>()),
    );
  });

  test('a wrapper ends at its time; a kept code needs a far one', () async {
    final kit = SyncRecoveryKit.generateCode();
    final proof = SyncRecoveryProof.offlineKit(kit);
    final base = _context(
      'test-only-account',
      _load('rk1_v1')['wrapper'] as Map<String, dynamic>,
    );
    final protocol = SyncRecoveryProtocol();
    final rootKey = SecretKey(List<int>.generate(32, (i) => i));
    Future<List<int>> openAt(SyncRecoveryContext context, DateTime now) async {
      final wrapper = await protocol.wrapRootKey(
        rootKey: rootKey,
        proof: proof,
        context: context,
        now: DateTime.utc(2026, 12, 23),
      );
      final opened = await protocol.unwrapRootKey(
        wrapper: wrapper,
        proof: proof,
        expectedContext: context,
        now: now,
      );
      return opened.extractBytes();
    }

    final short = base.copyWith(expiresAt: DateTime.utc(2027));
    final refused = throwsA(isA<SyncRecoveryRejected>());
    expect(
      await openAt(short, DateTime.utc(2026, 12, 31, 23, 59, 59)),
      hasLength(32),
    );
    await expectLater(openAt(short, DateTime.utc(2027)), refused);
    final kept = base.copyWith(
      expiresAt: DateTime.utc(9999, 12, 31, 23, 59, 59),
    );
    expect(
      utf8.decode(kept.aad(proof.kind)),
      contains('9999-12-31T23:59:59.000Z'),
    );
    expect(await openAt(kept, DateTime.utc(2060)), hasLength(32));
    for (final bad in [
      base.copyWith(accountBinding: 'a\u0000b'),
      base.copyWith(sourceDeviceId: 'a\u0000b'),
      base.copyWith(recipientDeviceId: 'a\u0000b'),
      base.copyWith(sessionId: 'a\u0000b'),
      base.copyWith(recipientPublicKeyDigest: 'a\u0000b'),
    ]) {
      await expectLater(openAt(bad, DateTime.utc(2027)), refused);
    }
  });

  test('RK1 kits: new ones differ, a repeated byte is refused', () {
    final a = SyncRecoveryKit.generateCode();
    final b = SyncRecoveryKit.generateCode();
    expect(a.encoded, startsWith('RK1-'));
    expect(a.byteLength, 16);
    expect(a.encoded, isNot(b.encoded));
    expect(SyncRecoveryKit.parseCode(a.encoded).encoded, a.encoded);
    expect(a.toString(), isNot(contains('RK1')));
    for (final byte in [0, 255]) {
      expect(
        () => SyncRecoveryKit.parseCode(
          RecoveryCode.encode(List.filled(16, byte)),
        ),
        throwsA(isA<SyncRecoveryKitInvalid>()),
      );
    }
    // Neither reader takes the other spelling.
    expect(
      () => SyncRecoveryKit.parse(a.encoded),
      throwsA(isA<SyncRecoveryKitInvalid>()),
    );
  });

  group('package of TC1', () {
    final file = _load('tc1_package_v1');
    final code = _hex(file['codeBytesHex']);
    final package = base64Decode(file['packageBase64'] as String);
    late Directory root;

    setUp(() => root = Directory.systemTemp.createTempSync('l2_122_'));
    tearDown(() => root.deleteSync(recursive: true));

    TransferHeader header() {
      final h = file['header'] as Map<String, dynamic>;
      return TransferHeader(
        fmt: h['fmt'] as int,
        app: h['app'] as String,
        appVersion: h['appVersion'] as String,
        dbSchema: h['dbSchema'] as int,
        createdAt: h['createdAt'] as String,
        salt: _hex(h['saltHex']),
      );
    }

    Future<Uint8List> write(Map<String, List<int>> files) async {
      final out = File('${root.path}/new.lxt');
      await TransferFormat.write(
        destination: out,
        header: header(),
        code: code,
        entries: [
          for (final e in files.entries) TransferEntry.bytes(e.key, e.value),
        ],
      );
      return out.readAsBytesSync();
    }

    Future<StagedTransfer> stage(List<int> bytes, {List<int>? withCode}) {
      final input = File('${root.path}/in.lxt')..writeAsBytesSync(bytes);
      return TransferFormat.stage(
        package: input,
        code: withCode ?? code,
        stagingDir: Directory('${root.path}/staging'),
        maxDbSchema: 22,
      );
    }

    Future<void> refused(
      List<int> bytes,
      Object failure, {
      List<int>? withCode,
      String? reason,
    }) async {
      await expectLater(
        stage(bytes, withCode: withCode),
        throwsA(
          isA<TransferFormatException>().having(
            (e) => e.failure,
            'failure',
            failure,
          ),
        ),
        reason: reason,
      );
      final staging = Directory('${root.path}/staging');
      expect(
        staging.existsSync() ? staging.listSync() : const <Object>[],
        isEmpty,
        reason: 'half result: $reason',
      );
    }

    test('is read completely with the written code', () async {
      final staged = await stage(
        package,
        withCode: TransferCode.parse(file['code'] as String),
      );
      final files = _list(file['files']);
      expect(staged.entries.map((e) => e.name), files.map((f) => f['name']));
      for (final f in files) {
        expect(
          staged.fileOf(f['name'] as String).readAsBytesSync(),
          _hex(f['bytesHex']),
        );
      }
    });

    test('is still written byte for byte the same, also when large', () async {
      expect(
        await write({
          for (final f in _list(file['files']))
            f['name'] as String: _hex(f['bytesHex']),
        }),
        package,
      );
      final large = file['large'] as Map<String, dynamic>;
      final bytes = await write({
        for (final f in _list(large['files']))
          f['name'] as String: List.generate(f['size'] as int, (i) => i % 251),
      });
      expect(digest.sha256.convert(bytes).toString(), large['packageSha256']);
    });

    test('wrong code, empty file, every cut, every changed byte', () async {
      await refused(
        package,
        TransferFailure.wrongCodeOrCorrupted,
        withCode: _flip(code, 15),
      );
      for (var length = 0; length < package.length; length++) {
        await refused(
          Uint8List.sublistView(package, 0, length),
          isNotNull,
          reason: 'cut at $length',
        );
      }
      for (var i = 0; i < package.length; i++) {
        await refused(_flip(package, i), isNotNull, reason: 'byte $i');
      }
    });

    List<int> withHeader(Map<String, Object> fields) {
      final head = utf8.encode(jsonEncode(fields));
      final length = ByteData(4)..setUint32(0, head.length);
      return [
        ...TransferFormat.magic,
        ...length.buffer.asUint8List(),
        ...head,
        1,
        2,
        3,
      ];
    }

    final fields = <String, Object>{
      'app': 'lifeos',
      'appVersion': '9.0.0',
      'createdAt': '2030-01-01T00:00:00Z',
      'dbSchema': 22,
      'fmt': 2,
      'salt': base64Encode(List.filled(16, 7)),
    };

    test('a later version is named, also with fields we do not know', () async {
      await refused(withHeader(fields), TransferFailure.newerFormat);
      await refused(
        withHeader({...fields, 'kdf': 'later'}),
        TransferFailure.newerFormat,
      );
      await refused(
        withHeader({'app': 'lifeos', 'fmt': 3}),
        TransferFailure.newerFormat,
      );
    });

    test(
      'an unknown field in version 1, or another app, is not newer',
      () async {
        await refused(
          withHeader({...fields, 'fmt': 1, 'kdf': 'x'}),
          TransferFailure.malformedHeader,
        );
        await refused(
          withHeader({...fields, 'app': 'other', 'kdf': 'x'}),
          TransferFailure.malformedHeader,
        );
      },
    );

    test(
      'a code of a later version asks for the update, a typo does not',
      () async {
        final input = File('${root.path}/in.lxt')..writeAsBytesSync(package);
        const actions = RealTransferActions();
        for (final v in _list(
          _load('refused_codes_v1')['refused'],
        ).where((v) => v['kind'] == 'transfer')) {
          final result = actions.restore(input, v['input'] as String);
          if (v['newer'] as bool) {
            await expectLater(
              result,
              throwsA(
                isA<TransferRestoreException>().having(
                  (e) => e.packageFailure,
                  'packageFailure',
                  TransferFailure.newerFormat,
                ),
              ),
            );
          } else {
            expect(await result, isNull, reason: v['why'] as String);
          }
        }
      },
    );
  });
}

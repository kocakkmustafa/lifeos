import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/hive_service.dart';

void main() {
  late Directory fixture;
  final cipher = HiveAesCipher(List.generate(32, (i) => (i * 11 + 5) % 256));
  const expected = {'a': 'SYNTHETIC_MIGRATION_A', 'b': 'SYNTHETIC_MIGRATION_B'};
  setUp(() async {
    fixture = await Directory.systemTemp.createTemp('lifeos_migration_resume_');
    Hive.init(fixture.path);
    EncryptedBoxOpener.debugCipherProvider = () async => cipher;
  });
  tearDown(() async {
    await Hive.close();
    EncryptedBoxOpener.debugCipherProvider = null;
    await fixture.delete(recursive: true);
  });
  Future<void> stage(String name, Map<String, String> values) async {
    final box = await Hive.openBox<String>(
      '${name}__enc',
      encryptionCipher: cipher,
      crashRecovery: false,
    );
    await box.putAll(values);
    await box.flush();
    await box.close();
  }

  Future<void> phase(String name, Object value) async {
    final registry = await Hive.openBox('box_cipher_registry');
    await registry.put(name, value);
    await registry.flush();
  }

  Future<void> expectReopen(String name) async {
    final box = await EncryptedBoxOpener.open<String>(name);
    expect(box.toMap(), expected);
    await Hive.close();
    final again = await EncryptedBoxOpener.open<String>(name);
    expect(again.toMap(), expected);
    expect(await Hive.boxExists('${name}__enc'), isFalse);
  }

  test(
    'legacy crash after primary deletion resumes complete staging',
    () async {
      await stage('legacy', expected);
      await expectReopen('legacy');
    },
  );
  test('copying phase keeps intact plaintext over partial staging', () async {
    final plain = await Hive.openBox<String>('copying');
    await plain.putAll(expected);
    await plain.close();
    await stage('copying', {'a': expected['a']!});
    await phase('copying', 'copying');
    await expectReopen('copying');
  });
  test(
    'promoting phase restores complete stage over partial encrypted target',
    () async {
      await stage('promoting', expected);
      final partial = await Hive.openBox<String>(
        'promoting',
        encryptionCipher: cipher,
      );
      await partial.put('a', expected['a']!);
      await partial.close();
      await phase('promoting', 'promoting');
      await expectReopen('promoting');
    },
  );
  test('committed primary wins over stale staging', () async {
    await stage('committed', {'a': 'STALE'});
    final primary = await Hive.openBox<String>(
      'committed',
      encryptionCipher: cipher,
    );
    await primary.putAll(expected);
    await primary.close();
    await phase('committed', true);
    await expectReopen('committed');
  });
  for (final unavailable in [true, false]) {
    test(
      'pending stage with ${unavailable ? 'missing' : 'wrong'} key preserves bytes',
      () async {
        await stage('locked', expected);
        final file = File('${fixture.path}/locked__enc.hive');
        final before = await file.readAsBytes();
        EncryptedBoxOpener.debugCipherProvider = () async =>
            unavailable ? null : HiveAesCipher(List.filled(32, 99));
        await expectLater(
          EncryptedBoxOpener.open<String>('locked'),
          throwsA(anything),
        );
        expect(await file.readAsBytes(), before);
        expect(await Hive.boxExists('locked'), isFalse);
        EncryptedBoxOpener.debugCipherProvider = () async => cipher;
        await expectReopen('locked');
      },
    );
  }
  test(
    'legacy encrypted primary without ledger fails without truncation',
    () async {
      final primary = await Hive.openBox<String>(
        'unmarked',
        encryptionCipher: cipher,
      );
      await primary.putAll(expected);
      await primary.close();
      final file = File('${fixture.path}/unmarked.hive');
      final before = await file.readAsBytes();
      await expectLater(
        EncryptedBoxOpener.open<String>('unmarked'),
        throwsA(anything),
      );
      expect(await file.readAsBytes(), before);
      final direct = await Hive.openBox<String>(
        'unmarked',
        encryptionCipher: cipher,
        crashRecovery: false,
      );
      expect(direct.toMap(), expected);
    },
  );
  for (final pending in ['copying', 'promoting']) {
    test(
      'explicit full wipe clears $pending phase without resurrecting data',
      () async {
        await HiveService.initForTesting(fixture.path, cipher: cipher);
        await stage('wiped', expected);
        await phase('wiped', pending);
        await HiveService.clearAllUserData();
        expect(await Hive.boxExists('wiped__enc'), isFalse);
        final fresh = await EncryptedBoxOpener.open<String>('wiped');
        expect(fresh.isEmpty, isTrue);
        await fresh.put('new', 'SYNTHETIC_AFTER_WIPE');
        await fresh.close();
        expect((await EncryptedBoxOpener.open<String>('wiped')).toMap(), {
          'new': 'SYNTHETIC_AFTER_WIPE',
        });
      },
    );
    test('$pending missing files fail outside explicit wipe', () async {
      await phase('missing', pending);
      await expectLater(
        EncryptedBoxOpener.open<String>('missing'),
        throwsStateError,
      );
      expect(await Hive.boxExists('missing'), isFalse);
    });
  }

  test('corrupt registry fails without truncating ledger or staging', () async {
    await stage('ledger_locked', expected);
    await phase('ledger_locked', 'promoting');
    await Hive.close();
    final ledger = File('${fixture.path}/box_cipher_registry.hive');
    final bytes = await ledger.readAsBytes();
    bytes[bytes.length - 1] ^= 0xff;
    await ledger.writeAsBytes(bytes, flush: true);
    final staged = File('${fixture.path}/ledger_locked__enc.hive');
    final stageBytes = await staged.readAsBytes();
    await expectLater(
      EncryptedBoxOpener.open<String>('ledger_locked'),
      throwsA(anything),
    );
    expect(await ledger.readAsBytes(), bytes);
    expect(await staged.readAsBytes(), stageBytes);
    expect(await Hive.boxExists('ledger_locked'), isFalse);
  });

  test('concurrent opens share migration and preserve all records', () async {
    final plain = await Hive.openBox<String>('concurrent');
    await plain.putAll(expected);
    await plain.close();
    final boxes = await Future.wait(
      List.generate(6, (_) => EncryptedBoxOpener.open<String>('concurrent')),
    );
    expect(boxes.every((box) => identical(box, boxes.first)), isTrue);
    expect(boxes.first.toMap(), expected);
  });
}

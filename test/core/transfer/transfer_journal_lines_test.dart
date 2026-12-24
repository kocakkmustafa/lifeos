import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:sqlite3/sqlite3.dart';

import 'package:lifeos/core/database/sqlcipher_key_escape.dart';
import 'package:lifeos/core/transfer/transfer_code.dart';
import 'package:lifeos/core/transfer/transfer_export_service.dart';
import 'package:lifeos/core/transfer/transfer_keys.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';

// L2-050 · gratitude journal lines live only in the key store of the device
// (L2-026). They travel in the encrypted keys entry of the package, are
// written before the keys, and are never written over a line of the phone.

/// One key store of the platform: what the transfer store reads and writes
/// through it, by name.
class _Mem extends Fake implements FlutterSecureStorage {
  final map = <String, String>{};
  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => map[key];

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      map.remove(key);
    } else {
      map[key] = value;
    }
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => map.remove(key);

  @override
  Future<Map<String, String>> readAll({
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async => Map.of(map);
}

class _Live implements TransferLiveData {
  @override
  Future<void> close() async {}
  @override
  Future<void> reopen() async {}
}

class _Keys implements TransferKeyStore {
  _Keys([Map<String, String>? initial]) : map = {...?initial};
  final Map<String, String> map;
  final order = <String>[];
  int failWriteAt = -1;
  int writes = 0;

  @override
  Future<Map<String, String>> readTransferKeys() async {
    return {
      for (final e in map.entries)
        if (TransferKeys.isTransferKeyName(e.key)) e.key: e.value,
    };
  }

  @override
  Future<String?> read(String name) async => map[name];

  @override
  Future<void> write(String name, String value) async {
    if (writes++ == failWriteAt) throw StateError('disk full');
    order.add(name);
    map[name] = value;
  }

  @override
  Future<void> delete(String name) async => map.remove(name);
}

// Made up, in two parts so that no scanner takes it for a credential.
const _dbKey =
    'AAECAwQFBgcICQoLDA0ODxAR'
    'EhMUFRYXGBkaGxwdHh8=';
final _hiveKey = Uint8List.fromList(List<int>.generate(32, (i) => 200 - i));

Map<String, String> _keys() => {
  TransferKeys.activeIdName: 'v1',
  '${TransferKeys.dbKeyPrefix}v1': _dbKey,
  TransferKeys.hiveKeyName: base64Url.encode(_hiveKey),
};

const _lines = {
  'gratitude_2026-12-20_l1': 'sun',
  'gratitude_2026-12-20_l2': 'tea',
  'gratitude_2026-12-20_l3': 'a friend',
  'gratitude_2026-12-21_l2': 'quiet',
};

void _makeDb(File file, {int version = 22}) {
  final db = sqlite3.open(file.path);
  db.execute("PRAGMA cipher = 'sqlcipher'");
  db.execute('PRAGMA legacy = 4');
  db.execute("PRAGMA key = '${escapeSqlCipherKey(_dbKey)}'");
  db.execute('CREATE TABLE notes (id INTEGER PRIMARY KEY, body TEXT)');
  db.execute("INSERT INTO notes (body) VALUES ('old phone')");
  db.execute('PRAGMA user_version = $version');
  db.close();
}

void main() {
  group('TransferKeys and journal lines', () {
    test('a journal line name belongs to the family; look-alikes do not', () {
      for (final name in [
        'gratitude_2026-12-20_l1',
        'gratitude_2026-12-20_l3',
        'gratitude_x_l2',
      ]) {
        expect(TransferKeys.isJournalName(name), isTrue, reason: name);
        expect(TransferKeys.isTransferKeyName(name), isTrue, reason: name);
      }
      for (final name in [
        'gratitude_2026-12-20',
        'gratitude__l1',
        'gratitude_2026-12-20_l4',
        'gratitude_2026-12-20_l1x',
        'xgratitude_2026-12-20_l1',
        'gratitude_${'d' * 65}_l1',
        'lifeos_sync_key_v1',
      ]) {
        expect(TransferKeys.isJournalName(name), isFalse, reason: name);
        expect(TransferKeys.isTransferKeyName(name), isFalse, reason: name);
      }
    });

    test('lines survive the encrypted keys entry, keys stay valid', () {
      final keys = TransferKeys.fromStore({
        ..._keys(),
        ..._lines,
        'lifeos_sync_key_v1': 'not carried',
      });
      expect(keys.journalLines, _lines);
      expect(keys.values.containsKey('lifeos_sync_key_v1'), isFalse);
      final back = TransferKeys.parse(keys.toBytes());
      expect(back.journalLines, _lines);
      expect(back.activeDbKey, _dbKey);
      expect(back.hiveKeyBytes, _hiveKey);
      // An empty line is a line too (the person cleared one of three).
      expect(
        TransferKeys.fromStore({
          ..._keys(),
          'gratitude_2026-12-21_l1': '',
        }).journalLines,
        {'gratitude_2026-12-21_l1': ''},
      );
    });

    test(
      'a line longer than the limit is refused, the limit itself is not',
      () {
        final ok = 'a' * TransferKeys.maxJournalLineLength;
        expect(
          TransferKeys.fromStore({
            ..._keys(),
            'gratitude_d_l1': ok,
          }).journalLines['gratitude_d_l1'],
          ok,
        );
        expect(
          () =>
              TransferKeys.fromStore({..._keys(), 'gratitude_d_l1': '${ok}a'}),
          throwsA(isA<TransferKeysException>()),
        );
      },
    );

    test('more lines than the limit are refused', () {
      final many = {
        for (var i = 0; i <= TransferKeys.maxJournalLines; i++)
          'gratitude_d${i}_l1': 'x',
      };
      expect(
        () => TransferKeys.fromStore({..._keys(), ...many}),
        throwsA(isA<TransferKeysException>()),
      );
      many.remove('gratitude_d0_l1');
      expect(
        TransferKeys.fromStore({..._keys(), ...many}).journalLines,
        hasLength(TransferKeys.maxJournalLines),
      );
    });

    test('lines alone are no key set (keys are still required)', () {
      expect(
        () => TransferKeys.fromStore(_lines),
        throwsA(isA<TransferKeysException>()),
      );
    });
  });

  group('SecureTransferKeyStore', () {
    test('reads keys from the key store and lines from the journal store, '
        'nothing else', () async {
      final keys = _Mem()..map.addAll({..._keys(), 'lifeos_sync_key_v1': 's'});
      // A line in the wrong store is not the journal's (its store never
      // writes there) and is not carried.
      keys.map['gratitude_2026-01-01_l1'] = 'stray';
      final journal = _Mem()
        ..map.addAll({..._lines, 'other_journal_setting': 'x'});
      final store = SecureTransferKeyStore(keys, journal);
      expect(await store.readTransferKeys(), {..._keys(), ..._lines});
    });

    test('a line is written, read and deleted in the journal store only; a '
        'key in the key store only', () async {
      final keys = _Mem();
      final journal = _Mem();
      final store = SecureTransferKeyStore(keys, journal);
      await store.write('gratitude_2026-12-20_l1', 'sun');
      await store.write(TransferKeys.activeIdName, 'v1');
      expect(journal.map, {'gratitude_2026-12-20_l1': 'sun'});
      expect(keys.map, {TransferKeys.activeIdName: 'v1'});
      expect(await store.read('gratitude_2026-12-20_l1'), 'sun');
      expect(await store.read(TransferKeys.activeIdName), 'v1');
      await store.delete('gratitude_2026-12-20_l1');
      expect(journal.map, isEmpty);
      expect(keys.map, {TransferKeys.activeIdName: 'v1'});
    });
  });

  group('restore with journal lines', () {
    late Directory root, oldDocs, oldSupport, docs, support;
    late Uint8List code;
    late File package;
    final now = DateTime.utc(2026, 12, 24, 9, 0, 0);

    TransferRestoreService service(_Keys store) => TransferRestoreService(
      documentsDir: docs,
      supportDir: support,
      keyStore: store,
      live: _Live(),
      now: () => now,
      afterKeysWritten: () {},
      refusalLog: (_) async {},
    );

    setUp(() async {
      root = Directory.systemTemp.createTempSync('lifeos_l2050_journal_');
      oldDocs = Directory('${root.path}/old_docs')..createSync();
      oldSupport = Directory('${root.path}/old_support')..createSync();
      docs = Directory('${root.path}/docs')..createSync();
      support = Directory('${root.path}/support')..createSync();
      final share = Directory('${root.path}/share')..createSync();
      code = TransferCode.generate(Random(7));
      _makeDb(File('${oldDocs.path}/lifeos_encrypted.sqlite'));
      Hive.init(oldSupport.path);
      final box = await Hive.openBox<dynamic>(
        'lifeos',
        encryptionCipher: HiveAesCipher(_hiveKey),
      );
      await box.put('k', 'v');
      await box.close();
      await Hive.close();
      package = await TransferExportService(
        documentsDir: oldDocs,
        supportDir: oldSupport,
        keyStore: _Keys({..._keys(), ..._lines}),
        live: _Live(),
        appVersion: '2.0.0+1',
        workDir: Directory('${root.path}/work')..createSync(),
        now: () => DateTime.utc(2026, 12, 23),
      ).export(code: code, outputDir: share);
    });

    tearDown(() async {
      await Hive.close();
      root.deleteSync(recursive: true);
    });

    test(
      'lines are written after the files and before the first key',
      () async {
        final store = _Keys();
        await service(store).restore(package: package, code: code);
        expect(store.map, {..._keys(), ..._lines});
        final written = store.order
            .where((n) => n != TransferRestoreService.pendingKeysName)
            .toList();
        final firstKey = written.indexWhere(
          (n) => !TransferKeys.isJournalName(n),
        );
        expect(firstKey, _lines.length, reason: 'all lines before any key');
        expect(written.take(_lines.length).toSet(), _lines.keys.toSet());
      },
    );

    test('a cut after the lines, before the keys, resumes to the whole '
        'set, each line once', () async {
      // Write 0 is the pending record, 1..4 the lines, 5 the first key.
      final failing = _Keys()..failWriteAt = 1 + _lines.length;
      await expectLater(
        service(failing).restore(package: package, code: code),
        throwsA(
          isA<TransferRestoreException>().having(
            (e) => e.failure,
            'failure',
            TransferRestoreFailure.placementFailed,
          ),
        ),
      );
      expect({
        for (final e in failing.map.entries)
          if (TransferKeys.isJournalName(e.key)) e.key: e.value,
      }, _lines);
      expect(failing.map.containsKey(TransferKeys.activeIdName), isFalse);
      final healthy = _Keys(failing.map);
      expect(await service(healthy).resumeIfNeeded(), isNotNull);
      expect(healthy.map, {..._keys(), ..._lines});
      // No copy of a line under a set-aside name.
      expect(
        healthy.map.keys.where((k) => k.startsWith('lifeos_yana_')),
        isEmpty,
      );
    });

    test('a different line on this phone is kept; the package line goes '
        'beside it; a resume adds nothing', () async {
      final store = _Keys({
        'gratitude_2026-12-20_l1': 'mine',
        'gratitude_aside1_2026-12-20_l1': 'older aside',
        'gratitude_2026-12-20_l2': 'tea',
        'gratitude_2026-12-20_l3': ' ',
      });
      await service(store).restore(package: package, code: code);
      expect(store.map, {
        ..._keys(),
        ..._lines,
        'gratitude_2026-12-20_l1': 'mine',
        'gratitude_aside1_2026-12-20_l1': 'older aside',
        'gratitude_aside2_2026-12-20_l1': 'sun',
      });
      // Equal line: not written again, no aside.
      expect(store.order, isNot(contains('gratitude_2026-12-20_l2')));
      expect(store.order, isNot(contains('gratitude_2026-12-20_l1')));
    });

    test(
      'a resume after a cut past an aside line writes no second aside',
      () async {
        // Write 0 is the pending record; the aside line and three more lines
        // follow; the cut is at the first key.
        final failing = _Keys({'gratitude_2026-12-20_l1': 'mine'})
          ..failWriteAt = 1 + _lines.length;
        await expectLater(
          service(failing).restore(package: package, code: code),
          throwsA(isA<TransferRestoreException>()),
        );
        expect(failing.map['gratitude_aside1_2026-12-20_l1'], 'sun');
        final healthy = _Keys(failing.map);
        expect(await service(healthy).resumeIfNeeded(), isNotNull);
        expect(healthy.map, {
          ..._keys(),
          ..._lines,
          'gratitude_2026-12-20_l1': 'mine',
          'gratitude_aside1_2026-12-20_l1': 'sun',
        });
      },
    );

    test('abandoned after the lines were placed, the next restore of the '
        'same package still succeeds', () async {
      final failing = _Keys()..failWriteAt = 1 + _lines.length;
      await expectLater(
        service(failing).restore(package: package, code: code),
        throwsA(isA<TransferRestoreException>()),
      );
      final store = _Keys(failing.map);
      await service(store).abandonPending();
      expect(store.map, _lines, reason: 'placed lines stay; nothing else');
      // The files placed before are not set aside data of the person: their
      // key never arrived, so the next restore sets them aside and goes on.
      await service(store).restore(package: package, code: code);
      expect(store.map, {..._keys(), ..._lines});
    });
  });
}

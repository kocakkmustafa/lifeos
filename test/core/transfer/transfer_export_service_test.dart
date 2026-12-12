import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/sqlcipher_key_escape.dart';
import 'package:lifeos/core/transfer/transfer_code.dart';
import 'package:lifeos/core/transfer/transfer_export_service.dart';
import 'package:lifeos/core/transfer/transfer_format.dart';
import 'package:lifeos/core/transfer/transfer_keys.dart';
import 'package:sqlite3/sqlite3.dart';

class _Live implements TransferLiveData {
  final events = <String>[];
  bool failReopen = false;
  bool failClose = false;
  @override
  Future<void> close() async {
    events.add('close');
    if (failClose) throw StateError('close failed');
  }

  @override
  Future<void> reopen() async {
    events.add('reopen');
    if (failReopen) throw StateError('reopen failed');
  }
}

class _Keys implements TransferKeyStore {
  _Keys(this.map);
  final Map<String, String> map;
  @override
  Future<Map<String, String>> readTransferKeys() async => Map.of(map);
  @override
  Future<String?> read(String name) async => map[name];
  @override
  Future<void> write(String name, String value) async => map[name] = value;
  @override
  Future<void> delete(String name) async => map.remove(name);
}

const dbKey = 'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8=';
final hiveKey = base64Url.encode(List<int>.generate(32, (i) => 255 - i));

Map<String, String> goodKeys() => {
  TransferKeys.activeIdName: 'v1',
  '${TransferKeys.dbKeyPrefix}v1': dbKey,
  TransferKeys.hiveKeyName: hiveKey,
};

void makeDb(File file, String key, {int version = 22, String? sentinel}) {
  final db = sqlite3.open(file.path);
  db.execute("PRAGMA cipher = 'sqlcipher'");
  db.execute('PRAGMA legacy = 4');
  db.execute("PRAGMA key = '${escapeSqlCipherKey(key)}'");
  db.execute('PRAGMA journal_mode = WAL');
  db.execute('CREATE TABLE notes (id INTEGER PRIMARY KEY, body TEXT)');
  if (sentinel != null) {
    db.execute('INSERT INTO notes (body) VALUES (?)', [sentinel]);
  }
  db.execute('PRAGMA user_version = $version');
  db.close();
}

String? readSentinel(File file, String key) {
  final db = sqlite3.open(file.path, mode: OpenMode.readOnly);
  try {
    db.execute("PRAGMA cipher = 'sqlcipher'");
    db.execute('PRAGMA legacy = 4');
    db.execute("PRAGMA key = '${escapeSqlCipherKey(key)}'");
    final rows = db.select('SELECT body FROM notes');
    return rows.isEmpty ? null : rows.single['body'] as String;
  } finally {
    db.close();
  }
}

void main() {
  late Directory root;
  late Directory documents;
  late Directory support;
  late Directory out;
  late Directory work;
  late _Live live;
  late _Keys keyStore;
  late Uint8List code;
  late Uint8List hiveBytes;

  TransferExportService service() => TransferExportService(
    documentsDir: documents,
    supportDir: support,
    keyStore: keyStore,
    live: live,
    appVersion: '1.6.2+33',
    workDir: work,
    now: () => DateTime.utc(2026, 12, 3, 10, 0, 0),
  );

  setUp(() {
    root = Directory.systemTemp.createTempSync('lifeos_export_');
    documents = Directory('${root.path}/documents')..createSync();
    support = Directory('${root.path}/support')..createSync();
    out = Directory('${root.path}/share')..createSync();
    work = Directory('${root.path}/work')..createSync();
    live = _Live();
    keyStore = _Keys(goodKeys());
    code = TransferCode.generate(Random(1));
    hiveBytes = Uint8List.fromList(
      utf8.encode('HIVE-PLAIN-SENTINEL-') +
          List<int>.generate(500, (i) => i % 251),
    );
    makeDb(
      File('${documents.path}/lifeos_encrypted.sqlite'),
      dbKey,
      sentinel: 'ana-veri-ğüş',
    );
    makeDb(
      File('${documents.path}/brain.sqlite'),
      dbKey,
      version: 1,
      sentinel: 'beyin-veri',
    );
    File('${support.path}/lifeos.hive').writeAsBytesSync(hiveBytes);
    File('${support.path}/lifeos.lock').writeAsBytesSync([1]);
    File('${support.path}/lifeos.hivec').writeAsBytesSync([2]);
    File(
      '${support.path}/hive_encryption_migration.hive',
    ).writeAsBytesSync([9, 9, 9]);
  });

  tearDown(() => root.deleteSync(recursive: true));

  test('close → copy → reopen, and the package opens with the code', () async {
    final file = await service().export(code: code, outputDir: out);
    expect(live.events, ['close', 'reopen']);
    expect(file.path, startsWith(out.path));
    expect(file.path.endsWith('.lxt'), isTrue);

    final staging = Directory('${root.path}/stage');
    final staged = await TransferFormat.stage(
      package: file,
      code: code,
      stagingDir: staging,
      maxDbSchema: 22,
    );
    expect(staged.header.dbSchema, 22);
    expect(staged.header.appVersion, '1.6.2+33');
    expect(staged.entries.map((e) => e.name).toSet(), {
      'lifeos_encrypted.sqlite',
      'brain.sqlite',
      'lifeos.hive',
      'hive_encryption_migration.hive',
      'keys.json',
    });
    expect(
      readSentinel(staged.fileOf('lifeos_encrypted.sqlite'), dbKey),
      'ana-veri-ğüş',
    );
    expect(readSentinel(staged.fileOf('brain.sqlite'), dbKey), 'beyin-veri');
    expect(staged.fileOf('lifeos.hive').readAsBytesSync(), hiveBytes);
    final keys = TransferKeys.parse(
      staged.fileOf('keys.json').readAsBytesSync(),
    );
    expect(keys.activeDbKey, dbKey);
    expect(keys.hiveKeyBytes, base64Url.decode(hiveKey));
  });

  test('lock and recovery side files are not carried', () async {
    final file = await service().export(code: code, outputDir: out);
    final staged = await TransferFormat.stage(
      package: file,
      code: code,
      stagingDir: Directory('${root.path}/stage'),
      maxDbSchema: 22,
    );
    expect(staged.has('lifeos.lock'), isFalse);
    expect(staged.has('lifeos.hivec'), isFalse);
    expect(staged.entries.any((e) => e.name.contains('-wal')), isFalse);
  });

  test(
    'nothing plain is left behind: only the package in the output folder',
    () async {
      final file = await service().export(code: code, outputDir: out);
      final names = out.listSync(recursive: true).map((e) => e.path).toList();
      expect(names, [file.path]);
      // Geçici dizinde de hiçbir şey kalmaz (kopyalar + anahtar dosyası yok).
      expect(work.listSync(recursive: true), isEmpty);
      final raw = file.readAsBytesSync();
      expect(_indexOf(raw, utf8.encode('HIVE-PLAIN-SENTINEL')), -1);
      expect(_indexOf(raw, utf8.encode(dbKey)), -1);
      expect(_indexOf(raw, utf8.encode(hiveKey)), -1);
    },
  );

  test('live data and source files stay as they were', () async {
    await service().export(code: code, outputDir: out);
    expect(File('${support.path}/lifeos.hive').readAsBytesSync(), hiveBytes);
    expect(
      readSentinel(File('${documents.path}/lifeos_encrypted.sqlite'), dbKey),
      'ana-veri-ğüş',
    );
    expect(
      File('${documents.path}/lifeos_encrypted.sqlite-wal').existsSync() &&
          File('${documents.path}/lifeos_encrypted.sqlite-wal').lengthSync() >
              0,
      isFalse,
    );
  });

  test('brain.sqlite is optional', () async {
    File('${documents.path}/brain.sqlite').deleteSync();
    final file = await service().export(code: code, outputDir: out);
    final staged = await TransferFormat.stage(
      package: file,
      code: code,
      stagingDir: Directory('${root.path}/stage'),
      maxDbSchema: 22,
    );
    expect(staged.has('brain.sqlite'), isFalse);
    expect(staged.has('lifeos_encrypted.sqlite'), isTrue);
  });

  test('missing keys: stops before touching anything', () async {
    keyStore.map.remove(TransferKeys.hiveKeyName);
    await expectLater(
      service().export(code: code, outputDir: out),
      throwsA(
        isA<TransferExportException>().having(
          (e) => e.failure,
          'failure',
          TransferExportFailure.keysUnavailable,
        ),
      ),
    );
    expect(live.events, isEmpty);
    expect(out.listSync(recursive: true), isEmpty);
  });

  test(
    'unreadable main database: reopens, writes no package, no leftovers',
    () async {
      keyStore.map['${TransferKeys.dbKeyPrefix}v1'] = base64Url.encode(
        List<int>.filled(32, 7),
      );
      await expectLater(
        service().export(code: code, outputDir: out),
        throwsA(
          isA<TransferExportException>().having(
            (e) => e.failure,
            'failure',
            TransferExportFailure.databaseUnreadable,
          ),
        ),
      );
      expect(live.events, ['close', 'reopen']);
      expect(out.listSync(recursive: true), isEmpty);
    },
  );

  test('missing main database', () async {
    File('${documents.path}/lifeos_encrypted.sqlite').deleteSync();
    await expectLater(
      service().export(code: code, outputDir: out),
      throwsA(isA<TransferExportException>()),
    );
    expect(live.events, ['close', 'reopen']);
  });

  test(
    'a plaintext sqlite file is never packaged as the main database',
    () async {
      final plain = File('${documents.path}/lifeos_encrypted.sqlite');
      plain.deleteSync();
      final db = sqlite3.open(plain.path);
      db.execute('CREATE TABLE t (x)');
      db.close();
      await expectLater(
        service().export(code: code, outputDir: out),
        throwsA(isA<TransferExportException>()),
      );
      expect(out.listSync(recursive: true), isEmpty);
    },
  );

  test('keys.json is never written to disk while exporting', () async {
    // Paketleme sırasında çalışma dizinini izle: hiçbir anda keys.json yok.
    var seen = false;
    final watcher = work.watch(recursive: true).listen((e) {
      if (e.path.contains('keys.json')) seen = true;
    });
    await service().export(code: code, outputDir: out);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await watcher.cancel();
    expect(seen, isFalse);
  });

  test('reopen throwing: copies are still deleted, error surfaces', () async {
    live.failReopen = true;
    await expectLater(
      service().export(code: code, outputDir: out),
      throwsA(isA<StateError>()),
    );
    expect(work.listSync(recursive: true), isEmpty);
    expect(out.listSync(recursive: true), isEmpty);
    // reopen ikinci kez denenmez (tek çağrı).
    expect(live.events.where((e) => e == 'reopen').length, 1);
  });

  test('close throwing midway: still reopens and leaves nothing', () async {
    live.failClose = true;
    await expectLater(
      service().export(code: code, outputDir: out),
      throwsA(isA<StateError>()),
    );
    expect(live.events, ['close', 'reopen']);
    expect(work.listSync(recursive: true), isEmpty);
  });

  test('stale work folders from a crash are swept', () async {
    final stale = Directory('${work.path}/lifeos_tasima_hazirlik_1')
      ..createSync();
    File('${stale.path}/x').writeAsBytesSync([1]);
    await service().export(code: code, outputDir: out);
    expect(stale.existsSync(), isFalse);
  });

  test('a hive box with an unsafe name is refused, not skipped', () async {
    File('${support.path}/bad name.hive').writeAsBytesSync([1]);
    await expectLater(
      service().export(code: code, outputDir: out),
      throwsA(
        isA<TransferExportException>().having(
          (e) => e.failure,
          'failure',
          TransferExportFailure.unsupportedFile,
        ),
      ),
    );
    expect(live.events, ['close', 'reopen']);
    expect(out.listSync(recursive: true), isEmpty);
  });

  test('db schema in the header is the highest user_version found', () async {
    File('${documents.path}/lifeos_encrypted.sqlite').deleteSync();
    makeDb(
      File('${documents.path}/lifeos_encrypted.sqlite'),
      dbKey,
      version: 21,
      sentinel: 'x',
    );
    final file = await service().export(code: code, outputDir: out);
    final staged = await TransferFormat.stage(
      package: file,
      code: code,
      stagingDir: Directory('${root.path}/stage'),
      maxDbSchema: 22,
    );
    expect(staged.header.dbSchema, 21);
  });
}

int _indexOf(List<int> haystack, List<int> needle) {
  outer:
  for (var i = 0; i <= haystack.length - needle.length; i++) {
    for (var j = 0; j < needle.length; j++) {
      if (haystack[i + j] != needle[j]) continue outer;
    }
    return i;
  }
  return -1;
}

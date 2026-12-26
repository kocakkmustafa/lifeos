// Every case packs and unpacks for real, with the slow key derivation of the
// product; on a loaded machine one case takes longer than 30 seconds.
@Timeout(Duration(minutes: 3))
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/integrity/failure_journal.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lifeos/core/database/db_factory.dart' show appSchemaVersion;
import 'package:lifeos/core/database/sqlcipher_key_escape.dart';
import 'package:lifeos/core/transfer/transfer_code.dart';
import 'package:lifeos/core/transfer/transfer_export_service.dart';
import 'package:lifeos/core/transfer/transfer_format.dart';
import 'package:lifeos/core/transfer/transfer_keys.dart';
import 'package:lifeos/core/transfer/transfer_restore_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';

// LIFE-142 · geri yükleme (md.3): her şey önce hazırlıkta doğrulanır; yanlış
// kod / kesik / kurcalanmış / yeni şemalı → SIFIR yazım; dolu veri ezilmez;
// okunamayan ya da boş veri yana alınır (silinmez); anahtarlar en son.
class _Live implements TransferLiveData {
  final events = <String>[];
  @override
  Future<void> close() async => events.add('close');
  @override
  Future<void> reopen() async => events.add('reopen');
}

class _Keys implements TransferKeyStore {
  _Keys([Map<String, String>? initial]) : map = {...?initial};
  final Map<String, String> map;
  // Yazım sırası: 0 = bekleyen anahtar kaydı, 1.. = gerçek anahtarlar.
  int failWriteAt = -1; // n. yazımda hata (0 tabanlı)
  int writes = 0;
  bool failRead = false;
  bool failDelete = false;
  void Function(String name)? onWrite;

  @override
  Future<Map<String, String>> readTransferKeys() async => Map.of(map);
  @override
  Future<String?> read(String name) async {
    if (failRead) throw StateError('keychain locked');
    return map[name];
  }

  @override
  Future<void> write(String name, String value) async {
    onWrite?.call(name);
    if (writes++ == failWriteAt) throw StateError('disk full');
    map[name] = value;
  }

  @override
  Future<void> delete(String name) async {
    if (failDelete) throw StateError('delete failed');
    map.remove(name);
  }
}

const packageDbKey = 'AAECAwQFBgcICQoLDA0ODxAREhMUFRYXGBkaGxwdHh8=';
const otherDbKey = 'ZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmZmY=';
final packageHiveKey = Uint8List.fromList(
  List<int>.generate(32, (i) => 200 - i),
);

Map<String, String> keysFor(
  String dbKey,
  Uint8List hiveKey, {
  String id = 'v1',
}) => {
  TransferKeys.activeIdName: id,
  '${TransferKeys.dbKeyPrefix}$id': dbKey,
  TransferKeys.hiveKeyName: base64Url.encode(hiveKey),
};

void makeDb(
  File file,
  String key, {
  int version = 22,
  String? sentinel,
  bool wal = false,
}) {
  final db = sqlite3.open(file.path);
  db.execute("PRAGMA cipher = 'sqlcipher'");
  db.execute('PRAGMA legacy = 4');
  db.execute("PRAGMA key = '${escapeSqlCipherKey(key)}'");
  if (wal) db.execute('PRAGMA journal_mode = WAL');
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
    return rows.isEmpty ? null : rows.first['body'] as String;
  } finally {
    db.close();
  }
}

Future<void> makeHive(
  Directory dir,
  String name,
  Uint8List key,
  String value,
) async {
  Hive.init(dir.path);
  final box = await Hive.openBox<dynamic>(
    name,
    encryptionCipher: HiveAesCipher(key),
  );
  await box.put('k', value);
  await box.close();
  await Hive.close();
}

/// Üretimdeki biçim: `app_meta` kutusunda tek kayıt `meta` (harita).
Future<void> makeAppMeta(
  Directory dir,
  Uint8List key,
  Map<String, dynamic> meta,
) async {
  Hive.init(dir.path);
  final box = await Hive.openBox<dynamic>(
    'app_meta',
    encryptionCipher: HiveAesCipher(key),
  );
  await box.put('meta', meta);
  await box.close();
  await Hive.close();
}

Map<String, Uint8List> snapshot(Directory dir) => {
  for (final f in dir.listSync(recursive: true).whereType<File>())
    p.relative(f.path, from: dir.path): f.readAsBytesSync(),
};

void expectSame(Map<String, Uint8List> a, Map<String, Uint8List> b) {
  expect(a.keys.toSet(), b.keys.toSet());
  for (final k in a.keys) {
    expect(a[k], b[k], reason: k);
  }
}

void main() {
  late Directory root;
  late Directory oldDocs, oldSupport; // eski telefon (paketin kaynağı)
  late Directory docs, support; // yeni telefon
  late Directory share;
  late Uint8List code;
  late File package;
  late _Live live;
  late _Keys keys;
  final now = DateTime.utc(2026, 12, 4, 9, 0, 0);

  TransferRestoreService service({
    TransferHiveValidator? validator,
    _Keys? store,
    void Function()? afterKeys,
  }) => TransferRestoreService(
    documentsDir: docs,
    supportDir: support,
    keyStore: store ?? keys,
    live: live,
    hiveValidator: validator ?? const HiveBoxTransferValidator(),
    now: () => now,
    afterKeysWritten: afterKeys ?? () {},
  );

  Future<File> exportFromOldPhone({
    int dbVersion = 22,
    String? name,
    Map<String, String>? overrideKeys,
  }) async {
    final svc = TransferExportService(
      documentsDir: oldDocs,
      supportDir: oldSupport,
      keyStore: _Keys(overrideKeys ?? keysFor(packageDbKey, packageHiveKey)),
      live: _Live(),
      appVersion: '1.6.2+33',
      workDir: Directory('${root.path}/old_work'),
      now: () => DateTime.utc(2026, 12, 3, 8, 0, 0),
    );
    return svc.export(code: code, outputDir: share);
  }

  setUp(() async {
    root = Directory.systemTemp.createTempSync('lifeos_restore_');
    oldDocs = Directory('${root.path}/old_docs')..createSync();
    oldSupport = Directory('${root.path}/old_support')..createSync();
    docs = Directory('${root.path}/docs')..createSync();
    support = Directory('${root.path}/support')..createSync();
    share = Directory('${root.path}/share')..createSync();
    code = TransferCode.generate(Random(3));
    live = _Live();
    keys = _Keys();
    makeDb(
      File('${oldDocs.path}/lifeos_encrypted.sqlite'),
      packageDbKey,
      sentinel: 'eski-telefon-verisi',
    );
    makeDb(
      File('${oldDocs.path}/brain.sqlite'),
      packageDbKey,
      version: 1,
      sentinel: 'eski-beyin',
    );
    await makeHive(oldSupport, 'lifeos', packageHiveKey, 'eski-hive-degeri');
    package = await exportFromOldPhone();
  });

  tearDown(() async {
    await Hive.close();
    root.deleteSync(recursive: true);
  });

  group('empty phone', () {
    test(
      'restores databases, boxes and keys; marker and staging are gone',
      () async {
        final result = await service().restore(package: package, code: code);
        expect(result.setAside, isEmpty);
        expect(result.yanaDocuments, isNull);
        expect(
          readSentinel(
            File('${docs.path}/lifeos_encrypted.sqlite'),
            packageDbKey,
          ),
          'eski-telefon-verisi',
        );
        expect(
          readSentinel(File('${docs.path}/brain.sqlite'), packageDbKey),
          'eski-beyin',
        );
        expect(File('${support.path}/lifeos.hive').existsSync(), isTrue);
        expect(keys.map, keysFor(packageDbKey, packageHiveKey));
        expect(
          File(
            '${support.path}/${TransferRestoreService.markerName}',
          ).existsSync(),
          isFalse,
        );
        expect(
          support.listSync().whereType<Directory>().where(
            (d) => p.basename(d.path).startsWith('tasima_hazirlik'),
          ),
          isEmpty,
        );
        // Başarıdan sonra uygulama yeniden BAŞLATILIR: reopen çağrılmaz.
        expect(live.events, ['close']);
      },
    );

    test('the restored Hive box opens with the package key', () async {
      await service().restore(package: package, code: code);
      Hive.init(support.path);
      final box = await Hive.openBox<dynamic>(
        'lifeos',
        encryptionCipher: HiveAesCipher(packageHiveKey),
        crashRecovery: false,
      );
      expect(box.get('k'), 'eski-hive-degeri');
      await box.close();
    });

    test(
      'an OLDER package schema is accepted (migrations run on next open)',
      () async {
        File('${oldDocs.path}/lifeos_encrypted.sqlite').deleteSync();
        makeDb(
          File('${oldDocs.path}/lifeos_encrypted.sqlite'),
          packageDbKey,
          version: 21,
          sentinel: 'v21-verisi',
        );
        final older = await exportFromOldPhone();
        await service().restore(package: older, code: code);
        expect(
          readSentinel(
            File('${docs.path}/lifeos_encrypted.sqlite'),
            packageDbKey,
          ),
          'v21-verisi',
        );
      },
    );

    test('a newer app (schema 23) accepts a schema-22 package', () async {
      final newerApp = TransferRestoreService(
        documentsDir: docs,
        supportDir: support,
        keyStore: keys,
        live: live,
        appDbSchema: 23,
        now: () => now,
        afterKeysWritten: () {},
      );
      await newerApp.restore(package: package, code: code);
      expect(
        readSentinel(
          File('${docs.path}/lifeos_encrypted.sqlite'),
          packageDbKey,
        ),
        'eski-telefon-verisi',
      );
    });

    test('files are in place BEFORE the first key is written', () async {
      keys.onWrite = (name) {
        if (name == TransferRestoreService.pendingKeysName) return;
        expect(
          File('${docs.path}/lifeos_encrypted.sqlite').existsSync(),
          isTrue,
          reason: 'database must be placed before key "$name"',
        );
        expect(File('${support.path}/lifeos.hive').existsSync(), isTrue);
      };
      await service().restore(package: package, code: code);
      expect(keys.writes, greaterThan(0));
    });
  });

  group('rejected packages: zero writes anywhere', () {
    late Map<String, Uint8List> docsBefore;
    late Map<String, Uint8List> supportBefore;
    late Map<String, String> keysBefore;

    setUp(() {
      // Yeni telefonda anlamlı içerik: kalıcı yerlere dokunulmadığını göstersin.
      File('${support.path}/other.txt').writeAsStringSync('x');
      docsBefore = snapshot(docs);
      supportBefore = snapshot(support);
      keysBefore = Map.of(keys.map);
    });

    void expectUntouched() {
      expectSame(snapshot(docs), docsBefore);
      // Hazırlık dizini de kalmamalı.
      expectSame(snapshot(support), supportBefore);
      expect(
        support.listSync().whereType<Directory>().where(
          (d) => p.basename(d.path).startsWith('tasima_hazirlik'),
        ),
        isEmpty,
      );
      expect(keys.map, keysBefore);
      expect(keys.writes, 0);
      expect(live.events, ['close', 'reopen']);
    }

    Future<void> expectRejected(
      File pkg, {
      List<int>? useCode,
      TransferRestoreFailure failure = TransferRestoreFailure.packageRejected,
      TransferFailure? cause,
    }) async {
      await expectLater(
        service().restore(package: pkg, code: useCode ?? code),
        throwsA(
          isA<TransferRestoreException>()
              .having((e) => e.failure, 'failure', failure)
              .having((e) => e.packageFailure, 'cause', cause),
        ),
      );
      expectUntouched();
    }

    test('wrong code', () async {
      await expectRejected(
        package,
        useCode: TransferCode.generate(Random(99)),
        cause: TransferFailure.wrongCodeOrCorrupted,
      );
    });

    test('truncated', () async {
      final raw = package.readAsBytesSync();
      final cut = File('${root.path}/cut.lxt')
        ..writeAsBytesSync(raw.sublist(0, raw.length - 5000));
      await expectRejected(cut, cause: TransferFailure.truncated);
    });

    test('tampered', () async {
      final raw = Uint8List.fromList(package.readAsBytesSync());
      raw[raw.length ~/ 2] ^= 0x10;
      final bad = File('${root.path}/bad.lxt')..writeAsBytesSync(raw);
      await expectRejected(bad, cause: TransferFailure.wrongCodeOrCorrupted);
    });

    test('newer database schema than this app', () async {
      File('${oldDocs.path}/lifeos_encrypted.sqlite').deleteSync();
      makeDb(
        File('${oldDocs.path}/lifeos_encrypted.sqlite'),
        packageDbKey,
        // LIFE-230: uygulamanın şemasının bir fazlası "yeni".
        version: appSchemaVersion + 1,
        sentinel: 'gelecek',
      );
      File('${share.path}/new.lxt');
      final newer = await exportFromOldPhone();
      await expectRejected(newer, cause: TransferFailure.newerFormat);
    });

    test('not a package', () async {
      final junk = File('${root.path}/junk.lxt')
        ..writeAsBytesSync(utf8.encode('not a package at all'));
      await expectRejected(junk, cause: TransferFailure.notAPackage);
    });

    Future<File> craft(
      List<TransferEntry> entries, {
      List<int>? useCode,
    }) async {
      final out = File('${root.path}/crafted.lxt');
      await TransferFormat.write(
        destination: out,
        header: TransferHeader(
          fmt: 1,
          app: 'lifeos',
          appVersion: '1.6.2+33',
          dbSchema: 22,
          createdAt: '2026-12-03T00:00:00Z',
          salt: TransferHeader.freshSalt(),
        ),
        code: useCode ?? code,
        entries: entries,
      );
      return out;
    }

    test('package without keys.json', () async {
      final pkg = await craft([
        TransferEntry(
          'lifeos_encrypted.sqlite',
          File('${oldDocs.path}/lifeos_encrypted.sqlite'),
        ),
      ]);
      await expectRejected(pkg, failure: TransferRestoreFailure.keysInvalid);
    });

    test('keys.json that does not open the database', () async {
      final wrongKeys = File('${root.path}/keys.json')
        ..writeAsBytesSync(
          TransferKeys.fromStore(keysFor(otherDbKey, packageHiveKey)).toBytes(),
        );
      final pkg = await craft([
        TransferEntry(
          'lifeos_encrypted.sqlite',
          File('${oldDocs.path}/lifeos_encrypted.sqlite'),
        ),
        TransferEntry('keys.json', wrongKeys),
      ]);
      await expectRejected(
        pkg,
        failure: TransferRestoreFailure.databaseInvalid,
      );
    });

    test('unrecognised entry is refused, not silently placed', () async {
      final keysFile = File('${root.path}/keys.json')
        ..writeAsBytesSync(
          TransferKeys.fromStore(
            keysFor(packageDbKey, packageHiveKey),
          ).toBytes(),
        );
      final evil = File('${root.path}/evil.sh')..writeAsStringSync('x');
      final pkg = await craft([
        TransferEntry(
          'lifeos_encrypted.sqlite',
          File('${oldDocs.path}/lifeos_encrypted.sqlite'),
        ),
        TransferEntry('evil.sh', evil),
        TransferEntry('keys.json', keysFile),
      ]);
      await expectRejected(pkg, cause: TransferFailure.manifestInvalid);
    });

    test('hive box that does not open with the package key', () async {
      final keysFile = File('${root.path}/keys.json')
        ..writeAsBytesSync(
          TransferKeys.fromStore(
            keysFor(packageDbKey, packageHiveKey),
          ).toBytes(),
        );
      final garbage = File('${root.path}/lifeos.hive')
        ..writeAsBytesSync(List<int>.generate(300, (i) => i % 256));
      final pkg = await craft([
        TransferEntry(
          'lifeos_encrypted.sqlite',
          File('${oldDocs.path}/lifeos_encrypted.sqlite'),
        ),
        TransferEntry('lifeos.hive', garbage),
        TransferEntry('keys.json', keysFile),
      ]);
      await expectRejected(pkg, failure: TransferRestoreFailure.hiveInvalid);
    });
  });

  group('existing data on this phone', () {
    test('readable AND full data is never overwritten', () async {
      makeDb(
        File('${docs.path}/lifeos_encrypted.sqlite'),
        otherDbKey,
        sentinel: 'benim-verim',
      );
      keys.map.addAll(keysFor(otherDbKey, Uint8List(32)));
      final docsBefore = snapshot(docs);
      final keysBefore = Map.of(keys.map);
      await expectLater(
        service().restore(package: package, code: code),
        throwsA(
          isA<TransferRestoreException>().having(
            (e) => e.failure,
            'failure',
            TransferRestoreFailure.alreadyHasData,
          ),
        ),
      );
      expect(
        readSentinel(File('${docs.path}/lifeos_encrypted.sqlite'), otherDbKey),
        'benim-verim',
      );
      expect(snapshot(docs).keys, docsBefore.keys);
      expect(keys.map, keysBefore);
      expect(keys.writes, 0);
      expect(live.events, ['close', 'reopen']);
    });

    test('unreadable (key missing) data is set aside, not deleted', () async {
      final old = File('${docs.path}/lifeos_encrypted.sqlite');
      makeDb(old, otherDbKey, sentinel: 'anahtarsiz-veri');
      final oldBytes = old.readAsBytesSync();
      File('${support.path}/lifeos.hive').writeAsBytesSync([1, 2, 3, 4, 5]);
      File('${support.path}/lifeos.lock').writeAsBytesSync([7]);

      final result = await service().restore(package: package, code: code);

      expect(result.yanaDocuments, isNotNull);
      expect(p.basename(result.yanaDocuments!.path), 'lifeos_yana_2026-12-04');
      expect(
        result.setAside,
        containsAll(['lifeos_encrypted.sqlite', 'lifeos.hive', 'lifeos.lock']),
      );
      // Eski dosyalar bayt bayt yana alınmış durumda.
      expect(
        File(
          '${result.yanaDocuments!.path}/lifeos_encrypted.sqlite',
        ).readAsBytesSync(),
        oldBytes,
      );
      expect(
        File('${result.yanaSupport!.path}/lifeos.hive').readAsBytesSync(),
        [1, 2, 3, 4, 5],
      );
      expect(
        readSentinel(
          File('${docs.path}/lifeos_encrypted.sqlite'),
          packageDbKey,
        ),
        'eski-telefon-verisi',
      );
    });

    test('readable-but-EMPTY data (key minted at first launch) is set aside; '
        'the minted key is kept under a backup name', () async {
      makeDb(File('${docs.path}/lifeos_encrypted.sqlite'), otherDbKey);
      keys.map.addAll(
        keysFor(otherDbKey, Uint8List.fromList(List<int>.filled(32, 5))),
      );

      final result = await service().restore(package: package, code: code);

      expect(result.setAside, contains('lifeos_encrypted.sqlite'));
      // Yana alınan boş DB hâlâ üretilen anahtarla açılıyor.
      expect(
        readSentinel(
          File('${result.yanaDocuments!.path}/lifeos_encrypted.sqlite'),
          otherDbKey,
        ),
        isNull,
      );
      expect(
        keys.map['lifeos_yana_2026-12-04_${TransferKeys.dbKeyPrefix}v1'],
        otherDbKey,
      );
      expect(
        keys.map['lifeos_yana_2026-12-04_${TransferKeys.hiveKeyName}'],
        base64Url.encode(List<int>.filled(32, 5)),
      );
      // Paket anahtarları şimdi geçerli.
      expect(
        keys.map[TransferKeys.hiveKeyName],
        base64Url.encode(packageHiveKey),
      );
      expect(keys.map['${TransferKeys.dbKeyPrefix}v1'], packageDbKey);
      expect(
        readSentinel(
          File('${docs.path}/lifeos_encrypted.sqlite'),
          packageDbKey,
        ),
        'eski-telefon-verisi',
      );
    });

    test('a second restore the same day gets its own aside folder', () async {
      Directory('${docs.path}/lifeos_yana_2026-12-04').createSync();
      File(
        '${docs.path}/lifeos_yana_2026-12-04/keep.txt',
      ).writeAsStringSync('önceki');
      makeDb(File('${docs.path}/lifeos_encrypted.sqlite'), otherDbKey);
      final result = await service().restore(package: package, code: code);
      expect(
        p.basename(result.yanaDocuments!.path),
        'lifeos_yana_2026-12-04_2',
      );
      expect(
        File('${docs.path}/lifeos_yana_2026-12-04/keep.txt').readAsStringSync(),
        'önceki',
      );
    });

    test(
      'nothing is ever deleted: every old file is in place or set aside',
      () async {
        makeDb(File('${docs.path}/brain.sqlite'), otherDbKey);
        File('${support.path}/notes_old.hive').writeAsBytesSync([9, 9, 9, 9]);
        final before = {
          'brain.sqlite': File('${docs.path}/brain.sqlite').readAsBytesSync(),
          'notes_old.hive': Uint8List.fromList([9, 9, 9, 9]),
        };
        final result = await service().restore(package: package, code: code);
        expect(
          File('${result.yanaDocuments!.path}/brain.sqlite').readAsBytesSync(),
          before['brain.sqlite'],
        );
        expect(
          File('${result.yanaSupport!.path}/notes_old.hive').readAsBytesSync(),
          before['notes_old.hive'],
        );
      },
    );
  });

  group('interrupted restore resumes', () {
    test(
      'key write fails midway → marker and staging stay; resume completes',
      () async {
        File('${support.path}/lifeos.hive').writeAsBytesSync([1, 2, 3]);
        final failing = _Keys()..failWriteAt = 2;
        await expectLater(
          service(store: failing).restore(package: package, code: code),
          throwsA(
            isA<TransferRestoreException>().having(
              (e) => e.failure,
              'failure',
              TransferRestoreFailure.placementFailed,
            ),
          ),
        );
        final marker = File(
          '${support.path}/${TransferRestoreService.markerName}',
        );
        expect(marker.existsSync(), isTrue);
        expect(
          support.listSync().whereType<Directory>().any(
            (d) => p.basename(d.path).startsWith('tasima_hazirlik'),
          ),
          isTrue,
        );
        // Dosyalar yerinde, eski kutu yana alınmış; anahtarlar yarım.
        expect(
          File('${docs.path}/lifeos_encrypted.sqlite').existsSync(),
          isTrue,
        );

        // Yeniden başlatma: yeni servis nesnesi, sağlam depo (aynı içerik).
        final healthy = _Keys(failing.map);
        final resumed = await service(store: healthy).resumeIfNeeded();
        expect(resumed, isNotNull);
        expect(healthy.map, keysFor(packageDbKey, packageHiveKey));
        expect(marker.existsSync(), isFalse);
        expect(
          readSentinel(
            File('${docs.path}/lifeos_encrypted.sqlite'),
            packageDbKey,
          ),
          'eski-telefon-verisi',
        );
        // İlk koşuda yana alınan eski kutu kayıpsız duruyor.
        final yana = support.listSync().whereType<Directory>().firstWhere(
          (d) => p.basename(d.path).startsWith('lifeos_yana_'),
        );
        expect(File('${yana.path}/lifeos.hive').readAsBytesSync(), [1, 2, 3]);
        // Paket kutusu yerinde (eski kutu geri ezilmedi).
        expect(
          File('${support.path}/lifeos.hive').readAsBytesSync(),
          isNot([1, 2, 3]),
        );
      },
    );

    test('a restore refuses to start while a reset is unfinished', () async {
      SharedPreferences.setMockInitialValues({
        FailureJournal.wipeStatePreferenceKey: 'started',
      });
      addTearDown(() => SharedPreferences.setMockInitialValues({}));
      final before = support.listSync().map((e) => e.path).toSet();
      await expectLater(
        service().restore(package: package, code: code),
        throwsA(
          isA<TransferRestoreException>().having(
            (e) => e.failure,
            'failure',
            TransferRestoreFailure.resumePending,
          ),
        ),
      );
      expect(support.listSync().map((e) => e.path).toSet(), before);
    });

    test('a new restore refuses to start while one is pending', () async {
      final failing = _Keys()..failWriteAt = 1;
      await expectLater(
        service(store: failing).restore(package: package, code: code),
        throwsA(isA<TransferRestoreException>()),
      );
      await expectLater(
        service().restore(package: package, code: code),
        throwsA(
          isA<TransferRestoreException>().having(
            (e) => e.failure,
            'failure',
            TransferRestoreFailure.resumePending,
          ),
        ),
      );
    });

    test(
      'resume with damaged staging fails closed and keeps the marker',
      () async {
        final failing = _Keys()..failWriteAt = 1;
        await expectLater(
          service(store: failing).restore(package: package, code: code),
          throwsA(isA<TransferRestoreException>()),
        );
        final staging = support.listSync().whereType<Directory>().firstWhere(
          (d) => p.basename(d.path).startsWith('tasima_hazirlik'),
        );
        File('${staging.path}/brain.sqlite').writeAsBytesSync([0, 0, 0]);
        await expectLater(
          service(store: _Keys(failing.map)).resumeIfNeeded(),
          throwsA(isA<TransferRestoreException>()),
        );
        expect(
          File(
            '${support.path}/${TransferRestoreService.markerName}',
          ).existsSync(),
          isTrue,
        );
      },
    );

    test('nothing pending → resumeIfNeeded does nothing', () async {
      expect(await service().resumeIfNeeded(), isNull);
      expect(live.events, isEmpty);
    });

    test('a failed resume leaves the app CLOSED (no reopen)', () async {
      final failing = _Keys()..failWriteAt = 1;
      await expectLater(
        service(store: failing).restore(package: package, code: code),
        throwsA(isA<TransferRestoreException>()),
      );
      live.events.clear();
      final stuck = _Keys(failing.map)..failWriteAt = 0;
      await expectLater(
        service(store: stuck).resumeIfNeeded(),
        throwsA(isA<TransferRestoreException>()),
      );
      expect(live.events, ['close']);
    });

    test('marker without staging: resume fails closed; abandon frees the '
        'phone and a fresh restore then works', () async {
      final failing = _Keys()..failWriteAt = 1;
      await expectLater(
        service(store: failing).restore(package: package, code: code),
        throwsA(isA<TransferRestoreException>()),
      );
      for (final d in support.listSync().whereType<Directory>().where(
        (d) => p.basename(d.path).startsWith('tasima_hazirlik_'),
      )) {
        d.deleteSync(recursive: true);
      }
      final store = _Keys(failing.map);
      await expectLater(
        service(store: store).resumeIfNeeded(),
        throwsA(
          isA<TransferRestoreException>().having(
            (e) => e.failure,
            'failure',
            TransferRestoreFailure.placementFailed,
          ),
        ),
      );
      final svc = service(store: store);
      expect(svc.hasPendingResume, isTrue);
      await svc.abandonPending();
      expect(svc.hasPendingResume, isFalse);
      expect(
        store.map.containsKey(TransferRestoreService.pendingKeysName),
        isFalse,
      );

      await service(store: store).restore(package: package, code: code);
      expect(store.map, keysFor(packageDbKey, packageHiveKey));
    });

    test('tampered marker paths cannot escape the app folders', () async {
      final marker = File(
        '${support.path}/${TransferRestoreService.markerName}',
      );
      marker.writeAsStringSync(
        jsonEncode({
          'state': 'placing',
          'staging': '../../etc',
          'yana': 'lifeos_yana_2026-12-04',
          'createdAt': 'x',
        }),
      );
      await expectLater(
        service().resumeIfNeeded(),
        throwsA(isA<TransferRestoreException>()),
      );
      marker.writeAsStringSync(
        jsonEncode({
          'state': 'placing',
          'staging': 'tasima_hazirlik_1',
          'yana': '../outside',
          'createdAt': 'x',
        }),
      );
      await expectLater(
        service().resumeIfNeeded(),
        throwsA(isA<TransferRestoreException>()),
      );
    });

    test('done state: cleanup interrupted → resume only finishes cleanup, '
        'even when staging is already gone', () async {
      final store = _Keys()..failDelete = true;
      final result = await service(
        store: store,
      ).restore(package: package, code: code);
      expect(result.setAside, isEmpty);
      final marker = File(
        '${support.path}/${TransferRestoreService.markerName}',
      );
      expect(marker.existsSync(), isTrue);
      expect(jsonDecode(marker.readAsStringSync())['state'], 'done');
      // Anahtarlar yazıldı; temizlik takıldı. Hazırlık dizini de yok olsun.
      for (final d in support.listSync().whereType<Directory>().where(
        (d) => p.basename(d.path).startsWith('tasima_hazirlik_'),
      )) {
        d.deleteSync(recursive: true);
      }
      store.failDelete = false;
      final resumed = await service(store: store).resumeIfNeeded();
      expect(resumed, isNotNull);
      expect(marker.existsSync(), isFalse);
      expect(store.map, keysFor(packageDbKey, packageHiveKey));
    });
  });

  group('secrets stay off the disk', () {
    test(
      'a failed placement leaves no keys.json and no key text on disk',
      () async {
        final failing = _Keys()..failWriteAt = 2;
        await expectLater(
          service(store: failing).restore(package: package, code: code),
          throwsA(isA<TransferRestoreException>()),
        );
        final needles = [
          utf8.encode(packageDbKey),
          utf8.encode(base64Url.encode(packageHiveKey)),
        ];
        for (final root in [docs, support]) {
          for (final f in root.listSync(recursive: true).whereType<File>()) {
            expect(p.basename(f.path), isNot('keys.json'));
            final bytes = f.readAsBytesSync();
            for (final n in needles) {
              expect(_indexOf(bytes, n), -1, reason: f.path);
            }
          }
        }
      },
    );

    test(
      'stale staging folders from a crash are swept on the next run',
      () async {
        final stale = Directory('${support.path}/tasima_hazirlik_999')
          ..createSync();
        File('${stale.path}/leftover').writeAsBytesSync([1, 2, 3]);
        await service().restore(package: package, code: code);
        expect(stale.existsSync(), isFalse);
      },
    );
  });

  group('local Hive data and key-store errors', () {
    final localHiveKey = Uint8List.fromList(List<int>.filled(32, 9));

    test('FULL Hive box with an empty SQLite is never overwritten', () async {
      await makeHive(support, 'lifeos', localHiveKey, 'benim-hive-verim');
      keys.map.addAll(keysFor(otherDbKey, localHiveKey));
      final supportBefore = snapshot(support);
      final keysBefore = Map.of(keys.map);
      await expectLater(
        service().restore(package: package, code: code),
        throwsA(
          isA<TransferRestoreException>().having(
            (e) => e.failure,
            'failure',
            TransferRestoreFailure.alreadyHasData,
          ),
        ),
      );
      expectSame(snapshot(support), supportBefore);
      expect(keys.map, keysBefore);
      expect(live.events, ['close', 'reopen']);
    });

    test('Hive box that will not open although a key exists: refuse '
        '(ambiguous counts as full)', () async {
      File(
        '${support.path}/lifeos.hive',
      ).writeAsBytesSync(List<int>.generate(300, (i) => i % 256));
      keys.map.addAll(keysFor(otherDbKey, localHiveKey));
      await expectLater(
        service().restore(package: package, code: code),
        throwsA(
          isA<TransferRestoreException>().having(
            (e) => e.failure,
            'failure',
            TransferRestoreFailure.alreadyHasData,
          ),
        ),
      );
      expect(File('${support.path}/lifeos.hive').lengthSync(), 300);
    });

    test('system boxes only (no user data) do not block a restore', () async {
      await makeHive(
        support,
        'app_health_logs',
        localHiveKey,
        'acilis-gunlugu',
      );
      keys.map.addAll(keysFor(otherDbKey, localHiveKey));
      final result = await service().restore(package: package, code: code);
      expect(result.setAside, contains('app_health_logs.hive'));
    });

    // LIFE-226 (gözden geçiren ÖNEMLİ-1): `app_meta` ayar bayrağı + kullanıcı
    // verisi taşır; ad listesiyle değil İÇERİĞE göre sayılır.
    test('app_meta with only system/preference keys does not block', () async {
      await makeAppMeta(support, localHiveKey, {
        'schemaVersion': 3,
        'deviceId': 'd',
        'uiLocaleTag': 'tr',
        'onboardingCompleted': false,
        'scopes': {
          'guest': {'entitlement': 'free'},
        },
      });
      keys.map.addAll(keysFor(otherDbKey, localHiveKey));
      final result = await service().restore(package: package, code: code);
      expect(result.setAside, contains('app_meta.hive'));
    });

    test(
      'app_meta holding user data (profile) is full: refuse, untouched',
      () async {
        await makeAppMeta(support, localHiveKey, {
          'schemaVersion': 3,
          'userProfile': {'name': 'Ada'},
        });
        keys.map.addAll(keysFor(otherDbKey, localHiveKey));
        final supportBefore = snapshot(support);
        await expectLater(
          service().restore(package: package, code: code),
          throwsA(
            isA<TransferRestoreException>().having(
              (e) => e.failure,
              'failure',
              TransferRestoreFailure.alreadyHasData,
            ),
          ),
        );
        expectSame(snapshot(support), supportBefore);
      },
    );

    test('app_meta with a stray non-"meta" key is full: refuse', () async {
      await makeHive(support, 'app_meta', localHiveKey, 'sadece-ayar');
      keys.map.addAll(keysFor(otherDbKey, localHiveKey));
      await expectLater(
        service().restore(package: package, code: code),
        throwsA(
          isA<TransferRestoreException>().having(
            (e) => e.failure,
            'failure',
            TransferRestoreFailure.alreadyHasData,
          ),
        ),
      );
    });

    test('key store unreadable: stop, change nothing, reopen', () async {
      makeDb(
        File('${docs.path}/lifeos_encrypted.sqlite'),
        otherDbKey,
        sentinel: 'benim',
      );
      final docsBefore = snapshot(docs);
      keys.failRead = true;
      await expectLater(
        service().restore(package: package, code: code),
        throwsA(
          isA<TransferRestoreException>().having(
            (e) => e.failure,
            'failure',
            TransferRestoreFailure.keyUnavailable,
          ),
        ),
      );
      expectSame(snapshot(docs), docsBefore);
      expect(live.events, ['close', 'reopen']);
    });

    test('close() throwing midway: reopens and writes nothing', () async {
      final badLive = _FailingCloseLive();
      final svc = TransferRestoreService(
        documentsDir: docs,
        supportDir: support,
        keyStore: keys,
        live: badLive,
        now: () => now,
        afterKeysWritten: () {},
      );
      await expectLater(
        svc.restore(package: package, code: code),
        throwsA(isA<StateError>()),
      );
      expect(badLive.events, ['close', 'reopen']);
      expect(keys.writes, 0);
    });
  });

  group('package edge cases', () {
    test('a WAL-mode database in the package restores', () async {
      File('${oldDocs.path}/lifeos_encrypted.sqlite').deleteSync();
      makeDb(
        File('${oldDocs.path}/lifeos_encrypted.sqlite'),
        packageDbKey,
        sentinel: 'wal-verisi',
        wal: true,
      );
      final wal = await exportFromOldPhone();
      await service().restore(package: wal, code: code);
      expect(
        readSentinel(
          File('${docs.path}/lifeos_encrypted.sqlite'),
          packageDbKey,
        ),
        'wal-verisi',
      );
    });

    test(
      'a manifest that lies about a hash is rejected, zero writes',
      () async {
        TransferFormat.debugManifestOverride = (infos) => [
          for (final i in infos)
            i.name == 'lifeos.hive'
                ? TransferEntryInfo(
                    name: i.name,
                    size: i.size,
                    sha256: '0' * 64,
                  )
                : i,
        ];
        final lying = await exportFromOldPhone();
        TransferFormat.debugManifestOverride = null;
        final docsBefore = snapshot(docs);
        await expectLater(
          service().restore(package: lying, code: code),
          throwsA(
            isA<TransferRestoreException>().having(
              (e) => e.packageFailure,
              'cause',
              TransferFailure.entryMismatch,
            ),
          ),
        );
        expectSame(snapshot(docs), docsBefore);
        expect(keys.writes, 0);
      },
    );

    test('default schema constants match the real databases', () async {
      final app = AppDatabase.forTesting(NativeDatabase.memory());
      final brain = BrainDatabase(NativeDatabase.memory());
      addTearDown(app.close);
      addTearDown(brain.close);
      expect(service().appDbSchema, app.schemaVersion);
      expect(service().brainDbSchema, brain.schemaVersion);
    });
  });
}

class _FailingCloseLive implements TransferLiveData {
  final events = <String>[];
  @override
  Future<void> close() async {
    events.add('close');
    throw StateError('close failed');
  }

  @override
  Future<void> reopen() async => events.add('reopen');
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

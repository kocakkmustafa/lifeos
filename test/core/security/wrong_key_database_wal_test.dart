// L2-025 · Çökmeden sonra `-wal` dosyasında kalan satırlar, hatalı ya da eksik
// anahtarla açılışta kaybolmaz. `wrong_key_boot_test.dart` temiz kapatılmış
// dosyayı sınar; burada ana ve beyin veri tabanı ÜRETİM açıcılarıyla, kapanmadan
// kesilmiş hâlde (dosya + `-wal`) ve yanlarındaki yedeklerle açılır.
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/db_factory.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/database/sqlcipher_key_escape.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/features/brain/brain_persistence.dart';
import 'package:lifeos/features/brain/data/brain_database_factory.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:sqlite3/sqlite3.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.documents, this.cache);
  final Directory documents;
  final Directory cache;
  @override
  Future<String?> getApplicationDocumentsPath() async => documents.path;
  @override
  Future<String?> getTemporaryPath() async => cache.path;
}

// Uydurma, base64url alfabesinde; gerçek anahtar değil.
final _right = '${'R' * 43}=';
final _wrong = '${'W' * 43}=';
const _rowCount = 25;

Database _open(String path, String key) => sqlite3.open(path)
  ..execute("PRAGMA cipher = 'sqlcipher'")
  ..execute('PRAGMA legacy = 4')
  ..execute("PRAGMA key = '${escapeSqlCipherKey(key)}'");

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late Directory documents;
  late PathProviderPlatform previous;

  File doc(String name) => File('${documents.path}/$name');

  /// `-shm` hariç: yeniden üretilen paylaşımlı bellek dizinidir, veri taşımaz.
  Map<String, String> snapshot() => {
    for (final f in documents.listSync().whereType<File>())
      if (!f.path.endsWith('-shm'))
        f.uri.pathSegments.last:
            '${f.lengthSync()}:${sha256.convert(f.readAsBytesSync())}',
  };

  /// Satırları yalnız `-wal` içinde duran, kapanmadan kesilmiş veri tabanı.
  void crash(String name) {
    final live = '${root.path}/live.sqlite';
    final db = _open(live, _right)
      ..execute('PRAGMA journal_mode = WAL')
      ..execute('PRAGMA wal_autocheckpoint = 0')
      ..execute('PRAGMA user_version = $appSchemaVersion')
      ..execute('CREATE TABLE l2_025 (v TEXT)')
      ..execute('PRAGMA wal_checkpoint(TRUNCATE)');
    for (var i = 0; i < _rowCount; i++) {
      db.execute('INSERT INTO l2_025 VALUES (?)', ['satir $i']);
    }
    File(live).copySync(doc(name).path);
    File('$live-wal').copySync(doc('$name-wal').path);
    db.close();
    expect(doc('$name-wal').lengthSync(), greaterThan(0));
  }

  int rowsWithRightKey(String name) {
    final db = _open(doc(name).path, _right);
    try {
      return db.select('SELECT count(*) FROM l2_025').single.values.single
          as int;
    } finally {
      db.close();
    }
  }

  setUp(() {
    root = Directory.systemTemp.createTempSync('lifeos_l2_025_db_');
    documents = Directory('${root.path}/documents')..createSync();
    previous = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(
      documents,
      Directory('${root.path}/cache')..createSync(),
    );
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    DbInstanceGuard.reset();
  });
  tearDown(() {
    PathProviderPlatform.instance = previous;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    DbInstanceGuard.reset();
    root.deleteSync(recursive: true);
  });

  for (final (label, stored) in [
    ('hatalı', {'lifeos_db_active_key_id': 'v1', 'lifeos_db_key_v1': _wrong}),
    ('eksik', <String, String>{}),
  ]) {
    test('ana veri tabanı, $label anahtar: dosya, -wal ve yedekler '
        'aynen; doğru anahtar bütün satırları açar', () async {
      FlutterSecureStorage.setMockInitialValues(stored);
      crash('lifeos_encrypted.sqlite');
      for (final backup in ['pre-upgrade', 'pre-v22']) {
        doc(
          'lifeos_encrypted.sqlite',
        ).copySync(doc('lifeos_encrypted.$backup.sqlite').path);
      }
      final before = snapshot();
      final db = AppDatabase.forTesting(
        createAppDatabase(registration: DbInstanceRegistration()),
      );
      await expectLater(db.customSelect('SELECT 1').get(), throwsA(anything));
      await db.close();
      expect(snapshot(), before);
      expect(rowsWithRightKey('lifeos_encrypted.sqlite'), _rowCount);
    });

    test('beyin veri tabanı, $label anahtar: dosya ve -wal aynen; doğru '
        'anahtar bütün satırları açar', () async {
      FlutterSecureStorage.setMockInitialValues(stored);
      crash('brain.sqlite');
      final before = snapshot();
      final result = await openEncryptedBrainDatabase();
      expect(result.mode, BrainStorageMode.inMemoryFallback);
      await result.db.close();
      expect(snapshot(), before);
      expect(rowsWithRightKey('brain.sqlite'), _rowCount);
    });
  }
}

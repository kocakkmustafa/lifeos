// A database written by an earlier release of the storage packages still
// opens through the app's own opener, with every row, and can be written.
// The fixture was made with sqlite3 3.9.1 (bundled sqlite3mc) and drift
// 2.35.4 at schema 30, encrypted with the invented key below. It is kept as a
// file on purpose: never make it again with newer packages.
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/database/db_instance_guard.dart';
import 'package:lifeos/core/database/encryption_key_manager.dart';
import 'package:lifeos/core/database/finance_rollback_point.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Paths extends PathProviderPlatform {
  _Paths(this.root);
  final Directory root;
  @override
  Future<String?> getApplicationDocumentsPath() async => root.path;
  @override
  Future<String?> getTemporaryPath() async => root.path;
}

const _key = 'fixture-key-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=';
const _fixture = 'test/fixtures/app_db_v30_sqlite3_3_9_1.sqlite';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late PathProviderPlatform previousPaths;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({
      'lifeos_db_active_key_id': 'v1',
      'lifeos_db_key_v1': _key,
    });
    dir = Directory.systemTemp.createTempSync('lifeos_older_db_');
    File(
      _fixture,
    ).copySync(p.join(dir.path, FinanceRollbackPoint.mainFileName));
    previousPaths = PathProviderPlatform.instance;
    PathProviderPlatform.instance = _Paths(dir);
    EncryptionKeyManager.disableDevFallbackForTesting = true;
    DbInstanceGuard.reset();
  });

  tearDown(() {
    PathProviderPlatform.instance = previousPaths;
    EncryptionKeyManager.disableDevFallbackForTesting = false;
    dir.deleteSync(recursive: true);
  });

  Future<List<String>> payloads(AppDatabase db) async => [
    for (final row
        in await db
            .customSelect('SELECT payload FROM records ORDER BY occurred_at')
            .get())
      row.read<String>('payload'),
  ];

  test('the older file is encrypted', () {
    final header = Uint8List.fromList(
      File(_fixture).readAsBytesSync(),
    ).sublist(0, 15);
    expect(String.fromCharCodes(header), isNot('SQLite format 3'));
  });

  test('an older file opens with every row and takes a new write', () async {
    final written = [
      for (var i = 0; i < 200; i++) '{"title":"Örnek not $i","amount":$i.25}',
    ];

    var db = AppDatabase();
    expect(await payloads(db), written);
    final settings = await db.select(db.appSettings).getSingle();
    expect(settings.themeMode, 'dark');
    expect(settings.onboardingCompleted, isTrue);
    final check = await db.customSelect('PRAGMA quick_check').getSingle();
    expect(check.data.values.single, 'ok');

    await db
        .update(db.appSettings)
        .write(const AppSettingsCompanion(themeMode: Value('light')));
    await db.close();

    DbInstanceGuard.reset();
    db = AppDatabase();
    expect((await db.select(db.appSettings).getSingle()).themeMode, 'light');
    expect(await payloads(db), written);
    await db.close();
  });
}
